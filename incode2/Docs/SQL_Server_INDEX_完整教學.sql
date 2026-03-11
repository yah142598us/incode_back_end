-- SQL Server INDEX 完整指南
-- 配合 incode2 專案實例講解

/*
============================================================
[0] 核心概念：為什麼要建 INDEX？
============================================================

沒有 INDEX（掃表方式）：
SELECT * FROM content WHERE category_id = 5;
→ SQL Server 要掃 content 表的「所有行」，逐行比較 category_id == 5
→ 如果有 100 萬筆內容，就要 100 萬次比較（Full Table Scan）

有 INDEX（樹狀查詢）：
CREATE INDEX IX_content_category_id ON content(category_id);
→ SQL Server 會在 category_id 上建立「排序結構」（通常是 B+ 樹）
→ 直接定位到值為 5 的分支，可能只需 log(N) 次查詢
→ 效率差異：從 100 萬 → 可能 20 次查詢（極大加速）

缺點：
- 佔用磁碟空間
- 新增/更新/刪除資料時，INDEX 也要維護（變慢）
- 過多 INDEX 會拖累寫入性能

所以：「讀多寫少」的欄位才建 INDEX。
*/

/*
============================================================
[1] CREATE INDEX 基本語法
============================================================
*/

-- 1-1. 單欄位 INDEX（你們專案最常見）
CREATE INDEX [IX_content_category_id] ON [content] ([category_id]);

-- 語法拆解：
-- CREATE INDEX         = 建立非唯一索引
-- [IX_content_category_id]  = 索引名稱（慣例：IX_表名_欄位名）
-- ON [content]              = 作用於 content 表
-- ([category_id])           = 索引的欄位

-- 1-2. 多欄位 INDEX（複合索引）
CREATE INDEX [idx_point_log_source] ON [point_log] ([source_type], [source_id]);

-- 前導欄位 source_type，次要欄位 source_id
-- 效率：適合 WHERE source_type = '...' AND source_id = 123
-- 不適合：WHERE source_id = 123（沒有 source_type 前導會跳過索引）

-- 1-3. UNIQUE INDEX（唯一性約束）
CREATE UNIQUE INDEX [UQ__user__AB6E616435E209F4] ON [user] ([email]);

-- 意思：email 不可重複（同時施加唯一性與索引效益）
-- 慣例：前綴 UQ 表示 UNIQUE

-- 1-4. 過濾條件 INDEX（Filtered Index）
CREATE UNIQUE INDEX [UX_User_Mission_Cycle] ON [mission_progress] ([user_id], [mission_id], [cycle_start_at])
WHERE [cycle_start_at] IS NOT NULL;

-- WHERE 子句限制：只對滿足條件的行建立索引
-- 場景：若 cycle_start_at 多數為 NULL，建索引時忽略它們
-- 效益：索引更小、維護成本更低

/*
============================================================
[2] 你們專案中的 INDEX 分析
============================================================
*/

-- 2-1. 最常被查的：content.category_id
CREATE INDEX [IX_content_category_id] ON [content] ([category_id]);

-- 為什麼要建？
-- 場景：ContentService.GetContents() 會做 WHERE category_id = X 的過濾
-- 沒索引：每次列表查詢要掃整個 content 表
-- 有索引：直接找到該分類下的所有內容

-- 2-2. 外鍵關聯多欄位
CREATE INDEX [IX_content_interaction_category_id] ON [content_interaction] ([category_id]);
CREATE INDEX [IX_content_interaction_content_id] ON [content_interaction] ([content_id]);
CREATE INDEX [IX_content_interaction_user_id] ON [content_interaction] ([user_id]);

-- 為什麼拆成三個？
-- - 不同查詢可能按不同欄位過濾
-- - 例如「查某內容的所有互動」→ WHERE content_id = X
-- - 「查某使用者的所有讚」→ WHERE user_id = X AND category_id = 1

-- 2-3. 複合查詢（打賞記錄）
CREATE INDEX [idx_point_log_source] ON [point_log] ([source_type], [source_id]);
CREATE INDEX [idx_point_log_user_time] ON [point_log] ([user_id], [created_at]);

-- 為什麼這樣設計？
-- idx_point_log_source：
--   → WHERE source_type = 'tip' AND source_id = 123（很快）
--   → WHERE source_type = 'tip'（可用）
--   → WHERE source_id = 123（跳過索引，不會用）
//
// idx_point_log_user_time：
//   → WHERE user_id = 5 AND created_at > '2025-01-01'（很快）
//   → WHERE user_id = 5（可用）
//   → WHERE created_at > '2025-01-01'（跳過索引）

// 2-4. 分頁常用
CREATE INDEX [point_recharge_index_3] ON [point_recharge] ([user_id], [created_at]);

// 場景：「查該使用者最近的儲值記錄」→ 先按 user_id 分組，再按時間排序
// 效率：直接在索引上讀，不用掃回 heap

/*
============================================================
[3] INDEX 選擇決策樹（依據什麼條件建？）
============================================================
*/

-- 檢查清單：
-- ? 這個欄位會在 WHERE 子句被使用？
-- ? 這個欄位會在 JOIN ON 條件被使用？
-- ? 這個欄位會在 ORDER BY 排序被使用？
-- ? 這個欄位會在 GROUP BY 被使用？
-- ? 這個欄位值的「離散度」夠高？（如果 80% 都是同一值，INDEX 效益低）
-- ? 寫入頻率不要太高？（INSERT/UPDATE/DELETE 頻繁會拖累索引維護）

-- 應該建 INDEX：
-- - user_id（Foreign Key，常被 WHERE/JOIN 使用）
-- - created_at（常被排序、時間範圍查詢）
-- - category_id（過濾常用）
-- - email, username（作為唯一約束 + 登入查詢）

-- 不應該建 INDEX：
-- - is_active（通常只有 0/1，離散度低）
-- - description（字長長，索引自身就佔空間）
-- - body（內容超大，且通常不在 WHERE 用）

/*
============================================================
[4] 你們專案的 INDEX 清單解讀
============================================================
*/

-- 外鍵 INDEX（FK 一定要建）
-- 原因：FK 用於 JOIN，JOIN 要快就要 INDEX FK 欄位
CREATE INDEX [IX_chat_session_user_id] ON [chat_session] ([user_id]);
CREATE INDEX [IX_content_user_id] ON [content] ([user_id]);
CREATE INDEX [IX_orders_user_id] ON [orders] ([user_id]);
-- ... 共 20+ 個 FK INDEX

-- 唯一性 INDEX（UNIQUE CONSTRAINT）
CREATE UNIQUE INDEX [UQ__user__AB6E616435E209F4] ON [user] ([email]);
CREATE UNIQUE INDEX [UQ__user__F3DBC572D7FD706C] ON [user] ([username]);
CREATE UNIQUE INDEX [UQ__point_re__465C81B85405B334] ON [point_recharge] ([order_no]);
CREATE UNIQUE INDEX [UQ__point_ty__543C4FD97A2B551B] ON [point_type_definition] ([type_name]);
-- 好處：不只檢查唯一性，同時提速查詢

-- 複合 INDEX（多欄位搭配常用的查詢模式）
CREATE INDEX [idx_point_log_source] ON [point_log] ([source_type], [source_id]);
-- ↑ 打賞查詢常用

CREATE INDEX [idx_point_log_user_time] ON [point_log] ([user_id], [created_at]);
-- ↑ 個人點數歷史查詢常用

CREATE INDEX [point_recharge_index_3] ON [point_recharge] ([user_id], [created_at]);
-- ↑ 個人儲值歷史查詢常用

-- 過濾 INDEX（WHERE 條件限制）
CREATE UNIQUE INDEX [UX_User_Mission_Cycle] ON [mission_progress] ([user_id], [mission_id], [cycle_start_at])
WHERE [cycle_start_at] IS NOT NULL;
-- 原因：cycle_start_at 很多 NULL，過濾掉它們可以縮小索引

/*
============================================================
[5] 實際範例：你們 ContentService 的查詢
============================================================
*/

-- 你們 ContentService.GetContents() 的虛擬 SQL：
SELECT 
    c.content_id, c.title, c.body, c.type,
    COUNT(CASE WHEN ci.category_id = 1 THEN 1 END) AS LikeCount,
    COUNT(DISTINCT cr.content_id) AS ReplyCount
FROM content c
LEFT JOIN content_interaction ci ON c.content_id = ci.content_id
LEFT JOIN content cr ON c.content_id = cr.parent_content_id
WHERE 
    c.is_active = 1
    AND c.category_id = @categoryId          -- ← 需要 IX_content_category_id
    AND c.type IN (1, 2, 3)
    AND (c.title LIKE @keyword OR c.body LIKE @keyword)
ORDER BY c.created_at DESC
OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY;

-- 應該有的 INDEX：
-- 1. IX_content_category_id              ? (在檔案中有)
-- 2. IX_content_type                     ? (沒看到，若查詢多按 type 過濾可以加)
-- 3. IX_content_created_at               ? (ORDER BY created_at，沒索引會排序慢)

/*
============================================================
[6] INDEX 與 PRIMARY KEY / FOREIGN KEY 的關係
============================================================
*/

-- 6-1. PRIMARY KEY 自動帶 CLUSTERED INDEX
CREATE TABLE [content] (
    [content_id] INT PRIMARY KEY,  -- ← 自動建 CLUSTERED INDEX
    [category_id] INT,
    ...
);
-- 解釋：表的「實際資料排列順序」就是按 PK（content_id）

-- 6-2. FOREIGN KEY 需要另外建 INDEX
CREATE TABLE [content] (
    [content_id] INT PRIMARY KEY,
    [category_id] INT,
    CONSTRAINT FK_content_category FOREIGN KEY ([category_id]) 
        REFERENCES [content_category] ([content_category_id])
);

CREATE INDEX [IX_content_category_id] ON [content] ([category_id]);
-- ↑ 為什麼要分開？
-- - PK 已經有 CLUSTERED INDEX（資料本身的排列）
-- - FK 欄位另建 NON-CLUSTERED INDEX，幫助 JOIN 時快速定位

// 6-3. 同時滿足 PK 和 FK 的場景
CREATE TABLE [follow] (
    [follower_id] INT NOT NULL,
    [followee_id] INT NOT NULL,
    PRIMARY KEY ([follower_id], [followee_id]),  -- ← 複合 PK，CLUSTERED
    FOREIGN KEY ([followee_id]) REFERENCES [user] ([user_id])
);

CREATE INDEX [IX_follow_followee_id] ON [follow] ([followee_id]);
// ↑ 雖然 PK 包含 follower_id，但 FK 用 followee_id
//   查詢「A 被誰追蹤」需要按 followee_id 找，所以要額外 INDEX

/*
============================================================
[7] EF Core 自動產生的 INDEX 對照
============================================================

在 Migration 中：
*/

migrationBuilder.CreateIndex(
    name: "IX_content_category_id",
    table: "content",
    column: "category_id");

-- 對應的 SQL 是：
CREATE INDEX [IX_content_category_id] ON [content] ([category_id]);

-- EF Core 的 Fluent API 寫法例子：
/*
modelBuilder.Entity<Content>()
    .HasIndex(c => c.CategoryId)
    .HasName("IX_content_category_id");

modelBuilder.Entity<PointLog>()
    .HasIndex(p => new { p.SourceType, p.SourceId })
    .HasName("idx_point_log_source");

modelBuilder.Entity<MissionProgress>()
    .HasIndex(m => new { m.UserId, m.MissionId, m.CycleStartAt })
    .HasName("UX_User_Mission_Cycle")
    .IsUnique()
    .HasFilter("[cycle_start_at] IS NOT NULL");
*/

/*
============================================================
[8] 性能測試：有 INDEX vs 沒 INDEX
============================================================

場景：查詢「分類 ID = 5 的所有內容」
假設 content 表有 1,000,000 筆資料

?有 INDEX（Full Table Scan）：
SELECT * FROM content WHERE category_id = 5;
執行時間：~2000 ms（掃 100 萬行）
IO 讀取：~4000 頁

有 INDEX（Seek）：
SELECT * FROM content WHERE category_id = 5;
執行時間：~5 ms（樹狀查詢）
IO 讀取：~30 頁

性能差異：400 倍！

你可以在 SQL Server Management Studio 用「顯示執行計畫」查看：
- 有索引 → Index Seek（綠色，好）
- 沒索引 → Table Scan（紅色，慢）
*/

/*
============================================================
[9] 你們專案的建議檢視清單
============================================================

已建立且合理的 INDEX：
? 所有 Foreign Key 欄位都建了
? Email/Username 用 UNIQUE INDEX（登入查詢加速）
? 複合查詢的前導欄位有索引（point_log_source、point_log_user_time）
? 過濾索引用在 cycle_start_at（減少 NULL 拖累）

可能不足的 INDEX：
? content.type - 若常按類型過濾，可以加
? content.created_at - 若常按時間排序，可以加
? content_interaction.created_at - 互動時間軸查詢

若要驗證，可以用以下 SQL 查看欄位存取熱度：
*/

-- 查看最常被用於 WHERE/JOIN/ORDER BY 的欄位
SELECT 
    OBJECT_NAME(s.object_id) AS TableName,
    c.name AS ColumnName,
    s.user_seeks + s.user_scans + s.user_lookups AS UsageCount
FROM sys.dm_db_column_store_row_group_physical_stats s
JOIN sys.columns c ON s.object_id = c.object_id
ORDER BY UsageCount DESC;

-- 查看有哪些索引沒被用過（可以刪）
SELECT 
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    s.user_seeks + s.user_scans + s.user_lookups AS UsageCount
FROM sys.indexes i
LEFT JOIN sys.dm_db_index_usage_stats s ON i.object_id = s.object_id AND i.index_id = s.index_id
WHERE database_id = DB_ID()
ORDER BY UsageCount ASC;

/*
============================================================
[10] 總結：建立 INDEX 的關鍵條件
============================================================

何時建 INDEX：
1. 是 Foreign Key（幾乎一定要）
2. 是 UNIQUE 約束（登入/身分查詢）
3. 在 WHERE 常用（經常被過濾的欄位）
4. 在 ORDER BY 常用（排序涉及的欄位）
5. 在 JOIN ON 常用（關聯查詢）
6. 複合查詢時，前導欄位要最常被使用

何時不建 INDEX：
1. 寫入非常頻繁的表（例如日誌表，但你們有點數日誌要快速插入）
2. 離散度低（同一值佔 >80%）
3. 欄位長度太大（文本索引空間浪費）
4. 從不在 WHERE/JOIN/ORDER BY/GROUP BY 出現

慣例：
- 索引名稱：IX_表名_欄位，或 UQ__表名__序號（系統產生）
- 複合索引：按查詢頻率排序欄位（最常用的前導）
- 過濾索引：WHERE 子句用於排除 NULL 或特定值

你們的專案做得不錯，索引佈局合理！
*/
