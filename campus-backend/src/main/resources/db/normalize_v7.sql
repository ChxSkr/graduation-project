-- ============================================================================
--  campus_life 规范化迁移脚本 v7
--  主题：1NF 收口（多值列 images） + 3NF 去冗余（4 处传递依赖）
--  依据：会话 #105 范式审计结论
--        —— 1NF 局部不达标 / 2NF 达标 / 3NF 4 处严格违背 / BCNF 不满足
--  生成：2026-11-30
-- ----------------------------------------------------------------------------
--  【执行模型】三阶段，严禁一次性全跑。每阶段独立可回滚。
--
--    Stage A (P0) 纯新增：图片子表 + 数据回填 + 一致性校验
--                  → 零 Java 改动即可执行；旧 images 列保留并继续被读写
--
--    Stage B (P1) 删冗余列：student_card_record.user_id
--                           teacher_course.class_name
--                  → 必须先完成对应 Java 改造（见各节「代码前置」），否则接口报 500
--
--    Stage C (P2) 建 course_catalog + student_grade.course_id
--                  → student_grade 无任何 Java 实体/Mapper 引用（grep 已核），安全
--
--    Stage D (下线) DROP 4 张表的 images 旧列
--                  → 必须后端 PostServiceImpl/LostFoundServiceImpl 与 App 解析全部改完
--                    再执行，本文件默认注释，需手工放开
--
--  【不在本脚本范围】以下冗余经评估保留，属有意设计，勿"顺手清理"：
--    · 派生计数：campus_card.balance / post.like_count / post.comment_count /
--      activity.current_participants / club.member_count / book.available_count
--      → 列表读性能刚需，写入同事务维护（须补对账 SQL，见 §5.2）
--    · 单据快照：attendance.course_name / leave_application.course_name /
--      homework.course_name / course_change_request.course_name
--      → 单据需冻结提交时点的课程名，属合法快照，非传递依赖
--    · student.grade / student.major：分班「前」的必要输入（用户导入 6 列以
--      grade+major 匹配班级），删列会断掉导入→分班链路，判定为受控冗余
--
--  【兼容性】MySQL 8.0（JSON_TABLE 需 8.0.4+）。本脚本依赖 MySQL 不支持
--            ADD/DROP COLUMN IF [NOT] EXISTS，重复执行会报 1060/1091，属预期。
-- ============================================================================

USE campus_life;
SET NAMES utf8mb4;


-- ============================================================================
-- §0  备份与基线（Stage A 之前必执行）
-- ============================================================================

-- 0.1 逻辑备份：整表快照，命名带日期，回滚时可直接换回
CREATE TABLE IF NOT EXISTS `b_student_post_20261130`        AS SELECT * FROM `student_post`;
CREATE TABLE IF NOT EXISTS `b_teacher_post_20261130`        AS SELECT * FROM `teacher_post`;
CREATE TABLE IF NOT EXISTS `b_student_lost_found_20261130`  AS SELECT * FROM `student_lost_found`;
CREATE TABLE IF NOT EXISTS `b_teacher_lost_found_20261130`  AS SELECT * FROM `teacher_lost_found`;
CREATE TABLE IF NOT EXISTS `b_student_card_record_20261130` AS SELECT * FROM `student_card_record`;
CREATE TABLE IF NOT EXISTS `b_teacher_card_record_20261130` AS SELECT * FROM `teacher_card_record`;
CREATE TABLE IF NOT EXISTS `b_teacher_course_20261130`      AS SELECT * FROM `teacher_course`;
CREATE TABLE IF NOT EXISTS `b_student_grade_20261130`       AS SELECT * FROM `student_grade`;

-- 0.2 基线：记录迁移前的多值列规模（回填后用它做交叉校验）
SELECT 'student_post'       AS `表`, COUNT(*) AS `行数`,
       SUM(CASE WHEN `images` IS NOT NULL AND TRIM(`images`) <> '' THEN 1 ELSE 0 END) AS `含图行`
FROM `student_post`
UNION ALL
SELECT 'teacher_post',       COUNT(*), SUM(CASE WHEN `images` IS NOT NULL AND TRIM(`images`) <> '' THEN 1 ELSE 0 END) FROM `teacher_post`
UNION ALL
SELECT 'student_lost_found', COUNT(*), SUM(CASE WHEN `images` IS NOT NULL AND TRIM(`images`) <> '' THEN 1 ELSE 0 END) FROM `student_lost_found`
UNION ALL
SELECT 'teacher_lost_found', COUNT(*), SUM(CASE WHEN `images` IS NOT NULL AND TRIM(`images`) <> '' THEN 1 ELSE 0 END) FROM `teacher_lost_found`;


-- ============================================================================
-- §1  Stage A —— 1NF：images 多值列拆为子表（一图一行）
--
--  问题：`images TEXT COMMENT '图片URL，逗号分隔'`
--        split_users_v3.sql:387 / :464 / :723 / :800（init.sql:152 为 v1 遗留）
--        应用层被迫拆列：PostServiceImpl.java:467  images.split(",")
--  方案：每张表建 `*_image` 子表，(父ID, url) 唯一，sort_no 保序（0 = 首图/封面）
--  影响：本阶段只新增，不改旧列，现有接口行为不变
-- ============================================================================

-- 1.1 子表 DDL（4 张，结构同构）
CREATE TABLE IF NOT EXISTS `student_post_image` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT       NOT NULL                COMMENT '动态ID（student_post.id）',
    `url`         VARCHAR(255) NOT NULL                COMMENT '图片地址',
    `sort_no`     INT          NOT NULL DEFAULT 0      COMMENT '顺序：0 为首图（封面）',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_post_url` (`post_id`, `url`),
    KEY `idx_post_sort` (`post_id`, `sort_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生动态配图（1NF）';

CREATE TABLE IF NOT EXISTS `teacher_post_image` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT       NOT NULL                COMMENT '动态ID（teacher_post.id）',
    `url`         VARCHAR(255) NOT NULL                COMMENT '图片地址',
    `sort_no`     INT          NOT NULL DEFAULT 0      COMMENT '顺序：0 为首图（封面）',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_post_url` (`post_id`, `url`),
    KEY `idx_post_sort` (`post_id`, `sort_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师动态配图（1NF）';

CREATE TABLE IF NOT EXISTS `student_lost_found_image` (
    `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `lost_found_id`   BIGINT       NOT NULL                COMMENT '失物招领ID（student_lost_found.id）',
    `url`             VARCHAR(255) NOT NULL                COMMENT '图片地址',
    `sort_no`         INT          NOT NULL DEFAULT 0      COMMENT '顺序：0 为首图',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_lost_url` (`lost_found_id`, `url`),
    KEY `idx_lost_sort` (`lost_found_id`, `sort_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生失物招领配图（1NF）';

CREATE TABLE IF NOT EXISTS `teacher_lost_found_image` (
    `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `lost_found_id`   BIGINT       NOT NULL                COMMENT '失物招领ID（teacher_lost_found.id）',
    `url`             VARCHAR(255) NOT NULL                COMMENT '图片地址',
    `sort_no`         INT          NOT NULL DEFAULT 0      COMMENT '顺序：0 为首图',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_lost_url` (`lost_found_id`, `url`),
    KEY `idx_lost_sort` (`lost_found_id`, `sort_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师失物招领配图（1NF）';

-- 1.2 回填：JSON_TABLE 把逗号串展开成行（ORM 无关，纯 SQL 完成）
--     说明：图片地址不含引号/反斜杠，故 CONCAT 构 JSON 数组安全；
--           空段（"a,,b" 或尾逗号）由 TRIM(j.url) <> '' 过滤；
--           INSERT IGNORE + uk 保证可重复执行且不产生重复行。

INSERT IGNORE INTO `student_post_image` (`post_id`, `url`, `sort_no`)
SELECT p.`id`, TRIM(j.`url`),
       ROW_NUMBER() OVER (PARTITION BY p.`id` ORDER BY j.`ord`) - 1
FROM `student_post` p
JOIN JSON_TABLE(
         CONCAT('["', REPLACE(TRIM(p.`images`), ',', '","'), '"]'),
         '$[*]' COLUMNS (`ord` FOR ORDINALITY, `url` VARCHAR(255) PATH '$')
     ) j
WHERE p.`images` IS NOT NULL AND TRIM(p.`images`) <> ''
  AND TRIM(j.`url`) <> '';

INSERT IGNORE INTO `teacher_post_image` (`post_id`, `url`, `sort_no`)
SELECT p.`id`, TRIM(j.`url`),
       ROW_NUMBER() OVER (PARTITION BY p.`id` ORDER BY j.`ord`) - 1
FROM `teacher_post` p
JOIN JSON_TABLE(
         CONCAT('["', REPLACE(TRIM(p.`images`), ',', '","'), '"]'),
         '$[*]' COLUMNS (`ord` FOR ORDINALITY, `url` VARCHAR(255) PATH '$')
     ) j
WHERE p.`images` IS NOT NULL AND TRIM(p.`images`) <> ''
  AND TRIM(j.`url`) <> '';

INSERT IGNORE INTO `student_lost_found_image` (`lost_found_id`, `url`, `sort_no`)
SELECT l.`id`, TRIM(j.`url`),
       ROW_NUMBER() OVER (PARTITION BY l.`id` ORDER BY j.`ord`) - 1
FROM `student_lost_found` l
JOIN JSON_TABLE(
         CONCAT('["', REPLACE(TRIM(l.`images`), ',', '","'), '"]'),
         '$[*]' COLUMNS (`ord` FOR ORDINALITY, `url` VARCHAR(255) PATH '$')
     ) j
WHERE l.`images` IS NOT NULL AND TRIM(l.`images`) <> ''
  AND TRIM(j.`url`) <> '';

INSERT IGNORE INTO `teacher_lost_found_image` (`lost_found_id`, `url`, `sort_no`)
SELECT l.`id`, TRIM(j.`url`),
       ROW_NUMBER() OVER (PARTITION BY l.`id` ORDER BY j.`ord`) - 1
FROM `teacher_lost_found` l
JOIN JSON_TABLE(
         CONCAT('["', REPLACE(TRIM(l.`images`), ',', '","'), '"]'),
         '$[*]' COLUMNS (`ord` FOR ORDINALITY, `url` VARCHAR(255) PATH '$')
     ) j
WHERE l.`images` IS NOT NULL AND TRIM(l.`images`) <> ''
  AND TRIM(j.`url`) <> '';

-- 1.3 校验：子表行数 == 旧列按逗号切分后的非空段数（4 表 diff 必须全为 0）
SELECT x.`表`, x.`子表行数`, x.`旧列应有行数`, (x.`子表行数` - x.`旧列应有行数`) AS `差异`
FROM (
    SELECT 'student_post' AS `表`,
           (SELECT COUNT(*) FROM `student_post_image`) AS `子表行数`,
           (SELECT COUNT(*) FROM `student_post` p
              JOIN JSON_TABLE(CONCAT('["', REPLACE(TRIM(p.`images`), ',', '","'), '"]'),
                              '$[*]' COLUMNS (`u` VARCHAR(255) PATH '$')) j
             WHERE p.`images` IS NOT NULL AND TRIM(p.`images`) <> '' AND TRIM(j.`u`) <> '') AS `旧列应有行数`
    UNION ALL
    SELECT 'teacher_post',
           (SELECT COUNT(*) FROM `teacher_post_image`),
           (SELECT COUNT(*) FROM `teacher_post` p
              JOIN JSON_TABLE(CONCAT('["', REPLACE(TRIM(p.`images`), ',', '","'), '"]'),
                              '$[*]' COLUMNS (`u` VARCHAR(255) PATH '$')) j
             WHERE p.`images` IS NOT NULL AND TRIM(p.`images`) <> '' AND TRIM(j.`u`) <> '')
    UNION ALL
    SELECT 'student_lost_found',
           (SELECT COUNT(*) FROM `student_lost_found_image`),
           (SELECT COUNT(*) FROM `student_lost_found` l
              JOIN JSON_TABLE(CONCAT('["', REPLACE(TRIM(l.`images`), ',', '","'), '"]'),
                              '$[*]' COLUMNS (`u` VARCHAR(255) PATH '$')) j
             WHERE l.`images` IS NOT NULL AND TRIM(l.`images`) <> '' AND TRIM(j.`u`) <> '')
    UNION ALL
    SELECT 'teacher_lost_found',
           (SELECT COUNT(*) FROM `teacher_lost_found_image`),
           (SELECT COUNT(*) FROM `teacher_lost_found` l
              JOIN JSON_TABLE(CONCAT('["', REPLACE(TRIM(l.`images`), ',', '","'), '"]'),
                              '$[*]' COLUMNS (`u` VARCHAR(255) PATH '$')) j
             WHERE l.`images` IS NOT NULL AND TRIM(l.`images`) <> '' AND TRIM(j.`u`) <> '')
) x;

-- 1.4 过渡期双写对账（Stage A 之后、Stage D 之前，每次发布前后各跑一次）
--     旧列有图但子表缺行 → 代码仍有写 images 未写子表的路径
SELECT p.`id`, p.`create_time`, p.`images`
FROM `student_post` p
LEFT JOIN `student_post_image` i ON i.`post_id` = p.`id`
WHERE p.`images` IS NOT NULL AND TRIM(p.`images`) <> '' AND i.`id` IS NULL;


-- ============================================================================
-- §2  Stage B-①  3NF：student_card_record / teacher_card_record 去 user_id
--
--  问题：card_id → user_id 为非超键决定子，而 user_id 又非主属性 → 传递依赖
--        split_users_v3.sql:131-132（student）/ :536-537（teacher）
--        同一条记录两个入口可推出同一用户，卡转移/换卡即产生不一致
--
--  【代码前置 · 必须先改，改完再执行 ALTER】
--    · CampusCardServiceImpl.java:131  record.setUserId(card.getUserId())   ← 删除
--    · CampusCardServiceImpl.java:164  record.setUserId(card.getUserId())   ← 删除
--    · CampusCardServiceImpl.java:269-280 selectRecords() 按 user_id 过滤
--      → 改为按卡查：
--          SELECT r.* FROM student_card_record r
--          JOIN student_campus_card c ON c.id = r.card_id
--          WHERE c.user_id = #{userId} AND r.deleted = 0
--          ORDER BY r.record_time DESC
--    · BaseMapper 的 LambdaQueryWrapper eq(CardRecord::getUserId, …) 全部改写
-- ============================================================================

-- 2.1 前置校验：确认没有孤儿记录（card_id 找不到卡），否则删列后彻底丢失归属
SELECT 'student_card_record' AS `表`, COUNT(*) AS `孤儿行数`
FROM `student_card_record` r
LEFT JOIN `student_campus_card` c ON c.`id` = r.`card_id`
WHERE c.`id` IS NULL
UNION ALL
SELECT 'teacher_card_record', COUNT(*)
FROM `teacher_card_record` r
LEFT JOIN `teacher_campus_card` c ON c.`id` = r.`card_id`
WHERE c.`id` IS NULL;

-- 2.2 过渡视图：给报表/对账保留 user_id 视角（不做实体映射，仅 SQL 查询用）
CREATE OR REPLACE VIEW `v_student_card_record` AS
SELECT r.`id`, r.`card_id`, c.`user_id`, r.`amount`, r.`type`,
       r.`location`, r.`description`, r.`record_time`, r.`deleted`, r.`create_time`
FROM `student_card_record` r
JOIN `student_campus_card` c ON c.`id` = r.`card_id`;

CREATE OR REPLACE VIEW `v_teacher_card_record` AS
SELECT r.`id`, r.`card_id`, c.`user_id`, r.`amount`, r.`type`,
       r.`location`, r.`description`, r.`record_time`, r.`deleted`, r.`create_time`
FROM `teacher_card_record` r
JOIN `teacher_campus_card` c ON c.`id` = r.`card_id`;

-- 2.3 删列（确认 §2.1 全为 0、且 Java 已改完，再放开）
-- ALTER TABLE `student_card_record` DROP COLUMN `user_id`;
-- ALTER TABLE `teacher_card_record` DROP COLUMN `user_id`;


-- ============================================================================
-- §3  Stage B-②  3NF：teacher_course 下线冗余 class_name
--
--  问题：class_id → class_name 为非超键决定子（同班级多行课表）→ 传递依赖
--        split_users_v3.sql:567；class_module_v5.sql:11 自注「保留 class_name 兼容旧数据」
--        ClassServiceImpl.java:223-227 还要在班级改名时手工同步该文本
--
--  【代码前置 · 必须先改】
--    · AdminCourseServiceImpl.java:115  .eq(TeacherCourse::getClassName, className)  ← 改 class_id
--    · AdminCourseServiceImpl.java:142  entity.setClassName(className)               ← 改 setClassId
--    · ClassServiceImpl.java:223-227    班级改名同步 class_name 的整段逻辑            ← 删除
--    · CourseImportRequest.className 改为 classId（或保留 className 入参、服务端换 class_id）
--    · 保留兜底：ClassServiceImpl.java:425「历史数据可能只有 class_name 文本」分支随之失效
-- ============================================================================

-- 3.1 前置校验：未回填 class_id 的课表行（必须为 0 才能删列）
SELECT COUNT(*) AS `未关联班级的教师课表行数`
FROM `teacher_course`
WHERE `deleted` = 0 AND `class_id` IS NULL;

-- 3.2 若上面 > 0，先按文本补齐（仅补能唯一匹配的，多义残留需人工处理）
UPDATE `teacher_course` tc
JOIN `class_info` ci
  ON ci.`class_name` = tc.`class_name` AND ci.`deleted` = 0
SET tc.`class_id` = ci.`id`
WHERE tc.`class_id` IS NULL AND tc.`deleted` = 0 AND tc.`class_name` IS NOT NULL;

-- 3.3 一致性抽查：class_id 与 class_name 文本已互相矛盾的行（应为 0）
SELECT tc.`id`, tc.`class_name` AS `冗余文本`, ci.`class_name` AS `实际班级名`
FROM `teacher_course` tc
JOIN `class_info` ci ON ci.`id` = tc.`class_id`
WHERE tc.`deleted` = 0
  AND tc.`class_name` IS NOT NULL
  AND tc.`class_name` <> ci.`class_name`;

-- 3.4 删列（§3.1 = 0 且 §3.3 无输出、Java 已改完，再放开）
-- ALTER TABLE `teacher_course` DROP COLUMN `class_name`;


-- ============================================================================
-- §4  Stage C  3NF：student_grade 去 course_code → course_name 传递依赖
--
--  问题：split_users_v3.sql:191-192 同行存 course_code 与 course_name，
--        course_code → course_name 为非超键决定子 → 传递依赖
--  现状：student_grade 无 Java 实体/Mapper 引用（全仓 grep 无 StudentGrade），
--        属"建了表未接线"，改造零代码风险，可放心执行
--  方案：抽课程目录表 course_catalog，成绩只留 course_id
-- ============================================================================

-- 4.1 数据体检：同一 course_code 对应多个 course_name 的冲突组（必须为空）
SELECT `course_code`, COUNT(DISTINCT `course_name`) AS `名称数`,
       GROUP_CONCAT(DISTINCT `course_name` ORDER BY `course_name` SEPARATOR ' | ') AS `候选名`
FROM `student_grade`
WHERE `course_code` IS NOT NULL AND `course_code` <> ''
GROUP BY `course_code`
HAVING COUNT(DISTINCT `course_name`) > 1;

-- 4.2 数据体检：缺课程代码的成绩行（本脚本不自动造码，需人工指定后重跑）
SELECT COUNT(*) AS `缺课程代码的成绩行数`
FROM `student_grade`
WHERE `course_code` IS NULL OR `course_code` = '';

-- 4.3 课程目录表
CREATE TABLE IF NOT EXISTS `course_catalog` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_code` VARCHAR(30)  NOT NULL                COMMENT '课程代码（业务唯一键）',
    `name`        VARCHAR(100) NOT NULL                COMMENT '课程名称',
    `credit`      DECIMAL(3,1) DEFAULT NULL            COMMENT '学分',
    `college`     VARCHAR(100) DEFAULT NULL            COMMENT '开课学院',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_course_code` (`course_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程目录（课程主数据）';

-- 4.4 由既有成绩去重生成目录（code 为唯一键，名称取同组首值；冲突已由 §4.1 拦截）
INSERT INTO `course_catalog` (`course_code`, `name`, `credit`)
SELECT g.`course_code`, MAX(g.`course_name`), MAX(g.`credit`)
FROM `student_grade` g
WHERE g.`course_code` IS NOT NULL AND g.`course_code` <> ''
GROUP BY g.`course_code`
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`), `credit` = VALUES(`credit`);

-- 4.5 成绩表挂外键列并回填
ALTER TABLE `student_grade`
    ADD COLUMN `course_id` BIGINT DEFAULT NULL COMMENT '课程ID（course_catalog.id）',
    ADD KEY `idx_course_id` (`course_id`);

UPDATE `student_grade` g
JOIN `course_catalog` c ON c.`course_code` = g.`course_code`
SET g.`course_id` = c.`id`
WHERE g.`course_id` IS NULL;

-- 4.6 校验：未回填行数必须为 0
SELECT COUNT(*) AS `未回填 course_id 的成绩行数`
FROM `student_grade` WHERE `course_id` IS NULL;

-- 4.7 下线两列（§4.1 无输出、§4.2 与 §4.6 均为 0，再放开）
-- ALTER TABLE `student_grade` DROP COLUMN `course_name`;
-- ALTER TABLE `student_grade` DROP COLUMN `course_code`;


-- ============================================================================
-- §5  Stage D  下线 1NF 旧列（最后一步，必须后端 + App 全部改完）
--
--  【代码前置】
--    写路径：
--      · PostServiceImpl.java:158-163   images 用 , 拼接后 setImages  ← 改逐行插 child 表
--      · LostFoundServiceImpl.java:119-120  Collectors.joining(",")   ← 同上
--    读路径：
--      · PostServiceImpl.java:368 / :672  vo.setImages(splitImages(...))  ← 改查子表
--      · PostServiceImpl.java:462-470     splitImages()                    ← 可删
--      · StudentLostFound/TeacherLostFound 详情接口直接返回 images 字符串  ← 改批量查子表
--    App 侧：
--      · MyApplication 失物招领详情/列表页对 images 的逗号 split 解析
--    admin-web：
--      · AdminPostVO.images 已是 List<String>，改由子表填充即可
--
--  【性能约定】列表页必须 `WHERE post_id IN (...)` 批量取图再按 post_id 分组，
--              禁止逐条查（N+1）。
-- ============================================================================

-- ALTER TABLE `student_post`        DROP COLUMN `images`;
-- ALTER TABLE `teacher_post`        DROP COLUMN `images`;
-- ALTER TABLE `student_lost_found`  DROP COLUMN `images`;
-- ALTER TABLE `teacher_lost_found`  DROP COLUMN `images`;


-- ============================================================================
-- §6  收尾：3NF 对账（保留的派生字段一致性）
--     这些字段按设计保留冗余，但必须能对账；任何一行不平即为脏数据
-- ============================================================================

-- 6.1 校园卡余额 vs 流水累计（差额应为 0）
SELECT c.`id`, c.`card_no`, c.`balance` AS `账面余额`,
       COALESCE(SUM(r.`amount`), 0) AS `流水累计`,
       c.`balance` - COALESCE(SUM(r.`amount`), 0) AS `差额`
FROM `student_campus_card` c
LEFT JOIN `student_card_record` r ON r.`card_id` = c.`id` AND r.`deleted` = 0
WHERE c.`deleted` = 0
GROUP BY c.`id`, c.`card_no`, c.`balance`
HAVING `差额` <> 0;

-- 6.2 动态点赞/评论计数 vs 明细（差额应为 0）
SELECT p.`id`,
       p.`like_count`    AS `记录点赞数`,
       (SELECT COUNT(*) FROM `student_post_like`    l WHERE l.`post_id` = p.`id`) AS `实际点赞数`,
       p.`comment_count` AS `记录评论数`,
       (SELECT COUNT(*) FROM `student_post_comment` c WHERE c.`post_id` = p.`id`) AS `实际评论数`
FROM `student_post` p
HAVING `记录点赞数` <> `实际点赞数` OR `记录评论数` <> `实际评论数`;

-- 6.3 活动报名数 / 社团成员数 vs 明细（差额应为 0）
SELECT a.`id`, a.`title`, a.`current_participants` AS `记录报名数`,
       (SELECT COUNT(*) FROM `activity_registration` r WHERE r.`activity_id` = a.`id`) AS `实际报名数`
FROM `activity` a
HAVING `记录报名数` <> `实际报名数`;

SELECT c.`id`, c.`name`, c.`member_count` AS `记录成员数`,
       (SELECT COUNT(*) FROM `club_member` m WHERE m.`club_id` = c.`id`) AS `实际成员数`
FROM `club` c
HAVING `记录成员数` <> `实际成员数`;


-- ============================================================================
-- §7  回滚脚本（按需单独执行，勿整体运行）
-- ============================================================================

-- 7.1 回滚 Stage D（还原 images 旧列）
-- ALTER TABLE `student_post` ADD COLUMN `images` TEXT DEFAULT NULL COMMENT '图片URL，逗号分隔';
-- UPDATE `student_post` p
-- JOIN (SELECT `post_id`, GROUP_CONCAT(`url` ORDER BY `sort_no`, `id` SEPARATOR ',') AS `imgs`
--         FROM `student_post_image` GROUP BY `post_id`) x ON x.`post_id` = p.`id`
-- SET p.`images` = x.`imgs`;
-- （teacher_post / student_lost_found / teacher_lost_found 同构，键名分别为 post_id / lost_found_id）

-- 7.2 回滚 Stage C（还原 student_grade 两列）
-- ALTER TABLE `student_grade` ADD COLUMN `course_name` VARCHAR(100) DEFAULT NULL;
-- ALTER TABLE `student_grade` ADD COLUMN `course_code` VARCHAR(30)  DEFAULT NULL;
-- UPDATE `student_grade` g JOIN `course_catalog` c ON c.`id` = g.`course_id`
-- SET g.`course_name` = c.`name`, g.`course_code` = c.`course_code`;
-- ALTER TABLE `student_grade` DROP COLUMN `course_id`;

-- 7.3 回滚 Stage B（还原冗余列，值从备份表取）
-- ALTER TABLE `teacher_course` ADD COLUMN `class_name` VARCHAR(100) DEFAULT NULL COMMENT '授课班级';
-- UPDATE `teacher_course` tc JOIN `b_teacher_course_20261130` b ON b.`id` = tc.`id`
-- SET tc.`class_name` = b.`class_name`;

-- 7.4 整表回滚（最坏情况，用 §0.1 快照覆盖）
-- TRUNCATE TABLE `student_post`; INSERT INTO `student_post` SELECT * FROM `b_student_post_20261130`;

-- 7.5 回滚 Stage A（子表整表删除，无副作用）
-- DROP TABLE IF EXISTS `student_post_image`, `teacher_post_image`,
--                      `student_lost_found_image`, `teacher_lost_found_image`;

-- ============================================================================
-- 执行完成后自检清单：
--   [ ] §1.3 四表差异全为 0
--   [ ] §2.1 孤儿行数为 0，且 CampusCardServiceImpl 已改 JOIN
--   [ ] §3.1 = 0 且 §3.3 无输出，且导入/改名逻辑已去掉 class_name
--   [ ] §4.6 = 0
--   [ ] §6 四组对账无输出
-- ============================================================================
