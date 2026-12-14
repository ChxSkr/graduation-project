-- ------------------------------------------------------------
-- 社团模块 v5
-- 1）新建「社团创建申请」表 club_creation_request
--    学生提交创建申请（含指导教师）→ 管理员审核 → 通过后成立社团。
-- 2）修复社团成员表：student_club_member / teacher_club_member 缺 update_time 列，
--    而实体的 BaseEntity.updateTime 带 @TableField(fill = INSERT_UPDATE)，
--    MyBatis-Plus 的 MetaObjectHandler 在 insert/update 时都会写入该列，
--    缺列会导致「加入社团 / 退出社团 / 社长审批」全部报 Unknown column。
-- 依赖：club、student_club_member、teacher_club_member、student、teacher、admin
-- ------------------------------------------------------------

-- ============================================================
-- 一、社团创建申请表
-- ============================================================
CREATE TABLE IF NOT EXISTS `club_creation_request` (
    `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `applicant_id`    BIGINT       NOT NULL                COMMENT '申请人ID（student.id）',
    `club_name`       VARCHAR(100) NOT NULL                COMMENT '拟成立社团名称',
    `category`        VARCHAR(50)  DEFAULT NULL            COMMENT '社团类别',
    `description`     TEXT         DEFAULT NULL            COMMENT '社团简介',
    `logo`            VARCHAR(255) DEFAULT NULL            COMMENT '社团Logo',
    `teacher_id`      BIGINT       NOT NULL                COMMENT '指导教师ID（teacher.id）',
    `teacher_name`    VARCHAR(50)  DEFAULT NULL            COMMENT '指导教师姓名（冗余，便于列表展示）',
    `reason`          VARCHAR(255) DEFAULT NULL            COMMENT '申请理由',
    `status`          VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
    `reviewer_id`     BIGINT       DEFAULT NULL            COMMENT '审核人ID（admin.id）',
    `review_remark`   VARCHAR(255) DEFAULT NULL            COMMENT '审核备注',
    `created_club_id` BIGINT       DEFAULT NULL            COMMENT '通过后成立的社团ID（club.id）',
    `deleted`         TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_applicant_id` (`applicant_id`),
    KEY `idx_status` (`status`),
    KEY `idx_teacher_id` (`teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社团创建申请';

-- ============================================================
-- 二、社团成员表补 update_time（必执行）
--    成员状态口径扩展为：pending-待社长审核 approved-已加入 rejected-社长驳回 left-已退出
--    注意：uk_club_user(club_id, user_id) 不含 deleted，
--    因此成员行一律不做逻辑删除，退出/驳回只改 status，否则该用户将永久无法再次申请。
-- ============================================================
ALTER TABLE `student_club_member`
    ADD COLUMN `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间' AFTER `create_time`;

ALTER TABLE `teacher_club_member`
    ADD COLUMN `update_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间' AFTER `create_time`;

-- ============================================================
-- 三、（可选）存量社团社长数据修复
--    现状：club 表 5 条存量社团 leader_id 全为 NULL，成员行 role 全为 member，
--    导致这些社团没有社长，其历史 pending 加入申请无人可审批。
--    如需让存量社团可被管理，请按需取消下面 SQL 的注释后执行。
-- ============================================================
-- -- 3.1 把每个社团最早一条已通过成员提升为社长
-- UPDATE `student_club_member` m
--     JOIN (SELECT club_id, MIN(id) AS mid FROM `student_club_member`
--           WHERE status = 'approved' AND deleted = 0 GROUP BY club_id) t
--     ON m.id = t.mid
--     SET m.role = 'president'
--     WHERE m.status = 'approved' AND m.deleted = 0;
--
-- -- 3.2 按成员行的社长回写社团 leader_id
-- UPDATE `club` c
--     JOIN `student_club_member` m ON m.club_id = c.id AND m.role = 'president' AND m.deleted = 0
--     SET c.leader_id = m.user_id
--     WHERE c.leader_id IS NULL AND c.deleted = 0;
