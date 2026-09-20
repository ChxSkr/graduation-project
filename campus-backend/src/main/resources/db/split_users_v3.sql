-- ============================================================
-- 智慧校园 APP 数据库拆分脚本 v3
-- 方案：用户表完全隔离拆分
--   sys_user  -> student（学生）/ teacher（教师）/ admin（管理员）
--   业务表     -> 按角色拆为 student_* / teacher_* 两套
-- 执行顺序：建新表 -> 迁移数据 -> 删除旧表（保证数据不丢失）
-- 说明：news / news_category / school_calendar / book / library_seat /
--       exam / classroom / club / activity 为全局主数据（无用户身份外键，或
--       引用保持不变的 id），予以保留不动
-- 字符集：utf8mb4
-- ============================================================

USE campus_life;

-- ============================================================
-- 一、身份表（3 张）
-- ============================================================

-- 1.1 学生表
CREATE TABLE `student` (
    `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `student_id`      VARCHAR(20)  NOT NULL                COMMENT '学号',
    `password`        VARCHAR(100) NOT NULL                COMMENT '密码（BCrypt 加密）',
    `name`            VARCHAR(50)  NOT NULL                COMMENT '姓名',
    `college`         VARCHAR(100) DEFAULT NULL            COMMENT '学院',
    `major`           VARCHAR(100) DEFAULT NULL            COMMENT '专业',
    `grade`           VARCHAR(20)  DEFAULT NULL            COMMENT '年级',
    `avatar`          VARCHAR(255) DEFAULT NULL            COMMENT '头像URL',
    `phone`           VARCHAR(20)  DEFAULT NULL            COMMENT '手机号',
    `email`           VARCHAR(100) DEFAULT NULL            COMMENT '邮箱',
    `status`          TINYINT      NOT NULL DEFAULT 1      COMMENT '账号状态：0-禁用 1-正常',
    `must_change_pwd` TINYINT      NOT NULL DEFAULT 0      COMMENT '首次登录需改密：0-否 1-是',
    `deleted`         TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_student_id` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生表';

-- 1.2 教师表
CREATE TABLE `teacher` (
    `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `employee_id`     VARCHAR(20)  NOT NULL                COMMENT '工号',
    `password`        VARCHAR(100) NOT NULL                COMMENT '密码（BCrypt 加密）',
    `name`            VARCHAR(50)  NOT NULL                COMMENT '姓名',
    `college`         VARCHAR(100) DEFAULT NULL            COMMENT '学院',
    `title`           VARCHAR(50)  DEFAULT NULL            COMMENT '职称',
    `avatar`          VARCHAR(255) DEFAULT NULL            COMMENT '头像URL',
    `phone`           VARCHAR(20)  DEFAULT NULL            COMMENT '手机号',
    `email`           VARCHAR(100) DEFAULT NULL            COMMENT '邮箱',
    `status`          TINYINT      NOT NULL DEFAULT 1      COMMENT '账号状态：0-禁用 1-正常',
    `must_change_pwd` TINYINT      NOT NULL DEFAULT 0      COMMENT '首次登录需改密：0-否 1-是',
    `deleted`         TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_employee_id` (`employee_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师表';

-- 1.3 管理员表
CREATE TABLE `admin` (
    `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `account`         VARCHAR(50)  NOT NULL                COMMENT '管理账号',
    `password`        VARCHAR(100) NOT NULL                COMMENT '密码（BCrypt 加密）',
    `name`            VARCHAR(50)  NOT NULL                COMMENT '姓名',
    `avatar`          VARCHAR(255) DEFAULT NULL            COMMENT '头像URL',
    `phone`           VARCHAR(20)  DEFAULT NULL            COMMENT '手机号',
    `email`           VARCHAR(100) DEFAULT NULL            COMMENT '邮箱',
    `status`          TINYINT      NOT NULL DEFAULT 1      COMMENT '账号状态：0-禁用 1-正常',
    `must_change_pwd` TINYINT      NOT NULL DEFAULT 0      COMMENT '首次登录需改密：0-否 1-是',
    `deleted`         TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_account` (`account`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理员表';


-- ============================================================
-- 二、学生业务表（student_*，25 张）
-- ============================================================

-- 2.1 登录设备
CREATE TABLE `student_login_device` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `device_name` VARCHAR(100) DEFAULT NULL            COMMENT '设备名称',
    `device_type` VARCHAR(20)  DEFAULT NULL            COMMENT '设备类型',
    `login_ip`    VARCHAR(50)  DEFAULT NULL            COMMENT '登录IP',
    `login_time`  DATETIME     NOT NULL                COMMENT '登录时间',
    `status`      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-已下线 1-在线',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生登录设备记录';

-- 2.2 意见反馈
CREATE TABLE `student_feedback` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `type`        VARCHAR(20)  NOT NULL                COMMENT '类型：bug/suggestion/other',
    `content`     TEXT         NOT NULL                COMMENT '反馈内容',
    `contact`     VARCHAR(50)  DEFAULT NULL            COMMENT '联系方式',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/processing/resolved',
    `reply`       TEXT         DEFAULT NULL            COMMENT '回复内容',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生意见反馈';

-- 2.3 校园卡
CREATE TABLE `student_campus_card` (
    `id`          BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT        NOT NULL                COMMENT '学生ID',
    `card_no`     VARCHAR(30)   NOT NULL                COMMENT '卡号',
    `balance`     DECIMAL(10,2) NOT NULL DEFAULT 0      COMMENT '余额',
    `user_name`   VARCHAR(50)   NOT NULL                COMMENT '持卡人姓名',
    `status`      VARCHAR(10)   NOT NULL DEFAULT 'normal' COMMENT '状态：normal/frozen/lost',
    `deleted`     TINYINT       NOT NULL DEFAULT 0,
    `create_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    UNIQUE KEY `uk_card_no` (`card_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生校园卡';

-- 2.4 校园卡消费记录
CREATE TABLE `student_card_record` (
    `id`          BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `card_id`     BIGINT        NOT NULL                COMMENT '校园卡ID',
    `user_id`     BIGINT        NOT NULL                COMMENT '学生ID',
    `amount`      DECIMAL(10,2) NOT NULL                COMMENT '金额（正为充值，负为消费）',
    `type`        VARCHAR(10)   NOT NULL                COMMENT '类型：recharge/consume',
    `location`    VARCHAR(100)  DEFAULT NULL            COMMENT '地点',
    `description` VARCHAR(255)  DEFAULT NULL            COMMENT '描述',
    `record_time` DATETIME      NOT NULL                COMMENT '记录时间',
    `deleted`     TINYINT       NOT NULL DEFAULT 0,
    `create_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_card_id` (`card_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生校园卡消费记录';

-- 2.5 缴费记录
CREATE TABLE `student_payment` (
    `id`             BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`        BIGINT        NOT NULL                COMMENT '学生ID',
    `payment_no`     VARCHAR(50)   NOT NULL                COMMENT '缴费单号',
    `type`           VARCHAR(30)   NOT NULL                COMMENT '类型：tuition/dormitory/textbook/other',
    `description`    VARCHAR(255)  DEFAULT NULL            COMMENT '缴费描述',
    `amount`         DECIMAL(10,2) NOT NULL                COMMENT '缴费金额',
    `payment_method` VARCHAR(20)   DEFAULT NULL            COMMENT '支付方式：wechat/alipay/bank/campus_card',
    `status`         VARCHAR(20)   NOT NULL DEFAULT 'pending' COMMENT '状态：pending/paid/failed/refunded',
    `pay_time`       DATETIME      DEFAULT NULL            COMMENT '支付时间',
    `transaction_id` VARCHAR(100)  DEFAULT NULL            COMMENT '第三方交易号',
    `remark`         VARCHAR(500)  DEFAULT NULL            COMMENT '备注',
    `deleted`        TINYINT       NOT NULL DEFAULT 0,
    `create_time`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生缴费记录';

-- 2.6 学生课表
CREATE TABLE `student_course` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '学生ID',
    `name`          VARCHAR(100) NOT NULL                COMMENT '课程名称',
    `teacher`       VARCHAR(50)  DEFAULT NULL            COMMENT '授课教师',
    `classroom`     VARCHAR(100) DEFAULT NULL            COMMENT '教室',
    `day_of_week`   INT          NOT NULL                COMMENT '星期几：1-7',
    `start_section` INT          NOT NULL                COMMENT '开始节次：1-12',
    `end_section`   INT          NOT NULL                COMMENT '结束节次：1-12',
    `week_start`    INT          NOT NULL                COMMENT '起始周',
    `week_end`      INT          NOT NULL                COMMENT '结束周',
    `color`         VARCHAR(20)  DEFAULT '#1890FF'       COMMENT '课程卡片颜色',
    `credit`        DECIMAL(3,1) DEFAULT 0               COMMENT '学分',
    `remark`        VARCHAR(255) DEFAULT NULL            COMMENT '备注',
    `deleted`       TINYINT      NOT NULL DEFAULT 0,
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生课表';

-- 2.7 成绩
CREATE TABLE `student_grade` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `course_name` VARCHAR(100) NOT NULL                COMMENT '课程名称',
    `course_code` VARCHAR(30)  DEFAULT NULL            COMMENT '课程代码',
    `semester`    VARCHAR(20)  NOT NULL                COMMENT '学期：如 2025-2026-1',
    `score`       DECIMAL(5,2) DEFAULT NULL            COMMENT '成绩',
    `gpa`         DECIMAL(3,2) DEFAULT NULL            COMMENT '绩点',
    `credit`      DECIMAL(3,1) DEFAULT NULL            COMMENT '学分',
    `rank`        INT          DEFAULT NULL            COMMENT '班级排名',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'normal' COMMENT '状态：normal/failed/makeup',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生成绩';

-- 2.8 考试座位
CREATE TABLE `student_exam_seat` (
    `id`          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `exam_id`     BIGINT      NOT NULL                COMMENT '考试ID',
    `user_id`     BIGINT      NOT NULL                COMMENT '学生ID',
    `seat_no`     VARCHAR(20) DEFAULT NULL            COMMENT '座位号',
    `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_exam_user` (`exam_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生考试座位';

-- 2.9 借阅记录
CREATE TABLE `student_borrow_record` (
    `id`          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `book_id`     BIGINT      NOT NULL                COMMENT '图书ID',
    `user_id`     BIGINT      NOT NULL                COMMENT '学生ID',
    `borrow_time` DATETIME    NOT NULL                COMMENT '借阅时间',
    `due_time`    DATETIME    NOT NULL                COMMENT '应还时间',
    `return_time` DATETIME    DEFAULT NULL            COMMENT '实际归还时间',
    `status`      VARCHAR(20) NOT NULL DEFAULT 'borrowing' COMMENT '状态：borrowing/returned/overdue',
    `renew_count` INT         NOT NULL DEFAULT 0      COMMENT '续借次数',
    `deleted`     TINYINT     NOT NULL DEFAULT 0,
    `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_book_id` (`book_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生借阅记录';

-- 2.10 座位预约
CREATE TABLE `student_seat_reservation` (
    `id`             BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `seat_id`        BIGINT      NOT NULL                COMMENT '座位ID',
    `user_id`        BIGINT      NOT NULL                COMMENT '学生ID',
    `reserve_date`   DATE        NOT NULL                COMMENT '预约日期',
    `start_time`     TIME        NOT NULL                COMMENT '开始时间',
    `end_time`       TIME        NOT NULL                COMMENT '结束时间',
    `status`         VARCHAR(20) NOT NULL DEFAULT 'reserved' COMMENT '状态：reserved/checked_in/checked_out/canceled/violation',
    `deleted`        TINYINT     NOT NULL DEFAULT 0,
    `check_in_time`  DATETIME    DEFAULT NULL            COMMENT '签到时间',
    `check_out_time` DATETIME    DEFAULT NULL            COMMENT '签退时间',
    `create_time`    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_seat_date` (`seat_id`, `reserve_date`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生座位预约';

-- 2.11 资讯评论
CREATE TABLE `student_news_comment` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `news_id`     BIGINT   NOT NULL                COMMENT '资讯ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '学生ID',
    `content`     TEXT     NOT NULL                COMMENT '评论内容',
    `parent_id`   BIGINT   DEFAULT NULL            COMMENT '父评论ID',
    `like_count`  INT      NOT NULL DEFAULT 0      COMMENT '点赞数',
    `status`      TINYINT  NOT NULL DEFAULT 1      COMMENT '状态：0-隐藏 1-正常',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_news_id` (`news_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生资讯评论';

-- 2.12 资讯收藏
CREATE TABLE `student_news_favorite` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `news_id`     BIGINT   NOT NULL                COMMENT '资讯ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '学生ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_news_user` (`news_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生资讯收藏';

-- 2.13 学习课程成员
CREATE TABLE `student_study_course_member` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`   BIGINT   NOT NULL                COMMENT '课程ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '学生ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_course_user` (`course_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习课程成员';

-- 2.14 作业提交
CREATE TABLE `student_homework_submission` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `homework_id` BIGINT       NOT NULL                COMMENT '作业ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `content`     TEXT         DEFAULT NULL            COMMENT '文字内容',
    `file_url`    VARCHAR(255) DEFAULT NULL            COMMENT '文件URL',
    `submit_time` DATETIME     DEFAULT NULL            COMMENT '提交时间',
    `score`       DECIMAL(5,2) DEFAULT NULL            COMMENT '得分',
    `comment`     TEXT         DEFAULT NULL            COMMENT '教师评语',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/submitted/graded',
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_homework_user` (`homework_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生作业提交';

-- 2.15 考勤记录
CREATE TABLE `student_attendance` (
    `id`          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`   BIGINT      NOT NULL                COMMENT '课程ID',
    `user_id`     BIGINT      NOT NULL                COMMENT '学生ID',
    `attend_date` DATE        NOT NULL                COMMENT '考勤日期',
    `status`      VARCHAR(20) NOT NULL                COMMENT '状态：present/late/absent/leave',
    `deleted`     TINYINT     NOT NULL DEFAULT 0,
    `sign_method` VARCHAR(20) DEFAULT NULL            COMMENT '签到方式：gps/qrcode/gesture',
    `sign_time`   DATETIME    DEFAULT NULL            COMMENT '签到时间',
    `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_course_date` (`course_id`, `attend_date`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生考勤记录';

-- 2.16 请假申请（审批人 approver_id 指向 teacher.id）
CREATE TABLE `student_leave_application` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`      BIGINT       NOT NULL                COMMENT '学生ID',
    `course_id`    BIGINT       DEFAULT NULL            COMMENT '课程ID',
    `leave_type`   VARCHAR(20)  NOT NULL                COMMENT '请假类型：sick/personal/official',
    `start_time`   DATETIME     NOT NULL                COMMENT '开始时间',
    `end_time`     DATETIME     NOT NULL                COMMENT '结束时间',
    `reason`       TEXT         NOT NULL                COMMENT '请假原因',
    `proof_url`    VARCHAR(255) DEFAULT NULL            COMMENT '证明材料URL',
    `status`       VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
    `approver_id`  BIGINT       DEFAULT NULL            COMMENT '审批教师ID(teacher.id)',
    `approve_time` DATETIME     DEFAULT NULL            COMMENT '审批时间',
    `deleted`      TINYINT      NOT NULL DEFAULT 0,
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生请假申请';

-- 2.17 社团成员
CREATE TABLE `student_club_member` (
    `id`          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `club_id`     BIGINT      NOT NULL                COMMENT '社团ID',
    `user_id`     BIGINT      NOT NULL                COMMENT '学生ID',
    `role`        VARCHAR(20) NOT NULL DEFAULT 'member' COMMENT '角色：leader/member',
    `status`      VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
    `deleted`     TINYINT     NOT NULL DEFAULT 0,
    `join_time`   DATETIME    DEFAULT NULL            COMMENT '加入时间',
    `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_club_user` (`club_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生社团成员';

-- 2.18 活动报名
CREATE TABLE `student_activity_registration` (
    `id`            BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `activity_id`   BIGINT      NOT NULL                COMMENT '活动ID',
    `user_id`       BIGINT      NOT NULL                COMMENT '学生ID',
    `status`        VARCHAR(20) NOT NULL DEFAULT 'registered' COMMENT '状态：registered/checked_in/canceled',
    `deleted`       TINYINT     NOT NULL DEFAULT 0,
    `check_in_time` DATETIME    DEFAULT NULL            COMMENT '签到时间',
    `create_time`   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_activity_user` (`activity_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生活动报名';

-- 2.19 第二课堂学分
CREATE TABLE `student_second_class_credit` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `credit_type` VARCHAR(30)  NOT NULL                COMMENT '类型：second_class/quality/labor',
    `amount`      DECIMAL(5,2) NOT NULL                COMMENT '学分值',
    `source`      VARCHAR(100) DEFAULT NULL            COMMENT '来源',
    `activity_id` BIGINT       DEFAULT NULL            COMMENT '关联活动ID',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生第二课堂学分';

-- 2.20 校园广场动态
CREATE TABLE `student_post` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '学生ID',
    `content`       TEXT         NOT NULL                COMMENT '内容',
    `images`        TEXT         DEFAULT NULL            COMMENT '图片URL，逗号分隔',
    `video_url`     VARCHAR(255) DEFAULT NULL            COMMENT '视频URL',
    `topic`         VARCHAR(100) DEFAULT NULL            COMMENT '话题',
    `like_count`    INT          NOT NULL DEFAULT 0      COMMENT '点赞数',
    `comment_count` INT          NOT NULL DEFAULT 0      COMMENT '评论数',
    `status`        TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-隐藏 1-正常',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生校园广场动态';

-- 2.21 动态评论
CREATE TABLE `student_post_comment` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT   NOT NULL                COMMENT '动态ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '学生ID',
    `content`     TEXT     NOT NULL                COMMENT '评论内容',
    `parent_id`   BIGINT   DEFAULT NULL            COMMENT '父评论ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_post_id` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生动态评论';

-- 2.22 动态点赞
CREATE TABLE `student_post_like` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT   NOT NULL                COMMENT '动态ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '学生ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_post_user` (`post_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生动态点赞';

-- 2.23 消息
CREATE TABLE `student_message` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '接收学生ID',
    `sender_id`   BIGINT       DEFAULT NULL            COMMENT '发送人ID',
    `sender_type` VARCHAR(20)  DEFAULT NULL            COMMENT '发送人类型：SYSTEM/STUDENT/TEACHER',
    `type`        VARCHAR(30)  NOT NULL                COMMENT '类型：system/business/comment/like/private',
    `title`       VARCHAR(100) DEFAULT NULL            COMMENT '标题',
    `content`     TEXT         NOT NULL                COMMENT '内容',
    `ref_type`    VARCHAR(30)  DEFAULT NULL            COMMENT '关联类型',
    `ref_id`      BIGINT       DEFAULT NULL            COMMENT '关联ID',
    `is_read`     TINYINT      NOT NULL DEFAULT 0      COMMENT '是否已读：0-未读 1-已读',
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `read_time`   DATETIME     DEFAULT NULL            COMMENT '阅读时间',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_read` (`user_id`, `is_read`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生消息';

-- 2.24 消息推送设置
CREATE TABLE `student_message_setting` (
    `id`           BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`      BIGINT      NOT NULL                COMMENT '学生ID',
    `msg_type`     VARCHAR(30) NOT NULL                COMMENT '消息类型',
    `push_enabled` TINYINT     NOT NULL DEFAULT 1      COMMENT '是否推送：0-关 1-开',
    `dnd_start`    TIME        DEFAULT NULL            COMMENT '免打扰开始时间',
    `dnd_end`      TIME        DEFAULT NULL            COMMENT '免打扰结束时间',
    `create_time`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_type` (`user_id`, `msg_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生消息推送设置';

-- 2.25 失物招领
CREATE TABLE `student_lost_found` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`      BIGINT       NOT NULL                COMMENT '学生ID',
    `type`         VARCHAR(10)  NOT NULL                COMMENT '类型：lost/found',
    `title`        VARCHAR(100) NOT NULL                COMMENT '标题',
    `description`  TEXT         DEFAULT NULL            COMMENT '描述',
    `location`     VARCHAR(200) DEFAULT NULL            COMMENT '地点',
    `contact`      VARCHAR(50)  DEFAULT NULL            COMMENT '联系方式',
    `category`     VARCHAR(30)  DEFAULT NULL            COMMENT '分类',
    `images`       TEXT         DEFAULT NULL            COMMENT '图片URL，逗号分隔',
    `status`       VARCHAR(10)  NOT NULL DEFAULT 'active' COMMENT '状态：active/completed',
    `event_time`   DATETIME     DEFAULT NULL            COMMENT '事件发生时间',
    `publish_time` DATETIME     NOT NULL                COMMENT '发布时间',
    `deleted`      TINYINT      NOT NULL DEFAULT 0,
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学生失物招领';


-- ============================================================
-- 三、教师业务表（teacher_*，21 张）
-- ============================================================

-- 3.1 登录设备
CREATE TABLE `teacher_login_device` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '教师ID',
    `device_name` VARCHAR(100) DEFAULT NULL            COMMENT '设备名称',
    `device_type` VARCHAR(20)  DEFAULT NULL            COMMENT '设备类型',
    `login_ip`    VARCHAR(50)  DEFAULT NULL            COMMENT '登录IP',
    `login_time`  DATETIME     NOT NULL                COMMENT '登录时间',
    `status`      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-已下线 1-在线',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师登录设备记录';

-- 3.2 意见反馈
CREATE TABLE `teacher_feedback` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '教师ID',
    `type`        VARCHAR(20)  NOT NULL                COMMENT '类型：bug/suggestion/other',
    `content`     TEXT         NOT NULL                COMMENT '反馈内容',
    `contact`     VARCHAR(50)  DEFAULT NULL            COMMENT '联系方式',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/processing/resolved',
    `reply`       TEXT         DEFAULT NULL            COMMENT '回复内容',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师意见反馈';

-- 3.3 校园卡
CREATE TABLE `teacher_campus_card` (
    `id`          BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT        NOT NULL                COMMENT '教师ID',
    `card_no`     VARCHAR(30)   NOT NULL                COMMENT '卡号',
    `balance`     DECIMAL(10,2) NOT NULL DEFAULT 0      COMMENT '余额',
    `user_name`   VARCHAR(50)   NOT NULL                COMMENT '持卡人姓名',
    `status`      VARCHAR(10)   NOT NULL DEFAULT 'normal' COMMENT '状态：normal/frozen/lost',
    `deleted`     TINYINT       NOT NULL DEFAULT 0,
    `create_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`),
    UNIQUE KEY `uk_card_no` (`card_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师校园卡';

-- 3.4 校园卡消费记录
CREATE TABLE `teacher_card_record` (
    `id`          BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `card_id`     BIGINT        NOT NULL                COMMENT '校园卡ID',
    `user_id`     BIGINT        NOT NULL                COMMENT '教师ID',
    `amount`      DECIMAL(10,2) NOT NULL                COMMENT '金额（正为充值，负为消费）',
    `type`        VARCHAR(10)   NOT NULL                COMMENT '类型：recharge/consume',
    `location`    VARCHAR(100)  DEFAULT NULL            COMMENT '地点',
    `description` VARCHAR(255)  DEFAULT NULL            COMMENT '描述',
    `record_time` DATETIME      NOT NULL                COMMENT '记录时间',
    `deleted`     TINYINT       NOT NULL DEFAULT 0,
    `create_time` DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师校园卡消费记录';

-- 3.5 缴费记录
CREATE TABLE `teacher_payment` (
    `id`             BIGINT        NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`        BIGINT        NOT NULL                COMMENT '教师ID',
    `payment_no`     VARCHAR(50)   NOT NULL                COMMENT '缴费单号',
    `type`           VARCHAR(30)   NOT NULL                COMMENT '类型：utility/union/activity/other',
    `description`    VARCHAR(255)  DEFAULT NULL            COMMENT '缴费描述',
    `amount`         DECIMAL(10,2) NOT NULL                COMMENT '缴费金额',
    `payment_method` VARCHAR(20)   DEFAULT NULL            COMMENT '支付方式',
    `status`         VARCHAR(20)   NOT NULL DEFAULT 'pending' COMMENT '状态：pending/paid/failed/refunded',
    `pay_time`       DATETIME      DEFAULT NULL            COMMENT '支付时间',
    `transaction_id` VARCHAR(100)  DEFAULT NULL            COMMENT '第三方交易号',
    `remark`         VARCHAR(500)  DEFAULT NULL            COMMENT '备注',
    `deleted`        TINYINT       NOT NULL DEFAULT 0,
    `create_time`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师缴费记录';

-- 3.6 教师授课课表
CREATE TABLE `teacher_course` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '教师ID',
    `name`          VARCHAR(100) NOT NULL                COMMENT '课程名称',
    `classroom`     VARCHAR(100) DEFAULT NULL            COMMENT '教室',
    `class_name`    VARCHAR(100) DEFAULT NULL            COMMENT '授课班级',
    `day_of_week`   INT          NOT NULL                COMMENT '星期几：1-7',
    `start_section` INT          NOT NULL                COMMENT '开始节次：1-12',
    `end_section`   INT          NOT NULL                COMMENT '结束节次：1-12',
    `week_start`    INT          NOT NULL                COMMENT '起始周',
    `week_end`      INT          NOT NULL                COMMENT '结束周',
    `color`         VARCHAR(20)  DEFAULT '#1890FF'       COMMENT '课程卡片颜色',
    `remark`        VARCHAR(255) DEFAULT NULL            COMMENT '备注',
    `deleted`       TINYINT      NOT NULL DEFAULT 0,
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师授课课表';

-- 3.7 借阅记录
CREATE TABLE `teacher_borrow_record` (
    `id`          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `book_id`     BIGINT      NOT NULL                COMMENT '图书ID',
    `user_id`     BIGINT      NOT NULL                COMMENT '教师ID',
    `borrow_time` DATETIME    NOT NULL                COMMENT '借阅时间',
    `due_time`    DATETIME    NOT NULL                COMMENT '应还时间',
    `return_time` DATETIME    DEFAULT NULL            COMMENT '实际归还时间',
    `status`      VARCHAR(20) NOT NULL DEFAULT 'borrowing' COMMENT '状态：borrowing/returned/overdue',
    `renew_count` INT         NOT NULL DEFAULT 0      COMMENT '续借次数',
    `deleted`     TINYINT     NOT NULL DEFAULT 0,
    `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师借阅记录';

-- 3.8 座位预约
CREATE TABLE `teacher_seat_reservation` (
    `id`             BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `seat_id`        BIGINT      NOT NULL                COMMENT '座位ID',
    `user_id`        BIGINT      NOT NULL                COMMENT '教师ID',
    `reserve_date`   DATE        NOT NULL                COMMENT '预约日期',
    `start_time`     TIME        NOT NULL                COMMENT '开始时间',
    `end_time`       TIME        NOT NULL                COMMENT '结束时间',
    `status`         VARCHAR(20) NOT NULL DEFAULT 'reserved' COMMENT '状态：reserved/checked_in/checked_out/canceled/violation',
    `deleted`        TINYINT     NOT NULL DEFAULT 0,
    `check_in_time`  DATETIME    DEFAULT NULL            COMMENT '签到时间',
    `check_out_time` DATETIME    DEFAULT NULL            COMMENT '签退时间',
    `create_time`    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_seat_date` (`seat_id`, `reserve_date`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师座位预约';

-- 3.9 资讯评论
CREATE TABLE `teacher_news_comment` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `news_id`     BIGINT   NOT NULL                COMMENT '资讯ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '教师ID',
    `content`     TEXT     NOT NULL                COMMENT '评论内容',
    `parent_id`   BIGINT   DEFAULT NULL            COMMENT '父评论ID',
    `like_count`  INT      NOT NULL DEFAULT 0      COMMENT '点赞数',
    `status`      TINYINT  NOT NULL DEFAULT 1      COMMENT '状态：0-隐藏 1-正常',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_news_id` (`news_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师资讯评论';

-- 3.10 资讯收藏
CREATE TABLE `teacher_news_favorite` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `news_id`     BIGINT   NOT NULL                COMMENT '资讯ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '教师ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_news_user` (`news_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师资讯收藏';

-- 3.11 学习课程（教师创建）
CREATE TABLE `teacher_study_course` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `teacher_id`  BIGINT       NOT NULL                COMMENT '教师ID',
    `name`        VARCHAR(100) NOT NULL                COMMENT '课程名称',
    `description` TEXT         DEFAULT NULL            COMMENT '课程简介',
    `syllabus`    TEXT         DEFAULT NULL            COMMENT '教学大纲',
    `cover_image` VARCHAR(255) DEFAULT NULL            COMMENT '封面URL',
    `semester`    VARCHAR(20)  DEFAULT NULL            COMMENT '学期',
    `status`      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-关闭 1-开放',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_teacher_id` (`teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习课程';

-- 3.12 课程资料
CREATE TABLE `teacher_course_material` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`      BIGINT       NOT NULL                COMMENT '课程ID(teacher_study_course.id)',
    `title`          VARCHAR(100) NOT NULL                COMMENT '资料标题',
    `file_url`       VARCHAR(255) NOT NULL                COMMENT '文件URL',
    `file_type`      VARCHAR(20)  DEFAULT NULL            COMMENT '文件类型',
    `file_size`      BIGINT       DEFAULT NULL            COMMENT '文件大小（字节）',
    `download_count` INT          NOT NULL DEFAULT 0      COMMENT '下载次数',
    `create_time`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_course_id` (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程资料';

-- 3.13 作业
CREATE TABLE `teacher_homework` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`     BIGINT       NOT NULL                COMMENT '课程ID',
    `teacher_id`    BIGINT       NOT NULL                COMMENT '发布教师ID',
    `title`         VARCHAR(100) NOT NULL                COMMENT '作业标题',
    `description`   TEXT         DEFAULT NULL            COMMENT '作业描述',
    `submit_format` VARCHAR(50)  DEFAULT NULL            COMMENT '提交格式：text/image/file',
    `start_time`    DATETIME     NOT NULL                COMMENT '发布时间',
    `deadline`      DATETIME     NOT NULL                COMMENT '截止时间',
    `total_score`   DECIMAL(5,2) DEFAULT 100             COMMENT '总分',
    `deleted`       TINYINT      NOT NULL DEFAULT 0,
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_course_id` (`course_id`),
    KEY `idx_teacher_id` (`teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业';

-- 3.14 社团成员（教师/指导）
CREATE TABLE `teacher_club_member` (
    `id`          BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `club_id`     BIGINT      NOT NULL                COMMENT '社团ID',
    `user_id`     BIGINT      NOT NULL                COMMENT '教师ID',
    `role`        VARCHAR(20) NOT NULL DEFAULT 'member' COMMENT '角色：advisor/member',
    `status`      VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
    `deleted`     TINYINT     NOT NULL DEFAULT 0,
    `join_time`   DATETIME    DEFAULT NULL            COMMENT '加入时间',
    `create_time` DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_club_user` (`club_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师社团成员';

-- 3.15 活动报名
CREATE TABLE `teacher_activity_registration` (
    `id`            BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `activity_id`   BIGINT      NOT NULL                COMMENT '活动ID',
    `user_id`       BIGINT      NOT NULL                COMMENT '教师ID',
    `status`        VARCHAR(20) NOT NULL DEFAULT 'registered' COMMENT '状态：registered/checked_in/canceled',
    `deleted`       TINYINT     NOT NULL DEFAULT 0,
    `check_in_time` DATETIME    DEFAULT NULL            COMMENT '签到时间',
    `create_time`   DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_activity_user` (`activity_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师活动报名';

-- 3.16 校园广场动态
CREATE TABLE `teacher_post` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '教师ID',
    `content`       TEXT         NOT NULL                COMMENT '内容',
    `images`        TEXT         DEFAULT NULL            COMMENT '图片URL，逗号分隔',
    `video_url`     VARCHAR(255) DEFAULT NULL            COMMENT '视频URL',
    `topic`         VARCHAR(100) DEFAULT NULL            COMMENT '话题',
    `like_count`    INT          NOT NULL DEFAULT 0      COMMENT '点赞数',
    `comment_count` INT          NOT NULL DEFAULT 0      COMMENT '评论数',
    `status`        TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-隐藏 1-正常',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师校园广场动态';

-- 3.17 动态评论
CREATE TABLE `teacher_post_comment` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT   NOT NULL                COMMENT '动态ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '教师ID',
    `content`     TEXT     NOT NULL                COMMENT '评论内容',
    `parent_id`   BIGINT   DEFAULT NULL            COMMENT '父评论ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_post_id` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师动态评论';

-- 3.18 动态点赞
CREATE TABLE `teacher_post_like` (
    `id`          BIGINT   NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT   NOT NULL                COMMENT '动态ID',
    `user_id`     BIGINT   NOT NULL                COMMENT '教师ID',
    `create_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_post_user` (`post_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师动态点赞';

-- 3.19 消息
CREATE TABLE `teacher_message` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '接收教师ID',
    `sender_id`   BIGINT       DEFAULT NULL            COMMENT '发送人ID',
    `sender_type` VARCHAR(20)  DEFAULT NULL            COMMENT '发送人类型：SYSTEM/STUDENT/TEACHER',
    `type`        VARCHAR(30)  NOT NULL                COMMENT '类型：system/business/comment/like/private',
    `title`       VARCHAR(100) DEFAULT NULL            COMMENT '标题',
    `content`     TEXT         NOT NULL                COMMENT '内容',
    `ref_type`    VARCHAR(30)  DEFAULT NULL            COMMENT '关联类型',
    `ref_id`      BIGINT       DEFAULT NULL            COMMENT '关联ID',
    `is_read`     TINYINT      NOT NULL DEFAULT 0      COMMENT '是否已读：0-未读 1-已读',
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `read_time`   DATETIME     DEFAULT NULL            COMMENT '阅读时间',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_read` (`user_id`, `is_read`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师消息';

-- 3.20 消息推送设置
CREATE TABLE `teacher_message_setting` (
    `id`           BIGINT      NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`      BIGINT      NOT NULL                COMMENT '教师ID',
    `msg_type`     VARCHAR(30) NOT NULL                COMMENT '消息类型',
    `push_enabled` TINYINT     NOT NULL DEFAULT 1      COMMENT '是否推送：0-关 1-开',
    `dnd_start`    TIME        DEFAULT NULL            COMMENT '免打扰开始时间',
    `dnd_end`      TIME        DEFAULT NULL            COMMENT '免打扰结束时间',
    `create_time`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`  DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_type` (`user_id`, `msg_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师消息推送设置';

-- 3.21 失物招领
CREATE TABLE `teacher_lost_found` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`      BIGINT       NOT NULL                COMMENT '教师ID',
    `type`         VARCHAR(10)  NOT NULL                COMMENT '类型：lost/found',
    `title`        VARCHAR(100) NOT NULL                COMMENT '标题',
    `description`  TEXT         DEFAULT NULL            COMMENT '描述',
    `location`     VARCHAR(200) DEFAULT NULL            COMMENT '地点',
    `contact`      VARCHAR(50)  DEFAULT NULL            COMMENT '联系方式',
    `category`     VARCHAR(30)  DEFAULT NULL            COMMENT '分类',
    `images`       TEXT         DEFAULT NULL            COMMENT '图片URL，逗号分隔',
    `status`       VARCHAR(10)  NOT NULL DEFAULT 'active' COMMENT '状态：active/completed',
    `event_time`   DATETIME     DEFAULT NULL            COMMENT '事件发生时间',
    `publish_time` DATETIME     NOT NULL                COMMENT '发布时间',
    `deleted`      TINYINT      NOT NULL DEFAULT 0,
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教师失物招领';


-- ============================================================
-- 四、管理后台表（1 张）
-- ============================================================

CREATE TABLE `admin_operation_log` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `admin_id`    BIGINT       DEFAULT NULL            COMMENT '操作管理员ID',
    `username`    VARCHAR(50)  DEFAULT NULL            COMMENT '操作人账号',
    `module`      VARCHAR(50)  DEFAULT NULL            COMMENT '模块',
    `operation`   VARCHAR(100) DEFAULT NULL            COMMENT '操作描述',
    `method`      VARCHAR(200) DEFAULT NULL            COMMENT '请求方法',
    `params`      TEXT         DEFAULT NULL            COMMENT '请求参数',
    `ip`          VARCHAR(50)  DEFAULT NULL            COMMENT 'IP地址',
    `result`      TINYINT      DEFAULT NULL            COMMENT '结果：0-失败 1-成功',
    `error_msg`   TEXT         DEFAULT NULL            COMMENT '错误信息',
    `cost_time`   BIGINT       DEFAULT NULL            COMMENT '耗时（毫秒）',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_admin_id` (`admin_id`),
    KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='管理操作日志';


-- ============================================================
-- 五、数据迁移（从旧表按角色拆分导入新表）
--     说明：全局主数据表(news/book/club/activity 等)保留不动，无需迁移
-- ============================================================

-- 5.1 身份数据
INSERT INTO `student` (`id`,`student_id`,`password`,`name`,`college`,`major`,`grade`,`avatar`,`phone`,`email`,`status`,`must_change_pwd`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`student_id`,`password`,`name`,`college`,`major`,`grade`,`avatar`,`phone`,`email`,`status`,`must_change_pwd`,`deleted`,`create_time`,`update_time`
FROM `sys_user` WHERE `role` = 'STUDENT';

INSERT INTO `teacher` (`id`,`employee_id`,`password`,`name`,`college`,`title`,`avatar`,`phone`,`email`,`status`,`must_change_pwd`,`deleted`,`create_time`,`update_time`)
SELECT `id`, IFNULL(NULLIF(`employee_id`,''), `student_id`), `password`,`name`,`college`,`title`,`avatar`,`phone`,`email`,`status`,`must_change_pwd`,`deleted`,`create_time`,`update_time`
FROM `sys_user` WHERE `role` = 'TEACHER';

INSERT INTO `admin` (`id`,`account`,`password`,`name`,`avatar`,`phone`,`email`,`status`,`must_change_pwd`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`student_id`,`password`,`name`,`avatar`,`phone`,`email`,`status`,`must_change_pwd`,`deleted`,`create_time`,`update_time`
FROM `sys_user` WHERE `role` = 'ADMIN';

-- 5.2 登录设备
INSERT INTO `student_login_device` (`id`,`user_id`,`device_name`,`device_type`,`login_ip`,`login_time`,`status`,`create_time`)
SELECT `id`,`user_id`,`device_name`,`device_type`,`login_ip`,`login_time`,`status`,`create_time`
FROM `login_device` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_login_device` (`id`,`user_id`,`device_name`,`device_type`,`login_ip`,`login_time`,`status`,`create_time`)
SELECT `id`,`user_id`,`device_name`,`device_type`,`login_ip`,`login_time`,`status`,`create_time`
FROM `login_device` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.3 意见反馈
INSERT INTO `student_feedback` (`id`,`user_id`,`type`,`content`,`contact`,`status`,`reply`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`type`,`content`,`contact`,`status`,`reply`,`create_time`,`update_time`
FROM `feedback` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_feedback` (`id`,`user_id`,`type`,`content`,`contact`,`status`,`reply`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`type`,`content`,`contact`,`status`,`reply`,`create_time`,`update_time`
FROM `feedback` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.4 校园卡
INSERT INTO `student_campus_card` (`id`,`user_id`,`card_no`,`balance`,`user_name`,`status`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`card_no`,`balance`,`user_name`,`status`,`deleted`,`create_time`,`update_time`
FROM `campus_card` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_campus_card` (`id`,`user_id`,`card_no`,`balance`,`user_name`,`status`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`card_no`,`balance`,`user_name`,`status`,`deleted`,`create_time`,`update_time`
FROM `campus_card` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.5 校园卡消费记录
INSERT INTO `student_card_record` (`id`,`card_id`,`user_id`,`amount`,`type`,`location`,`description`,`record_time`,`deleted`,`create_time`)
SELECT `id`,`card_id`,`user_id`,`amount`,`type`,`location`,`description`,`record_time`,`deleted`,`create_time`
FROM `card_record` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_card_record` (`id`,`card_id`,`user_id`,`amount`,`type`,`location`,`description`,`record_time`,`deleted`,`create_time`)
SELECT `id`,`card_id`,`user_id`,`amount`,`type`,`location`,`description`,`record_time`,`deleted`,`create_time`
FROM `card_record` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.6 缴费记录
INSERT INTO `student_payment` (`id`,`user_id`,`payment_no`,`type`,`description`,`amount`,`payment_method`,`status`,`pay_time`,`transaction_id`,`remark`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`payment_no`,`type`,`description`,`amount`,`payment_method`,`status`,`pay_time`,`transaction_id`,`remark`,`deleted`,`create_time`,`update_time`
FROM `payment` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_payment` (`id`,`user_id`,`payment_no`,`type`,`description`,`amount`,`payment_method`,`status`,`pay_time`,`transaction_id`,`remark`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`payment_no`,`type`,`description`,`amount`,`payment_method`,`status`,`pay_time`,`transaction_id`,`remark`,`deleted`,`create_time`,`update_time`
FROM `payment` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.7 学生课表（旧 course 全部归属学生）
INSERT INTO `student_course` (`id`,`user_id`,`name`,`teacher`,`classroom`,`day_of_week`,`start_section`,`end_section`,`week_start`,`week_end`,`color`,`credit`,`remark`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`name`,`teacher`,`classroom`,`day_of_week`,`start_section`,`end_section`,`week_start`,`week_end`,`color`,`credit`,`remark`,`deleted`,`create_time`,`update_time`
FROM `course` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.8 成绩（全部归属学生）
INSERT INTO `student_grade` (`id`,`user_id`,`course_name`,`course_code`,`semester`,`score`,`gpa`,`credit`,`rank`,`status`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`course_name`,`course_code`,`semester`,`score`,`gpa`,`credit`,`rank`,`status`,`create_time`,`update_time`
FROM `grade` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.9 考试座位（全部归属学生）
INSERT INTO `student_exam_seat` (`id`,`exam_id`,`user_id`,`seat_no`,`create_time`)
SELECT `id`,`exam_id`,`user_id`,`seat_no`,`create_time`
FROM `exam_seat` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.10 借阅记录
INSERT INTO `student_borrow_record` (`id`,`book_id`,`user_id`,`borrow_time`,`due_time`,`return_time`,`status`,`renew_count`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`book_id`,`user_id`,`borrow_time`,`due_time`,`return_time`,`status`,`renew_count`,`deleted`,`create_time`,`update_time`
FROM `borrow_record` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_borrow_record` (`id`,`book_id`,`user_id`,`borrow_time`,`due_time`,`return_time`,`status`,`renew_count`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`book_id`,`user_id`,`borrow_time`,`due_time`,`return_time`,`status`,`renew_count`,`deleted`,`create_time`,`update_time`
FROM `borrow_record` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.11 座位预约
INSERT INTO `student_seat_reservation` (`id`,`seat_id`,`user_id`,`reserve_date`,`start_time`,`end_time`,`status`,`deleted`,`check_in_time`,`check_out_time`,`create_time`)
SELECT `id`,`seat_id`,`user_id`,`reserve_date`,`start_time`,`end_time`,`status`,`deleted`,`check_in_time`,`check_out_time`,`create_time`
FROM `seat_reservation` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_seat_reservation` (`id`,`seat_id`,`user_id`,`reserve_date`,`start_time`,`end_time`,`status`,`deleted`,`check_in_time`,`check_out_time`,`create_time`)
SELECT `id`,`seat_id`,`user_id`,`reserve_date`,`start_time`,`end_time`,`status`,`deleted`,`check_in_time`,`check_out_time`,`create_time`
FROM `seat_reservation` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.12 资讯评论
INSERT INTO `student_news_comment` (`id`,`news_id`,`user_id`,`content`,`parent_id`,`like_count`,`status`,`create_time`)
SELECT `id`,`news_id`,`user_id`,`content`,`parent_id`,`like_count`,`status`,`create_time`
FROM `news_comment` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_news_comment` (`id`,`news_id`,`user_id`,`content`,`parent_id`,`like_count`,`status`,`create_time`)
SELECT `id`,`news_id`,`user_id`,`content`,`parent_id`,`like_count`,`status`,`create_time`
FROM `news_comment` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.13 资讯收藏
INSERT INTO `student_news_favorite` (`id`,`news_id`,`user_id`,`create_time`)
SELECT `id`,`news_id`,`user_id`,`create_time`
FROM `news_favorite` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_news_favorite` (`id`,`news_id`,`user_id`,`create_time`)
SELECT `id`,`news_id`,`user_id`,`create_time`
FROM `news_favorite` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.14 学习课程与资料（教师）
INSERT INTO `teacher_study_course` (`id`,`teacher_id`,`name`,`description`,`syllabus`,`cover_image`,`semester`,`status`,`create_time`,`update_time`)
SELECT `id`,`teacher_id`,`name`,`description`,`syllabus`,`cover_image`,`semester`,`status`,`create_time`,`update_time`
FROM `study_course` WHERE `teacher_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');
INSERT INTO `teacher_course_material` (`id`,`course_id`,`title`,`file_url`,`file_type`,`file_size`,`download_count`,`create_time`)
SELECT `id`,`course_id`,`title`,`file_url`,`file_type`,`file_size`,`download_count`,`create_time`
FROM `course_material`;

-- 5.15 课程成员（学生）
INSERT INTO `student_study_course_member` (`id`,`course_id`,`user_id`,`create_time`)
SELECT `id`,`course_id`,`user_id`,`create_time`
FROM `study_course_member` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.16 作业与提交
INSERT INTO `teacher_homework` (`id`,`course_id`,`teacher_id`,`title`,`description`,`submit_format`,`start_time`,`deadline`,`total_score`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`course_id`,`teacher_id`,`title`,`description`,`submit_format`,`start_time`,`deadline`,`total_score`,`deleted`,`create_time`,`update_time`
FROM `homework`;
INSERT INTO `student_homework_submission` (`id`,`homework_id`,`user_id`,`content`,`file_url`,`submit_time`,`score`,`comment`,`status`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`homework_id`,`user_id`,`content`,`file_url`,`submit_time`,`score`,`comment`,`status`,`deleted`,`create_time`,`update_time`
FROM `homework_submission` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.17 考勤（学生）
INSERT INTO `student_attendance` (`id`,`course_id`,`user_id`,`attend_date`,`status`,`deleted`,`sign_method`,`sign_time`,`create_time`)
SELECT `id`,`course_id`,`user_id`,`attend_date`,`status`,`deleted`,`sign_method`,`sign_time`,`create_time`
FROM `attendance` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.18 请假申请（学生）
INSERT INTO `student_leave_application` (`id`,`user_id`,`course_id`,`leave_type`,`start_time`,`end_time`,`reason`,`proof_url`,`status`,`approver_id`,`approve_time`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`course_id`,`leave_type`,`start_time`,`end_time`,`reason`,`proof_url`,`status`,`approver_id`,`approve_time`,`deleted`,`create_time`,`update_time`
FROM `leave_application` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.19 社团成员
INSERT INTO `student_club_member` (`id`,`club_id`,`user_id`,`role`,`status`,`deleted`,`join_time`,`create_time`)
SELECT `id`,`club_id`,`user_id`,`role`,`status`,`deleted`,`join_time`,`create_time`
FROM `club_member` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_club_member` (`id`,`club_id`,`user_id`,`role`,`status`,`deleted`,`join_time`,`create_time`)
SELECT `id`,`club_id`,`user_id`,`role`,`status`,`deleted`,`join_time`,`create_time`
FROM `club_member` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.20 活动报名
INSERT INTO `student_activity_registration` (`id`,`activity_id`,`user_id`,`status`,`deleted`,`check_in_time`,`create_time`)
SELECT `id`,`activity_id`,`user_id`,`status`,`deleted`,`check_in_time`,`create_time`
FROM `activity_registration` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_activity_registration` (`id`,`activity_id`,`user_id`,`status`,`deleted`,`check_in_time`,`create_time`)
SELECT `id`,`activity_id`,`user_id`,`status`,`deleted`,`check_in_time`,`create_time`
FROM `activity_registration` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.21 第二课堂学分（学生）
INSERT INTO `student_second_class_credit` (`id`,`user_id`,`credit_type`,`amount`,`source`,`activity_id`,`create_time`)
SELECT `id`,`user_id`,`credit_type`,`amount`,`source`,`activity_id`,`create_time`
FROM `second_class_credit` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');

-- 5.22 校园广场动态
INSERT INTO `student_post` (`id`,`user_id`,`content`,`images`,`video_url`,`topic`,`like_count`,`comment_count`,`status`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`content`,`images`,`video_url`,`topic`,`like_count`,`comment_count`,`status`,`create_time`,`update_time`
FROM `post` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_post` (`id`,`user_id`,`content`,`images`,`video_url`,`topic`,`like_count`,`comment_count`,`status`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`content`,`images`,`video_url`,`topic`,`like_count`,`comment_count`,`status`,`create_time`,`update_time`
FROM `post` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.23 动态评论
INSERT INTO `student_post_comment` (`id`,`post_id`,`user_id`,`content`,`parent_id`,`create_time`)
SELECT `id`,`post_id`,`user_id`,`content`,`parent_id`,`create_time`
FROM `post_comment` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_post_comment` (`id`,`post_id`,`user_id`,`content`,`parent_id`,`create_time`)
SELECT `id`,`post_id`,`user_id`,`content`,`parent_id`,`create_time`
FROM `post_comment` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.24 动态点赞
INSERT INTO `student_post_like` (`id`,`post_id`,`user_id`,`create_time`)
SELECT `id`,`post_id`,`user_id`,`create_time`
FROM `post_like` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_post_like` (`id`,`post_id`,`user_id`,`create_time`)
SELECT `id`,`post_id`,`user_id`,`create_time`
FROM `post_like` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.25 消息（含发送人类型判定）
INSERT INTO `student_message` (`id`,`user_id`,`sender_id`,`sender_type`,`type`,`title`,`content`,`ref_type`,`ref_id`,`is_read`,`deleted`,`read_time`,`create_time`)
SELECT m.`id`, m.`user_id`, m.`sender_id`,
       CASE WHEN m.`sender_id` IS NULL THEN 'SYSTEM'
            WHEN (SELECT `role` FROM `sys_user` WHERE `id`=m.`sender_id`)='TEACHER' THEN 'TEACHER'
            ELSE 'STUDENT' END,
       m.`type`, m.`title`, m.`content`, m.`ref_type`, m.`ref_id`, m.`is_read`, m.`deleted`, m.`read_time`, m.`create_time`
FROM `message` m WHERE m.`user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_message` (`id`,`user_id`,`sender_id`,`sender_type`,`type`,`title`,`content`,`ref_type`,`ref_id`,`is_read`,`deleted`,`read_time`,`create_time`)
SELECT m.`id`, m.`user_id`, m.`sender_id`,
       CASE WHEN m.`sender_id` IS NULL THEN 'SYSTEM'
            WHEN (SELECT `role` FROM `sys_user` WHERE `id`=m.`sender_id`)='STUDENT' THEN 'STUDENT'
            ELSE 'TEACHER' END,
       m.`type`, m.`title`, m.`content`, m.`ref_type`, m.`ref_id`, m.`is_read`, m.`deleted`, m.`read_time`, m.`create_time`
FROM `message` m WHERE m.`user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.26 消息推送设置
INSERT INTO `student_message_setting` (`id`,`user_id`,`msg_type`,`push_enabled`,`dnd_start`,`dnd_end`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`msg_type`,`push_enabled`,`dnd_start`,`dnd_end`,`create_time`,`update_time`
FROM `message_setting` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_message_setting` (`id`,`user_id`,`msg_type`,`push_enabled`,`dnd_start`,`dnd_end`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`msg_type`,`push_enabled`,`dnd_start`,`dnd_end`,`create_time`,`update_time`
FROM `message_setting` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.27 失物招领
INSERT INTO `student_lost_found` (`id`,`user_id`,`type`,`title`,`description`,`location`,`contact`,`category`,`images`,`status`,`event_time`,`publish_time`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`type`,`title`,`description`,`location`,`contact`,`category`,`images`,`status`,`event_time`,`publish_time`,`deleted`,`create_time`,`update_time`
FROM `lost_found` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='STUDENT');
INSERT INTO `teacher_lost_found` (`id`,`user_id`,`type`,`title`,`description`,`location`,`contact`,`category`,`images`,`status`,`event_time`,`publish_time`,`deleted`,`create_time`,`update_time`)
SELECT `id`,`user_id`,`type`,`title`,`description`,`location`,`contact`,`category`,`images`,`status`,`event_time`,`publish_time`,`deleted`,`create_time`,`update_time`
FROM `lost_found` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='TEACHER');

-- 5.28 操作日志（管理员）
INSERT INTO `admin_operation_log` (`id`,`admin_id`,`username`,`module`,`operation`,`method`,`params`,`ip`,`result`,`error_msg`,`cost_time`,`create_time`)
SELECT `id`,`user_id`,`username`,`module`,`operation`,`method`,`params`,`ip`,`result`,`error_msg`,`cost_time`,`create_time`
FROM `operation_log` WHERE `user_id` IN (SELECT `id` FROM `sys_user` WHERE `role`='ADMIN');


-- ============================================================
-- 六、删除旧表（数据已迁移完成）
-- ============================================================
DROP TABLE IF EXISTS `sys_user`;
DROP TABLE IF EXISTS `login_device`;
DROP TABLE IF EXISTS `feedback`;
DROP TABLE IF EXISTS `campus_card`;
DROP TABLE IF EXISTS `card_record`;
DROP TABLE IF EXISTS `payment`;
DROP TABLE IF EXISTS `course`;
DROP TABLE IF EXISTS `grade`;
DROP TABLE IF EXISTS `exam_seat`;
DROP TABLE IF EXISTS `news_comment`;
DROP TABLE IF EXISTS `news_favorite`;
DROP TABLE IF EXISTS `borrow_record`;
DROP TABLE IF EXISTS `seat_reservation`;
DROP TABLE IF EXISTS `study_course`;
DROP TABLE IF EXISTS `study_course_member`;
DROP TABLE IF EXISTS `course_material`;
DROP TABLE IF EXISTS `homework`;
DROP TABLE IF EXISTS `homework_submission`;
DROP TABLE IF EXISTS `attendance`;
DROP TABLE IF EXISTS `leave_application`;
DROP TABLE IF EXISTS `club_member`;
DROP TABLE IF EXISTS `activity_registration`;
DROP TABLE IF EXISTS `second_class_credit`;
DROP TABLE IF EXISTS `post`;
DROP TABLE IF EXISTS `post_comment`;
DROP TABLE IF EXISTS `post_like`;
DROP TABLE IF EXISTS `message`;
DROP TABLE IF EXISTS `message_setting`;
DROP TABLE IF EXISTS `lost_found`;
DROP TABLE IF EXISTS `operation_log`;
