-- ============================================================
-- AI 助手 v8：会话置顶
-- 为 chat_conversation 增加 pinned 列（0-普通 1-置顶）
-- 置顶会话在历史列表中排在最前，其余按 update_time 倒序
-- ============================================================

USE campus_life;

ALTER TABLE chat_conversation
    ADD COLUMN pinned TINYINT NOT NULL DEFAULT 0 COMMENT '是否置顶 0-否 1-是' AFTER title;

-- 回滚语句（如需撤销本变更，放开下面一行执行）：
-- ALTER TABLE chat_conversation DROP COLUMN pinned;
