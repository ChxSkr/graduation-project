-- MySQL dump 10.13  Distrib 8.0.22, for Win64 (x86_64)
--
-- Host: localhost    Database: campus_life
-- ------------------------------------------------------
-- Server version	8.0.22

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `activity`
--

DROP TABLE IF EXISTS `activity`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `title` varchar(100) NOT NULL COMMENT '活动标题',
  `description` text COMMENT '活动描述',
  `organizer_id` bigint NOT NULL COMMENT '组织者ID',
  `organizer_type` varchar(20) NOT NULL DEFAULT 'club' COMMENT '组织者类型：club/official',
  `location` varchar(200) DEFAULT NULL COMMENT '活动地点',
  `start_time` datetime NOT NULL COMMENT '开始时间',
  `end_time` datetime NOT NULL COMMENT '结束时间',
  `max_participants` int DEFAULT NULL COMMENT '人数上限',
  `current_participants` int NOT NULL DEFAULT '0' COMMENT '已报名人数',
  `credit` decimal(3,1) DEFAULT NULL COMMENT '第二课堂学分',
  `cover_image` varchar(255) DEFAULT NULL COMMENT '封面URL',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/ongoing/ended/canceled',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_status` (`status`),
  KEY `idx_start_time` (`start_time`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity`
--

LOCK TABLES `activity` WRITE;
/*!40000 ALTER TABLE `activity` DISABLE KEYS */;
INSERT INTO `activity` VALUES (1,'2026年春季编程大赛','面向全校学生的编程竞赛，设有算法、前端、后端三个赛道，丰厚奖金等你来拿！',1,'club','计算机学院楼报告厅','2026-04-10 09:00:00','2026-04-10 17:00:00',200,156,2.0,'/activity/cover_coding.png','ended',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,'校园篮球联赛','全校篮球联赛火热开战，快来为你的院系加油助威！',2,'club','学校体育馆','2026-05-01 09:00:00','2026-05-15 18:00:00',500,380,1.5,'/activity/cover_basketball.png','ended',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,'摄影外拍活动','前往古镇进行摄影外拍，指导老师现场教学，适合所有摄影爱好者。',3,'club','古镇','2026-07-25 07:00:00','2026-07-26 20:00:00',30,18,1.0,'/activity/cover_photo.png','ongoing',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,'\"爱心启航\"志愿服务','前往乡村小学进行支教活动，传递温暖与知识。',4,'club','希望小学','2026-08-01 08:00:00','2026-08-07 18:00:00',50,32,3.0,'/activity/cover_volunteer.png','pending',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,'创新创业讲座','邀请知名企业家分享创业经验，解析互联网行业最新趋势。',5,'club','图书馆报告厅','2026-07-30 14:00:00','2026-07-30 17:00:00',150,88,1.0,'/activity/cover_startup.png','pending',0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `activity` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `activity_registration`
--

DROP TABLE IF EXISTS `activity_registration`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_registration` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `activity_id` bigint NOT NULL COMMENT '活动ID',
  `user_id` bigint NOT NULL COMMENT '报名人ID',
  `status` varchar(20) NOT NULL DEFAULT 'registered' COMMENT '状态：registered/checked_in/canceled',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `check_in_time` datetime DEFAULT NULL COMMENT '签到时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_activity_user` (`activity_id`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='活动报名';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_registration`
--

LOCK TABLES `activity_registration` WRITE;
/*!40000 ALTER TABLE `activity_registration` DISABLE KEYS */;
INSERT INTO `activity_registration` VALUES (1,1,1,'checked_in',0,'2026-04-10 08:30:00','2026-07-23 18:05:52'),(2,1,2,'checked_in',0,'2026-04-10 08:45:00','2026-07-23 18:05:52'),(3,2,1,'checked_in',0,'2026-05-01 09:10:00','2026-07-23 18:05:52'),(4,3,2,'registered',0,NULL,'2026-07-23 18:05:52'),(5,4,1,'registered',0,NULL,'2026-07-23 18:05:52'),(6,5,2,'registered',0,NULL,'2026-07-23 18:05:52');
/*!40000 ALTER TABLE `activity_registration` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `attendance`
--

DROP TABLE IF EXISTS `attendance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `attendance` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `attend_date` date NOT NULL COMMENT '考勤日期',
  `status` varchar(20) NOT NULL COMMENT '状态：present/late/absent/leave',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `sign_method` varchar(20) DEFAULT NULL COMMENT '签到方式：gps/qrcode/gesture',
  `sign_time` datetime DEFAULT NULL COMMENT '签到时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_course_date` (`course_id`,`attend_date`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='考勤记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `attendance`
--

LOCK TABLES `attendance` WRITE;
/*!40000 ALTER TABLE `attendance` DISABLE KEYS */;
INSERT INTO `attendance` VALUES (1,1,1,'2026-07-14','present',0,'gps','2026-07-14 07:55:00','2026-07-23 18:05:52'),(2,1,2,'2026-07-14','absent',0,NULL,NULL,'2026-07-23 18:05:52'),(3,2,1,'2026-07-14','late',0,'qrcode','2026-07-14 08:15:00','2026-07-23 18:05:52'),(4,2,2,'2026-07-14','present',0,'gps','2026-07-14 07:50:00','2026-07-23 18:05:52'),(5,3,1,'2026-07-15','present',0,'gesture','2026-07-15 07:58:00','2026-07-23 18:05:52'),(6,3,2,'2026-07-15','leave',0,NULL,NULL,'2026-07-23 18:05:52'),(7,4,1,'2026-07-15','present',0,'gps','2026-07-15 08:00:00','2026-07-23 18:05:52'),(8,5,1,'2026-07-16','absent',0,NULL,NULL,'2026-07-23 18:05:52'),(9,5,2,'2026-07-16','present',0,'qrcode','2026-07-16 07:52:00','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `attendance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `book`
--

DROP TABLE IF EXISTS `book`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `book` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `isbn` varchar(20) DEFAULT NULL COMMENT 'ISBN',
  `title` varchar(200) NOT NULL COMMENT '书名',
  `author` varchar(100) DEFAULT NULL COMMENT '作者',
  `publisher` varchar(100) DEFAULT NULL COMMENT '出版社',
  `category` varchar(50) DEFAULT NULL COMMENT '分类号',
  `location` varchar(100) DEFAULT NULL COMMENT '馆藏位置',
  `total_count` int NOT NULL DEFAULT '1' COMMENT '总数量',
  `available_count` int NOT NULL DEFAULT '1' COMMENT '可借数量',
  `summary` text COMMENT '简介',
  `cover_image` varchar(255) DEFAULT NULL COMMENT '封面URL',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除 0-未删除 1-已删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_title` (`title`),
  KEY `idx_isbn` (`isbn`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='图书';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `book`
--

LOCK TABLES `book` WRITE;
/*!40000 ALTER TABLE `book` DISABLE KEYS */;
INSERT INTO `book` VALUES (1,'978-7-111-40702-1','算法导论','Thomas H.Cormen','机械工业出版社','TP3','图书馆A区-01-01',5,3,'全面介绍了算法的设计与分析方法，是计算机科学领域的经典教材。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,'978-7-111-12806-9','深入理解计算机系统','Randal E.Bryant','机械工业出版社','TP3','图书馆A区-01-02',3,1,'从程序员的角度深入剖析计算机系统的本质概念。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,'978-7-115-28028-2','代码整洁之道','Robert C.Martin','人民邮电出版社','TP3','图书馆A区-01-03',4,2,'讲述编写可读、可维护代码的原则和实践。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,'978-7-5442-5399-4','活着','余华','作家出版社','I24','图书馆B区-02-01',6,4,'一部描写人生苦难与坚韧的经典文学作品。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,'978-7-0200-7012-5','百年孤独','加西亚·马尔克斯','人民文学出版社','I24','图书馆B区-02-02',3,2,'魔幻现实主义文学的代表作，布恩迪亚家族百年兴衰史。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(6,'978-7-5086-4735-7','从0到1','彼得·蒂尔','中信出版社','F27','图书馆C区-03-01',5,3,'探讨创业思维和垄断理论的商业畅销书。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(7,'978-7-115-42802-8','机器学习','周志华','人民邮电出版社','TP3','图书馆A区-01-04',8,5,'系统介绍机器学习的基本理论和经典算法。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(8,'978-7-111-67560-5','深度学习','Ian Goodfellow','人民邮电出版社','TP3','图书馆A区-01-05',4,2,'深度学习领域最权威的教材之一。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(9,'978-7-111-54608-8','设计模式','Erich Gamma','机械工业出版社','TP3','图书馆A区-01-06',3,1,'面向对象设计的经典23种设计模式。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(10,'978-7-302-23990-1','计算机网络：自顶向下方法','James F.Kurose','清华大学出版社','TP3','图书馆A区-01-07',4,3,'采用自顶向下方法讲解计算机网络的经典教材。',NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `book` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `borrow_record`
--

DROP TABLE IF EXISTS `borrow_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `borrow_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `book_id` bigint NOT NULL COMMENT '图书ID',
  `user_id` bigint NOT NULL COMMENT '借阅人ID',
  `borrow_time` datetime NOT NULL COMMENT '借阅时间',
  `due_time` datetime NOT NULL COMMENT '应还时间',
  `return_time` datetime DEFAULT NULL COMMENT '实际归还时间',
  `status` varchar(20) NOT NULL DEFAULT 'borrowing' COMMENT '状态：borrowing-借阅中 returned-已归还 overdue-已逾期',
  `renew_count` int NOT NULL DEFAULT '0' COMMENT '续借次数',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_book_id` (`book_id`),
  KEY `idx_status` (`status`),
  KEY `idx_due_time` (`due_time`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='借阅记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `borrow_record`
--

LOCK TABLES `borrow_record` WRITE;
/*!40000 ALTER TABLE `borrow_record` DISABLE KEYS */;
INSERT INTO `borrow_record` VALUES (1,1,1,'2026-06-01 10:00:00','2026-07-01 10:00:00','2026-06-28 15:30:00','returned',0,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,3,1,'2026-07-10 09:00:00','2026-08-10 09:00:00',NULL,'borrowing',1,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,4,2,'2026-06-15 14:00:00','2026-07-15 14:00:00','2026-07-12 16:00:00','returned',0,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,7,2,'2026-07-01 11:00:00','2026-08-01 11:00:00',NULL,'borrowing',0,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,2,1,'2026-05-01 08:00:00','2026-06-01 08:00:00',NULL,'overdue',2,0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `borrow_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `campus_card`
--

DROP TABLE IF EXISTS `campus_card`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `campus_card` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `card_no` varchar(30) NOT NULL COMMENT '卡号',
  `balance` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT '余额',
  `user_name` varchar(50) NOT NULL COMMENT '持卡人姓名',
  `status` varchar(10) NOT NULL DEFAULT 'normal' COMMENT '状态：normal/frozen/lost',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_id` (`user_id`),
  UNIQUE KEY `uk_card_no` (`card_no`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='校园卡';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `campus_card`
--

LOCK TABLES `campus_card` WRITE;
/*!40000 ALTER TABLE `campus_card` DISABLE KEYS */;
INSERT INTO `campus_card` VALUES (1,1,'62284800101234567890',258.50,'张三','normal',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(2,2,'62284800101234567891',156.80,'李四','normal',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(3,3,'62280000000000000003',0.00,'王老师','inactive',0,'2026-08-18 21:01:44','2026-08-18 21:01:44');
/*!40000 ALTER TABLE `campus_card` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `card_record`
--

DROP TABLE IF EXISTS `card_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `card_record` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `card_id` bigint NOT NULL COMMENT '校园卡ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `amount` decimal(10,2) NOT NULL COMMENT '金额（正为充值，负为消费）',
  `type` varchar(10) NOT NULL COMMENT '类型：recharge/consume',
  `location` varchar(100) DEFAULT NULL COMMENT '地点',
  `description` varchar(255) DEFAULT NULL COMMENT '描述',
  `record_time` datetime NOT NULL COMMENT '记录时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_card_id` (`card_id`),
  KEY `idx_record_time` (`record_time`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='校园卡消费记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `card_record`
--

LOCK TABLES `card_record` WRITE;
/*!40000 ALTER TABLE `card_record` DISABLE KEYS */;
INSERT INTO `card_record` VALUES (1,1,1,50.00,'recharge','线上充值','微信充值','2026-07-01 10:00:00',0,'2026-07-14 13:04:10'),(2,1,1,-12.50,'consume','第一食堂','午餐','2026-07-10 12:30:00',0,'2026-07-14 13:04:10'),(3,1,1,-8.00,'consume','第二食堂','晚餐','2026-07-10 18:15:00',0,'2026-07-14 13:04:10'),(4,1,1,-3.50,'consume','校园超市','饮料','2026-07-11 14:20:00',0,'2026-07-14 13:04:10'),(5,1,1,100.00,'recharge','线上充值','支付宝充值','2026-07-12 09:00:00',0,'2026-07-14 13:04:10'),(6,1,1,-15.00,'consume','图书馆咖啡厅','咖啡','2026-07-13 15:00:00',0,'2026-07-14 13:04:10'),(7,1,1,-6.00,'consume','第一食堂','早餐','2026-07-14 07:30:00',0,'2026-07-14 13:04:10');
/*!40000 ALTER TABLE `card_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `classroom`
--

DROP TABLE IF EXISTS `classroom`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `classroom` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(50) NOT NULL COMMENT '教室名称',
  `building` varchar(50) DEFAULT NULL COMMENT '楼栋',
  `floor` int DEFAULT NULL COMMENT '楼层',
  `capacity` int DEFAULT NULL COMMENT '容量',
  `type` varchar(20) DEFAULT NULL COMMENT '类型：lecture/lab/computer',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-占用 1-空闲',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教室';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `classroom`
--

LOCK TABLES `classroom` WRITE;
/*!40000 ALTER TABLE `classroom` DISABLE KEYS */;
/*!40000 ALTER TABLE `classroom` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `club`
--

DROP TABLE IF EXISTS `club`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `club` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(100) NOT NULL COMMENT '社团名称',
  `category` varchar(50) DEFAULT NULL COMMENT '社团类别',
  `description` text COMMENT '社团简介',
  `logo` varchar(255) DEFAULT NULL COMMENT '社团Logo',
  `leader_id` bigint DEFAULT NULL COMMENT '社长ID',
  `teacher_id` bigint DEFAULT NULL COMMENT '指导教师ID',
  `member_count` int NOT NULL DEFAULT '0' COMMENT '成员数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-停用 1-正常',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='社团';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `club`
--

LOCK TABLES `club` WRITE;
/*!40000 ALTER TABLE `club` DISABLE KEYS */;
INSERT INTO `club` VALUES (1,'计算机协会','学术','探索计算机技术，分享编程经验，举办编程竞赛和技术讲座。','/club/logo_cs.png',NULL,1,128,1,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,'篮球俱乐部','体育','热爱篮球的同学聚集地，定期组织训练和校际比赛。','/club/logo_basketball.png',NULL,2,56,1,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,'摄影协会','艺术','记录校园生活，提升摄影技巧，定期组织外拍和作品展览。','/club/logo_photo.png',NULL,3,42,1,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,'志愿服务队','志愿','服务社会，奉献爱心，组织各类志愿服务活动。','/club/logo_volunteer.png',NULL,4,85,1,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,'创业社','创业','培养创业意识，提供创业指导，举办创业大赛和沙龙。','/club/logo_startup.png',NULL,5,36,1,0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `club` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `club_member`
--

DROP TABLE IF EXISTS `club_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `club_member` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `club_id` bigint NOT NULL COMMENT '社团ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `role` varchar(20) NOT NULL DEFAULT 'member' COMMENT '角色：leader/member',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `join_time` datetime DEFAULT NULL COMMENT '加入时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_club_user` (`club_id`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='社团成员';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `club_member`
--

LOCK TABLES `club_member` WRITE;
/*!40000 ALTER TABLE `club_member` DISABLE KEYS */;
INSERT INTO `club_member` VALUES (1,1,1,'member','approved',0,'2026-03-01 10:00:00','2026-07-23 18:05:52'),(2,1,2,'member','approved',0,'2026-03-15 14:00:00','2026-07-23 18:05:52'),(3,2,1,'member','approved',0,'2026-04-01 09:00:00','2026-07-23 18:05:52'),(4,3,2,'member','approved',0,'2026-03-20 11:00:00','2026-07-23 18:05:52'),(5,4,1,'member','approved',0,'2026-05-01 08:00:00','2026-07-23 18:05:52'),(6,5,2,'member','pending',0,'2026-07-15 16:00:00','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `club_member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `course`
--

DROP TABLE IF EXISTS `course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `course` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `name` varchar(100) NOT NULL COMMENT '课程名称',
  `teacher` varchar(50) DEFAULT NULL COMMENT '授课教师',
  `classroom` varchar(100) DEFAULT NULL COMMENT '教室',
  `day_of_week` int NOT NULL COMMENT '星期几：1-7',
  `start_section` int NOT NULL COMMENT '开始节次：1-12',
  `end_section` int NOT NULL COMMENT '结束节次：1-12',
  `week_start` int NOT NULL COMMENT '起始周',
  `week_end` int NOT NULL COMMENT '结束周',
  `color` varchar(20) DEFAULT '#1890FF' COMMENT '课程卡片颜色',
  `credit` decimal(3,1) DEFAULT '0.0' COMMENT '学分',
  `remark` varchar(255) DEFAULT NULL COMMENT '备注',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='课程表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course`
--

LOCK TABLES `course` WRITE;
/*!40000 ALTER TABLE `course` DISABLE KEYS */;
INSERT INTO `course` VALUES (1,1,'高等数学','王教授','A101',1,1,2,1,16,'#1890FF',4.0,'必修',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(2,1,'大学英语','李老师','B203',2,3,4,1,16,'#52C41A',3.0,'必修',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(3,1,'数据结构','张教授','C305',3,5,6,1,18,'#FAAD14',3.5,'专业必修',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(4,1,'操作系统','刘教授','D407',4,7,8,1,18,'#722ED1',3.5,'专业必修',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(5,1,'计算机网络','陈教授','A201',5,1,2,1,16,'#EB2F96',3.0,'专业必修',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(6,1,'软件工程','赵教授','B110',1,5,6,1,18,'#13C2C2',3.0,'专业必修',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(7,1,'数据库原理','孙教授','C402',3,1,2,1,16,'#FA8C16',3.0,'专业必修',0,'2026-07-14 13:04:10','2026-07-14 13:04:10');
/*!40000 ALTER TABLE `course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `course_material`
--

DROP TABLE IF EXISTS `course_material`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `course_material` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID',
  `title` varchar(100) NOT NULL COMMENT '资料标题',
  `file_url` varchar(255) NOT NULL COMMENT '文件URL',
  `file_type` varchar(20) DEFAULT NULL COMMENT '文件类型',
  `file_size` bigint DEFAULT NULL COMMENT '文件大小（字节）',
  `download_count` int NOT NULL DEFAULT '0' COMMENT '下载次数',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_course_id` (`course_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='课程资料';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course_material`
--

LOCK TABLES `course_material` WRITE;
/*!40000 ALTER TABLE `course_material` DISABLE KEYS */;
/*!40000 ALTER TABLE `course_material` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exam`
--

DROP TABLE IF EXISTS `exam`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exam` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_name` varchar(100) NOT NULL COMMENT '课程名称',
  `exam_type` varchar(20) NOT NULL COMMENT '类型：final/makeup/grade',
  `exam_time` datetime NOT NULL COMMENT '考试时间',
  `duration` int DEFAULT '120' COMMENT '时长（分钟）',
  `location` varchar(100) DEFAULT NULL COMMENT '考场',
  `semester` varchar(20) NOT NULL COMMENT '学期',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_semester` (`semester`),
  KEY `idx_exam_time` (`exam_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='考试安排';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exam`
--

LOCK TABLES `exam` WRITE;
/*!40000 ALTER TABLE `exam` DISABLE KEYS */;
/*!40000 ALTER TABLE `exam` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exam_seat`
--

DROP TABLE IF EXISTS `exam_seat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exam_seat` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `exam_id` bigint NOT NULL COMMENT '考试ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `seat_no` varchar(20) DEFAULT NULL COMMENT '座位号',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exam_user` (`exam_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='考试座位';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exam_seat`
--

LOCK TABLES `exam_seat` WRITE;
/*!40000 ALTER TABLE `exam_seat` DISABLE KEYS */;
/*!40000 ALTER TABLE `exam_seat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `feedback`
--

DROP TABLE IF EXISTS `feedback`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `feedback` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '提交人ID',
  `type` varchar(20) NOT NULL COMMENT '类型：bug/suggestion/other',
  `content` text NOT NULL COMMENT '反馈内容',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系方式',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/processing/resolved',
  `reply` text COMMENT '回复内容',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='意见反馈';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `feedback`
--

LOCK TABLES `feedback` WRITE;
/*!40000 ALTER TABLE `feedback` DISABLE KEYS */;
/*!40000 ALTER TABLE `feedback` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `grade`
--

DROP TABLE IF EXISTS `grade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `grade` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `course_name` varchar(100) NOT NULL COMMENT '课程名称',
  `course_code` varchar(30) DEFAULT NULL COMMENT '课程代码',
  `semester` varchar(20) NOT NULL COMMENT '学期：如 2025-2026-1',
  `score` decimal(5,2) DEFAULT NULL COMMENT '成绩',
  `gpa` decimal(3,2) DEFAULT NULL COMMENT '绩点',
  `credit` decimal(3,1) DEFAULT NULL COMMENT '学分',
  `rank` int DEFAULT NULL COMMENT '班级排名',
  `status` varchar(20) NOT NULL DEFAULT 'normal' COMMENT '状态：normal/failed/makeup',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_semester` (`semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='成绩';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `grade`
--

LOCK TABLES `grade` WRITE;
/*!40000 ALTER TABLE `grade` DISABLE KEYS */;
/*!40000 ALTER TABLE `grade` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `homework`
--

DROP TABLE IF EXISTS `homework`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `homework` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID',
  `teacher_id` bigint NOT NULL COMMENT '发布教师ID',
  `title` varchar(100) NOT NULL COMMENT '作业标题',
  `description` text COMMENT '作业描述',
  `submit_format` varchar(50) DEFAULT NULL COMMENT '提交格式：text-文字 image-图片 file-文件',
  `start_time` datetime NOT NULL COMMENT '发布时间',
  `deadline` datetime NOT NULL COMMENT '截止时间',
  `total_score` decimal(5,2) DEFAULT '100.00' COMMENT '总分',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_course_id` (`course_id`),
  KEY `idx_teacher_id` (`teacher_id`),
  KEY `idx_deadline` (`deadline`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='作业';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `homework`
--

LOCK TABLES `homework` WRITE;
/*!40000 ALTER TABLE `homework` DISABLE KEYS */;
INSERT INTO `homework` VALUES (1,1,1,'高等数学第五章习题','完成课本第五章课后所有习题，重点复习多元函数微分学。','file','2026-07-10 00:00:00','2026-07-20 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,2,2,'英语写作练习','以\"The Importance of Lifelong Learning\"为题写一篇不少于300字的短文。','text','2026-07-12 00:00:00','2026-07-22 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,3,3,'数据结构实验：链表','使用C语言实现一个双向链表，并完成指定的增删改查操作。','file','2026-07-08 00:00:00','2026-07-18 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,4,4,'操作系统论文','撰写一篇关于进程调度算法的综述，不少于2000字。','file','2026-07-05 00:00:00','2026-07-25 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,5,5,'网络编程作业','使用Socket实现一个简单的聊天室程序。','file','2026-07-11 00:00:00','2026-07-21 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `homework` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `homework_submission`
--

DROP TABLE IF EXISTS `homework_submission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `homework_submission` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `homework_id` bigint NOT NULL COMMENT '作业ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `content` text COMMENT '文字内容',
  `file_url` varchar(255) DEFAULT NULL COMMENT '文件URL',
  `submit_time` datetime DEFAULT NULL COMMENT '提交时间',
  `score` decimal(5,2) DEFAULT NULL COMMENT '得分',
  `comment` text COMMENT '教师评语',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待批改 submitted-已提交 graded-已批改',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_homework_user` (`homework_id`,`user_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='作业提交';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `homework_submission`
--

LOCK TABLES `homework_submission` WRITE;
/*!40000 ALTER TABLE `homework_submission` DISABLE KEYS */;
INSERT INTO `homework_submission` VALUES (1,1,1,'已完成所有习题，详见附件。','/homework/1_1.pdf','2026-07-18 16:30:00',92.00,'解题思路清晰，步骤完整，个别计算需注意精度。','graded',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,2,1,'The Importance of Lifelong Learning\n\nIn today\'s rapidly changing world...',NULL,'2026-07-20 20:15:00',NULL,NULL,'submitted',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,3,1,'双向链表实现代码见附件。','/homework/3_1.zip','2026-07-17 10:00:00',88.00,'功能实现完整，代码风格良好，建议增加异常处理。','graded',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,4,2,'进程调度算法综述论文。','/homework/4_2.pdf','2026-07-24 18:00:00',NULL,NULL,'submitted',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,5,2,'聊天室程序源码见附件。','/homework/5_2.zip','2026-07-20 22:00:00',NULL,NULL,'pending',0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `homework_submission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `leave_application`
--

DROP TABLE IF EXISTS `leave_application`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `leave_application` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '申请人ID',
  `course_id` bigint DEFAULT NULL COMMENT '课程ID',
  `leave_type` varchar(20) NOT NULL COMMENT '请假类型：sick-病假 personal-事假 official-因公',
  `start_time` datetime NOT NULL COMMENT '开始时间',
  `end_time` datetime NOT NULL COMMENT '结束时间',
  `reason` text NOT NULL COMMENT '请假原因',
  `proof_url` varchar(255) DEFAULT NULL COMMENT '证明材料URL',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待审批 approved-已通过 rejected-已驳回',
  `approver_id` bigint DEFAULT NULL COMMENT '审批人ID',
  `approve_time` datetime DEFAULT NULL COMMENT '审批时间',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='请假申请';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `leave_application`
--

LOCK TABLES `leave_application` WRITE;
/*!40000 ALTER TABLE `leave_application` DISABLE KEYS */;
INSERT INTO `leave_application` VALUES (1,1,4,'sick','2026-07-15 08:00:00','2026-07-15 18:00:00','感冒发烧，需要去医院就诊。','/leave_proof/1_1.jpg','approved',1,'2026-07-15 07:30:00',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,2,5,'personal','2026-07-18 08:00:00','2026-07-19 18:00:00','家中有事，需要回家处理。',NULL,'pending',NULL,NULL,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,1,2,'official','2026-07-20 08:00:00','2026-07-20 17:00:00','代表学校参加省级大学生计算机竞赛。','/leave_proof/1_2.pdf','approved',1,'2026-07-19 16:00:00',0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `leave_application` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `library_seat`
--

DROP TABLE IF EXISTS `library_seat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `library_seat` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `seat_no` varchar(20) NOT NULL COMMENT '座位号',
  `floor` int NOT NULL COMMENT '楼层',
  `area` varchar(50) DEFAULT NULL COMMENT '区域',
  `status` varchar(20) NOT NULL DEFAULT 'available' COMMENT '状态：available/occupied/maintenance',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_seat_no` (`seat_no`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='图书馆座位';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `library_seat`
--

LOCK TABLES `library_seat` WRITE;
/*!40000 ALTER TABLE `library_seat` DISABLE KEYS */;
INSERT INTO `library_seat` VALUES (1,'A001',1,'自习区A','available',0,'2026-07-23 18:05:52'),(2,'A002',1,'自习区A','occupied',0,'2026-07-23 18:05:52'),(3,'A003',1,'自习区A','available',0,'2026-07-23 18:05:52'),(4,'A004',1,'自习区A','available',0,'2026-07-23 18:05:52'),(5,'A005',1,'自习区A','maintenance',0,'2026-07-23 18:05:52'),(6,'B001',2,'自习区B','available',0,'2026-07-23 18:05:52'),(7,'B002',2,'自习区B','occupied',0,'2026-07-23 18:05:52'),(8,'B003',2,'自习区B','available',0,'2026-07-23 18:05:52'),(9,'B004',2,'自习区B','available',0,'2026-07-23 18:05:52'),(10,'B005',2,'自习区B','occupied',0,'2026-07-23 18:05:52'),(11,'C001',3,'研讨区C','available',0,'2026-07-23 18:05:52'),(12,'C002',3,'研讨区C','available',0,'2026-07-23 18:05:52'),(13,'C003',3,'研讨区C','occupied',0,'2026-07-23 18:05:52'),(14,'D001',4,'电子阅览区D','available',0,'2026-07-23 18:05:52'),(15,'D002',4,'电子阅览区D','available',0,'2026-07-23 18:05:52'),(16,'D003',4,'电子阅览区D','maintenance',0,'2026-07-23 18:05:52'),(17,'D004',4,'电子阅览区D','occupied',0,'2026-07-23 18:05:52'),(18,'D005',4,'电子阅览区D','available',0,'2026-07-23 18:05:52');
/*!40000 ALTER TABLE `library_seat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `login_device`
--

DROP TABLE IF EXISTS `login_device`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `login_device` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `device_name` varchar(100) DEFAULT NULL COMMENT '设备名称',
  `device_type` varchar(20) DEFAULT NULL COMMENT '设备类型',
  `login_ip` varchar(50) DEFAULT NULL COMMENT '登录IP',
  `login_time` datetime NOT NULL COMMENT '登录时间',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-已下线 1-在线',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='登录设备记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `login_device`
--

LOCK TABLES `login_device` WRITE;
/*!40000 ALTER TABLE `login_device` DISABLE KEYS */;
/*!40000 ALTER TABLE `login_device` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lost_found`
--

DROP TABLE IF EXISTS `lost_found`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lost_found` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` bigint NOT NULL COMMENT '发布人ID',
  `type` varchar(10) NOT NULL COMMENT '类型：lost/found',
  `title` varchar(100) NOT NULL COMMENT '标题',
  `description` text COMMENT '描述',
  `location` varchar(200) DEFAULT NULL COMMENT '地点',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系方式',
  `category` varchar(30) DEFAULT NULL COMMENT '分类：证件/电子产品/钥匙/书籍/其他',
  `images` text COMMENT '图片URL，逗号分隔',
  `status` varchar(10) NOT NULL DEFAULT 'active' COMMENT '状态：active/completed',
  `event_time` datetime DEFAULT NULL COMMENT '事件发生时间',
  `publish_time` datetime NOT NULL COMMENT '发布时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_type_status` (`type`,`status`),
  KEY `idx_publish_time` (`publish_time`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='失物招领';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lost_found`
--

LOCK TABLES `lost_found` WRITE;
/*!40000 ALTER TABLE `lost_found` DISABLE KEYS */;
INSERT INTO `lost_found` VALUES (1,1,'lost','丢失一张校园卡','在第一食堂附近丢失一张校园卡，卡号尾号6789，请拾到者联系，必有重谢！','第一食堂','13800138000','证件',NULL,'completed','2026-07-12 12:00:00','2026-07-12 14:00:00',1,'2026-07-14 13:04:10','2026-09-19 21:16:34'),(2,2,'found','拾到黑色钱包','在图书馆三楼自习室拾到一个黑色钱包，内有身份证和若干现金，请失主联系认领。','图书馆三楼','13800138001','其他',NULL,'active','2026-07-13 10:00:00','2026-07-13 11:00:00',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(3,1,'lost','丢失黑色雨伞','7月10日下午在教学楼A栋到食堂的路上丢失一把黑色雨伞，长柄的。','教学楼A栋','13800138000','其他',NULL,'active','2026-07-10 16:00:00','2026-07-10 18:00:00',1,'2026-07-14 13:04:10','2026-09-19 21:16:36'),(4,2,'found','拾到蓝牙耳机','在操场跑步道旁拾到一只白色蓝牙耳机，airpods款式。','操场','13800138001','电子产品',NULL,'active','2026-07-11 07:00:00','2026-07-11 09:00:00',0,'2026-07-14 13:04:10','2026-07-14 13:04:10');
/*!40000 ALTER TABLE `lost_found` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message`
--

DROP TABLE IF EXISTS `message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `message` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '接收人ID',
  `sender_id` bigint DEFAULT NULL COMMENT '发送人ID（系统消息为空）',
  `type` varchar(30) NOT NULL COMMENT '类型：system/business/comment/like/private',
  `title` varchar(100) DEFAULT NULL COMMENT '标题',
  `content` text NOT NULL COMMENT '内容',
  `ref_type` varchar(30) DEFAULT NULL COMMENT '关联类型',
  `ref_id` bigint DEFAULT NULL COMMENT '关联ID',
  `is_read` tinyint NOT NULL DEFAULT '0' COMMENT '是否已读：0-未读 1-已读',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `read_time` datetime DEFAULT NULL COMMENT '阅读时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_read` (`user_id`,`is_read`),
  KEY `idx_type` (`type`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消息';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message`
--

LOCK TABLES `message` WRITE;
/*!40000 ALTER TABLE `message` DISABLE KEYS */;
INSERT INTO `message` VALUES (1,1,NULL,'system','欢迎使用智慧校园','欢迎加入智慧校园，祝您使用愉快！',NULL,NULL,1,0,'2026-03-01 10:00:00','2026-07-23 18:05:52'),(2,1,2,'private','关于作业的问题','你好，请问数据结构作业的第三题怎么做？',NULL,NULL,1,0,'2026-07-15 14:00:00','2026-07-23 18:05:52'),(3,1,NULL,'business','借阅即将到期提醒','您借阅的《代码整洁之道》将于7月20日到期，请及时归还或续借。','book',3,0,0,NULL,'2026-07-23 18:05:52'),(4,2,1,'private','周末一起吃饭吗','周末有空吗？一起去食堂吃饭讨论一下作业？',NULL,NULL,1,0,'2026-07-16 12:00:00','2026-07-23 18:05:52'),(5,2,NULL,'system','缴费通知','您的学费缴纳截止日期为8月31日，请按时缴纳。','payment',1,0,0,NULL,'2026-07-23 18:05:52'),(6,1,NULL,'business','活动报名成功','恭喜您成功报名\"摄影外拍活动\"，请按时参加。','activity',3,1,0,'2026-07-17 09:00:00','2026-07-23 18:05:52'),(7,1,NULL,'comment','你的作业被批改了','您提交的高等数学作业已被批改，得分92分。','homework_submission',1,1,0,'2026-07-19 10:00:00','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `message` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `message_setting`
--

DROP TABLE IF EXISTS `message_setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `message_setting` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `msg_type` varchar(30) NOT NULL COMMENT '消息类型',
  `push_enabled` tinyint NOT NULL DEFAULT '1' COMMENT '是否推送：0-关 1-开',
  `dnd_start` time DEFAULT NULL COMMENT '免打扰开始时间',
  `dnd_end` time DEFAULT NULL COMMENT '免打扰结束时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_type` (`user_id`,`msg_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='消息推送设置';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `message_setting`
--

LOCK TABLES `message_setting` WRITE;
/*!40000 ALTER TABLE `message_setting` DISABLE KEYS */;
/*!40000 ALTER TABLE `message_setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news`
--

DROP TABLE IF EXISTS `news`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL COMMENT '标题',
  `summary` varchar(500) DEFAULT NULL COMMENT '摘要',
  `content` text COMMENT '正文',
  `category_code` varchar(30) NOT NULL COMMENT '分类编码',
  `cover_image` varchar(255) DEFAULT NULL COMMENT '封面图URL',
  `author` varchar(50) DEFAULT NULL COMMENT '作者',
  `views` int NOT NULL DEFAULT '0' COMMENT '阅读量',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-下架 1-上架',
  `publish_time` datetime NOT NULL COMMENT '发布时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category_code`),
  KEY `idx_publish_time` (`publish_time`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='资讯';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news`
--

LOCK TABLES `news` WRITE;
/*!40000 ALTER TABLE `news` DISABLE KEYS */;
INSERT INTO `news` VALUES (1,'2026年春季学期开学典礼圆满举行','我校于3月1日隆重举行春季学期开学典礼，校长发表重要讲话。','春风送暖，万象更新。3月1日上午，我校2026年春季学期开学典礼在学校体育馆隆重举行。校长在致辞中回顾了过去一年学校取得的辉煌成就，并对新学期提出了殷切期望。全校师生代表共计2000余人参加了典礼。','campus',NULL,'校宣传部',1280,1,'2026-03-02 09:00:00',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(2,'关于清明节放假安排的通知','根据国务院办公厅通知精神，现将清明节放假安排通知如下。','根据国务院办公厅通知精神，2026年清明节放假安排如下：4月4日至6日放假调休，共3天。请各部门做好值班安排，确保校园安全。','notice',NULL,'校办',2340,1,'2026-03-25 14:00:00',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(3,'人工智能与未来教育学术报告会','我院将于近期举办人工智能与未来教育主题学术报告会，欢迎参加。','报告主题：人工智能与未来教育\n主讲人：王院士（清华大学）\n时间：2026年4月15日 14:00\n地点：信息楼报告厅\n\n报告将围绕人工智能技术在教育领域的最新应用展开，探讨未来教育的发展趋势。','academic',NULL,'计算机学院',858,1,'2026-04-10 10:00:00',0,'2026-07-14 13:04:10','2026-07-23 22:49:16'),(4,'2026届毕业生春季校园招聘会','我校将于4月20日举办2026届毕业生春季校园招聘会。','2026届毕业生春季校园招聘会将于4月20日在大学生活动中心举行，届时将有100余家知名企业参会，提供2000余个就业岗位。请毕业生提前准备简历，踊跃参加。','job',NULL,'就业指导中心',1569,1,'2026-04-12 16:00:00',0,'2026-07-14 13:04:10','2026-07-23 22:49:13'),(5,'图书馆开放时间调整通知','自5月1日起，图书馆开放时间调整为7:00-22:30。','为满足广大师生学习需求，自5月1日起，图书馆开放时间调整为7:00-22:30，周末正常开放。请相互转告。','notice',NULL,'图书馆',3423,1,'2026-04-28 09:30:00',0,'2026-07-14 13:04:10','2026-08-18 21:21:10');
/*!40000 ALTER TABLE `news` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news_category`
--

DROP TABLE IF EXISTS `news_category`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news_category` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL COMMENT '分类编码：campus/notice/academic/job',
  `name` varchar(50) NOT NULL COMMENT '分类名称',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='资讯分类';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news_category`
--

LOCK TABLES `news_category` WRITE;
/*!40000 ALTER TABLE `news_category` DISABLE KEYS */;
INSERT INTO `news_category` VALUES (1,'campus','校园新闻',1,0,'2026-07-14 13:04:10'),(2,'notice','通知公告',2,0,'2026-07-14 13:04:10'),(3,'academic','学术活动',3,0,'2026-07-14 13:04:10'),(4,'job','就业信息',4,0,'2026-07-14 13:04:10');
/*!40000 ALTER TABLE `news_category` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news_comment`
--

DROP TABLE IF EXISTS `news_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `news_id` bigint NOT NULL COMMENT '资讯ID',
  `user_id` bigint NOT NULL COMMENT '评论人ID',
  `content` text NOT NULL COMMENT '评论内容',
  `parent_id` bigint DEFAULT NULL COMMENT '父评论ID（用于回复）',
  `like_count` int NOT NULL DEFAULT '0' COMMENT '点赞数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-隐藏 1-正常',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_news_id` (`news_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='资讯评论';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news_comment`
--

LOCK TABLES `news_comment` WRITE;
/*!40000 ALTER TABLE `news_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `news_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `news_favorite`
--

DROP TABLE IF EXISTS `news_favorite`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `news_favorite` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `news_id` bigint NOT NULL COMMENT '资讯ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_news_user` (`news_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='资讯收藏';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news_favorite`
--

LOCK TABLES `news_favorite` WRITE;
/*!40000 ALTER TABLE `news_favorite` DISABLE KEYS */;
/*!40000 ALTER TABLE `news_favorite` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `operation_log`
--

DROP TABLE IF EXISTS `operation_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `operation_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint DEFAULT NULL COMMENT '操作人ID',
  `username` varchar(50) DEFAULT NULL COMMENT '操作人账号',
  `module` varchar(50) DEFAULT NULL COMMENT '模块',
  `operation` varchar(100) DEFAULT NULL COMMENT '操作描述',
  `method` varchar(200) DEFAULT NULL COMMENT '请求方法',
  `params` text COMMENT '请求参数',
  `ip` varchar(50) DEFAULT NULL COMMENT 'IP地址',
  `result` tinyint DEFAULT NULL COMMENT '结果：0-失败 1-成功',
  `error_msg` text COMMENT '错误信息',
  `cost_time` bigint DEFAULT NULL COMMENT '耗时（毫秒）',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='操作日志';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `operation_log`
--

LOCK TABLES `operation_log` WRITE;
/*!40000 ALTER TABLE `operation_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `operation_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payment`
--

DROP TABLE IF EXISTS `payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `payment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `payment_no` varchar(50) NOT NULL COMMENT '缴费单号',
  `type` varchar(30) NOT NULL COMMENT '类型：tuition-学费 dormitory-住宿费 textbook-教材费 other-其他',
  `description` varchar(255) DEFAULT NULL COMMENT '缴费描述',
  `amount` decimal(10,2) NOT NULL COMMENT '缴费金额',
  `payment_method` varchar(20) NOT NULL DEFAULT 'wechat' COMMENT '支付方式：wechat-微信 alipay-支付宝 bank-银行卡 campus_card-校园卡',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待支付 paid-已支付 failed-已失败 refunded-已退款',
  `pay_time` datetime DEFAULT NULL COMMENT '支付时间',
  `transaction_id` varchar(100) DEFAULT NULL COMMENT '第三方交易号',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_payment_no` (`payment_no`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  KEY `idx_pay_time` (`pay_time`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='缴费记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payment`
--

LOCK TABLES `payment` WRITE;
/*!40000 ALTER TABLE `payment` DISABLE KEYS */;
INSERT INTO `payment` VALUES (1,1,'P202609010001','tuition','2026-2027学年学费',8500.00,'wechat','paid','2026-09-01 09:30:00','WX202609010001','秋季学期学费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,1,'P202609010002','dormitory','2026-2027学年住宿费',800.00,'wechat','paid','2026-09-01 09:35:00','WX202609010002','四人间住宿费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,2,'P202609010003','tuition','2026-2027学年学费',8500.00,'alipay','paid','2026-09-01 10:15:00','ALI202609010003','秋季学期学费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,1,'P202607150004','textbook','2026秋季教材费',350.00,'campus_card','paid','2026-07-15 14:20:00',NULL,'教材代收费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,2,'P202608200005','tuition','2026-2027学年学费',8500.00,'bank','pending',NULL,NULL,'待支付',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(6,1,'P202607100006','other','校园卡充值',100.00,'wechat','paid','2026-07-10 16:00:00','WX202607100006','校园卡充值',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(7,2,'P202607120007','dormitory','2026-2027学年住宿费',800.00,'alipay','pending',NULL,NULL,'待支付',0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `post`
--

DROP TABLE IF EXISTS `post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `post` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '发布人ID',
  `content` text NOT NULL COMMENT '内容',
  `images` text COMMENT '图片URL，逗号分隔',
  `video_url` varchar(255) DEFAULT NULL COMMENT '视频URL',
  `topic` varchar(100) DEFAULT NULL COMMENT '话题',
  `like_count` int NOT NULL DEFAULT '0' COMMENT '点赞数',
  `comment_count` int NOT NULL DEFAULT '0' COMMENT '评论数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-隐藏 1-正常',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_topic` (`topic`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='校园广场动态';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `post`
--

LOCK TABLES `post` WRITE;
/*!40000 ALTER TABLE `post` DISABLE KEYS */;
/*!40000 ALTER TABLE `post` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `post_comment`
--

DROP TABLE IF EXISTS `post_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `post_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `post_id` bigint NOT NULL COMMENT '动态ID',
  `user_id` bigint NOT NULL COMMENT '评论人ID',
  `content` text NOT NULL COMMENT '评论内容',
  `parent_id` bigint DEFAULT NULL COMMENT '父评论ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_post_id` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='动态评论';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `post_comment`
--

LOCK TABLES `post_comment` WRITE;
/*!40000 ALTER TABLE `post_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `post_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `post_like`
--

DROP TABLE IF EXISTS `post_like`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `post_like` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `post_id` bigint NOT NULL COMMENT '动态ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_post_user` (`post_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='动态点赞';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `post_like`
--

LOCK TABLES `post_like` WRITE;
/*!40000 ALTER TABLE `post_like` DISABLE KEYS */;
/*!40000 ALTER TABLE `post_like` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `school_calendar`
--

DROP TABLE IF EXISTS `school_calendar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `school_calendar` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `title` varchar(100) NOT NULL COMMENT '事件标题',
  `description` varchar(500) DEFAULT NULL COMMENT '描述',
  `event_type` varchar(20) NOT NULL COMMENT '类型：holiday/exam/enroll/activity',
  `start_date` date NOT NULL COMMENT '开始日期',
  `end_date` date NOT NULL COMMENT '结束日期',
  `academic_year` varchar(20) DEFAULT NULL COMMENT '学年',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_start_date` (`start_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='校历';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `school_calendar`
--

LOCK TABLES `school_calendar` WRITE;
/*!40000 ALTER TABLE `school_calendar` DISABLE KEYS */;
/*!40000 ALTER TABLE `school_calendar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `seat_reservation`
--

DROP TABLE IF EXISTS `seat_reservation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `seat_reservation` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `seat_id` bigint NOT NULL COMMENT '座位ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `reserve_date` date NOT NULL COMMENT '预约日期',
  `start_time` time NOT NULL COMMENT '开始时间',
  `end_time` time NOT NULL COMMENT '结束时间',
  `status` varchar(20) NOT NULL DEFAULT 'reserved' COMMENT '状态：reserved/checked_in/checked_out/canceled/violation',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `check_in_time` datetime DEFAULT NULL COMMENT '签到时间',
  `check_out_time` datetime DEFAULT NULL COMMENT '签退时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_seat_date` (`seat_id`,`reserve_date`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='座位预约';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `seat_reservation`
--

LOCK TABLES `seat_reservation` WRITE;
/*!40000 ALTER TABLE `seat_reservation` DISABLE KEYS */;
INSERT INTO `seat_reservation` VALUES (1,1,1,'2026-07-20','08:00:00','12:00:00','checked_out',0,'2026-07-20 08:05:00','2026-07-20 12:00:00','2026-07-23 18:05:52'),(2,3,2,'2026-07-20','13:00:00','18:00:00','checked_in',0,'2026-07-20 13:02:00',NULL,'2026-07-23 18:05:52'),(3,6,1,'2026-07-21','09:00:00','17:00:00','reserved',0,NULL,NULL,'2026-07-23 18:05:52'),(4,11,2,'2026-07-21','14:00:00','18:00:00','reserved',0,NULL,NULL,'2026-07-23 18:05:52'),(5,14,1,'2026-07-22','10:00:00','15:00:00','canceled',0,NULL,NULL,'2026-07-23 18:05:52');
/*!40000 ALTER TABLE `seat_reservation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `second_class_credit`
--

DROP TABLE IF EXISTS `second_class_credit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `second_class_credit` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `credit_type` varchar(30) NOT NULL COMMENT '类型：second_class/quality/labor',
  `amount` decimal(5,2) NOT NULL COMMENT '学分值',
  `source` varchar(100) DEFAULT NULL COMMENT '来源（活动名称等）',
  `activity_id` bigint DEFAULT NULL COMMENT '关联活动ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='第二课堂学分';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `second_class_credit`
--

LOCK TABLES `second_class_credit` WRITE;
/*!40000 ALTER TABLE `second_class_credit` DISABLE KEYS */;
/*!40000 ALTER TABLE `second_class_credit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `study_course`
--

DROP TABLE IF EXISTS `study_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `study_course` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `teacher_id` bigint NOT NULL COMMENT '教师ID',
  `name` varchar(100) NOT NULL COMMENT '课程名称',
  `description` text COMMENT '课程简介',
  `syllabus` text COMMENT '教学大纲',
  `cover_image` varchar(255) DEFAULT NULL COMMENT '封面URL',
  `semester` varchar(20) DEFAULT NULL COMMENT '学期',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-关闭 1-开放',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_teacher_id` (`teacher_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学习课程';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `study_course`
--

LOCK TABLES `study_course` WRITE;
/*!40000 ALTER TABLE `study_course` DISABLE KEYS */;
/*!40000 ALTER TABLE `study_course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `study_course_member`
--

DROP TABLE IF EXISTS `study_course_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `study_course_member` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_course_user` (`course_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学习课程成员';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `study_course_member`
--

LOCK TABLES `study_course_member` WRITE;
/*!40000 ALTER TABLE `study_course_member` DISABLE KEYS */;
/*!40000 ALTER TABLE `study_course_member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user`
--

DROP TABLE IF EXISTS `sys_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `student_id` varchar(20) NOT NULL COMMENT '学号',
  `employee_id` varchar(20) DEFAULT NULL COMMENT '工号（教师专用）',
  `password` varchar(100) NOT NULL COMMENT '密码（BCrypt 加密）',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  `college` varchar(100) DEFAULT NULL COMMENT '学院',
  `major` varchar(100) DEFAULT NULL COMMENT '专业',
  `title` varchar(50) DEFAULT NULL COMMENT '职称（教师专用）',
  `grade` varchar(20) DEFAULT NULL COMMENT '年级',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像URL',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `role` varchar(20) NOT NULL DEFAULT 'STUDENT' COMMENT '角色：STUDENT/TEACHER/ADMIN',
  `must_change_pwd` tinyint NOT NULL DEFAULT '0' COMMENT '首次登录需修改密码：0-否 1-是（管理员导入/重置后置1）',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '账号状态：0-禁用 1-正常',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_id` (`student_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='用户表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user`
--

LOCK TABLES `sys_user` WRITE;
/*!40000 ALTER TABLE `sys_user` DISABLE KEYS */;
INSERT INTO `sys_user` VALUES (1,'2021001001',NULL,'$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','张三','软件工程','软件工程',NULL,'2021级',NULL,'13900139000','zhangsan_new@campus.edu.cn','STUDENT',0,1,0,'2026-07-14 13:04:10','2026-07-14 14:41:23'),(2,'2021001002',NULL,'$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','李四','计算机科学与技术学院','计算机科学与技术',NULL,'2021级',NULL,'13800138001','lisi@campus.edu.cn','STUDENT',0,1,0,'2026-07-14 13:04:10','2026-07-14 14:41:23'),(3,'t001',NULL,'$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','王老师','计算机与软件工程学院','软件工程','副教授',NULL,NULL,NULL,NULL,'TEACHER',0,1,0,'2026-07-23 22:55:38','2026-07-23 22:55:38'),(4,'admin',NULL,'$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','系统管理员','信息中心',NULL,NULL,NULL,NULL,NULL,'admin@campus.edu.cn','ADMIN',0,1,0,'2026-09-11 20:55:03','2026-09-11 20:55:03');
/*!40000 ALTER TABLE `sys_user` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'campus_life'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-09-20 13:05:51
