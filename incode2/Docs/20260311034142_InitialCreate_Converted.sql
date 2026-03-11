-- Migration: 20260311034142_InitialCreate
-- Source: EF Core Migration `Up` / `Down`
-- Database: SQL Server

/* =========================================
   UP
   ========================================= */

CREATE TABLE [content_category] (
    [content_category_id] INT IDENTITY(1,1) NOT NULL,
    [parent_category_id] INT NULL,
    [category_name] NVARCHAR(100) NOT NULL,
    [description] NVARCHAR(200) NULL,
    [is_active] INT NOT NULL,
    CONSTRAINT [PK__content___0FFD1C56E08BA7CE] PRIMARY KEY ([content_category_id]),
    CONSTRAINT [FK__content_c__paren__3D2915A8] FOREIGN KEY ([parent_category_id]) REFERENCES [content_category] ([content_category_id])
);

CREATE TABLE [interaction_category] (
    [interaction_category_id] INT IDENTITY(1,1) NOT NULL,
    [name] NVARCHAR(100) NOT NULL,
    [description] NVARCHAR(200) NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_interaction_category_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL CONSTRAINT [DF_interaction_category_updated_at] DEFAULT (getdate()),
    [is_active] INT NOT NULL,
    CONSTRAINT [PK__interact__45DCC9961C981550] PRIMARY KEY ([interaction_category_id])
);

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

CREATE TABLE [point_type_definition] (
    [point_type_definition_id] INT IDENTITY(1,1) NOT NULL,
    [type_name] NVARCHAR(50) NOT NULL,
    [display_name] NVARCHAR(100) NOT NULL,
    [category] VARCHAR(20) NOT NULL,
    [is_active] BIT NOT NULL CONSTRAINT [DF_point_type_definition_is_active] DEFAULT (1),
    [created_at] DATETIME NULL CONSTRAINT [DF_point_type_definition_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL,
    CONSTRAINT [PK__point_ty__E69D541F652B6C64] PRIMARY KEY ([point_type_definition_id])
);

CREATE TABLE [product] (
    [product_id] INT IDENTITY(1,1) NOT NULL,
    [name] NVARCHAR(100) NOT NULL,
    [description] NVARCHAR(500) NULL,
    [image_name] NVARCHAR(100) NULL,
    [type] NVARCHAR(100) NULL,
    [series] NVARCHAR(100) NULL,
    [is_physical] BIT NOT NULL,
    [point] INT NOT NULL,
    [stock] INT NOT NULL,
    [created_at] DATETIME NOT NULL CONSTRAINT [DF_product_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NOT NULL CONSTRAINT [DF_product_updated_at] DEFAULT (getdate()),
    [on_sale] BIT NOT NULL CONSTRAINT [DF_product_on_sale] DEFAULT (1),
    CONSTRAINT [PK__product__47027DF552D294D0] PRIMARY KEY ([product_id])
);

CREATE TABLE [role] (
    [role_id] INT NOT NULL,
    [role_name] VARCHAR(20) NULL,
    [authority] INT NULL,
    CONSTRAINT [PK__role__760965CC2A1CCCE6] PRIMARY KEY ([role_id])
);

CREATE TABLE [pointchange] (
    [pointchange_id] INT IDENTITY(1,1) NOT NULL,
    [product_id] INT NOT NULL,
    [point] INT NOT NULL,
    [updated_at] DATETIME NOT NULL CONSTRAINT [DF_pointchange_updated_at] DEFAULT (getdate()),
    CONSTRAINT [PK__pointcha__314D95DCA6FCEB27] PRIMARY KEY ([pointchange_id]),
    CONSTRAINT [FK__pointchan__produ__5F7E2DAC] FOREIGN KEY ([product_id]) REFERENCES [product] ([product_id])
);

CREATE TABLE [productimage] (
    [productimage_id] INT IDENTITY(1,1) NOT NULL,
    [product_id] INT NOT NULL,
    [image_name] NVARCHAR(50) NULL,
    CONSTRAINT [PK__producti__EBDC9A4A3F03438C] PRIMARY KEY ([productimage_id]),
    CONSTRAINT [FK__productim__produ__607251E5] FOREIGN KEY ([product_id]) REFERENCES [product] ([product_id])
);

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

CREATE TABLE [chat_session] (
    [chat_session_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [title] NVARCHAR(100) NOT NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_chat_session_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL CONSTRAINT [DF_chat_session_updated_at] DEFAULT (getdate()),
    [ishumanmode] BIT NOT NULL,
    CONSTRAINT [PK__chat_ses__B39120D4F6412F6B] PRIMARY KEY ([chat_session_id]),
    CONSTRAINT [FK__chat_sess__user___625A9A57] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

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

CREATE TABLE [follow] (
    [follower_id] INT NOT NULL,
    [followee_id] INT NOT NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_follow_created_at] DEFAULT (getdate()),
    CONSTRAINT [PK__follow__710D19E63DF3603E] PRIMARY KEY ([follower_id], [followee_id]),
    CONSTRAINT [FK__follow__followee__489AC854] FOREIGN KEY ([followee_id]) REFERENCES [user] ([user_id]),
    CONSTRAINT [FK__follow__follower__47A6A41B] FOREIGN KEY ([follower_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [mission_progress] (
    [mission_progress_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [mission_id] INT NOT NULL,
    [current_count] INT NOT NULL,
    [status] NVARCHAR(50) NOT NULL CONSTRAINT [DF_mission_progress_status] DEFAULT (N'ongoing'),
    [accepted_at] DATETIME NULL CONSTRAINT [DF_mission_progress_accepted_at] DEFAULT (getdate()),
    [completed_at] DATETIME NULL,
    [rewarded_at] DATETIME NULL,
    [cycle_start_at] DATETIME NULL,
    [cycle_end_at] DATETIME NULL,
    CONSTRAINT [PK__mission___F43E603D79F28407] PRIMARY KEY ([mission_progress_id]),
    CONSTRAINT [FK__mission_p__missi__503BEA1C] FOREIGN KEY ([mission_id]) REFERENCES [mission] ([mission_id]),
    CONSTRAINT [FK__mission_p__user___4F47C5E3] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [notifications] (
    [notifications_id] INT IDENTITY(1,1) NOT NULL,
    [target_user_id] INT NULL,
    [title] NVARCHAR(255) NOT NULL,
    [content] NVARCHAR(255) NOT NULL,
    [category] NVARCHAR(50) NULL,
    [related_id] NVARCHAR(100) NULL,
    [link_url] NVARCHAR(500) NULL,
    [is_read] BIT NULL CONSTRAINT [DF_notifications_is_read] DEFAULT (0),
    [created_at] DATETIME NULL CONSTRAINT [DF_notifications_created_at] DEFAULT (getdate()),
    CONSTRAINT [PK__notifica__144A108BD3C5253D] PRIMARY KEY ([notifications_id]),
    CONSTRAINT [FK__notificat__targe__5AB9788F] FOREIGN KEY ([target_user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [orders] (
    [order_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [total_point] INT NOT NULL,
    [order_date] DATETIME NOT NULL CONSTRAINT [DF_orders_order_date] DEFAULT (getdate()),
    [remark] NVARCHAR(300) NULL,
    [status] NVARCHAR(50) NOT NULL,
    [canceled_at] DATETIME NULL,
    CONSTRAINT [PK__orders__46596229E1323C0A] PRIMARY KEY ([order_id]),
    CONSTRAINT [FK__orders__user_id__5BAD9CC8] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [point_log] (
    [point_log_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [source_type] NVARCHAR(50) NOT NULL,
    [source_id] INT NULL,
    [display_source] NVARCHAR(200) NULL,
    [display_source_sub_title] NVARCHAR(100) NULL,
    [point_type_definition_id] INT NOT NULL,
    [change_amount] INT NOT NULL,
    [balance_after] INT NOT NULL,
    [status] NVARCHAR(50) NOT NULL CONSTRAINT [DF_point_log_status] DEFAULT (N'success'),
    [created_at] DATETIME NULL CONSTRAINT [DF_point_log_created_at] DEFAULT (getdate()),
    CONSTRAINT [PK__point_lo__E2EBFE7C314689E5] PRIMARY KEY ([point_log_id]),
    CONSTRAINT [FK__point_log__point__4E53A1AA] FOREIGN KEY ([point_type_definition_id]) REFERENCES [point_type_definition] ([point_type_definition_id]),
    CONSTRAINT [FK__point_log__user___4D5F7D71] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [point_recharge] (
    [point_recharge_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [order_no] VARCHAR(100) NOT NULL,
    [cash_amount] DECIMAL(12,2) NOT NULL,
    [points_granted] INT NOT NULL,
    [payment_method] NVARCHAR(50) NULL,
    [payment_trade_no] VARCHAR(100) NULL,
    [status] NVARCHAR(50) NULL CONSTRAINT [DF_point_recharge_status] DEFAULT (N'pending'),
    [created_at] DATETIME NULL CONSTRAINT [DF_point_recharge_created_at] DEFAULT (getdate()),
    CONSTRAINT [PK__point_re__2FCEC81C6E87916E] PRIMARY KEY ([point_recharge_id]),
    CONSTRAINT [FK__point_rec__user___56E8E7AB] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [shipaddress] (
    [shipaddress_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [recipient_name] NVARCHAR(50) NOT NULL,
    [recipient_address] NVARCHAR(50) NOT NULL,
    [recipient_phone] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK__shipaddr__92A61417AC5163D5] PRIMARY KEY ([shipaddress_id]),
    CONSTRAINT [FK__shipaddre__user___6166761E] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [user_image] (
    [user_image_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [image_url] NVARCHAR(500) NOT NULL,
    [caption] NVARCHAR(200) NULL,
    [display_order] INT NULL CONSTRAINT [DF_user_image_display_order] DEFAULT (0),
    [created_at] DATETIME NULL CONSTRAINT [DF_user_image_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL CONSTRAINT [DF_user_image_updated_at] DEFAULT (getdate()),
    CONSTRAINT [PK__user_ima__A9249C9D9849318A] PRIMARY KEY ([user_image_id]),
    CONSTRAINT [FK__user_imag__user___45BE5BA9] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [user_inventory] (
    [inventory_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NULL,
    [item_id] INT NULL,
    [quantity] INT NULL CONSTRAINT [DF_user_inventory_quantity] DEFAULT (0),
    CONSTRAINT [PK__user_inv__B59ACC493B0D5CB7] PRIMARY KEY ([inventory_id]),
    CONSTRAINT [FK__user_inve__user___4B7734FF] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [user_loginlog] (
    [loginlog_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NULL,
    [logintime] DATETIME NULL CONSTRAINT [DF_user_loginlog_logintime] DEFAULT (getdate()),
    [ip_address] VARCHAR(50) NULL,
    CONSTRAINT [PK__user_log__2AF68B1E9AA99DEF] PRIMARY KEY ([loginlog_id]),
    CONSTRAINT [FK__user_logi__user___498EEC8D] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [user_notification] (
    [user_notification_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NULL,
    [title] NVARCHAR(50) NULL,
    [content] NVARCHAR(200) NULL,
    [target_url] NVARCHAR(500) NULL,
    [is_read] BIT NULL CONSTRAINT [DF_user_notification_is_read] DEFAULT (0),
    [type] VARCHAR(20) NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_user_notification_created_at] DEFAULT (getdate()),
    CONSTRAINT [PK__user_not__64BFFBDB07FC62D7] PRIMARY KEY ([user_notification_id]),
    CONSTRAINT [FK__user_noti__user___4C6B5938] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [user_status] (
    [user_id] INT NOT NULL,
    [experience] INT NULL CONSTRAINT [DF_user_status_experience] DEFAULT (0),
    [rank] INT NULL CONSTRAINT [DF_user_status_rank] DEFAULT (1),
    [points] INT NULL CONSTRAINT [DF_user_status_points] DEFAULT (0),
    CONSTRAINT [PK__user_sta__B9BE370F8259466A] PRIMARY KEY ([user_id]),
    CONSTRAINT [FK__user_stat__user___4A8310C6] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [chat_message] (
    [chat_message_id] BIGINT IDENTITY(1,1) NOT NULL,
    [session_id] INT NOT NULL,
    [role] VARCHAR(20) NOT NULL,
    [body] NVARCHAR(MAX) NOT NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_chat_message_created_at] DEFAULT (getdate()),
    [embedding] NVARCHAR(MAX) NULL,
    CONSTRAINT [PK__chat_mes__1F897716807E8F54] PRIMARY KEY ([chat_message_id]),
    CONSTRAINT [FK__chat_mess__sessi__634EBE90] FOREIGN KEY ([session_id]) REFERENCES [chat_session] ([chat_session_id])
);

CREATE TABLE [content_history] (
    [content_history_id] INT IDENTITY(1,1) NOT NULL,
    [content_id] INT NULL,
    [user_id] INT NULL,
    [old_title] NVARCHAR(200) NOT NULL,
    [old_body] NVARCHAR(MAX) NOT NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_content_history_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL CONSTRAINT [DF_content_history_updated_at] DEFAULT (getdate()),
    CONSTRAINT [PK__content___B78300946449E56B] PRIMARY KEY ([content_history_id]),
    CONSTRAINT [FK__content_h__conte__40F9A68C] FOREIGN KEY ([content_id]) REFERENCES [content] ([content_id]),
    CONSTRAINT [FK__content_h__user___41EDCAC5] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [content_interaction] (
    [content_interaction_id] INT IDENTITY(1,1) NOT NULL,
    [category_id] INT NOT NULL,
    [content_id] INT NOT NULL,
    [user_id] INT NOT NULL,
    [description] NVARCHAR(500) NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_content_interaction_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL CONSTRAINT [DF_content_interaction_updated_at] DEFAULT (getdate()),
    CONSTRAINT [PK__content___AA89BFE507276FFB] PRIMARY KEY ([content_interaction_id]),
    CONSTRAINT [FK__content_i__categ__3E1D39E1] FOREIGN KEY ([category_id]) REFERENCES [interaction_category] ([interaction_category_id]),
    CONSTRAINT [FK__content_i__conte__3F115E1A] FOREIGN KEY ([content_id]) REFERENCES [content] ([content_id]),
    CONSTRAINT [FK__content_i__user___40058253] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [content_notification] (
    [content_notification_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NULL,
    [content_id] INT NULL,
    [category_id] INT NULL,
    [title] NVARCHAR(200) NOT NULL,
    [description] NVARCHAR(200) NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_content_notification_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL CONSTRAINT [DF_content_notification_updated_at] DEFAULT (getdate()),
    [isread] INT NOT NULL,
    CONSTRAINT [PK__content___42595B287658AF8D] PRIMARY KEY ([content_notification_id]),
    CONSTRAINT [FK__content_n__categ__44CA3770] FOREIGN KEY ([category_id]) REFERENCES [interaction_category] ([interaction_category_id]),
    CONSTRAINT [FK__content_n__conte__43D61337] FOREIGN KEY ([content_id]) REFERENCES [content] ([content_id]),
    CONSTRAINT [FK__content_n__user___42E1EEFE] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [entrust_mission] (
    [entrust_mission_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [content_id] INT NOT NULL,
    [title] NVARCHAR(150) NOT NULL,
    [detail] NVARCHAR(500) NOT NULL,
    [reward_points] INT NOT NULL,
    [category] NVARCHAR(50) NOT NULL,
    [deadline] DATETIME NULL,
    [status] NVARCHAR(50) NOT NULL CONSTRAINT [DF_entrust_mission_status] DEFAULT (N'open'),
    [is_urgent] BIT NULL CONSTRAINT [DF_entrust_mission_is_urgent] DEFAULT (0),
    [is_active] BIT NOT NULL CONSTRAINT [DF_entrust_mission_is_active] DEFAULT (1),
    [created_at] DATETIME NULL CONSTRAINT [DF_entrust_mission_created_at] DEFAULT (getdate()),
    [updated_at] DATETIME NULL,
    [best_content_id] INT NULL,
    [best_user_id] INT NULL,
    [selected_at] DATETIME NULL,
    CONSTRAINT [PK__entrust___19471E95E1AEFB29] PRIMARY KEY ([entrust_mission_id]),
    CONSTRAINT [FK__entrust_m__best___531856C7] FOREIGN KEY ([best_content_id]) REFERENCES [content] ([content_id]),
    CONSTRAINT [FK__entrust_m__best___540C7B00] FOREIGN KEY ([best_user_id]) REFERENCES [user] ([user_id]),
    CONSTRAINT [FK__entrust_m__conte__5224328E] FOREIGN KEY ([content_id]) REFERENCES [content] ([content_id]),
    CONSTRAINT [FK__entrust_m__user___51300E55] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [point_tip] (
    [point_tip_id] INT IDENTITY(1,1) NOT NULL,
    [from_user_id] INT NOT NULL,
    [to_user_id] INT NOT NULL,
    [content_id] INT NOT NULL,
    [amount] INT NOT NULL,
    [created_at] DATETIME NULL CONSTRAINT [DF_point_tip_created_at] DEFAULT (getdate()),
    CONSTRAINT [PK__point_ti__7A2BD624F420DB49] PRIMARY KEY ([point_tip_id]),
    CONSTRAINT [FK__point_tip__conte__59C55456] FOREIGN KEY ([content_id]) REFERENCES [content] ([content_id]),
    CONSTRAINT [FK__point_tip__from___57DD0BE4] FOREIGN KEY ([from_user_id]) REFERENCES [user] ([user_id]),
    CONSTRAINT [FK__point_tip__to_us__58D1301D] FOREIGN KEY ([to_user_id]) REFERENCES [user] ([user_id])
);

CREATE TABLE [orderdetail] (
    [orderdetail_id] INT IDENTITY(1,1) NOT NULL,
    [order_id] INT NOT NULL,
    [product_id] INT NOT NULL,
    [quantity] INT NOT NULL,
    [unit_point_at_purchase] INT NOT NULL,
    [requires_shipping] BIT NOT NULL,
    CONSTRAINT [PK__orderdet__59AE7411EB8DE9D3] PRIMARY KEY ([orderdetail_id]),
    CONSTRAINT [FK__orderdeta__order__5CA1C101] FOREIGN KEY ([order_id]) REFERENCES [orders] ([order_id]),
    CONSTRAINT [FK__orderdeta__produ__5D95E53A] FOREIGN KEY ([product_id]) REFERENCES [product] ([product_id])
);

CREATE TABLE [shipped_detail] (
    [shipped_detail_id] INT IDENTITY(1,1) NOT NULL,
    [order_id] INT NOT NULL,
    [recipient_name] NVARCHAR(50) NOT NULL,
    [recipient_address] NVARCHAR(50) NOT NULL,
    [recipient_phone] NVARCHAR(50) NOT NULL,
    [shipped_date] DATETIME NULL,
    [arrival_date] DATETIME NULL,
    [is_failed] BIT NOT NULL,
    [remark] NVARCHAR(300) NULL,
    [is_completed] BIT NOT NULL,
    CONSTRAINT [PK__shipped___26C93C93A173F99C] PRIMARY KEY ([shipped_detail_id]),
    CONSTRAINT [FK__shipped_d__order__5E8A0973] FOREIGN KEY ([order_id]) REFERENCES [orders] ([order_id])
);

CREATE TABLE [entrust_mission_point_reserve] (
    [entrust_mission_point_reserve_id] INT IDENTITY(1,1) NOT NULL,
    [user_id] INT NOT NULL,
    [entrust_mission_id] INT NOT NULL,
    [reserved_points] INT NOT NULL,
    [status] NVARCHAR(50) NOT NULL CONSTRAINT [DF_entrust_mission_point_reserve_status] DEFAULT (N'reserved'),
    [created_at] DATETIME NULL CONSTRAINT [DF_entrust_mission_point_reserve_created_at] DEFAULT (getdate()),
    [released_at] DATETIME NULL,
    CONSTRAINT [PK__entrust___1500647043C9DD34] PRIMARY KEY ([entrust_mission_point_reserve_id]),
    CONSTRAINT [FK__entrust_m__entru__55F4C372] FOREIGN KEY ([entrust_mission_id]) REFERENCES [entrust_mission] ([entrust_mission_id]),
    CONSTRAINT [FK__entrust_m__user___55009F39] FOREIGN KEY ([user_id]) REFERENCES [user] ([user_id])
);

CREATE INDEX [IX_chat_message_session_id] ON [chat_message] ([session_id]);
CREATE INDEX [IX_chat_session_user_id] ON [chat_session] ([user_id]);
CREATE INDEX [IX_content_category_id] ON [content] ([category_id]);
CREATE INDEX [IX_content_parent_content_id] ON [content] ([parent_content_id]);
CREATE INDEX [IX_content_user_id] ON [content] ([user_id]);
CREATE INDEX [IX_content_category_parent_category_id] ON [content_category] ([parent_category_id]);
CREATE INDEX [IX_content_history_content_id] ON [content_history] ([content_id]);
CREATE INDEX [IX_content_history_user_id] ON [content_history] ([user_id]);
CREATE INDEX [IX_content_interaction_category_id] ON [content_interaction] ([category_id]);
CREATE INDEX [IX_content_interaction_content_id] ON [content_interaction] ([content_id]);
CREATE INDEX [IX_content_interaction_user_id] ON [content_interaction] ([user_id]);
CREATE INDEX [IX_content_notification_category_id] ON [content_notification] ([category_id]);
CREATE INDEX [IX_content_notification_content_id] ON [content_notification] ([content_id]);
CREATE INDEX [IX_content_notification_user_id] ON [content_notification] ([user_id]);
CREATE INDEX [IX_entrust_mission_best_content_id] ON [entrust_mission] ([best_content_id]);
CREATE INDEX [IX_entrust_mission_best_user_id] ON [entrust_mission] ([best_user_id]);
CREATE INDEX [IX_entrust_mission_content_id] ON [entrust_mission] ([content_id]);
CREATE INDEX [IX_entrust_mission_user_id] ON [entrust_mission] ([user_id]);
CREATE INDEX [IX_entrust_mission_point_reserve_entrust_mission_id] ON [entrust_mission_point_reserve] ([entrust_mission_id]);
CREATE INDEX [IX_entrust_mission_point_reserve_user_id] ON [entrust_mission_point_reserve] ([user_id]);
CREATE INDEX [IX_follow_followee_id] ON [follow] ([followee_id]);
CREATE INDEX [IX_mission_progress_mission_id] ON [mission_progress] ([mission_id]);
CREATE UNIQUE INDEX [UX_User_Mission_Cycle] ON [mission_progress] ([user_id], [mission_id], [cycle_start_at]) WHERE [cycle_start_at] IS NOT NULL;
CREATE INDEX [IX_notifications_target_user_id] ON [notifications] ([target_user_id]);
CREATE INDEX [IX_orderdetail_order_id] ON [orderdetail] ([order_id]);
CREATE INDEX [IX_orderdetail_product_id] ON [orderdetail] ([product_id]);
CREATE INDEX [IX_orders_user_id] ON [orders] ([user_id]);
CREATE INDEX [idx_point_log_source] ON [point_log] ([source_type], [source_id]);
CREATE INDEX [idx_point_log_user_time] ON [point_log] ([user_id], [created_at]);
CREATE INDEX [IX_point_log_point_type_definition_id] ON [point_log] ([point_type_definition_id]);
CREATE INDEX [point_recharge_index_3] ON [point_recharge] ([user_id], [created_at]);
CREATE UNIQUE INDEX [UQ__point_re__465C81B85405B334] ON [point_recharge] ([order_no]);
CREATE INDEX [IX_point_tip_content_id] ON [point_tip] ([content_id]);
CREATE INDEX [IX_point_tip_from_user_id] ON [point_tip] ([from_user_id]);
CREATE INDEX [IX_point_tip_to_user_id] ON [point_tip] ([to_user_id]);
CREATE UNIQUE INDEX [UQ__point_ty__543C4FD97A2B551B] ON [point_type_definition] ([type_name]);
CREATE INDEX [IX_pointchange_product_id] ON [pointchange] ([product_id]);
CREATE INDEX [IX_productimage_product_id] ON [productimage] ([product_id]);
CREATE INDEX [IX_shipaddress_user_id] ON [shipaddress] ([user_id]);
CREATE INDEX [IX_shipped_detail_order_id] ON [shipped_detail] ([order_id]);
CREATE INDEX [IX_user_role_id] ON [user] ([role_id]);
CREATE UNIQUE INDEX [UQ__user__AB6E616435E209F4] ON [user] ([email]);
CREATE UNIQUE INDEX [UQ__user__F3DBC572D7FD706C] ON [user] ([username]);
CREATE INDEX [IX_user_image_user_id] ON [user_image] ([user_id]);
CREATE INDEX [IX_user_inventory_user_id] ON [user_inventory] ([user_id]);
CREATE INDEX [IX_user_loginlog_user_id] ON [user_loginlog] ([user_id]);
CREATE INDEX [IX_user_notification_user_id] ON [user_notification] ([user_id]);

/* =========================================
   DOWN
   ========================================= */

DROP TABLE [chat_message];
DROP TABLE [content_history];
DROP TABLE [content_interaction];
DROP TABLE [content_notification];
DROP TABLE [entrust_mission_point_reserve];
DROP TABLE [follow];
DROP TABLE [mission_progress];
DROP TABLE [notifications];
DROP TABLE [orderdetail];
DROP TABLE [point_log];
DROP TABLE [point_recharge];
DROP TABLE [point_tip];
DROP TABLE [pointchange];
DROP TABLE [productimage];
DROP TABLE [shipaddress];
DROP TABLE [shipped_detail];
DROP TABLE [user_image];
DROP TABLE [user_inventory];
DROP TABLE [user_loginlog];
DROP TABLE [user_notification];
DROP TABLE [user_status];
DROP TABLE [chat_session];
DROP TABLE [interaction_category];
DROP TABLE [entrust_mission];
DROP TABLE [mission];
DROP TABLE [point_type_definition];
DROP TABLE [product];
DROP TABLE [orders];
DROP TABLE [content];
DROP TABLE [content_category];
DROP TABLE [user];
DROP TABLE [role];
