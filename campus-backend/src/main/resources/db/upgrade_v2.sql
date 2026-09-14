-- ============================================================
-- 智慧校园 APP 数据库升级脚本 v2
-- 基于「功能模块new.md」设计
-- 说明：保留原有 7 张表，扩展 sys_user 支持教师角色，新增各模块表
-- 字符集：utf8mb4
-- ============================================================

USE campus_life;

-- ============================================================
-- 零、原有用户表扩展（角色：学生/教师/管理员）
-- ============================================================
ALTER TABLE `sys_user`
    ADD COLUMN `role`        VARCHAR(20)  NOT NULL DEFAULT 'STUDENT' COMMENT '角色：STUDENT/TEACHER/ADMIN' AFTER `email`,
    ADD COLUMN `employee_id` VARCHAR(20)  DEFAULT NULL COMMENT '工号（教师专用）' AFTER `student_id`,
    ADD COLUMN `title`       VARCHAR(50)  DEFAULT NULL COMMENT '职称（教师专用）' AFTER `major`;


-- ============================================================
-- 一、个人中心模块
-- ============================================================

-- 1.1 登录设备记录
CREATE TABLE `login_device` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '用户ID',
    `device_name` VARCHAR(100) DEFAULT NULL            COMMENT '设备名称',
    `device_type` VARCHAR(20)  DEFAULT NULL            COMMENT '设备类型',
    `login_ip`    VARCHAR(50)  DEFAULT NULL            COMMENT '登录IP',
    `login_time`  DATETIME     NOT NULL                COMMENT '登录时间',
    `status`      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-已下线 1-在线',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='登录设备记录';

-- 1.2 意见反馈
CREATE TABLE `feedback` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '提交人ID',
    `type`        VARCHAR(20)  NOT NULL                COMMENT '类型：bug/suggestion/other',
    `content`     TEXT         NOT NULL                COMMENT '反馈内容',
    `contact`     VARCHAR(50)  DEFAULT NULL            COMMENT '联系方式',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/processing/resolved',
    `reply`       TEXT         DEFAULT NULL            COMMENT '回复内容',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='意见反馈';


-- ============================================================
-- 二、虚拟校园卡模块扩展
-- ============================================================

-- 2.1 水电费账单
CREATE TABLE `utility_bill` (
    `id`           BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`      BIGINT         NOT NULL                COMMENT '用户ID',
    `bill_type`    VARCHAR(10)    NOT NULL                COMMENT '类型：water/electric',
    `amount`       DECIMAL(10,2)  NOT NULL                COMMENT '金额',
    `period`       VARCHAR(10)    NOT NULL                COMMENT '账期：如 2026-07',
    `location`     VARCHAR(100)   DEFAULT NULL            COMMENT '宿舍/办公室',
    `usage_amount` DECIMAL(10,2)  DEFAULT NULL            COMMENT '用量',
    `status`       VARCHAR(20)    NOT NULL DEFAULT 'unpaid' COMMENT '状态：unpaid/paid',
    `pay_time`     DATETIME       DEFAULT NULL            COMMENT '支付时间',
    `create_time`  DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_period` (`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='水电费账单';


-- ============================================================
-- 三、教务系统模块扩展
-- ============================================================

-- 3.1 成绩
CREATE TABLE `grade` (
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
    KEY `idx_user_id` (`user_id`),
    KEY `idx_semester` (`semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='成绩';

-- 3.2 考试安排
CREATE TABLE `exam` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_name` VARCHAR(100) NOT NULL                COMMENT '课程名称',
    `exam_type`   VARCHAR(20)  NOT NULL                COMMENT '类型：final/makeup/grade',
    `exam_time`   DATETIME     NOT NULL                COMMENT '考试时间',
    `duration`    INT          DEFAULT 120             COMMENT '时长（分钟）',
    `location`    VARCHAR(100) DEFAULT NULL            COMMENT '考场',
    `semester`    VARCHAR(20)  NOT NULL                COMMENT '学期',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_semester` (`semester`),
    KEY `idx_exam_time` (`exam_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试安排';

-- 3.3 考试座位
CREATE TABLE `exam_seat` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `exam_id`     BIGINT       NOT NULL                COMMENT '考试ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `seat_no`     VARCHAR(20)  DEFAULT NULL            COMMENT '座位号',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_exam_user` (`exam_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考试座位';

-- 3.4 教室
CREATE TABLE `classroom` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name`        VARCHAR(50)  NOT NULL                COMMENT '教室名称',
    `building`    VARCHAR(50)  DEFAULT NULL            COMMENT '楼栋',
    `floor`       INT          DEFAULT NULL            COMMENT '楼层',
    `capacity`    INT          DEFAULT NULL            COMMENT '容量',
    `type`        VARCHAR(20)  DEFAULT NULL            COMMENT '类型：lecture/lab/computer',
    `status`      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-占用 1-空闲',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='教室';


-- ============================================================
-- 四、校园资讯模块扩展
-- ============================================================

-- 4.1 资讯评论
CREATE TABLE `news_comment` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `news_id`     BIGINT       NOT NULL                COMMENT '资讯ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '评论人ID',
    `content`     TEXT         NOT NULL                COMMENT '评论内容',
    `parent_id`   BIGINT       DEFAULT NULL            COMMENT '父评论ID（用于回复）',
    `like_count`  INT          NOT NULL DEFAULT 0      COMMENT '点赞数',
    `status`      TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-隐藏 1-正常',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_news_id` (`news_id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='资讯评论';

-- 4.2 资讯收藏
CREATE TABLE `news_favorite` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `news_id`     BIGINT       NOT NULL                COMMENT '资讯ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '用户ID',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_news_user` (`news_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='资讯收藏';

-- 4.3 校历
CREATE TABLE `school_calendar` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `title`         VARCHAR(100) NOT NULL                COMMENT '事件标题',
    `description`   VARCHAR(500) DEFAULT NULL            COMMENT '描述',
    `event_type`    VARCHAR(20)  NOT NULL                COMMENT '类型：holiday/exam/enroll/activity',
    `start_date`    DATE         NOT NULL                COMMENT '开始日期',
    `end_date`      DATE         NOT NULL                COMMENT '结束日期',
    `academic_year` VARCHAR(20)  DEFAULT NULL            COMMENT '学年',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_start_date` (`start_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='校历';


-- ============================================================
-- 五、图书馆系统模块
-- ============================================================

-- 5.1 图书
CREATE TABLE `book` (
    `id`              BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `isbn`            VARCHAR(20)  DEFAULT NULL            COMMENT 'ISBN',
    `title`           VARCHAR(200) NOT NULL                COMMENT '书名',
    `author`          VARCHAR(100) DEFAULT NULL            COMMENT '作者',
    `publisher`       VARCHAR(100) DEFAULT NULL            COMMENT '出版社',
    `category`        VARCHAR(50)  DEFAULT NULL            COMMENT '分类号',
    `location`        VARCHAR(100) DEFAULT NULL            COMMENT '馆藏位置',
    `total_count`     INT          NOT NULL DEFAULT 1      COMMENT '总数量',
    `available_count` INT          NOT NULL DEFAULT 1      COMMENT '可借数量',
    `summary`         TEXT         DEFAULT NULL            COMMENT '简介',
    `cover_image`     VARCHAR(255) DEFAULT NULL            COMMENT '封面URL',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_title` (`title`),
    KEY `idx_isbn` (`isbn`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书';

-- 5.2 借阅记录
CREATE TABLE `book_borrow` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `book_id`     BIGINT       NOT NULL                COMMENT '图书ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '借阅人ID',
    `borrow_time` DATETIME     NOT NULL                COMMENT '借阅时间',
    `due_time`    DATETIME     NOT NULL                COMMENT '应还时间',
    `return_time` DATETIME     DEFAULT NULL            COMMENT '实际归还时间',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'borrowing' COMMENT '状态：borrowing/returned/overdue',
    `renew_count` INT          NOT NULL DEFAULT 0      COMMENT '续借次数',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_book_id` (`book_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='借阅记录';

-- 5.3 图书馆座位
CREATE TABLE `library_seat` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `seat_no`     VARCHAR(20)  NOT NULL                COMMENT '座位号',
    `floor`       INT          NOT NULL                COMMENT '楼层',
    `area`        VARCHAR(50)  DEFAULT NULL            COMMENT '区域',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'available' COMMENT '状态：available/occupied/maintenance',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_seat_no` (`seat_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书馆座位';

-- 5.4 座位预约
CREATE TABLE `seat_reservation` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `seat_id`        BIGINT       NOT NULL                COMMENT '座位ID',
    `user_id`        BIGINT       NOT NULL                COMMENT '用户ID',
    `reserve_date`   DATE         NOT NULL                COMMENT '预约日期',
    `start_time`     TIME         NOT NULL                COMMENT '开始时间',
    `end_time`       TIME         NOT NULL                COMMENT '结束时间',
    `status`         VARCHAR(20)  NOT NULL DEFAULT 'reserved' COMMENT '状态：reserved/checked_in/checked_out/canceled/violation',
    `check_in_time`  DATETIME     DEFAULT NULL            COMMENT '签到时间',
    `check_out_time` DATETIME     DEFAULT NULL            COMMENT '签退时间',
    `create_time`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_seat_date` (`seat_id`, `reserve_date`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='座位预约';


-- ============================================================
-- 六、学习管理模块
-- ============================================================

-- 6.1 学习课程（线上教学课程，区别于教务 course 表）
CREATE TABLE `study_course` (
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

-- 6.2 学习课程选课关系
CREATE TABLE `study_course_member` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`   BIGINT       NOT NULL                COMMENT '课程ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_course_user` (`course_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='学习课程成员';

-- 6.3 课程资料
CREATE TABLE `course_material` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`     BIGINT       NOT NULL                COMMENT '课程ID',
    `title`         VARCHAR(100) NOT NULL                COMMENT '资料标题',
    `file_url`      VARCHAR(255) NOT NULL                COMMENT '文件URL',
    `file_type`     VARCHAR(20)  DEFAULT NULL            COMMENT '文件类型',
    `file_size`     BIGINT       DEFAULT NULL            COMMENT '文件大小（字节）',
    `download_count` INT         NOT NULL DEFAULT 0      COMMENT '下载次数',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_course_id` (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='课程资料';

-- 6.4 作业
CREATE TABLE `assignment` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`     BIGINT       NOT NULL                COMMENT '课程ID',
    `title`         VARCHAR(100) NOT NULL                COMMENT '作业标题',
    `description`   TEXT         DEFAULT NULL            COMMENT '作业描述',
    `submit_format` VARCHAR(50)  DEFAULT NULL            COMMENT '提交格式：text/image/file',
    `start_time`    DATETIME     NOT NULL                COMMENT '发布时间',
    `deadline`      DATETIME     NOT NULL                COMMENT '截止时间',
    `total_score`   DECIMAL(5,2) DEFAULT 100             COMMENT '总分',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_course_id` (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业';

-- 6.5 作业提交
CREATE TABLE `assignment_submit` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `assignment_id` BIGINT       NOT NULL                COMMENT '作业ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '学生ID',
    `content`       TEXT         DEFAULT NULL            COMMENT '文字内容',
    `file_url`      VARCHAR(255) DEFAULT NULL            COMMENT '文件URL',
    `submit_time`   DATETIME     DEFAULT NULL            COMMENT '提交时间',
    `score`         DECIMAL(5,2) DEFAULT NULL            COMMENT '得分',
    `comment`       TEXT         DEFAULT NULL            COMMENT '教师评语',
    `status`        VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/submitted/graded',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_assignment_user` (`assignment_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业提交';

-- 6.6 考勤记录
CREATE TABLE `attendance` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`   BIGINT       NOT NULL                COMMENT '课程ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `attend_date` DATE         NOT NULL                COMMENT '考勤日期',
    `status`      VARCHAR(20)  NOT NULL                COMMENT '状态：present/late/absent/leave',
    `sign_method` VARCHAR(20)  DEFAULT NULL            COMMENT '签到方式：gps/qrcode/gesture',
    `sign_time`   DATETIME     DEFAULT NULL            COMMENT '签到时间',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_course_date` (`course_id`, `attend_date`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考勤记录';

-- 6.7 请假申请
CREATE TABLE `leave_request` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '申请人ID',
    `course_id`   BIGINT       DEFAULT NULL            COMMENT '课程ID',
    `leave_type`  VARCHAR(20)  NOT NULL                COMMENT '请假类型：sick/personal/official',
    `start_time`  DATETIME     NOT NULL                COMMENT '开始时间',
    `end_time`    DATETIME     NOT NULL                COMMENT '结束时间',
    `reason`      TEXT         NOT NULL                COMMENT '请假原因',
    `proof_url`   VARCHAR(255) DEFAULT NULL            COMMENT '证明材料URL',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
    `approver_id` BIGINT       DEFAULT NULL            COMMENT '审批人ID',
    `approve_time` DATETIME    DEFAULT NULL            COMMENT '审批时间',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='请假申请';


-- ============================================================
-- 七、校园社交模块
-- ============================================================

-- 7.1 社团
CREATE TABLE `club` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name`         VARCHAR(100) NOT NULL                COMMENT '社团名称',
    `category`     VARCHAR(50)  DEFAULT NULL            COMMENT '社团类别',
    `description`  TEXT         DEFAULT NULL            COMMENT '社团简介',
    `logo`         VARCHAR(255) DEFAULT NULL            COMMENT '社团Logo',
    `leader_id`    BIGINT       DEFAULT NULL            COMMENT '社长ID',
    `teacher_id`   BIGINT       DEFAULT NULL            COMMENT '指导教师ID',
    `member_count` INT          NOT NULL DEFAULT 0      COMMENT '成员数',
    `status`       TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-停用 1-正常',
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社团';

-- 7.2 社团成员
CREATE TABLE `club_member` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `club_id`     BIGINT       NOT NULL                COMMENT '社团ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '用户ID',
    `role`        VARCHAR(20)  NOT NULL DEFAULT 'member' COMMENT '角色：leader/member',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
    `join_time`   DATETIME     DEFAULT NULL            COMMENT '加入时间',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_club_user` (`club_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社团成员';

-- 7.3 活动
CREATE TABLE `activity` (
    `id`                  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `title`               VARCHAR(100) NOT NULL                COMMENT '活动标题',
    `description`         TEXT         DEFAULT NULL            COMMENT '活动描述',
    `organizer_id`        BIGINT       NOT NULL                COMMENT '组织者ID',
    `organizer_type`      VARCHAR(20)  NOT NULL DEFAULT 'club' COMMENT '组织者类型：club/official',
    `location`            VARCHAR(200) DEFAULT NULL            COMMENT '活动地点',
    `start_time`          DATETIME     NOT NULL                COMMENT '开始时间',
    `end_time`            DATETIME     NOT NULL                COMMENT '结束时间',
    `max_participants`    INT          DEFAULT NULL            COMMENT '人数上限',
    `current_participants` INT         NOT NULL DEFAULT 0      COMMENT '已报名人数',
    `credit`              DECIMAL(3,1) DEFAULT NULL            COMMENT '第二课堂学分',
    `cover_image`         VARCHAR(255) DEFAULT NULL            COMMENT '封面URL',
    `status`              VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/ongoing/ended/canceled',
    `create_time`         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_status` (`status`),
    KEY `idx_start_time` (`start_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动';

-- 7.4 活动报名
CREATE TABLE `activity_registration` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `activity_id`   BIGINT       NOT NULL                COMMENT '活动ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '报名人ID',
    `status`        VARCHAR(20)  NOT NULL DEFAULT 'registered' COMMENT '状态：registered/checked_in/canceled',
    `check_in_time` DATETIME     DEFAULT NULL            COMMENT '签到时间',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_activity_user` (`activity_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动报名';

-- 7.5 第二课堂学分
CREATE TABLE `second_class_credit` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '用户ID',
    `credit_type` VARCHAR(30)  NOT NULL                COMMENT '类型：second_class/quality/labor',
    `amount`      DECIMAL(5,2) NOT NULL                COMMENT '学分值',
    `source`      VARCHAR(100) DEFAULT NULL            COMMENT '来源（活动名称等）',
    `activity_id` BIGINT       DEFAULT NULL            COMMENT '关联活动ID',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='第二课堂学分';

-- 7.6 校园广场动态
CREATE TABLE `post` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '发布人ID',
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
    KEY `idx_user_id` (`user_id`),
    KEY `idx_topic` (`topic`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='校园广场动态';

-- 7.7 动态评论
CREATE TABLE `post_comment` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT       NOT NULL                COMMENT '动态ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '评论人ID',
    `content`     TEXT         NOT NULL                COMMENT '评论内容',
    `parent_id`   BIGINT       DEFAULT NULL            COMMENT '父评论ID',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_post_id` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态评论';

-- 7.8 动态点赞
CREATE TABLE `post_like` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `post_id`     BIGINT       NOT NULL                COMMENT '动态ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '用户ID',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_post_user` (`post_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='动态点赞';


-- ============================================================
-- 八、消息通知模块
-- ============================================================

-- 8.1 消息
CREATE TABLE `message` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '接收人ID',
    `sender_id`   BIGINT       DEFAULT NULL            COMMENT '发送人ID（系统消息为空）',
    `type`        VARCHAR(30)  NOT NULL                COMMENT '类型：system/business/comment/like/private',
    `title`       VARCHAR(100) DEFAULT NULL            COMMENT '标题',
    `content`     TEXT         NOT NULL                COMMENT '内容',
    `ref_type`    VARCHAR(30)  DEFAULT NULL            COMMENT '关联类型',
    `ref_id`      BIGINT       DEFAULT NULL            COMMENT '关联ID',
    `is_read`     TINYINT      NOT NULL DEFAULT 0      COMMENT '是否已读：0-未读 1-已读',
    `read_time`   DATETIME     DEFAULT NULL            COMMENT '阅读时间',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_read` (`user_id`, `is_read`),
    KEY `idx_type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息';

-- 8.2 消息推送设置
CREATE TABLE `message_setting` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`      BIGINT       NOT NULL                COMMENT '用户ID',
    `msg_type`     VARCHAR(30)  NOT NULL                COMMENT '消息类型',
    `push_enabled` TINYINT      NOT NULL DEFAULT 1      COMMENT '是否推送：0-关 1-开',
    `dnd_start`    TIME         DEFAULT NULL            COMMENT '免打扰开始时间',
    `dnd_end`      TIME         DEFAULT NULL            COMMENT '免打扰结束时间',
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_type` (`user_id`, `msg_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息推送设置';


-- ============================================================
-- 九、管理后台
-- ============================================================

-- 9.1 操作日志
CREATE TABLE `operation_log` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       DEFAULT NULL            COMMENT '操作人ID',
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
    KEY `idx_user_id` (`user_id`),
    KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志';
