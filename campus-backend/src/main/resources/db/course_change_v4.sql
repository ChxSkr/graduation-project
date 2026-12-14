-- ------------------------------------------------------------
-- 调课申请表（course_change_request）
-- 教师申请更改上课时间 / 上课地点，管理员审批；通过后同步更新
-- teacher_course（教师课表）与对应学生课表 student_course。
-- 依赖：teacher_course、teacher、admin
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `course_change_request` (
    `id`                BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `teacher_id`        BIGINT       NOT NULL                COMMENT '申请教师ID（teacher.id）',
    `course_id`         BIGINT       NOT NULL                COMMENT '授课课表ID（teacher_course.id）',
    `course_name`       VARCHAR(100) DEFAULT NULL            COMMENT '课程名称（冗余，便于展示）',
    `old_day_of_week`   INT          DEFAULT NULL            COMMENT '原星期几：1-7',
    `old_start_section` INT          DEFAULT NULL            COMMENT '原开始节次：1-12',
    `old_end_section`   INT          DEFAULT NULL            COMMENT '原结束节次：1-12',
    `old_classroom`     VARCHAR(100) DEFAULT NULL            COMMENT '原教室',
    `new_day_of_week`   INT          DEFAULT NULL            COMMENT '新星期几：1-7',
    `new_start_section` INT          DEFAULT NULL            COMMENT '新开始节次：1-12',
    `new_end_section`   INT          DEFAULT NULL            COMMENT '新结束节次：1-12',
    `new_classroom`     VARCHAR(100) DEFAULT NULL            COMMENT '新教室',
    `reason`            VARCHAR(255) DEFAULT NULL            COMMENT '申请理由',
    `status`            VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
    `approver_id`       BIGINT       DEFAULT NULL            COMMENT '审批人ID（admin.id）',
    `review_remark`     VARCHAR(255) DEFAULT NULL            COMMENT '审批备注',
    `deleted`           TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除',
    `create_time`       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_teacher_id` (`teacher_id`),
    KEY `idx_course_id` (`course_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='调课申请表';
