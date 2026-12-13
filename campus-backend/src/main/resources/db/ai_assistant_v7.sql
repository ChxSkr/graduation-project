-- ============================================================
-- AI 校园助手（v7）
--
-- 背景：新增 AI 对话助手模块，基于智谱 GLM（Function Calling）实现
--       「自然语言问答 + 查询真实校园数据 + 行动建议」。
--       会话按身份隔离：student / teacher 各自只能访问自己的会话，
--       AI 工具查询业务数据时同样按 userType 在双表间派发（只读）。
--
-- ⚠️ MySQL 8 不支持 CREATE TABLE IF NOT EXISTS 之外的幂等语法，
--    重复执行整脚本会报 1050（Table exists），属预期；也可用下面的
--    information_schema 校验语句确认表是否已建。
-- ============================================================

USE campus_life;

-- ---------- AI 会话表 ----------
CREATE TABLE `chat_conversation` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '会话ID',
    `user_type` VARCHAR(16) NOT NULL COMMENT '用户类型：STUDENT/TEACHER',
    `user_id` BIGINT NOT NULL COMMENT '用户ID（student.id / teacher.id）',
    `title` VARCHAR(100) NOT NULL DEFAULT '新对话' COMMENT '会话标题（默认取首条用户消息截断）',
    `deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_type`, `user_id`, `deleted`),
    KEY `idx_update_time` (`update_time`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'AI助手会话表';

-- ---------- AI 消息表 ----------
CREATE TABLE `chat_message` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '消息ID',
    `conversation_id` BIGINT NOT NULL COMMENT '所属会话ID（chat_conversation.id）',
    `role` VARCHAR(16) NOT NULL COMMENT '角色：user-用户 / assistant-AI回复',
    `content` TEXT COMMENT '消息内容（assistant 为最终回复文本；tool 调用明细不落库，仅用于调试追踪时临时查看）',
    `tool_names` VARCHAR(255) DEFAULT NULL COMMENT '本轮回复实际调用的工具名，逗号分隔（用于前端展示「已查询课表」等标签）',
    `deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_conversation` (`conversation_id`, `deleted`, `id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = 'AI助手消息表';

-- ---------- 校验 ----------
SELECT 'chat_conversation 表' AS item, COUNT(*) AS cnt
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'campus_life' AND TABLE_NAME = 'chat_conversation'
UNION ALL
SELECT 'chat_message 表', COUNT(*)
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'campus_life' AND TABLE_NAME = 'chat_message';
