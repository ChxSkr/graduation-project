-- ============================================================
-- 校园智慧生活 APP 数据库扩展脚本
-- 数据库：campus_life
-- 字符集：utf8mb4
-- 说明：新增图书馆、学习管理、校园社交、消息、缴费等模块表结构
-- ============================================================

USE campus_life;

-- ============================================================
-- 一、图书馆模块
-- ============================================================

-- 1.1 图书信息
CREATE TABLE IF NOT EXISTS `book` (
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
    `deleted`         TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_title` (`title`),
    KEY `idx_isbn` (`isbn`),
    KEY `idx_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书信息';

-- 1.2 借阅记录
CREATE TABLE IF NOT EXISTS `borrow_record` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `book_id`     BIGINT       NOT NULL                COMMENT '图书ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '借阅人ID',
    `borrow_time` DATETIME     NOT NULL                COMMENT '借阅时间',
    `due_time`    DATETIME     NOT NULL                COMMENT '应还时间',
    `return_time` DATETIME     DEFAULT NULL            COMMENT '实际归还时间',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'borrowing' COMMENT '状态：borrowing-借阅中 returned-已归还 overdue-已逾期',
    `renew_count` INT          NOT NULL DEFAULT 0      COMMENT '续借次数',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_book_id` (`book_id`),
    KEY `idx_status` (`status`),
    KEY `idx_due_time` (`due_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='借阅记录';

-- 1.3 图书馆座位
CREATE TABLE IF NOT EXISTS `library_seat` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `seat_no`     VARCHAR(20)  NOT NULL                COMMENT '座位号',
    `floor`       INT          NOT NULL                COMMENT '楼层',
    `area`        VARCHAR(50)  DEFAULT NULL            COMMENT '区域',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'available' COMMENT '状态：available-空闲 occupied-使用中 maintenance-维护中',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_seat_no` (`seat_no`),
    KEY `idx_floor_area` (`floor`, `area`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='图书馆座位';

-- 1.4 座位预约
CREATE TABLE IF NOT EXISTS `seat_reservation` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `seat_id`        BIGINT       NOT NULL                COMMENT '座位ID',
    `user_id`        BIGINT       NOT NULL                COMMENT '用户ID',
    `reserve_date`   DATE         NOT NULL                COMMENT '预约日期',
    `start_time`     TIME         NOT NULL                COMMENT '开始时间',
    `end_time`       TIME         NOT NULL                COMMENT '结束时间',
    `status`         VARCHAR(20)  NOT NULL DEFAULT 'reserved' COMMENT '状态：reserved-已预约 checked_in-已签到 checked_out-已签退 canceled-已取消 violation-违约',
    `check_in_time`  DATETIME     DEFAULT NULL            COMMENT '签到时间',
    `check_out_time` DATETIME     DEFAULT NULL            COMMENT '签退时间',
    `deleted`        TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_seat_date` (`seat_id`, `reserve_date`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='座位预约';


-- ============================================================
-- 二、学习管理模块
-- ============================================================

-- 2.1 考勤记录
CREATE TABLE IF NOT EXISTS `attendance` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`   BIGINT       NOT NULL                COMMENT '课程ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '学生ID',
    `attend_date` DATE         NOT NULL                COMMENT '考勤日期',
    `status`      VARCHAR(20)  NOT NULL                COMMENT '状态：present-出勤 late-迟到 absent-缺勤 leave-请假',
    `sign_method` VARCHAR(20)  DEFAULT NULL            COMMENT '签到方式：gps-定位 qrcode-二维码 gesture-手势',
    `sign_time`   DATETIME     DEFAULT NULL            COMMENT '签到时间',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_course_date` (`course_id`, `attend_date`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='考勤记录';

-- 2.2 作业
CREATE TABLE IF NOT EXISTS `homework` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `course_id`     BIGINT       NOT NULL                COMMENT '课程ID',
    `teacher_id`    BIGINT       NOT NULL                COMMENT '发布教师ID',
    `title`         VARCHAR(100) NOT NULL                COMMENT '作业标题',
    `description`   TEXT         DEFAULT NULL            COMMENT '作业描述',
    `submit_format` VARCHAR(50)  DEFAULT NULL            COMMENT '提交格式：text-文字 image-图片 file-文件',
    `start_time`    DATETIME     NOT NULL                COMMENT '发布时间',
    `deadline`      DATETIME     NOT NULL                COMMENT '截止时间',
    `total_score`   DECIMAL(5,2) DEFAULT 100             COMMENT '总分',
    `deleted`       TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_course_id` (`course_id`),
    KEY `idx_teacher_id` (`teacher_id`),
    KEY `idx_deadline` (`deadline`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业';

-- 2.3 作业提交
CREATE TABLE IF NOT EXISTS `homework_submission` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `homework_id`   BIGINT       NOT NULL                COMMENT '作业ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '学生ID',
    `content`       TEXT         DEFAULT NULL            COMMENT '文字内容',
    `file_url`      VARCHAR(255) DEFAULT NULL            COMMENT '文件URL',
    `submit_time`   DATETIME     DEFAULT NULL            COMMENT '提交时间',
    `score`         DECIMAL(5,2) DEFAULT NULL            COMMENT '得分',
    `comment`       TEXT         DEFAULT NULL            COMMENT '教师评语',
    `status`        VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待批改 submitted-已提交 graded-已批改',
    `deleted`       TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_homework_user` (`homework_id`, `user_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='作业提交';

-- 2.4 请假申请
CREATE TABLE IF NOT EXISTS `leave_application` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '申请人ID',
    `course_id`   BIGINT       DEFAULT NULL            COMMENT '课程ID',
    `leave_type`  VARCHAR(20)  NOT NULL                COMMENT '请假类型：sick-病假 personal-事假 official-因公',
    `start_time`  DATETIME     NOT NULL                COMMENT '开始时间',
    `end_time`    DATETIME     NOT NULL                COMMENT '结束时间',
    `reason`      TEXT         NOT NULL                COMMENT '请假原因',
    `proof_url`   VARCHAR(255) DEFAULT NULL            COMMENT '证明材料URL',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待审批 approved-已通过 rejected-已驳回',
    `approver_id` BIGINT       DEFAULT NULL            COMMENT '审批人ID',
    `approve_time` DATETIME    DEFAULT NULL            COMMENT '审批时间',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='请假申请';


-- ============================================================
-- 三、校园社交模块
-- ============================================================

-- 3.1 活动
CREATE TABLE IF NOT EXISTS `activity` (
    `id`                  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `title`               VARCHAR(100) NOT NULL                COMMENT '活动标题',
    `description`         TEXT         DEFAULT NULL            COMMENT '活动描述',
    `organizer_id`        BIGINT       NOT NULL                COMMENT '组织者ID',
    `organizer_type`      VARCHAR(20)  NOT NULL DEFAULT 'club' COMMENT '组织者类型：club-社团 official-官方',
    `location`            VARCHAR(200) DEFAULT NULL            COMMENT '活动地点',
    `start_time`          DATETIME     NOT NULL                COMMENT '开始时间',
    `end_time`            DATETIME     NOT NULL                COMMENT '结束时间',
    `max_participants`    INT          DEFAULT NULL            COMMENT '人数上限',
    `current_participants` INT         NOT NULL DEFAULT 0      COMMENT '已报名人数',
    `credit`              DECIMAL(3,1) DEFAULT NULL            COMMENT '第二课堂学分',
    `cover_image`         VARCHAR(255) DEFAULT NULL            COMMENT '封面URL',
    `status`              VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待审核 approved-已发布 ongoing-进行中 ended-已结束 canceled-已取消',
    `deleted`             TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`         DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_status` (`status`),
    KEY `idx_start_time` (`start_time`),
    KEY `idx_organizer` (`organizer_id`, `organizer_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动';

-- 3.2 活动报名
CREATE TABLE IF NOT EXISTS `activity_registration` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `activity_id`   BIGINT       NOT NULL                COMMENT '活动ID',
    `user_id`       BIGINT       NOT NULL                COMMENT '报名人ID',
    `status`        VARCHAR(20)  NOT NULL DEFAULT 'registered' COMMENT '状态：registered-已报名 checked_in-已签到 canceled-已取消',
    `check_in_time` DATETIME     DEFAULT NULL            COMMENT '签到时间',
    `deleted`       TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_activity_user` (`activity_id`, `user_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动报名';

-- 3.3 社团
CREATE TABLE IF NOT EXISTS `club` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `name`         VARCHAR(100) NOT NULL                COMMENT '社团名称',
    `category`     VARCHAR(50)  DEFAULT NULL            COMMENT '社团类别',
    `description`  TEXT         DEFAULT NULL            COMMENT '社团简介',
    `logo`         VARCHAR(255) DEFAULT NULL            COMMENT '社团Logo',
    `leader_id`    BIGINT       DEFAULT NULL            COMMENT '社长ID',
    `teacher_id`   BIGINT       DEFAULT NULL            COMMENT '指导教师ID',
    `member_count` INT          NOT NULL DEFAULT 0      COMMENT '成员数',
    `status`       TINYINT      NOT NULL DEFAULT 1      COMMENT '状态：0-停用 1-正常',
    `deleted`      TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`),
    KEY `idx_category` (`category`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社团';

-- 3.4 社团成员
CREATE TABLE IF NOT EXISTS `club_member` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `club_id`     BIGINT       NOT NULL                COMMENT '社团ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '用户ID',
    `role`        VARCHAR(20)  NOT NULL DEFAULT 'member' COMMENT '角色：leader-社长 member-成员',
    `status`      VARCHAR(20)  NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待审核 approved-已通过 rejected-已驳回',
    `join_time`   DATETIME     DEFAULT NULL            COMMENT '加入时间',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_club_user` (`club_id`, `user_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='社团成员';


-- ============================================================
-- 四、消息模块
-- ============================================================

-- 4.1 消息
CREATE TABLE IF NOT EXISTS `message` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`     BIGINT       NOT NULL                COMMENT '接收人ID',
    `sender_id`   BIGINT       DEFAULT NULL            COMMENT '发送人ID（系统消息为空）',
    `type`        VARCHAR(30)  NOT NULL                COMMENT '类型：system-系统 business-业务 comment-评论 like-点赞 private-私信',
    `title`       VARCHAR(100) DEFAULT NULL            COMMENT '标题',
    `content`     TEXT         NOT NULL                COMMENT '内容',
    `ref_type`    VARCHAR(30)  DEFAULT NULL            COMMENT '关联类型',
    `ref_id`      BIGINT       DEFAULT NULL            COMMENT '关联ID',
    `is_read`     TINYINT      NOT NULL DEFAULT 0      COMMENT '是否已读：0-未读 1-已读',
    `read_time`   DATETIME     DEFAULT NULL            COMMENT '阅读时间',
    `deleted`     TINYINT      NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_read` (`user_id`, `is_read`),
    KEY `idx_type` (`type`),
    KEY `idx_sender` (`sender_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='消息';


-- ============================================================
-- 五、缴费模块
-- ============================================================

-- 5.1 缴费记录
CREATE TABLE IF NOT EXISTS `payment` (
    `id`            BIGINT         NOT NULL AUTO_INCREMENT COMMENT '主键ID',
    `user_id`       BIGINT         NOT NULL                COMMENT '用户ID',
    `payment_no`    VARCHAR(50)    DEFAULT NULL            COMMENT '缴费单号',
    `type`          VARCHAR(30)    NOT NULL                COMMENT '类型：water-水费 electricity-电费 union-党费 other-其他',
    `title`         VARCHAR(255)   NOT NULL DEFAULT ''     COMMENT '缴费标题',
    `description`   VARCHAR(255)   DEFAULT NULL            COMMENT '缴费描述',
    `amount`        DECIMAL(10,2)  NOT NULL                COMMENT '缴费金额',
    `period`        VARCHAR(30)    NOT NULL DEFAULT ''     COMMENT '缴费周期',
    `payment_method` VARCHAR(20)    NOT NULL DEFAULT 'wechat' COMMENT '支付方式：wechat-微信 alipay-支付宝 bank-银行卡 campus_card-校园卡',
    `status`        VARCHAR(20)    NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待缴费 completed-已缴费 failed-缴费失败',
    `pay_time`      DATETIME       DEFAULT NULL            COMMENT '支付时间',
    `transaction_id` VARCHAR(100)   DEFAULT NULL            COMMENT '第三方交易号',
    `remark`        VARCHAR(500)   DEFAULT NULL            COMMENT '备注',
    `deleted`       TINYINT        NOT NULL DEFAULT 0      COMMENT '逻辑删除：0-未删 1-已删',
    `create_time`   DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_payment_no` (`payment_no`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_type` (`type`),
    KEY `idx_status` (`status`),
    KEY `idx_pay_time` (`pay_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='缴费记录';


-- ============================================================
-- 初始化测试数据
-- ============================================================

-- 图书数据
INSERT INTO `book` (`isbn`, `title`, `author`, `publisher`, `category`, `location`, `total_count`, `available_count`, `summary`) VALUES
('978-7-111-40702-1', '算法导论', 'Thomas H.Cormen', '机械工业出版社', 'TP3', '图书馆A区-01-01', 5, 3, '全面介绍了算法的设计与分析方法，是计算机科学领域的经典教材。'),
('978-7-111-12806-9', '深入理解计算机系统', 'Randal E.Bryant', '机械工业出版社', 'TP3', '图书馆A区-01-02', 3, 1, '从程序员的角度深入剖析计算机系统的本质概念。'),
('978-7-115-28028-2', '代码整洁之道', 'Robert C.Martin', '人民邮电出版社', 'TP3', '图书馆A区-01-03', 4, 2, '讲述编写可读、可维护代码的原则和实践。'),
('978-7-5442-5399-4', '活着', '余华', '作家出版社', 'I24', '图书馆B区-02-01', 6, 4, '一部描写人生苦难与坚韧的经典文学作品。'),
('978-7-0200-7012-5', '百年孤独', '加西亚·马尔克斯', '人民文学出版社', 'I24', '图书馆B区-02-02', 3, 2, '魔幻现实主义文学的代表作，布恩迪亚家族百年兴衰史。'),
('978-7-5086-4735-7', '从0到1', '彼得·蒂尔', '中信出版社', 'F27', '图书馆C区-03-01', 5, 3, '探讨创业思维和垄断理论的商业畅销书。'),
('978-7-115-42802-8', '机器学习', '周志华', '人民邮电出版社', 'TP3', '图书馆A区-01-04', 8, 5, '系统介绍机器学习的基本理论和经典算法。'),
('978-7-111-67560-5', '深度学习', 'Ian Goodfellow', '人民邮电出版社', 'TP3', '图书馆A区-01-05', 4, 2, '深度学习领域最权威的教材之一。'),
('978-7-111-54608-8', '设计模式', 'Erich Gamma', '机械工业出版社', 'TP3', '图书馆A区-01-06', 3, 1, '面向对象设计的经典23种设计模式。'),
('978-7-302-23990-1', '计算机网络：自顶向下方法', 'James F.Kurose', '清华大学出版社', 'TP3', '图书馆A区-01-07', 4, 3, '采用自顶向下方法讲解计算机网络的经典教材。');

-- 图书馆座位数据
INSERT INTO `library_seat` (`seat_no`, `floor`, `area`, `status`) VALUES
('A001', 1, '自习区A', 'available'),
('A002', 1, '自习区A', 'occupied'),
('A003', 1, '自习区A', 'available'),
('A004', 1, '自习区A', 'available'),
('A005', 1, '自习区A', 'maintenance'),
('B001', 2, '自习区B', 'available'),
('B002', 2, '自习区B', 'occupied'),
('B003', 2, '自习区B', 'available'),
('B004', 2, '自习区B', 'available'),
('B005', 2, '自习区B', 'occupied'),
('C001', 3, '研讨区C', 'available'),
('C002', 3, '研讨区C', 'available'),
('C003', 3, '研讨区C', 'occupied'),
('D001', 4, '电子阅览区D', 'available'),
('D002', 4, '电子阅览区D', 'available'),
('D003', 4, '电子阅览区D', 'maintenance'),
('D004', 4, '电子阅览区D', 'occupied'),
('D005', 4, '电子阅览区D', 'available');

-- 借阅记录数据
INSERT INTO `borrow_record` (`book_id`, `user_id`, `borrow_time`, `due_time`, `return_time`, `status`, `renew_count`) VALUES
(1, 1, '2026-06-01 10:00:00', '2026-07-01 10:00:00', '2026-06-28 15:30:00', 'returned', 0),
(3, 1, '2026-07-10 09:00:00', '2026-08-10 09:00:00', NULL, 'borrowing', 1),
(4, 2, '2026-06-15 14:00:00', '2026-07-15 14:00:00', '2026-07-12 16:00:00', 'returned', 0),
(7, 2, '2026-07-01 11:00:00', '2026-08-01 11:00:00', NULL, 'borrowing', 0),
(2, 1, '2026-05-01 08:00:00', '2026-06-01 08:00:00', NULL, 'overdue', 2);

-- 考勤记录数据
INSERT INTO `attendance` (`course_id`, `user_id`, `attend_date`, `status`, `sign_method`, `sign_time`) VALUES
(1, 1, '2026-07-14', 'present', 'gps', '2026-07-14 07:55:00'),
(1, 2, '2026-07-14', 'absent', NULL, NULL),
(2, 1, '2026-07-14', 'late', 'qrcode', '2026-07-14 08:15:00'),
(2, 2, '2026-07-14', 'present', 'gps', '2026-07-14 07:50:00'),
(3, 1, '2026-07-15', 'present', 'gesture', '2026-07-15 07:58:00'),
(3, 2, '2026-07-15', 'leave', NULL, NULL),
(4, 1, '2026-07-15', 'present', 'gps', '2026-07-15 08:00:00'),
(5, 1, '2026-07-16', 'absent', NULL, NULL),
(5, 2, '2026-07-16', 'present', 'qrcode', '2026-07-16 07:52:00');

-- 作业数据
INSERT INTO `homework` (`course_id`, `teacher_id`, `title`, `description`, `submit_format`, `start_time`, `deadline`, `total_score`) VALUES
(1, 1, '高等数学第五章习题', '完成课本第五章课后所有习题，重点复习多元函数微分学。', 'file', '2026-07-10 00:00:00', '2026-07-20 23:59:59', 100.00),
(2, 2, '英语写作练习', '以"The Importance of Lifelong Learning"为题写一篇不少于300字的短文。', 'text', '2026-07-12 00:00:00', '2026-07-22 23:59:59', 100.00),
(3, 3, '数据结构实验：链表', '使用C语言实现一个双向链表，并完成指定的增删改查操作。', 'file', '2026-07-08 00:00:00', '2026-07-18 23:59:59', 100.00),
(4, 4, '操作系统论文', '撰写一篇关于进程调度算法的综述，不少于2000字。', 'file', '2026-07-05 00:00:00', '2026-07-25 23:59:59', 100.00),
(5, 5, '网络编程作业', '使用Socket实现一个简单的聊天室程序。', 'file', '2026-07-11 00:00:00', '2026-07-21 23:59:59', 100.00);

-- 作业提交数据
INSERT INTO `homework_submission` (`homework_id`, `user_id`, `content`, `file_url`, `submit_time`, `score`, `comment`, `status`) VALUES
(1, 1, '已完成所有习题，详见附件。', '/homework/1_1.pdf', '2026-07-18 16:30:00', 92.00, '解题思路清晰，步骤完整，个别计算需注意精度。', 'graded'),
(2, 1, 'The Importance of Lifelong Learning\n\nIn today\'s rapidly changing world...', NULL, '2026-07-20 20:15:00', NULL, NULL, 'submitted'),
(3, 1, '双向链表实现代码见附件。', '/homework/3_1.zip', '2026-07-17 10:00:00', 88.00, '功能实现完整，代码风格良好，建议增加异常处理。', 'graded'),
(4, 2, '进程调度算法综述论文。', '/homework/4_2.pdf', '2026-07-24 18:00:00', NULL, NULL, 'submitted'),
(5, 2, '聊天室程序源码见附件。', '/homework/5_2.zip', '2026-07-20 22:00:00', NULL, NULL, 'pending');

-- 请假申请数据
INSERT INTO `leave_application` (`user_id`, `course_id`, `leave_type`, `start_time`, `end_time`, `reason`, `proof_url`, `status`, `approver_id`, `approve_time`) VALUES
(1, 4, 'sick', '2026-07-15 08:00:00', '2026-07-15 18:00:00', '感冒发烧，需要去医院就诊。', '/leave_proof/1_1.jpg', 'approved', 1, '2026-07-15 07:30:00'),
(2, 5, 'personal', '2026-07-18 08:00:00', '2026-07-19 18:00:00', '家中有事，需要回家处理。', NULL, 'pending', NULL, NULL),
(1, 2, 'official', '2026-07-20 08:00:00', '2026-07-20 17:00:00', '代表学校参加省级大学生计算机竞赛。', '/leave_proof/1_2.pdf', 'approved', 1, '2026-07-19 16:00:00');

-- 社团数据
INSERT INTO `club` (`name`, `category`, `description`, `logo`, `leader_id`, `teacher_id`, `member_count`, `status`) VALUES
('计算机协会', '学术', '探索计算机技术，分享编程经验，举办编程竞赛和技术讲座。', '/club/logo_cs.png', NULL, 1, 128, 1),
('篮球俱乐部', '体育', '热爱篮球的同学聚集地，定期组织训练和校际比赛。', '/club/logo_basketball.png', NULL, 2, 56, 1),
('摄影协会', '艺术', '记录校园生活，提升摄影技巧，定期组织外拍和作品展览。', '/club/logo_photo.png', NULL, 3, 42, 1),
('志愿服务队', '志愿', '服务社会，奉献爱心，组织各类志愿服务活动。', '/club/logo_volunteer.png', NULL, 4, 85, 1),
('创业社', '创业', '培养创业意识，提供创业指导，举办创业大赛和沙龙。', '/club/logo_startup.png', NULL, 5, 36, 1);

-- 社团成员数据
INSERT INTO `club_member` (`club_id`, `user_id`, `role`, `status`, `join_time`) VALUES
(1, 1, 'member', 'approved', '2026-03-01 10:00:00'),
(1, 2, 'member', 'approved', '2026-03-15 14:00:00'),
(2, 1, 'member', 'approved', '2026-04-01 09:00:00'),
(3, 2, 'member', 'approved', '2026-03-20 11:00:00'),
(4, 1, 'member', 'approved', '2026-05-01 08:00:00'),
(5, 2, 'member', 'pending', '2026-07-15 16:00:00');

-- 活动数据
INSERT INTO `activity` (`title`, `description`, `organizer_id`, `organizer_type`, `location`, `start_time`, `end_time`, `max_participants`, `current_participants`, `credit`, `cover_image`, `status`) VALUES
('2026年春季编程大赛', '面向全校学生的编程竞赛，设有算法、前端、后端三个赛道，丰厚奖金等你来拿！', 1, 'club', '计算机学院楼报告厅', '2026-04-10 09:00:00', '2026-04-10 17:00:00', 200, 156, 2.0, '/activity/cover_coding.png', 'ended'),
('校园篮球联赛', '全校篮球联赛火热开战，快来为你的院系加油助威！', 2, 'club', '学校体育馆', '2026-05-01 09:00:00', '2026-05-15 18:00:00', 500, 380, 1.5, '/activity/cover_basketball.png', 'ended'),
('摄影外拍活动', '前往古镇进行摄影外拍，指导老师现场教学，适合所有摄影爱好者。', 3, 'club', '古镇', '2026-07-25 07:00:00', '2026-07-26 20:00:00', 30, 18, 1.0, '/activity/cover_photo.png', 'ongoing'),
('"爱心启航"志愿服务', '前往乡村小学进行支教活动，传递温暖与知识。', 4, 'club', '希望小学', '2026-08-01 08:00:00', '2026-08-07 18:00:00', 50, 32, 3.0, '/activity/cover_volunteer.png', 'pending'),
('创新创业讲座', '邀请知名企业家分享创业经验，解析互联网行业最新趋势。', 5, 'club', '图书馆报告厅', '2026-07-30 14:00:00', '2026-07-30 17:00:00', 150, 88, 1.0, '/activity/cover_startup.png', 'pending');

-- 活动报名数据
INSERT INTO `activity_registration` (`activity_id`, `user_id`, `status`, `check_in_time`) VALUES
(1, 1, 'checked_in', '2026-04-10 08:30:00'),
(1, 2, 'checked_in', '2026-04-10 08:45:00'),
(2, 1, 'checked_in', '2026-05-01 09:10:00'),
(3, 2, 'registered', NULL),
(4, 1, 'registered', NULL),
(5, 2, 'registered', NULL);

-- 消息数据
INSERT INTO `message` (`user_id`, `sender_id`, `type`, `title`, `content`, `ref_type`, `ref_id`, `is_read`, `read_time`) VALUES
(1, NULL, 'system', '欢迎使用智慧校园', '欢迎加入智慧校园，祝您使用愉快！', NULL, NULL, 1, '2026-03-01 10:00:00'),
(1, 2, 'private', '关于作业的问题', '你好，请问数据结构作业的第三题怎么做？', NULL, NULL, 1, '2026-07-15 14:00:00'),
(1, NULL, 'business', '借阅即将到期提醒', '您借阅的《代码整洁之道》将于7月20日到期，请及时归还或续借。', 'book', 3, 0, NULL),
(2, 1, 'private', '周末一起吃饭吗', '周末有空吗？一起去食堂吃饭讨论一下作业？', NULL, NULL, 1, '2026-07-16 12:00:00'),
(2, NULL, 'system', '缴费通知', '您的学费缴纳截止日期为8月31日，请按时缴纳。', 'payment', 1, 0, NULL),
(1, NULL, 'business', '活动报名成功', '恭喜您成功报名"摄影外拍活动"，请按时参加。', 'activity', 3, 1, '2026-07-17 09:00:00'),
(1, NULL, 'comment', '你的作业被批改了', '您提交的高等数学作业已被批改，得分92分。', 'homework_submission', 1, 1, '2026-07-19 10:00:00');

-- 缴费记录数据
INSERT INTO `payment` (`user_id`, `payment_no`, `type`, `title`, `description`, `amount`, `period`, `payment_method`, `status`, `pay_time`, `transaction_id`, `remark`) VALUES
(1, 'P202609010001', 'tuition', '2026-2027学年学费', '2026-2027学年学费', 8500.00, '2026-09', 'wechat', 'paid', '2026-09-01 09:30:00', 'WX202609010001', '秋季学期学费'),
(1, 'P202609010002', 'dormitory', '2026-2027学年住宿费', '2026-2027学年住宿费', 800.00, '2026-09', 'wechat', 'paid', '2026-09-01 09:35:00', 'WX202609010002', '四人间住宿费'),
(2, 'P202609010003', 'tuition', '2026-2027学年学费', '2026-2027学年学费', 8500.00, '2026-09', 'alipay', 'paid', '2026-09-01 10:15:00', 'ALI202609010003', '秋季学期学费'),
(1, 'P202607150004', 'textbook', '2026秋季教材费', '2026秋季教材费', 350.00, '2026-07', 'campus_card', 'paid', '2026-07-15 14:20:00', NULL, '教材代收费'),
(2, 'P202608200005', 'tuition', '2026-2027学年学费', '2026-2027学年学费', 8500.00, '2026-08', 'bank', 'pending', NULL, NULL, '待支付'),
(1, 'P202607100006', 'other', '校园卡充值', '校园卡充值', 100.00, '2026-07', 'wechat', 'paid', '2026-07-10 16:00:00', 'WX202607100006', '校园卡充值'),
(2, 'P202607120007', 'dormitory', '2026-2027学年住宿费', '2026-2027学年住宿费', 800.00, '2026-07', 'alipay', 'pending', NULL, NULL, '待支付');

-- 座位预约数据
INSERT INTO `seat_reservation` (`seat_id`, `user_id`, `reserve_date`, `start_time`, `end_time`, `status`, `check_in_time`, `check_out_time`) VALUES
(1, 1, '2026-07-20', '08:00:00', '12:00:00', 'checked_out', '2026-07-20 08:05:00', '2026-07-20 12:00:00'),
(3, 2, '2026-07-20', '13:00:00', '18:00:00', 'checked_in', '2026-07-20 13:02:00', NULL),
(6, 1, '2026-07-21', '09:00:00', '17:00:00', 'reserved', NULL, NULL),
(11, 2, '2026-07-21', '14:00:00', '18:00:00', 'reserved', NULL, NULL),
(14, 1, '2026-07-22', '10:00:00', '15:00:00', 'canceled', NULL, NULL);