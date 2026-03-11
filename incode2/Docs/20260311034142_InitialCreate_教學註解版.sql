-- Migration 教學註解版: 20260311034142_InitialCreate
-- 目標：逐段對照 EF Core `migrationBuilder` 與 SQL Server DDL
-- 說明：此檔以「對照教學」為主，保留關鍵片段與語法差異。

/*
============================================================
[0] 核心觀念：EF Migration -> SQL
============================================================

C# (EF Core) 常見寫法：
1) migrationBuilder.CreateTable(...)      -> CREATE TABLE ...
2) table.Column<T>(type, nullable, ...)   -> 欄位型別/NULL/DEFAULT
3) table.PrimaryKey(...)                  -> CONSTRAINT ... PRIMARY KEY
4) table.ForeignKey(...)                  -> CONSTRAINT ... FOREIGN KEY REFERENCES ...
5) migrationBuilder.CreateIndex(...)      -> CREATE INDEX / CREATE UNIQUE INDEX
6) migrationBuilder.DropTable(...)        -> DROP TABLE ...

補充：
- `.Annotation("SqlServer:Identity", "1, 1")` -> `IDENTITY(1,1)`
- `defaultValue: true/false` -> `DEFAULT (1)/(0)`
- `defaultValueSql: "(getdate())"` -> `DEFAULT (getdate())`
- `unicode: false` + string -> `VARCHAR(...)`；否則多為 `NVARCHAR(...)`
*/

/*
============================================================
[1] CreateTable 基本對照（content_category）
============================================================

[C# migrationBuilder]
migrationBuilder.CreateTable(
    name: "content_category",
    columns: table => new
    {
        content_category_id = table.Column<int>(type: "int", nullable: false)
            .Annotation("SqlServer:Identity", "1, 1"),
        parent_category_id = table.Column<int>(type: "int", nullable: true),
        category_name = table.Column<string>(type: "nvarchar(100)", maxLength: 100, nullable: false),
        description = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: true),
        is_active = table.Column<int>(type: "int", nullable: false)
    },
    constraints: table =>
    {
        table.PrimaryKey("PK__content___0FFD1C56E08BA7CE", x => x.content_category_id);
        table.ForeignKey(
            name: "FK__content_c__paren__3D2915A8",
            column: x => x.parent_category_id,
            principalTable: "content_category",
            principalColumn: "content_category_id");
    });

[SQL]
*/
CREATE TABLE [content_category] (
    [content_category_id] INT IDENTITY(1,1) NOT NULL,
    [parent_category_id] INT NULL,
    [category_name] NVARCHAR(100) NOT NULL,
    [description] NVARCHAR(200) NULL,
    [is_active] INT NOT NULL,
    CONSTRAINT [PK__content___0FFD1C56E08BA7CE] PRIMARY KEY ([content_category_id]),
    CONSTRAINT [FK__content_c__paren__3D2915A8] FOREIGN KEY ([parent_category_id]) REFERENCES [content_category] ([content_category_id])
);

/*
重點差異：
- `maxLength: 100` 在 SQL 呈現為 `NVARCHAR(100)`。
- `nullable: false` 對應 `NOT NULL`；`true` 對應 `NULL`。
- 同表自我參照 FK（parent_category_id -> content_category_id）直接寫在 CONSTRAINT。
*/

/*
============================================================
[2] 預設值對照（mission）
============================================================

[C# migrationBuilder 關鍵片段]
- difficulty: defaultValue: "??"
- reset_type: defaultValue: "none"
- participant_count: defaultValue: 0
- is_featured: defaultValue: false
- is_active: defaultValue: true
- created_at: defaultValueSql: "(getdate())"

[SQL]
*/
CREATE TABLE [mission] (
    [mission_id] INT IDENTITY(1,1) NOT NULL,
    [mission_name] NVARCHAR(100) NOT NULL,
    [mission_detail] NVARCHAR(500) NOT NULL,
    [target_type] NVARCHAR(50) NOT NULL,
    [target_count] INT NOT NULL,
    [reward_points] INT NOT NULL,
    [reward_exp] INT NOT NULL,
    [category] NVARCHAR(50) NOT NULL,
    [difficulty] NVARCHAR(20) NULL CONSTRAINT [DF_mission_difficulty] DEFAULT (N'??'),
    [estimated_duration] NVARCHAR(50) NULL,
    [reset_type] NVARCHAR(50) NOT NULL CONSTRAINT [DF_mission_reset_type] DEFAULT (N'none'),
    [participant_count] INT NULL CONSTRAINT [DF_mission_participant_count] DEFAULT (0),
    [is_featured] BIT NULL CONSTRAINT [DF_mission_is_featured] DEFAULT (0),
    [last_reset_at] DATETIME NULL,
    [is_active] BIT NOT NULL CONSTRAINT [DF_mission_is_active] DEFAULT (1),
    [created_at] DATETIME NULL CONSTRAINT [DF_mission_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL,
    CONSTRAINT [PK__mission__B5419AB286128CD6] PRIMARY KEY ([mission_id])
);

/*
重點差異：
- `defaultValue` => 常值 DEFAULT。
- `defaultValueSql` => SQL 函式/表達式 DEFAULT。
- C# bool 預設值在 SQL Server 是 BIT 的 0/1。
*/

/*
============================================================
[3] 型別對照（user）
============================================================

[C# migrationBuilder 關鍵片段]
- email: varchar(150), unicode: false
- username: nvarchar(150)
- birthday: DateOnly -> date
- ResetTokenExpiry: DateTime -> datetime2

[SQL]
*/
CREATE TABLE [user] (
    [user_id] INT IDENTITY(1,1) NOT NULL,
    [email] VARCHAR(150) NOT NULL,
    [username] NVARCHAR(150) NOT NULL,
    [password] NVARCHAR(255) NOT NULL,
    [image_url] NVARCHAR(500) NULL,
    [phone] VARCHAR(15) NULL,
    [birthday] DATE NULL,
    [address] NVARCHAR(500) NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_user_created_at] DEFAULT (getdate()),
    [is_active] BIT NULL CONSTRAINT [DF_user_is_active] DEFAULT (1),
    [role_id] INT NULL,
    [employeeid] INT NULL,
    [ResetToken] NVARCHAR(500) NULL,
    [ResetTokenExpiry] DATETIME2 NULL,
    CONSTRAINT [PK__user__B9BE370FD7BBF0C4] PRIMARY KEY ([user_id]),
    CONSTRAINT [FK__user__role_id__46B27FE2] FOREIGN KEY ([role_id]) REFERENCES [role] ([role_id])
);

/*
============================================================
[4] 多重 FK + 自我參照（content）
============================================================

[C# migrationBuilder]
- category_id -> content_category
- parent_content_id -> content (自我參照)
- user_id -> user

[SQL]
*/
CREATE TABLE [content] (
    [content_id] INT IDENTITY(1,1) NOT NULL,
    [parent_content_id] INT NULL,
    [category_id] INT NULL,
    [user_id] INT NOT NULL,
    [title] NVARCHAR(200) NOT NULL,
    [body] NVARCHAR(MAX) NOT NULL,
    [type] INT NOT NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_content_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL CONSTRAINT [DF_content_updated_at] DEFAULT (getdate()),
    [is_active] INT NOT NULL,
    CONSTRAINT [PK__content__655FE51052A8D3D0] PRIMARY KEY ([content_id]),
    CONSTRAINT [FK__content__categor__3B40CD36] FOREIGN KEY ([category_id]) REFERENCES [content_category] ([content_category_id]),
    CONSTRAINT [FK__content__parent___3A4CA8FD] FOREIGN KEY ([parent_content_id]) REFERENCES [content] ([content_id]),
    CONSTRAINT [FK__content__user_id__3C34F16F] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

/*
============================================================
[5] 複合主鍵對照（follow）
============================================================

[C# migrationBuilder]
table.PrimaryKey("PK__follow__...", x => new { x.follower_id, x.followee_id });

[SQL]
*/
CREATE TABLE [follow] (
    [follower_id] INT NOT NULL,
    [followee_id] INT NOT NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_follow_created_at] DEFAULT (getdate()),
    CONSTRAINT [PK__follow__710D19E63DF3603E] PRIMARY KEY ([follower_id], [followee_id]),
    CONSTRAINT [FK__follow__followee__489AC854] FOREIGN KEY ([followee_id]) REFERENCES [user] ([user_id]),
    CONSTRAINT [FK__follow__follower__47A6A41B] FOREIGN KEY ([follower_id]) REFERENCES [user] ([user_id])
);

/*
============================================================
[6] Index 對照（一般、唯一、過濾條件）
============================================================

[C# migrationBuilder]
CreateIndex(name: "IX_orders_user_id", table: "orders", column: "user_id");
CreateIndex(name: "UQ__user__AB6E...", table: "user", column: "email", unique: true);
CreateIndex(
    name: "UX_User_Mission_Cycle",
    table: "mission_progress",
    columns: new[] { "user_id", "mission_id", "cycle_start_at" },
    unique: true,
    filter: "[cycle_start_at] IS NOT NULL");

[SQL]
*/
CREATE INDEX [IX_orders_user_id] ON [orders] ([user_id]);
CREATE UNIQUE INDEX [UQ__user__AB6E616435E209F4] ON [user] ([email]);
CREATE UNIQUE INDEX [UX_User_Mission_Cycle] ON [mission_progress] ([user_id], [mission_id], [cycle_start_at]) WHERE [cycle_start_at] IS NOT NULL;

/*
重點差異：
- `unique: true` -> `CREATE UNIQUE INDEX`
- `filter` -> `WHERE ...`（SQL Server 的 filtered index）
*/

/*
============================================================
[7] Down 對照（DropTable）
============================================================

[C# migrationBuilder]
migrationBuilder.DropTable(name: "chat_message");
...
migrationBuilder.DropTable(name: "role");

[SQL]
*/
DROP TABLE [chat_message];
-- ...中略（依 FK 依賴順序往上層刪除）...
DROP TABLE [role];

/*
============================================================
[8] 你可以怎麼讀 Migration
============================================================

建議閱讀順序：
1. 先看 `CreateTable` 的 columns（資料型別、NULL、DEFAULT）
2. 再看 constraints（PK/FK）
3. 最後看 `CreateIndex`
4. `Down` 只要確認刪除順序合理（避免 FK 衝突）

若你要，我下一版可以幫你把「全部 30+ 張表」做成逐表雙欄對照：
- 左邊：C# migrationBuilder 片段
- 右邊：完整 SQL 區塊
（會是超完整教材版）
*/
