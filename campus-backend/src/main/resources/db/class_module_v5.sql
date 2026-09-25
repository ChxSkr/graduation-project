-- ------------------------------------------------------------
-- 班级模块（class_info）
--
-- 背景：此前系统内不存在班级实体，班级只是 student.grade + student.major
-- 的隐式组合，教师课表 teacher_course.class_name 为自由文本，导致
-- 学生无法查看同班同学、教师无法查看所教班级信息。
--
-- 本脚本：
--   1) 新建班级实体表 class_info；
--   2) student 增加 class_id（学生所属班级）；
--   3) teacher_course 增加 class_id（所授班级，保留 class_name 兼容旧数据）；
--   4) 由既有 grade + major 回填 student.class_id；
--   5) 由既有 teacher_course.class_name 回填 teacher_course.class_id。
--
-- 依赖：student、teacher_course
-- 注意：MySQL 8 不支持 ADD COLUMN IF NOT EXISTS，本脚本为一次性执行脚本；
--       重复执行第 2、3 步会报 1060（Duplicate column name），可忽略。
-- ------------------------------------------------------------

-- 1) 班级实体表
CREATE TABLE IF NOT EXISTS `class_info` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `class_name`  VARCHAR(100) NOT NULL                COMMENT '班级名称，如 2021级软件工程1班',
    `grade`       VARCHAR(50)  NOT NULL                COMMENT '年级，如 2021级',
    `major`       VARCHAR(100) NOT NULL                COMMENT '专业',
    `college`     VARCHAR(100) DEFAULT NULL            COMMENT '所属学院',
    `counselor`   VARCHAR(50)  DEFAULT NULL            COMMENT '辅导员姓名',
    `remark`      VARCHAR(255) DEFAULT NULL            COMMENT '备注',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删除 1-已删除',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_class_name` (`class_name`),
    KEY `idx_grade_major` (`grade`, `major`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班级信息表';
-- 说明：class_name 不建唯一索引。班级采用逻辑删除（deleted=1），若建唯一索引，
-- 删除后的班级名会被已删行长期占用，导致同名班级无法重建；
-- 唯一性改由服务层 existsClassName() 保证（MyBatis-Plus @TableLogic 自动排除已删行）。

-- 2) 学生所属班级
ALTER TABLE `student`
    ADD COLUMN `class_id` BIGINT DEFAULT NULL COMMENT '班级ID（class_info.id）',
    ADD KEY `idx_class_id` (`class_id`);

-- 3) 教师授课班级（保留 class_name 字段以兼容旧数据与调课同步逻辑）
ALTER TABLE `teacher_course`
    ADD COLUMN `class_id` BIGINT DEFAULT NULL COMMENT '授课班级ID（class_info.id）',
    ADD KEY `idx_class_id` (`class_id`);

-- 4) 初始班级数据（与既有数据对齐：2021级软件工程 / 2021级计算机科学与技术）
INSERT INTO `class_info` (`class_name`, `grade`, `major`, `college`, `counselor`, `remark`)
VALUES ('2021级软件工程', '2021级', '软件工程', '计算机与软件工程学院', '王老师', '由 grade+major 组合回填生成的初始班级'),
       ('2021级计科1班', '2021级', '计算机科学与技术', '计算机科学与技术学院', '王老师', '由 grade+major 组合回填生成的初始班级')
ON DUPLICATE KEY UPDATE `update_time` = CURRENT_TIMESTAMP;

-- 5) 回填学生所属班级：按 grade + major 精确定位（同一 grade+major 的班级取最早创建的一条）
UPDATE `student` s
SET s.`class_id` = (
    SELECT ci.`id` FROM `class_info` ci
    WHERE ci.`grade` = s.`grade` AND ci.`major` = s.`major` AND ci.`deleted` = 0
    ORDER BY ci.`id` ASC LIMIT 1
)
WHERE s.`class_id` IS NULL AND s.`deleted` = 0;

-- 6) 回填教师授课班级：按 class_name 精确匹配
UPDATE `teacher_course` tc
SET tc.`class_id` = (
    SELECT ci.`id` FROM `class_info` ci
    WHERE ci.`class_name` = tc.`class_name` AND ci.`deleted` = 0
    LIMIT 1
)
WHERE tc.`class_id` IS NULL AND tc.`deleted` = 0;

-- 7) 校验
SELECT '班级数' AS `项`, COUNT(*) AS `值` FROM `class_info` WHERE `deleted` = 0
UNION ALL
SELECT '已归属班级的学生数', COUNT(*) FROM `student` WHERE `deleted` = 0 AND `class_id` IS NOT NULL
UNION ALL
SELECT '未归属班级的学生数', COUNT(*) FROM `student` WHERE `deleted` = 0 AND `class_id` IS NULL
UNION ALL
SELECT '已关联班级的教师课表数', COUNT(*) FROM `teacher_course` WHERE `deleted` = 0 AND `class_id` IS NOT NULL
UNION ALL
SELECT '未关联班级的教师课表数', COUNT(*) FROM `teacher_course` WHERE `deleted` = 0 AND `class_id` IS NULL;
