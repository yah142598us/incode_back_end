-- SQL 執行順序完全指南
-- 以你提供的 SQL 為例，逐步拆解

/*
============================================================
[0] 先看答案：你的 SQL 順序是「完全正確」
============================================================

你的 SQL：
SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
GROUP BY d.DepartmentName
HAVING COUNT(e.Id) > 5
ORDER BY EmployeeCount DESC;

? 正確理由：按照 SQL Server 邏輯執行順序（不是寫的順序）完全合理

但首先要理解：「寫的順序」≠「執行的順序」
*/

/*
============================================================
[1] SQL 執行順序（SQL Server 實際執行）VS 寫的順序
============================================================

寫的順序（Syntax Order）：
1. SELECT
2. FROM
3. JOIN
4. WHERE
5. GROUP BY
6. HAVING
7. ORDER BY

執行的順序（Logical Order）：
1. FROM                    ← 先找表
2. JOIN                    ← 再關聯
3. WHERE                   ← 篩選行（聚合前）
4. GROUP BY                ← 分組
5. HAVING                  ← 篩選分組（聚合後）
6. SELECT                  ← 投影欄位
7. ORDER BY                ← 最後排序
*/

/*
============================================================
[2] 你的 SQL 逐步執行拆解
============================================================

原始 SQL：
SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
GROUP BY d.DepartmentName
HAVING COUNT(e.Id) > 5
ORDER BY EmployeeCount DESC;

*/

-- 第 1 步：FROM - 掃描 Employees 表
-- 虛擬結果：所有員工記錄
/*
Id | Name  | DepartmentId | Salary
1  | Alice | 10           | 60000
2  | Bob   | 10           | 45000  ← 後面會被篩掉
3  | Carol | 20           | 70000
4  | David | 10           | 55000
5  | Eve   | 30           | 75000
...
*/

-- 第 2 步：JOIN - 與 Departments 表關聯
-- ON e.DepartmentId = d.Id
/*
結果（部分）：
e.Id | e.Name | e.Salary | d.DepartmentId | d.DepartmentName
1    | Alice  | 60000    | 10             | Sales
2    | Bob    | 45000    | 10             | Sales
3    | Carol  | 70000    | 20             | Engineering
4    | David  | 55000    | 10             | Sales
5    | Eve    | 75000    | 30             | HR
...
*/

-- 第 3 步：WHERE - 篩選行（Salary > 50000）
-- 這是「聚合前過濾」，效率較好
/*
結果（只留 Salary > 50000）：
e.Id | e.Name | e.Salary | d.DepartmentId | d.DepartmentName
1    | Alice  | 60000    | 10             | Sales
3    | Carol  | 70000    | 20             | Engineering
4    | David  | 55000    | 10             | Sales
5    | Eve    | 75000    | 30             | HR
（Bob 被踢掉，因為 45000 <= 50000）
*/

-- 第 4 步：GROUP BY - 分組（按 DepartmentName）
/*
結果：
DepartmentName | Records in Group
Sales          | [Alice(60k), David(55k)]
Engineering    | [Carol(70k)]
HR             | [Eve(75k)]
*/

-- 第 5 步：HAVING - 篩選分組（COUNT(e.Id) > 5）
-- 這是「聚合後過濾」
/*
計算每分組的 COUNT(e.Id)：
Sales      → 2 人 > 5? NO → 被踢掉
Engineering → 1 人 > 5? NO → 被踢掉
HR         → 1 人 > 5? NO → 被踢掉

哦，這個例子沒人通過... 讓我改成：
HAVING COUNT(e.Id) > 1
*/

-- 第 6 步：SELECT - 投影欄位
-- 這時候「聚合已經完成」，才可以用 COUNT()
/*
結果：
DepartmentName | EmployeeCount
Sales          | 2
Engineering    | 1
HR             | 1
*/

-- 第 7 步：ORDER BY - 排序
/*
結果（按 EmployeeCount DESC）：
DepartmentName | EmployeeCount
Sales          | 2
Engineering    | 1
HR             | 1
*/

/*
============================================================
[3] 為什麼「寫的順序」和「執行的順序」不一樣？
============================================================

寫：SELECT
執行：FROM 開始

原因：SELECT 最後執行，因為：
- 需要知道有哪些行（FROM）
- 需要知道聚合結果（GROUP BY 後）
- 才能決定「投影哪些欄位」

舉例說明：
你寫了 SELECT COUNT(e.Id) AS EmployeeCount
但如果 COUNT() 還沒算，怎麼投影？
→ 所以 COUNT() 要在 GROUP BY 時計算，SELECT 才投影結果
*/

/*
============================================================
[4] 關鍵順序檢查清單
============================================================

你的 SQL 為什麼是對的：

? WHERE (Salary > 50000) 在 GROUP BY 前
  → 正確！篩選「聚合前」的個別行，這樣效率好
  
? HAVING (COUNT(e.Id) > 5) 在 GROUP BY 後
  → 正確！篩選「聚合後」的分組結果
  
? ORDER BY 在最後
  → 正確！排序一定要最後，這樣效率好

為什麼不能反過來？

錯誤範例 1：
SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
GROUP BY d.DepartmentName
WHERE e.Salary > 50000           ← ? 錯誤：WHERE 在 GROUP BY 後
HAVING COUNT(e.Id) > 5
ORDER BY EmployeeCount DESC;

為什麼錯？
- GROUP BY 後，只剩下聚合結果（按部門分組）
- WHERE 需要「個別行」的 e.Salary，但這時已經消失
- → 語法錯誤：「e.Salary」不在聚合中

正確做法：用 HAVING 代替
SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
GROUP BY d.DepartmentName
HAVING COUNT(e.Id) > 5           ← ? 用 HAVING，不是 WHERE
ORDER BY EmployeeCount DESC;

錯誤範例 2：
SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
ORDER BY EmployeeCount DESC;     ← ? 錯誤：沒有 GROUP BY，COUNT 怎麼算？
GROUP BY d.DepartmentName
HAVING COUNT(e.Id) > 5

為什麼錯？
- ORDER BY 放在 GROUP BY 前，邏輯上錯
- 寫的順序上，GROUP BY 寫在最後（語法錯誤）

*/

/*
============================================================
[5] 你的 SQL 和 incode2 專案的對應
============================================================

你的 SQL 用的技巧在 incode2 的 ContentService 也會用到：

例如：統計「每個分類下有多少條評論」
*/

-- 對應的 incode2 邏輯範例：
SELECT 
    cc.category_name,
    COUNT(c.content_id) AS ContentCount
FROM content c
INNER JOIN content_category cc ON c.category_id = cc.content_category_id
WHERE c.is_active = 1                    -- ← 聚合前篩選
GROUP BY cc.category_name
HAVING COUNT(c.content_id) > 5           -- ← 聚合後篩選（只顯示 5+ 篇)
ORDER BY ContentCount DESC;

執行順序同樣是：
1. FROM content
2. JOIN content_category
3. WHERE c.is_active = 1（只看有效內容）
4. GROUP BY cc.category_name（按分類分組）
5. HAVING COUNT(...) > 5（只要 5 篇以上的分類）
6. SELECT（投影分類名 + 計數）
7. ORDER BY（按計數降序）

/*
============================================================
[6] WHERE vs HAVING 如何選擇？
============================================================

WHERE：篩選「個別行」（聚合前）
- 不能用聚合函式（COUNT/SUM/AVG）
- 可以用欄位直接條件
- 執行早，效率好

HAVING：篩選「分組」（聚合後）
- 一定要用聚合函式
- 不能用非聚合欄位的直接條件
- 執行晚，但通常分組少，所以快

你的 SQL 設計很好：
- WHERE e.Salary > 50000       ← 先踢掉低薪員工（減少分組量）
- HAVING COUNT(e.Id) > 5       ← 再踢掉人數少的部門

如果反過來，HAVING 要計算所有員工的計數，效率會差。

/*
============================================================
[7] 完整 SQL 執行順序對照表
============================================================

| 執行順序 | 語句         | 作用                      | 例子                      |
|---------|-------------|---------------------------|--------------------------|
| 1       | FROM        | 定位表                    | FROM Employees e          |
| 2       | JOIN        | 關聯多表                  | INNER JOIN Departments d  |
| 3       | WHERE       | 篩選行（聚合前）          | WHERE e.Salary > 50000    |
| 4       | GROUP BY    | 分組                      | GROUP BY d.DepartmentName |
| 5       | HAVING      | 篩選分組（聚合後）        | HAVING COUNT(e.Id) > 5    |
| 6       | SELECT      | 投影欄位（聚合結果）      | SELECT d.DepartmentName   |
| 7       | DISTINCT    | 去重（如果有）            | SELECT DISTINCT ...       |
| 8       | ORDER BY    | 排序（最後）              | ORDER BY EmployeeCount    |
| 9       | OFFSET/FETCH| 分頁（最後）              | OFFSET 10 ROWS FETCH ...  |

（注：DISTINCT 在 SELECT 後但 ORDER BY 前）

/*
============================================================
[8] 常見錯誤與修正
============================================================

錯誤 1：WHERE 寫聚合函式
SELECT DepartmentId, COUNT(*) AS EmpCount
FROM Employees
WHERE COUNT(*) > 5                   ← ? 錯誤
GROUP BY DepartmentId;

修正：用 HAVING
SELECT DepartmentId, COUNT(*) AS EmpCount
FROM Employees
GROUP BY DepartmentId
HAVING COUNT(*) > 5;                 ← ? 正確

原因：COUNT() 需要 GROUP BY 先執行，WHERE 不能用聚合函式。

---

錯誤 2：WHERE 用選別名（ORDER BY 才行）
SELECT DepartmentId, COUNT(*) AS EmpCount
FROM Employees
WHERE EmpCount > 5                   ← ? 錯誤
GROUP BY DepartmentId;

修正：用欄位或 HAVING
SELECT DepartmentId, COUNT(*) AS EmpCount
FROM Employees
GROUP BY DepartmentId
HAVING COUNT(*) > 5;                 ← ? 正確

原因：WHERE 執行時，SELECT 別名還沒產生。

---

錯誤 3：GROUP BY 少欄位
SELECT DepartmentId, Name, COUNT(*) AS EmpCount
FROM Employees
GROUP BY DepartmentId;               ← ? 錯誤（Name 沒在 GROUP BY）

修正：所有非聚合欄位都加 GROUP BY
SELECT DepartmentId, Name, COUNT(*) AS EmpCount
FROM Employees
GROUP BY DepartmentId, Name;         ← ? 正確

或改成聚合函式：
SELECT DepartmentId, MAX(Name) AS LatestName, COUNT(*) AS EmpCount
FROM Employees
GROUP BY DepartmentId;               ← ? 正確

（SQL Server 有 ANSI 規則，不允許非聚合欄位不在 GROUP BY）

---

錯誤 4：ORDER BY 用欄位別名（有些資料庫可以，但不通用）
SELECT DepartmentId, COUNT(*) AS EmpCount
FROM Employees
GROUP BY DepartmentId
ORDER BY EmpCount DESC;              ← ? 通常可以（但依資料庫）

更保險做法：
SELECT DepartmentId, COUNT(*) AS EmpCount
FROM Employees
GROUP BY DepartmentId
ORDER BY COUNT(*) DESC;              ← ? 最安全

/*
============================================================
[9] 你的 SQL 再驗證一次（保證無誤）
============================================================

SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
GROUP BY d.DepartmentName
HAVING COUNT(e.Id) > 5
ORDER BY EmployeeCount DESC;

執行順序檢查：

1. FROM Employees e
   ? 最先掃 Employees 表

2. INNER JOIN Departments d ON e.DepartmentId = d.Id
   ? ?聯 Departments，在 WHERE 前

3. WHERE e.Salary > 50000
   ? 篩選個別行（聚合前），效率好
   ? 使用表格欄位（e.Salary），合法

4. GROUP BY d.DepartmentName
   ? 按部門分組，合理

5. HAVING COUNT(e.Id) > 5
   ? 篩選分組（計數 > 5），合法
   ? HAVING 用聚合函式，正確

6. SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
   ? 投影：分組的部門名 + 計數
   ? 別名 EmployeeCount 可用於 ORDER BY

7. ORDER BY EmployeeCount DESC
   ? 排序是最後一步，用別名是合法的
   ? DESC 降序，員工最多的部門優先

結論：??? 完全正確！無任何問題。

/*
============================================================
[10] 延伸：你可以怎麼優化或變化
============================================================

變化 1：加上部門 ID（可能有同名部門）
SELECT d.DepartmentId, d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
GROUP BY d.DepartmentId, d.DepartmentName  ← 加入 DepartmentId
HAVING COUNT(e.Id) > 5
ORDER BY EmployeeCount DESC;

變化 2：加平均薪資
SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount, AVG(e.Salary) AS AvgSalary
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
GROUP BY d.DepartmentName
HAVING COUNT(e.Id) > 5
ORDER BY EmployeeCount DESC, AvgSalary DESC;

變化 3：子查詢（另一種寫法）
SELECT DepartmentName, EmployeeCount
FROM (
    SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
    FROM Employees e
    INNER JOIN Departments d ON e.DepartmentId = d.Id
    WHERE e.Salary > 50000
    GROUP BY d.DepartmentName
    HAVING COUNT(e.Id) > 5
) AS DeptStats
ORDER BY EmployeeCount DESC;

變化 4：用 CTE（Common Table Expression）
WITH DeptStats AS (
    SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
    FROM Employees e
    INNER JOIN Departments d ON e.DepartmentId = d.Id
    WHERE e.Salary > 50000
    GROUP BY d.DepartmentName
    HAVING COUNT(e.Id) > 5
)
SELECT DepartmentName, EmployeeCount
FROM DeptStats
ORDER BY EmployeeCount DESC;

變化 5：加分頁（常用在 web API）
SELECT d.DepartmentName, COUNT(e.Id) AS EmployeeCount
FROM Employees e
INNER JOIN Departments d ON e.DepartmentId = d.Id
WHERE e.Salary > 50000
GROUP BY d.DepartmentName
HAVING COUNT(e.Id) > 5
ORDER BY EmployeeCount DESC
OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY;  ← 取前 10 筆

（OFFSET/FETCH 一定要在 ORDER BY 後）

/*
============================================================
[11] 和 incode2 專案的實務連結
============================================================

你在 incode2 的 ContentService.GetContents() 可能會寫類似的 SQL：

需求：「列出有超過 10 個有效回覆的貼文」
*/

SELECT 
    c.content_id,
    c.title,
    COUNT(DISTINCT cr.content_id) AS ReplyCount
FROM content c
LEFT JOIN content cr ON c.content_id = cr.parent_content_id AND cr.is_active = 1
WHERE c.is_active = 1
    AND c.type = 1                      -- ← 只看原始貼文（非回覆）
GROUP BY c.content_id, c.title
HAVING COUNT(DISTINCT cr.content_id) > 10
ORDER BY ReplyCount DESC;

執行順序完全同理：
1. FROM → 掃 content 主表
2. LEFT JOIN → 關聯回覆樹
3. WHERE → 篩選有效且是原文
4. GROUP BY → 按貼文分組
5. HAVING → 只要 10+ 回覆的貼文
6. SELECT → 投影貼文 ID、標題、回覆數
7. ORDER BY → 按回覆數降序

/*
============================================================
[最終總結]
============================================================

你的 SQL 順序：? 完全正確

記住核心規則：
1. FROM > JOIN > WHERE > GROUP BY > HAVING > SELECT > ORDER BY
2. WHERE：行級過濾（聚合前）
3. HAVING：組級過濾（聚合後）
4. SELECT：投影（不能亂放）
5. ORDER BY：排序（最後）

下次寫 SQL 時，按照「執行順序」思考，會更清晰。
*/
