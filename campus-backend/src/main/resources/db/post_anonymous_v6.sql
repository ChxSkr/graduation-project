-- ============================================================
-- 校园广场动态：匿名发布支持（v6）
--
-- 背景：发布动态时可选「匿名」，匿名动态对其他学生/教师隐藏作者身份，
--       但管理员在后台仍需看到真实作者（用于内容治理），故仅在出口脱敏、不做物理隔离。
--
-- ⚠️ MySQL 8 不支持 ADD COLUMN IF NOT EXISTS：重复执行会报 1060（Duplicate column name），属预期。
-- ============================================================

ALTER TABLE `student_post`
    ADD COLUMN `anonymous` TINYINT NOT NULL DEFAULT 0 COMMENT '是否匿名：0-实名 1-匿名' AFTER `topic`;

ALTER TABLE `teacher_post`
    ADD COLUMN `anonymous` TINYINT NOT NULL DEFAULT 0 COMMENT '是否匿名：0-实名 1-匿名' AFTER `topic`;

-- ---------- 校验 ----------
SELECT 'student_post.anonymous 列' AS item, COUNT(*) AS cnt
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'campus_life' AND TABLE_NAME = 'student_post' AND COLUMN_NAME = 'anonymous'
UNION ALL
SELECT 'teacher_post.anonymous 列', COUNT(*)
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = 'campus_life' AND TABLE_NAME = 'teacher_post' AND COLUMN_NAME = 'anonymous'
UNION ALL
SELECT 'student_post 匿名动态数（存量应为 0）', COUNT(*) FROM student_post WHERE anonymous = 1
UNION ALL
SELECT 'teacher_post 匿名动态数（存量应为 0）', COUNT(*) FROM teacher_post WHERE anonymous = 1
UNION ALL
SELECT 'student_post 总数', COUNT(*) FROM student_post
UNION ALL
SELECT 'teacher_post 总数', COUNT(*) FROM teacher_post;
