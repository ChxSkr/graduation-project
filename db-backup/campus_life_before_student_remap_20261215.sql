-- MySQL dump 10.13  Distrib 8.0.22, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: campus_life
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
/*!40000 ALTER TABLE `activity` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `admin`
--

DROP TABLE IF EXISTS `admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `account` varchar(50) NOT NULL COMMENT '管理账号',
  `password` varchar(100) NOT NULL COMMENT '密码（BCrypt 加密）',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像URL',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '账号状态：0-禁用 1-正常',
  `must_change_pwd` tinyint NOT NULL DEFAULT '0' COMMENT '首次登录需改密：0-否 1-是',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_account` (`account`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='管理员表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin`
--

LOCK TABLES `admin` WRITE;
/*!40000 ALTER TABLE `admin` DISABLE KEYS */;
INSERT INTO `admin` VALUES (4,'admin','$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','系统管理员',NULL,NULL,'admin@campus.edu.cn',1,0,0,'2026-09-11 20:55:03','2026-09-23 00:59:48');
/*!40000 ALTER TABLE `admin` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `admin_operation_log`
--

DROP TABLE IF EXISTS `admin_operation_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `admin_operation_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `admin_id` bigint DEFAULT NULL COMMENT '操作管理员ID',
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
  KEY `idx_admin_id` (`admin_id`),
  KEY `idx_create_time` (`create_time`)
) ENGINE=InnoDB AUTO_INCREMENT=82 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='管理操作日志';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `admin_operation_log`
--

LOCK TABLES `admin_operation_log` WRITE;
/*!40000 ALTER TABLE `admin_operation_log` DISABLE KEYS */;
INSERT INTO `admin_operation_log` VALUES (1,4,'admin','课表管理','按班级导入课表','AdminCourseController.importCourses','{\"grade\":\"2021级\",\"major\":\"计算机科学与技术\",\"className\":\"2021级计科1班\",\"overwrite\":true,\"courses\":[{\"name\":\"计算机组成原理\",\"teacher\":\"王老师\",\"classroom\":\"A305\",\"dayOfWeek\":1,\"startSection\":1,\"endSection\":2,\"weekStart\":1,\"weekEnd\":16,\"color\":\"#1890FF\",\"credit\":4,\"remark\":\"专业必修\"},{\"name\":\"离散数学\",\"teacher\":\"李教授\",\"classroom\":\"C201\",\"dayOfWeek\":1,\"startSection\":3,\"endSection\":4,\"weekStart\":1,\"weekEnd\":16,\"color\":\"#13C2C2\",\"credit\":4,\"remark\":\"专业必修\"},{\"name\":\"数据结构\",\"teacher\":\"王老师\",\"classroom\":\"C305\",\"dayOfWeek\":2,\"startSection\":1,\"endSection\":2,\"weekStart\":1,\"weekEnd\":18,\"color\":\"#52C41A\",\"credit\":3.5,\"remark\":\"专业必修\"},{\"name\":\"概率论与数理统计\",\"teacher\":\"刘老师\",\"classroom\":\"B104\",\"dayOfWeek\":2,\"startSection\":5,\"endSection\":6,\"weekStart\":1,\"weekEnd\":16,\"color\":\"#FA8C16\",\"credit\":3,\"remark\":\"公共必修\"},{\"name\":\"操作系统\",\"teacher\":\"王老师\",\"classroom\":\"D407\",\"dayOfWeek\":3,\"startSection\":3,\"endSection\":4,\"weekStart\":1,\"weekEnd\":18,\"color\":\"#FAAD14\",\"credit\":3.5,\"remark\":\"专业必修\"},{\"name\":\"计算机网络\",\"teacher\":\"陈老师\",\"classroom\":\"A201\",\"dayO','0:0:0:0:0:0:0:1',1,NULL,234,'2026-09-21 22:26:34'),(2,4,NULL,'课表管理','按班级导入课表','AdminCourseController.importCourses','{\"grade\":\"2021级\",\"major\":\"软件工程\",\"overwrite\":true,\"courses\":[{\"name\":\"软件工程\",\"teacher\":\"王老师\",\"classroom\":\"A101\",\"dayOfWeek\":1,\"startSection\":1,\"endSection\":2,\"weekStart\":1,\"weekEnd\":16,\"color\":\"#1890FF\",\"credit\":3,\"remark\":\"专业必修\"},{\"name\":\"数据库原理\",\"teacher\":\"王老师\",\"classroom\":\"C402\",\"dayOfWeek\":1,\"startSection\":5,\"endSection\":6,\"weekStart\":1,\"weekEnd\":16,\"color\":\"#13C2C2\",\"credit\":3,\"remark\":\"专业必修\"},{\"name\":\"计算机网络\",\"teacher\":\"王老师\",\"classroom\":\"A201\",\"dayOfWeek\":2,\"startSection\":1,\"endSection\":2,\"weekStart\":1,\"weekEnd\":16,\"color\":\"#52C41A\",\"credit\":3,\"remark\":\"专业必修\"},{\"name\":\"操作系统\",\"teacher\":\"王老师\",\"classroom\":\"D407\",\"dayOfWeek\":2,\"startSection\":5,\"endSection\":6,\"weekStart\":1,\"weekEnd\":18,\"color\":\"#FA8C16\",\"credit\":3.5,\"remark\":\"专业必修\"},{\"name\":\"软件测试技术\",\"teacher\":\"王老师\",\"classroom\":\"B203\",\"dayOfWeek\":3,\"startSection\":3,\"endSection\":4,\"weekStart\":1,\"weekEnd\":16,\"color\":\"#FAAD14\",\"credit\":2.5,\"remark\":\"专业选修\"},{\"name\":\"数据结构\",\"teacher\":\"王老师\",\"classroom\":\"C305\",\"dayOfWeek\":3,\"startSection\":7,\"endSe','127.0.0.1',1,NULL,57,'2026-09-21 22:32:06'),(3,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021001003\",\"password\":\"***\",\"name\":\"王小明\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001004\",\"password\":\"***\",\"name\":\"李思远\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001005\",\"password\":\"***\",\"name\":\"张雨欣\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001006\",\"password\":\"***\",\"name\":\"刘浩然\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001007\",\"password\":\"***\",\"name\":\"陈嘉怡\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001008\",\"password\":\"***\",\"name\":\"杨子墨\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001009\",\"password\":\"***\",\"name\":\"赵文博\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001010\",\"password\":\"***\",\"name\":\"黄诗涵\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\"},{\"account\":\"2021001011\",\"password\":\"***\",\"name\":\"周俊杰\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grad','0:0:0:0:0:0:0:1',1,NULL,1536,'2026-09-21 23:36:05'),(4,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2022级网络工程1班\",\"grade\":\"2022级\",\"major\":\"网络工程\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"李老师\",\"remark\":\"冒烟测试临时班级\"}','0:0:0:0:0:0:0:1',1,NULL,102,'2026-09-22 09:57:41'),(5,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2022级网络工程1班\",\"grade\":\"2022级\",\"major\":\"网络工程\"}','0:0:0:0:0:0:0:1',0,'班级名称已存在',3,'2026-09-22 09:57:42'),(6,4,'admin','班级管理','编辑班级','AdminClassController.updateClass','[3,{\"className\":\"2022级网络工程2班\",\"grade\":\"2022级\",\"major\":\"网络工程\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"李老师\",\"remark\":\"改名后\"}]','0:0:0:0:0:0:0:1',1,NULL,24,'2026-09-22 09:57:43'),(7,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[3,{\"studentIds\":[1]}]','0:0:0:0:0:0:0:1',0,'以下学生的年级/专业与班级「2022级网络工程2班」不一致，无法分班：张三（2021级 / 软件工程）',8,'2026-09-22 09:57:43'),(8,4,'admin','班级管理','学生移出班级','AdminClassController.removeStudent','[2,1]','0:0:0:0:0:0:0:1',0,'该学生不属于此班级',6,'2026-09-22 09:57:44'),(9,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','1','0:0:0:0:0:0:0:1',0,'该班级下仍有 19 名学生，请先移出学生后再删除',4,'2026-09-22 09:57:45'),(10,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','3','0:0:0:0:0:0:0:1',1,NULL,14,'2026-09-22 09:57:45'),(11,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级软件工程2班\",\"grade\":\"2021级\",\"major\":\"软件工程\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"陈老师\",\"remark\":\"冒烟测试班级\"}','0:0:0:0:0:0:0:1',1,NULL,103,'2026-09-22 10:00:01'),(12,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级软件工程2班\",\"grade\":\"2021级\",\"major\":\"软件工程\"}','0:0:0:0:0:0:0:1',0,'班级名称已存在',6,'2026-09-22 10:00:03'),(13,4,'admin','班级管理','编辑班级','AdminClassController.updateClass','[4,{\"className\":\"2021级软件工程2班\",\"grade\":\"2021级\",\"major\":\"软件工程\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"陈老师\",\"remark\":\"已改名\"}]','0:0:0:0:0:0:0:1',1,NULL,14,'2026-09-22 10:00:05'),(14,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','1','0:0:0:0:0:0:0:1',0,'该班级下仍有 19 名学生，请先移出学生后再删除',5,'2026-09-22 10:00:07'),(15,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[4,{\"studentIds\":[2]}]','0:0:0:0:0:0:0:1',0,'以下学生的年级/专业与班级「2021级软件工程2班」不一致，无法分班：李四（2021级 / 计算机科学与技术）',6,'2026-09-22 10:00:10'),(16,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[4,{\"studentIds\":[22,23]}]','0:0:0:0:0:0:0:1',1,NULL,11,'2026-09-22 10:00:12'),(17,4,'admin','班级管理','学生移出班级','AdminClassController.removeStudent','[1,22]','0:0:0:0:0:0:0:1',0,'该学生不属于此班级',5,'2026-09-22 10:00:15'),(18,4,'admin','班级管理','学生移出班级','AdminClassController.removeStudent','[4,22]','0:0:0:0:0:0:0:1',1,NULL,10,'2026-09-22 10:00:16'),(19,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','4','0:0:0:0:0:0:0:1',0,'该班级下仍有 1 名学生，请先移出学生后再删除',5,'2026-09-22 10:00:17'),(20,4,'admin','班级管理','学生移出班级','AdminClassController.removeStudent','[4,23]','0:0:0:0:0:0:0:1',1,NULL,9,'2026-09-22 10:00:18'),(21,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','4','0:0:0:0:0:0:0:1',1,NULL,12,'2026-09-22 10:00:19'),(22,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级软件工程2班\",\"grade\":\"2021级\",\"major\":\"软件工程\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"陈老师\",\"remark\":\"冒烟测试班级\"}','0:0:0:0:0:0:0:1',1,NULL,120,'2026-09-22 10:12:13'),(23,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级软件工程2班\",\"grade\":\"2021级\",\"major\":\"软件工程\"}','0:0:0:0:0:0:0:1',0,'班级名称已存在',5,'2026-09-22 10:12:15'),(24,4,'admin','班级管理','编辑班级','AdminClassController.updateClass','[5,{\"className\":\"2021级软件工程2班\",\"grade\":\"2021级\",\"major\":\"软件工程\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"陈老师\",\"remark\":\"已改名\"}]','0:0:0:0:0:0:0:1',1,NULL,16,'2026-09-22 10:12:18'),(25,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','1','0:0:0:0:0:0:0:1',0,'该班级下仍有 19 名学生，请先移出学生后再删除',6,'2026-09-22 10:12:19'),(26,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[5,{\"studentIds\":[2]}]','0:0:0:0:0:0:0:1',0,'以下学生的年级/专业与班级「2021级软件工程2班」不一致，无法分班：李四（2021级 / 计算机科学与技术）',8,'2026-09-22 10:12:23'),(27,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[5,{\"studentIds\":[22,23]}]','0:0:0:0:0:0:0:1',1,NULL,10,'2026-09-22 10:12:24'),(28,4,'admin','班级管理','学生移出班级','AdminClassController.removeStudent','[1,22]','0:0:0:0:0:0:0:1',0,'该学生不属于此班级',7,'2026-09-22 10:12:27'),(29,4,'admin','班级管理','学生移出班级','AdminClassController.removeStudent','[5,22]','0:0:0:0:0:0:0:1',1,NULL,11,'2026-09-22 10:12:28'),(30,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','5','0:0:0:0:0:0:0:1',0,'该班级下仍有 1 名学生，请先移出学生后再删除',5,'2026-09-22 10:12:29'),(31,4,'admin','班级管理','学生移出班级','AdminClassController.removeStudent','[5,23]','0:0:0:0:0:0:0:1',1,NULL,8,'2026-09-22 10:12:30'),(32,4,'admin','班级管理','删除班级','AdminClassController.deleteClass','5','0:0:0:0:0:0:0:1',1,NULL,15,'2026-09-22 10:12:32'),(33,4,NULL,'用户管理','导出用户列表','AdminController.exportUsers',NULL,'127.0.0.1',1,NULL,21,'2026-09-22 23:49:04'),(34,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"TEACHER\",\"users\":[{\"account\":\"t002\",\"password\":\"***\",\"name\":\"王明华\",\"college\":\"计算机与软件工程学院\",\"title\":\"教授\",\"phone\":\"13900000001\",\"email\":\"t002@campus.edu.cn\"},{\"account\":\"t003\",\"password\":\"***\",\"name\":\"李文轩\",\"college\":\"计算机与软件工程学院\",\"title\":\"副教授\",\"phone\":\"13900000002\",\"email\":\"t003@campus.edu.cn\"},{\"account\":\"t004\",\"password\":\"***\",\"name\":\"张建军\",\"college\":\"计算机与软件工程学院\",\"title\":\"讲师\",\"phone\":\"13900000003\",\"email\":\"t004@campus.edu.cn\"},{\"account\":\"t005\",\"password\":\"***\",\"name\":\"刘雅雯\",\"college\":\"计算机与软件工程学院\",\"title\":\"教授\",\"phone\":\"13900000004\",\"email\":\"t005@campus.edu.cn\"},{\"account\":\"t006\",\"password\":\"***\",\"name\":\"陈佳怡\",\"college\":\"计算机与软件工程学院\",\"title\":\"副教授\",\"phone\":\"13900000005\",\"email\":\"t006@campus.edu.cn\"},{\"account\":\"t007\",\"password\":\"***\",\"name\":\"杨晓彤\",\"college\":\"计算机与软件工程学院\",\"title\":\"讲师\",\"phone\":\"13900000006\",\"email\":\"t007@campus.edu.cn\"},{\"account\":\"t008\",\"password\":\"***\",\"name\":\"赵晓东\",\"college\":\"计算机与软件工程学院\",\"title\":\"教授\",\"phone\":\"13900000007\",\"email\":\"t008@campus.edu.cn\"},{\"account\":\"t00','127.0.0.1',1,NULL,2175,'2026-09-23 00:05:22'),(35,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021001021\",\"password\":\"***\",\"name\":\"郑文博\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\",\"phone\":\"13801000021\",\"email\":\"2021001021@campus.edu.cn\"},{\"account\":\"2021001022\",\"password\":\"***\",\"name\":\"梁天宇\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\",\"phone\":\"13801000022\",\"email\":\"2021001022@campus.edu.cn\"},{\"account\":\"2021001023\",\"password\":\"***\",\"name\":\"宋建国\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\",\"phone\":\"13801000023\",\"email\":\"2021001023@campus.edu.cn\"},{\"account\":\"2021001024\",\"password\":\"***\",\"name\":\"唐海燕\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\",\"phone\":\"13801000024\",\"email\":\"2021001024@campus.edu.cn\"},{\"account\":\"2021001025\",\"password\":\"***\",\"name\":\"许晓芸\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\",\"phone\":\"13801000025\",\"email\":\"2021001025@campus.edu.cn\"},{\"account\":\"2021001026\",\"password\":\"***\",\"name\":\"韩昊天\",\"college\":\"计算机与软件工程学院\",\"major\":\"软件工程\",\"grade\":\"2021级\",\"phone\":\"13801000026\",\"email\":\"','127.0.0.1',1,NULL,1720,'2026-09-23 00:05:24'),(36,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021002001\",\"password\":\"***\",\"name\":\"余欣怡\",\"college\":\"计算机科学与技术学院\",\"major\":\"计算机科学与技术\",\"grade\":\"2021级\",\"phone\":\"13802000001\",\"email\":\"2021002001@campus.edu.cn\"},{\"account\":\"2021002002\",\"password\":\"***\",\"name\":\"于明华\",\"college\":\"计算机科学与技术学院\",\"major\":\"计算机科学与技术\",\"grade\":\"2021级\",\"phone\":\"13802000002\",\"email\":\"2021002002@campus.edu.cn\"},{\"account\":\"2021002003\",\"password\":\"***\",\"name\":\"杜文轩\",\"college\":\"计算机科学与技术学院\",\"major\":\"计算机科学与技术\",\"grade\":\"2021级\",\"phone\":\"13802000003\",\"email\":\"2021002003@campus.edu.cn\"},{\"account\":\"2021002004\",\"password\":\"***\",\"name\":\"叶建军\",\"college\":\"计算机科学与技术学院\",\"major\":\"计算机科学与技术\",\"grade\":\"2021级\",\"phone\":\"13802000004\",\"email\":\"2021002004@campus.edu.cn\"},{\"account\":\"2021002005\",\"password\":\"***\",\"name\":\"程雅雯\",\"college\":\"计算机科学与技术学院\",\"major\":\"计算机科学与技术\",\"grade\":\"2021级\",\"phone\":\"13802000005\",\"email\":\"2021002005@campus.edu.cn\"},{\"account\":\"2021002006\",\"password\":\"***\",\"name\":\"魏佳怡\",\"college\":\"计算机科学与技术学院\",\"major\":\"计算机科学与技术\",\"grade\":\"2021级\",\"phone\"','127.0.0.1',1,NULL,1608,'2026-09-23 00:05:26'),(37,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021003001\",\"password\":\"***\",\"name\":\"黄宇轩\",\"college\":\"人工智能学院\",\"major\":\"人工智能\",\"grade\":\"2021级\",\"phone\":\"13803000001\",\"email\":\"2021003001@campus.edu.cn\"},{\"account\":\"2021003002\",\"password\":\"***\",\"name\":\"周丽娟\",\"college\":\"人工智能学院\",\"major\":\"人工智能\",\"grade\":\"2021级\",\"phone\":\"13803000002\",\"email\":\"2021003002@campus.edu.cn\"},{\"account\":\"2021003003\",\"password\":\"***\",\"name\":\"吴庆华\",\"college\":\"人工智能学院\",\"major\":\"人工智能\",\"grade\":\"2021级\",\"phone\":\"13803000003\",\"email\":\"2021003003@campus.edu.cn\"},{\"account\":\"2021003004\",\"password\":\"***\",\"name\":\"徐子豪\",\"college\":\"人工智能学院\",\"major\":\"人工智能\",\"grade\":\"2021级\",\"phone\":\"13803000004\",\"email\":\"2021003004@campus.edu.cn\"},{\"account\":\"2021003005\",\"password\":\"***\",\"name\":\"孙文博\",\"college\":\"人工智能学院\",\"major\":\"人工智能\",\"grade\":\"2021级\",\"phone\":\"13803000005\",\"email\":\"2021003005@campus.edu.cn\"},{\"account\":\"2021003006\",\"password\":\"***\",\"name\":\"马天宇\",\"college\":\"人工智能学院\",\"major\":\"人工智能\",\"grade\":\"2021级\",\"phone\":\"13803000006\",\"email\":\"2021003006@campus.edu.cn','127.0.0.1',1,NULL,1298,'2026-09-23 00:05:27'),(38,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021004001\",\"password\":\"***\",\"name\":\"郑梦琪\",\"college\":\"计算机与软件工程学院\",\"major\":\"数据科学与大数据技术\",\"grade\":\"2021级\",\"phone\":\"13804000001\",\"email\":\"2021004001@campus.edu.cn\"},{\"account\":\"2021004002\",\"password\":\"***\",\"name\":\"梁俊杰\",\"college\":\"计算机与软件工程学院\",\"major\":\"数据科学与大数据技术\",\"grade\":\"2021级\",\"phone\":\"13804000002\",\"email\":\"2021004002@campus.edu.cn\"},{\"account\":\"2021004003\",\"password\":\"***\",\"name\":\"宋若曦\",\"college\":\"计算机与软件工程学院\",\"major\":\"数据科学与大数据技术\",\"grade\":\"2021级\",\"phone\":\"13804000003\",\"email\":\"2021004003@campus.edu.cn\"},{\"account\":\"2021004004\",\"password\":\"***\",\"name\":\"唐思睿\",\"college\":\"计算机与软件工程学院\",\"major\":\"数据科学与大数据技术\",\"grade\":\"2021级\",\"phone\":\"13804000004\",\"email\":\"2021004004@campus.edu.cn\"},{\"account\":\"2021004005\",\"password\":\"***\",\"name\":\"许鹏飞\",\"college\":\"计算机与软件工程学院\",\"major\":\"数据科学与大数据技术\",\"grade\":\"2021级\",\"phone\":\"13804000005\",\"email\":\"2021004005@campus.edu.cn\"},{\"account\":\"2021004006\",\"password\":\"***\",\"name\":\"韩慧敏\",\"college\":\"计算机与软件工程学院\",\"major\":\"数据科学与大数据技术\",\"grade\":\"20','127.0.0.1',1,NULL,1288,'2026-09-23 00:05:28'),(39,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021005001\",\"password\":\"***\",\"name\":\"袁晓彤\",\"college\":\"计算机与软件工程学院\",\"major\":\"网络工程\",\"grade\":\"2021级\",\"phone\":\"13805000001\",\"email\":\"2021005001@campus.edu.cn\"},{\"account\":\"2021005002\",\"password\":\"***\",\"name\":\"潘晓东\",\"college\":\"计算机与软件工程学院\",\"major\":\"网络工程\",\"grade\":\"2021级\",\"phone\":\"13805000002\",\"email\":\"2021005002@campus.edu.cn\"},{\"account\":\"2021005003\",\"password\":\"***\",\"name\":\"蒋立新\",\"college\":\"计算机与软件工程学院\",\"major\":\"网络工程\",\"grade\":\"2021级\",\"phone\":\"13805000003\",\"email\":\"2021005003@campus.edu.cn\"},{\"account\":\"2021005004\",\"password\":\"***\",\"name\":\"蔡振宇\",\"college\":\"计算机与软件工程学院\",\"major\":\"网络工程\",\"grade\":\"2021级\",\"phone\":\"13805000004\",\"email\":\"2021005004@campus.edu.cn\"},{\"account\":\"2021005005\",\"password\":\"***\",\"name\":\"余雨桐\",\"college\":\"计算机与软件工程学院\",\"major\":\"网络工程\",\"grade\":\"2021级\",\"phone\":\"13805000005\",\"email\":\"2021005005@campus.edu.cn\"},{\"account\":\"2021005006\",\"password\":\"***\",\"name\":\"于一鸣\",\"college\":\"计算机与软件工程学院\",\"major\":\"网络工程\",\"grade\":\"2021级\",\"phone\":\"13805000006\",\"email\":\"','127.0.0.1',1,NULL,1110,'2026-09-23 00:05:29'),(40,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021006001\",\"password\":\"***\",\"name\":\"丁宇轩\",\"college\":\"网络空间安全学院\",\"major\":\"信息安全\",\"grade\":\"2021级\",\"phone\":\"13806000001\",\"email\":\"2021006001@campus.edu.cn\"},{\"account\":\"2021006002\",\"password\":\"***\",\"name\":\"任丽娟\",\"college\":\"网络空间安全学院\",\"major\":\"信息安全\",\"grade\":\"2021级\",\"phone\":\"13806000002\",\"email\":\"2021006002@campus.edu.cn\"},{\"account\":\"2021006003\",\"password\":\"***\",\"name\":\"沈庆华\",\"college\":\"网络空间安全学院\",\"major\":\"信息安全\",\"grade\":\"2021级\",\"phone\":\"13806000003\",\"email\":\"2021006003@campus.edu.cn\"},{\"account\":\"2021006004\",\"password\":\"***\",\"name\":\"王子豪\",\"college\":\"网络空间安全学院\",\"major\":\"信息安全\",\"grade\":\"2021级\",\"phone\":\"13806000004\",\"email\":\"2021006004@campus.edu.cn\"},{\"account\":\"2021006005\",\"password\":\"***\",\"name\":\"李文博\",\"college\":\"网络空间安全学院\",\"major\":\"信息安全\",\"grade\":\"2021级\",\"phone\":\"13806000005\",\"email\":\"2021006005@campus.edu.cn\"},{\"account\":\"2021006006\",\"password\":\"***\",\"name\":\"张天宇\",\"college\":\"网络空间安全学院\",\"major\":\"信息安全\",\"grade\":\"2021级\",\"phone\":\"13806000006\",\"email\":\"2021006006@c','127.0.0.1',1,NULL,1023,'2026-09-23 00:05:30'),(41,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021007001\",\"password\":\"***\",\"name\":\"吴志强\",\"college\":\"物联网工程学院\",\"major\":\"物联网工程\",\"grade\":\"2021级\",\"phone\":\"13807000001\",\"email\":\"2021007001@campus.edu.cn\"},{\"account\":\"2021007002\",\"password\":\"***\",\"name\":\"徐国栋\",\"college\":\"物联网工程学院\",\"major\":\"物联网工程\",\"grade\":\"2021级\",\"phone\":\"13807000002\",\"email\":\"2021007002@campus.edu.cn\"},{\"account\":\"2021007003\",\"password\":\"***\",\"name\":\"孙梦琪\",\"college\":\"物联网工程学院\",\"major\":\"物联网工程\",\"grade\":\"2021级\",\"phone\":\"13807000003\",\"email\":\"2021007003@campus.edu.cn\"},{\"account\":\"2021007004\",\"password\":\"***\",\"name\":\"马俊杰\",\"college\":\"物联网工程学院\",\"major\":\"物联网工程\",\"grade\":\"2021级\",\"phone\":\"13807000004\",\"email\":\"2021007004@campus.edu.cn\"},{\"account\":\"2021007005\",\"password\":\"***\",\"name\":\"朱若曦\",\"college\":\"物联网工程学院\",\"major\":\"物联网工程\",\"grade\":\"2021级\",\"phone\":\"13807000005\",\"email\":\"2021007005@campus.edu.cn\"},{\"account\":\"2021007006\",\"password\":\"***\",\"name\":\"胡思睿\",\"college\":\"物联网工程学院\",\"major\":\"物联网工程\",\"grade\":\"2021级\",\"phone\":\"13807000006\",\"email\":\"2021007006@c','127.0.0.1',1,NULL,506,'2026-09-23 00:05:31'),(42,4,'admin','用户管理','批量导入用户','AdminController.importUsers','{\"userType\":\"STUDENT\",\"users\":[{\"account\":\"2021008001\",\"password\":\"***\",\"name\":\"郭鹏飞\",\"college\":\"数字媒体学院\",\"major\":\"数字媒体技术\",\"grade\":\"2021级\",\"phone\":\"13808000001\",\"email\":\"2021008001@campus.edu.cn\"},{\"account\":\"2021008002\",\"password\":\"***\",\"name\":\"林慧敏\",\"college\":\"数字媒体学院\",\"major\":\"数字媒体技术\",\"grade\":\"2021级\",\"phone\":\"13808000002\",\"email\":\"2021008002@campus.edu.cn\"},{\"account\":\"2021008003\",\"password\":\"***\",\"name\":\"何婉君\",\"college\":\"数字媒体学院\",\"major\":\"数字媒体技术\",\"grade\":\"2021级\",\"phone\":\"13808000003\",\"email\":\"2021008003@campus.edu.cn\"},{\"account\":\"2021008004\",\"password\":\"***\",\"name\":\"高子墨\",\"college\":\"数字媒体学院\",\"major\":\"数字媒体技术\",\"grade\":\"2021级\",\"phone\":\"13808000004\",\"email\":\"2021008004@campus.edu.cn\"},{\"account\":\"2021008005\",\"password\":\"***\",\"name\":\"罗欣怡\",\"college\":\"数字媒体学院\",\"major\":\"数字媒体技术\",\"grade\":\"2021级\",\"phone\":\"13808000005\",\"email\":\"2021008005@campus.edu.cn\"},{\"account\":\"2021008006\",\"password\":\"***\",\"name\":\"谢明华\",\"college\":\"数字媒体学院\",\"major\":\"数字媒体技术\",\"grade\":\"2021级\",\"phone\":\"13808000006\",\"email\":\"2021008006@c','127.0.0.1',1,NULL,579,'2026-09-23 00:05:32'),(43,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级人工智能\",\"grade\":\"2021级\",\"major\":\"人工智能\",\"college\":\"人工智能学院\",\"counselor\":\"黄立新\",\"remark\":\"伴随 100 名学生批量导入（会话 #040）一并创建\"}','127.0.0.1',1,NULL,15,'2026-09-23 00:06:00'),(44,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级数据科学与大数据技术\",\"grade\":\"2021级\",\"major\":\"数据科学与大数据技术\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"李文轩\",\"remark\":\"伴随 100 名学生批量导入（会话 #040）一并创建\"}','127.0.0.1',1,NULL,9,'2026-09-23 00:06:00'),(45,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级网络工程\",\"grade\":\"2021级\",\"major\":\"网络工程\",\"college\":\"计算机与软件工程学院\",\"counselor\":\"张建军\",\"remark\":\"伴随 100 名学生批量导入（会话 #040）一并创建\"}','127.0.0.1',1,NULL,11,'2026-09-23 00:06:00'),(46,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级信息安全\",\"grade\":\"2021级\",\"major\":\"信息安全\",\"college\":\"网络空间安全学院\",\"counselor\":\"胡建平\",\"remark\":\"伴随 100 名学生批量导入（会话 #040）一并创建\"}','127.0.0.1',1,NULL,8,'2026-09-23 00:06:00'),(47,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级物联网工程\",\"grade\":\"2021级\",\"major\":\"物联网工程\",\"college\":\"物联网工程学院\",\"counselor\":\"高丽娟\",\"remark\":\"伴随 100 名学生批量导入（会话 #040）一并创建\"}','127.0.0.1',1,NULL,7,'2026-09-23 00:06:00'),(48,4,'admin','班级管理','新增班级','AdminClassController.createClass','{\"className\":\"2021级数字媒体技术\",\"grade\":\"2021级\",\"major\":\"数字媒体技术\",\"college\":\"数字媒体学院\",\"counselor\":\"谢子豪\",\"remark\":\"伴随 100 名学生批量导入（会话 #040）一并创建\"}','127.0.0.1',1,NULL,7,'2026-09-23 00:06:00'),(49,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[1,{\"studentIds\":[24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41]}]','127.0.0.1',1,NULL,32,'2026-09-23 00:06:00'),(50,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[2,{\"studentIds\":[42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59]}]','127.0.0.1',1,NULL,27,'2026-09-23 00:06:00'),(51,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[6,{\"studentIds\":[60,61,62,63,64,65,66,67,68,69,70,71,72,73]}]','127.0.0.1',1,NULL,18,'2026-09-23 00:06:00'),(52,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[7,{\"studentIds\":[74,75,76,77,78,79,80,81,82,83,84,85,86,87]}]','127.0.0.1',1,NULL,18,'2026-09-23 00:06:00'),(53,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[8,{\"studentIds\":[88,89,90,91,92,93,94,95,96,97,98,99]}]','127.0.0.1',1,NULL,16,'2026-09-23 00:06:00'),(54,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[9,{\"studentIds\":[100,101,102,103,104,105,106,107,108,109,110,111]}]','127.0.0.1',1,NULL,15,'2026-09-23 00:06:00'),(55,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[10,{\"studentIds\":[112,113,114,115,116,117]}]','127.0.0.1',1,NULL,12,'2026-09-23 00:06:00'),(56,4,'admin','班级管理','学生分班','AdminClassController.assignStudents','[11,{\"studentIds\":[118,119,120,121,122,123]}]','127.0.0.1',1,NULL,11,'2026-09-23 00:06:00'),(57,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[5,0]','127.0.0.1',1,NULL,16,'2026-09-23 00:38:33'),(58,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[4,0]','127.0.0.1',1,NULL,7,'2026-09-23 00:38:34'),(59,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[3,0]','127.0.0.1',1,NULL,6,'2026-09-23 00:38:36'),(60,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[2,0]','127.0.0.1',1,NULL,9,'2026-09-23 00:38:38'),(61,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[1,0]','127.0.0.1',1,NULL,7,'2026-09-23 00:38:39'),(62,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[5,1]','127.0.0.1',1,NULL,55,'2026-09-25 16:26:46'),(63,4,'admin','用户管理','导出用户列表','AdminController.exportUsers','[\"STUDENT\",\"计算机与软件工程学院\",\"软件工程\"]','127.0.0.1',1,NULL,6,'2026-09-25 16:33:12'),(64,4,'admin','用户管理','导出用户列表','AdminController.exportUsers','[\"STUDENT\",\"计算机与软件工程学院\",\"软件工程\"]','127.0.0.1',1,NULL,6,'2026-09-25 16:33:17'),(65,4,NULL,'用户管理','启用/禁用账号','AdminController.updateStatus','[59,\"STUDENT\",{\"status\":0}]','127.0.0.1',1,NULL,12,'2026-09-25 16:36:02'),(66,4,NULL,'用户管理','启用/禁用账号','AdminController.updateStatus','[59,\"STUDENT\",{\"status\":1}]','127.0.0.1',1,NULL,9,'2026-09-25 16:37:03'),(67,4,NULL,'社团管理','审批社团创建申请','AdminClubController.reviewCreation','[1,{\"approved\":true,\"remark\":\"\"}]','127.0.0.1',1,NULL,35,'2026-09-25 17:39:21'),(68,4,NULL,'公告管理','新增公告','AdminNewsController.create','{\"title\":\"放假\",\"summary\":\"放假！！\",\"content\":\"一、放假时间\\n9月25日（星期五）至10月7日（星期三）放假调休，共计13天。9月20日（星期日）、10月10日（星期六）上班。\\n二、教学调课等安排\\n9月20日（星期日）补上10月6日（星期二）的课，10月10日（星期六）补上10月7日（星期三）的课。\",\"categoryCode\":\"notice\",\"coverImage\":\"\",\"author\":\"\",\"status\":1}','127.0.0.1',1,NULL,178,'2026-09-25 21:40:38'),(69,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[7,0]','127.0.0.1',1,NULL,10,'2026-09-25 22:06:50'),(70,4,NULL,'公告管理','上架/下架公告','AdminNewsController.updateStatus','[5,0]','127.0.0.1',1,NULL,9,'2026-09-25 22:06:51'),(71,4,'admin','用户管理','导出用户列表','AdminController.exportUsers',NULL,'0:0:0:0:0:0:0:1',1,NULL,14,'2026-09-28 02:53:48'),(72,4,'admin','用户管理','导出用户列表','AdminController.exportUsers',NULL,'0:0:0:0:0:0:0:1',1,NULL,20,'2026-09-28 03:11:25'),(73,4,'admin','用户管理','导出用户列表','AdminController.exportUsers',NULL,'0:0:0:0:0:0:0:1',1,NULL,18,'2026-09-28 03:13:43'),(74,4,'admin','用户管理','导出用户列表','AdminController.exportUsers',NULL,'0:0:0:0:0:0:0:1',1,NULL,15,'2026-09-28 03:20:10'),(75,4,'admin','用户管理','导出用户列表','AdminController.exportUsers',NULL,'0:0:0:0:0:0:0:1',1,NULL,14,'2026-09-28 03:21:26'),(76,4,'admin','公告管理','上架/下架公告','AdminNewsController.updateStatus','[7,1]','127.0.0.1',1,NULL,48,'2026-09-30 23:37:39'),(77,4,'admin','公告管理','新增公告','AdminNewsController.create','{\"title\":\"关于2026年元旦放假安排的通知\",\"summary\":\"\",\"content\":\"根据国务院办公厅通知，2026年元旦放假安排如下：1月1日至1月3日放假调休，共3天。1月4日（星期日）正常上班上课。请各学院提前做好教学安排与安全提示。\",\"categoryCode\":\"notice\",\"coverImage\":\"\",\"author\":\"\",\"status\":1}','127.0.0.1',1,NULL,16,'2026-12-12 13:20:02'),(78,4,'admin','课表管理','审批调课申请','AdminCourseController.reviewChange','[2,{\"approved\":true,\"remark\":\"\"}]','127.0.0.1',1,NULL,29,'2026-12-12 13:22:33'),(79,4,'admin','课表管理','审批调课申请','AdminCourseController.reviewChange','[2,{\"approved\":true,\"remark\":\"\"}]','127.0.0.1',1,NULL,23,'2026-12-12 13:23:55'),(80,4,'admin','公告管理','新增公告','AdminNewsController.create','{\"title\":\"关于2026年元旦放假安排的通知\",\"summary\":\"\",\"content\":\"根据国务院办公厅通知，2026年元旦放假安排如下：1月1日至1月3日放假调休，共3天。1月4日（星期日）正常上班上课。请各学院提前做好教学安排与安全提示。\",\"categoryCode\":\"notice\",\"coverImage\":\"\",\"author\":\"\",\"status\":1}','127.0.0.1',1,NULL,12,'2026-12-12 13:37:13'),(81,4,'admin','课表管理','审批调课申请','AdminCourseController.reviewChange','[2,{\"approved\":true,\"remark\":\"\"}]','127.0.0.1',1,NULL,17,'2026-12-12 13:37:30');
/*!40000 ALTER TABLE `admin_operation_log` ENABLE KEYS */;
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
-- Table structure for table `chat_conversation`
--

DROP TABLE IF EXISTS `chat_conversation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_conversation` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '会话ID',
  `user_type` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户类型：STUDENT/TEACHER',
  `user_id` bigint NOT NULL COMMENT '用户ID（student.id / teacher.id）',
  `title` varchar(100) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '新对话' COMMENT '会话标题（默认取首条用户消息截断）',
  `pinned` tinyint NOT NULL DEFAULT '0' COMMENT '是否置顶 0-否 1-是',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_type`,`user_id`,`deleted`),
  KEY `idx_update_time` (`update_time`)
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='AI助手会话表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_conversation`
--

LOCK TABLES `chat_conversation` WRITE;
/*!40000 ALTER TABLE `chat_conversation` DISABLE KEYS */;
INSERT INTO `chat_conversation` VALUES (1,'STUDENT',1,'今天我有课吗？',0,1,'2026-12-08 11:46:14','2026-12-08 11:46:53'),(2,'STUDENT',1,'帮我找一下有没有人捡到钥匙',0,1,'2026-12-08 11:47:06','2026-12-08 12:27:08'),(4,'STUDENT',1,'今天我有课吗？',0,1,'2026-12-08 12:07:39','2026-12-08 12:07:59'),(5,'TEACHER',3,'今天我有课吗？',0,0,'2026-12-08 12:10:51','2026-12-08 12:10:51'),(6,'TEACHER',3,'近期有什么活动？',0,1,'2026-12-08 12:13:58','2026-12-08 14:28:44'),(7,'TEACHER',3,'这个月我花了多少钱？',0,1,'2026-12-08 12:14:09','2026-12-08 14:28:43'),(8,'STUDENT',1,'帮我看看图书馆有什么书',0,1,'2026-12-08 12:24:27','2026-12-08 12:25:07'),(9,'TEACHER',3,'today weather?',0,1,'2026-12-08 12:25:38','2026-12-08 14:28:43'),(10,'TEACHER',3,'今天我有课吗？',0,1,'2026-12-08 13:39:41','2026-12-08 14:28:42'),(11,'TEACHER',3,'我下午的课程在1哪里',0,1,'2026-12-08 13:42:58','2026-12-08 14:28:41'),(12,'STUDENT',1,'今天我有课吗？',0,0,'2026-12-08 14:25:12','2026-12-08 14:25:12'),(13,'STUDENT',1,'今天有什么活动？',0,1,'2026-12-08 14:35:45','2026-12-08 14:35:57'),(14,'STUDENT',1,'我的校园卡余额是多少？',0,0,'2026-12-11 16:44:57','2026-12-11 16:44:57'),(15,'STUDENT',1,'我今天有哪些课？',0,0,'2026-12-11 16:46:07','2026-12-11 16:46:07'),(16,'STUDENT',1,'帮我查一下第5周的完整课表',0,0,'2026-12-11 16:46:11','2026-12-11 16:46:11'),(17,'STUDENT',1,'最近有人捡到钥匙或者校园卡吗？',0,0,'2026-12-11 16:46:28','2026-12-11 16:46:28'),(18,'STUDENT',1,'现在有哪些校园活动正在报名？',0,0,'2026-12-11 16:46:35','2026-12-11 16:46:35'),(19,'STUDENT',1,'图书馆有算法方面的书可以借吗？',0,0,'2026-12-11 16:46:37','2026-12-11 16:46:37'),(20,'STUDENT',1,'图书馆3楼现在还有空座位吗？',0,0,'2026-12-11 16:46:40','2026-12-11 16:46:40'),(21,'STUDENT',1,'我有几条未读消息？',0,0,'2026-12-11 16:46:42','2026-12-11 16:46:42'),(22,'STUDENT',1,'帮我查一下图书馆有没有《算法导论》这本书…',0,0,'2026-12-11 16:49:22','2026-12-11 16:49:22'),(23,'STUDENT',1,'今天（2026-12-11）图书馆3楼还…',0,0,'2026-12-11 16:49:26','2026-12-11 16:49:26'),(24,'STUDENT',1,'帮我同时看看我的校园卡余额和今天有哪些课',0,0,'2026-12-11 16:49:29','2026-12-11 16:49:29'),(25,'STUDENT',1,'我今天一共有几节课？请把每节课的课程名、…',0,0,'2026-12-11 16:49:51','2026-12-11 16:49:51'),(26,'TEACHER',3,'我今天的课表和校园卡余额分别是？',0,0,'2026-12-11 16:51:45','2026-12-11 16:51:45'),(29,'STUDENT',1,'???????????',0,0,'2026-12-11 20:03:02','2026-12-11 20:03:02'),(30,'STUDENT',1,'????????',0,1,'2026-12-11 20:03:17','2026-12-11 20:07:28'),(31,'STUDENT',1,'我本周有哪些课？',0,1,'2026-12-11 20:04:30','2026-12-11 20:07:28'),(32,'TEACHER',3,'我本周有哪些课？',0,0,'2026-12-11 21:31:33','2026-12-11 21:31:33'),(33,'STUDENT',1,'我本周有哪些课？',0,0,'2026-12-12 13:29:06','2026-12-12 13:29:06'),(34,'STUDENT',1,'我本周有哪些课？',0,0,'2026-12-12 13:30:36','2026-12-12 13:30:36'),(35,'STUDENT',1,'我本周有哪些课？',0,0,'2026-12-12 14:28:48','2026-12-12 14:28:48'),(36,'STUDENT',1,'今天我有课吗？',0,0,'2026-12-13 10:10:23','2026-12-13 10:10:23');
/*!40000 ALTER TABLE `chat_conversation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chat_message`
--

DROP TABLE IF EXISTS `chat_message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `chat_message` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '消息ID',
  `conversation_id` bigint NOT NULL COMMENT '所属会话ID（chat_conversation.id）',
  `role` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色：user-用户 / assistant-AI回复',
  `content` text COLLATE utf8mb4_general_ci COMMENT '消息内容（assistant 为最终回复文本；tool 调用明细不落库，仅用于调试追踪时临时查看）',
  `tool_names` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '本轮回复实际调用的工具名，逗号分隔（用于前端展示「已查询课表」等标签）',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_conversation` (`conversation_id`,`deleted`,`id`)
) ENGINE=InnoDB AUTO_INCREMENT=81 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='AI助手消息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chat_message`
--

LOCK TABLES `chat_message` WRITE;
/*!40000 ALTER TABLE `chat_message` DISABLE KEYS */;
INSERT INTO `chat_message` VALUES (1,1,'user','今天我有课吗？',NULL,1,'2026-12-08 11:46:19','2026-12-08 11:46:53'),(2,1,'assistant','今天（2026年12月8日）您有两节课，分别是计算机网络和操作系统。计算机网络在A201教室，操作系统在D407教室。请提前做好准备哦！','query_today_courses',1,'2026-12-08 11:46:19','2026-12-08 11:46:53'),(3,1,'user','那我这个月校园卡花了多少钱？',NULL,1,'2026-12-08 11:46:36','2026-12-08 11:46:53'),(4,1,'assistant','您这个月的校园卡消费总额为0元，充值总额为100元。最近几个月的充值和消费情况如下：\n- 2026年9月：充值100元，消费0元\n- 2026年7月：充值150元，消费45元\n\n如果您需要查询更早的记录，可以在校园智慧生活App中查看校园卡详情。','query_card_summary',1,'2026-12-08 11:46:36','2026-12-08 11:46:53'),(5,2,'user','帮我找一下有没有人捡到钥匙',NULL,1,'2026-12-08 11:47:09','2026-12-08 12:27:08'),(6,2,'assistant','很抱歉，目前没有找到捡到钥匙的失物招领信息。您可以继续关注校园失物招领公告，或者尝试在其他渠道寻找。','search_lost_found',1,'2026-12-08 11:47:09','2026-12-08 12:27:08'),(7,4,'user','今天我有课吗？',NULL,1,'2026-12-08 12:07:43','2026-12-08 12:07:59'),(8,4,'assistant','今天（2026年12月8日）您有两节课，分别是计算机网络和操作系统。计算机网络课程在A201教室，操作系统课程在D407教室。请提前做好准备。','query_today_courses',1,'2026-12-08 12:07:43','2026-12-08 12:07:59'),(9,5,'user','今天我有课吗？',NULL,0,'2026-12-08 12:10:58','2026-12-08 12:10:58'),(10,5,'assistant','今天您有三节课，分别是：\n\n1. 数据结构，地点：C305，上课时间：上午第1-2节。\n2. 计算机网络，地点：A201，上课时间：上午第1-2节。\n3. 操作系统，地点：D407，上课时间：下午第5-6节。\n\n请提前做好准备。','query_today_courses',0,'2026-12-08 12:10:58','2026-12-08 12:10:58'),(11,6,'user','近期有什么活动？',NULL,1,'2026-12-08 12:14:01','2026-12-08 14:28:44'),(12,6,'assistant','近期没有正在报名中的校园活动。您可以关注校园智慧生活App，以便及时获取最新的活动信息。','list_activities',1,'2026-12-08 12:14:01','2026-12-08 14:28:44'),(13,7,'user','这个月我花了多少钱？',NULL,1,'2026-12-08 12:14:13','2026-12-08 14:28:43'),(14,7,'assistant','这个月您的校园卡消费金额为0元。如果您需要查询更详细的消费记录，可以在“校园智慧生活”App的校园卡功能中查看。','query_card_summary',1,'2026-12-08 12:14:13','2026-12-08 14:28:43'),(15,7,'user','1+1=?',NULL,1,'2026-12-08 12:14:50','2026-12-08 14:28:43'),(16,7,'assistant','1+1等于2。如果您有其他校园相关的问题，欢迎随时向我咨询。','',1,'2026-12-08 12:14:50','2026-12-08 14:28:43'),(17,7,'user','我刚刚问什么了',NULL,1,'2026-12-08 12:15:33','2026-12-08 14:28:43'),(18,7,'assistant','您刚刚问的是“1+1=?”，这是一个数学问题，答案是2。如果您有其他校园相关的问题或需求，请告诉我，我会尽力帮助您。','',1,'2026-12-08 12:15:33','2026-12-08 14:28:43'),(19,7,'user','再上一个问题',NULL,1,'2026-12-08 12:15:52','2026-12-08 14:28:43'),(20,7,'assistant','您上一个问题是“这个月我花了多少钱？”，我告诉您这个月您的校园卡消费金额为0元。如果您需要查询更详细的消费记录，可以在“校园智慧生活”App的校园卡功能中查看。','',1,'2026-12-08 12:15:52','2026-12-08 14:28:43'),(21,7,'user','你能不能写一段代码',NULL,1,'2026-12-08 12:16:23','2026-12-08 14:28:43'),(22,7,'assistant','当然可以，不过我需要知道您需要哪种类型的代码。例如，是编程语言学习、数据处理、网站开发，还是其他类型的代码？请提供更多细节，我将尽力帮助您。','',1,'2026-12-08 12:16:23','2026-12-08 14:28:43'),(23,7,'user','print（\"hello world!\"）',NULL,1,'2026-12-08 12:16:51','2026-12-08 14:28:43'),(24,7,'assistant','您提供的代码是Python语言中打印“hello world!”的示例。在Python环境中运行这段代码，会在屏幕上显示“hello world!”。以下是完整的代码示例：\n\n```python\nprint(\"hello world!\")\n```\n\n如果您需要在“校园智慧生活”App中实现类似功能，可能需要根据App提供的开发接口或API来实现。如果您是在询问如何在App中显示这样的信息，请提供更多关于App的信息，我将尽力提供帮助。','',1,'2026-12-08 12:16:51','2026-12-08 14:28:43'),(25,8,'user','帮我看看图书馆有什么书',NULL,1,'2026-12-08 12:24:43','2026-12-08 12:25:07'),(26,8,'assistant','好的，请问您想检索什么书名、作者或ISBN呢？','',1,'2026-12-08 12:24:43','2026-12-08 12:25:07'),(27,8,'user','谢谢',NULL,1,'2026-12-08 12:24:45','2026-12-08 12:25:07'),(28,8,'assistant','请问您想检索什么书名、作者或ISBN呢？','',1,'2026-12-08 12:24:45','2026-12-08 12:25:07'),(29,9,'user','today weather?',NULL,1,'2026-12-08 12:25:40','2026-12-08 14:28:43'),(30,9,'assistant','对不起，我无法提供天气信息。我主要协助校园相关事务，如果您需要查询天气信息，建议您使用专门的天气应用程序或网站。','',1,'2026-12-08 12:25:40','2026-12-08 14:28:43'),(31,10,'user','今天我有课吗？',NULL,1,'2026-12-08 13:39:45','2026-12-08 14:28:42'),(32,10,'assistant','今天您有三节课，分别是：\n\n1. 数据结构，地点：C305，上课时间：上午1-2节。\n2. 计算机网络，地点：A201，上课时间：上午1-2节。\n3. 操作系统，地点：D407，上课时间：下午5-6节。\n\n请提前做好准备。','query_today_courses',1,'2026-12-08 13:39:45','2026-12-08 14:28:42'),(33,11,'user','我下午的课程在1哪里',NULL,1,'2026-12-08 13:43:01','2026-12-08 14:28:41'),(34,11,'assistant','您下午的课程在1号教学楼，具体教室是C305。','query_today_courses',1,'2026-12-08 13:43:01','2026-12-08 14:28:41'),(35,12,'user','今天我有课吗？',NULL,0,'2026-12-08 14:25:16','2026-12-08 14:25:16'),(36,12,'assistant','今天您有两节课，分别是计算机网络和操作系统。计算机网络在A201教室，操作系统在D407教室。请注意上课时间和地点哦。','query_today_courses',0,'2026-12-08 14:25:16','2026-12-08 14:25:16'),(37,13,'user','今天有什么活动？',NULL,1,'2026-12-08 14:35:49','2026-12-08 14:35:57'),(38,13,'assistant','今天没有正在报名中的校园活动。您可以关注后续活动信息，以免错过精彩活动。','list_activities',1,'2026-12-08 14:35:49','2026-12-08 14:35:57'),(39,14,'user','我的校园卡余额是多少？',NULL,0,'2026-12-11 16:45:02','2026-12-11 16:45:02'),(40,14,'assistant','您的校园卡余额为358.50元。最近两个月充值和消费情况如下：\n- 2026年9月：充值100.00元，消费0元\n- 2026年7月：充值150.00元，消费45.00元\n\n建议您在余额不足时及时充值，以免影响校园卡的使用。您可以在App中查看充值记录和进行充值操作。','query_card_summary',0,'2026-12-11 16:45:02','2026-12-11 16:45:02'),(41,15,'user','我今天有哪些课？',NULL,0,'2026-12-11 16:46:11','2026-12-11 16:46:11'),(42,15,'assistant','今天您有一节大学英语课，上课时间是第3-4节，地点在B203教室，由王老师授课。','query_today_courses',0,'2026-12-11 16:46:11','2026-12-11 16:46:11'),(43,16,'user','帮我查一下第5周的完整课表',NULL,0,'2026-12-11 16:46:28','2026-12-11 16:46:28'),(44,16,'assistant','您好，第5周的完整课表如下：\n\n- 周一：\n  - 软件工程，A101，1-2节，王老师\n  - 数据库原理，C402，5-6节，王老师\n\n- 周二：\n  - 计算机网络，A201，1-2节，王老师\n  - 操作系统，D407，5-6节，王老师\n\n- 周三：\n  - 软件测试技术，B203，3-4节，王老师\n  - 数据结构，C305，7-8节，王老师\n\n- 周四：\n  - 软件项目管理，B110，1-2节，王老师\n  - 编译原理，A301，7-8节，王老师\n\n- 周五：\n  - 大学英语，B203，3-4节，王老师\n\n请注意上课时间和地点，如有变动请及时关注通知。','query_week_courses',0,'2026-12-11 16:46:28','2026-12-11 16:46:28'),(45,17,'user','最近有人捡到钥匙或者校园卡吗？',NULL,0,'2026-12-11 16:46:35','2026-12-11 16:46:35'),(46,17,'assistant','很抱歉，最近没有人在校园内捡到钥匙或校园卡。如果您有丢失物品，建议您在校园失物招领平台发布寻物启事，或者定期查看失物招领信息。','search_lost_found',0,'2026-12-11 16:46:35','2026-12-11 16:46:35'),(47,18,'user','现在有哪些校园活动正在报名？',NULL,0,'2026-12-11 16:46:37','2026-12-11 16:46:37'),(48,18,'assistant','目前没有正在报名的校园活动。您可以关注后续活动信息，以便及时报名参加。','list_activities',0,'2026-12-11 16:46:37','2026-12-11 16:46:37'),(49,19,'user','图书馆有算法方面的书可以借吗？',NULL,0,'2026-12-11 16:46:40','2026-12-11 16:46:40'),(50,19,'assistant','好的，请问您想查找哪本书？可以告诉我书名、作者或ISBN。','',0,'2026-12-11 16:46:40','2026-12-11 16:46:40'),(51,20,'user','图书馆3楼现在还有空座位吗？',NULL,0,'2026-12-11 16:46:42','2026-12-11 16:46:42'),(52,20,'assistant','您需要查询的是今天图书馆3楼的空余座位情况，是吗？请问具体是哪一天呢？','',0,'2026-12-11 16:46:42','2026-12-11 16:46:42'),(53,21,'user','我有几条未读消息？',NULL,0,'2026-12-11 16:46:47','2026-12-11 16:46:47'),(54,21,'assistant','很抱歉，目前无法查询您的未读消息数量，请您稍后重试。','count_unread_messages',0,'2026-12-11 16:46:47','2026-12-11 16:46:47'),(55,22,'user','帮我查一下图书馆有没有《算法导论》这本书，能借几本？',NULL,0,'2026-12-11 16:49:26','2026-12-11 16:49:26'),(56,22,'assistant','好的，经过查询，图书馆有《算法导论》这本书，共有5本，其中可借3本。','search_books',0,'2026-12-11 16:49:26','2026-12-11 16:49:26'),(57,23,'user','今天（2026-12-11）图书馆3楼还有空座位吗？',NULL,0,'2026-12-11 16:49:29','2026-12-11 16:49:29'),(58,23,'assistant','很抱歉，目前无法查询到图书馆3楼的空座位信息。您可以稍后再尝试查询，或者直接前往图书馆查看。','query_free_seats',0,'2026-12-11 16:49:29','2026-12-11 16:49:29'),(59,24,'user','帮我同时看看我的校园卡余额和今天有哪些课',NULL,0,'2026-12-11 16:49:36','2026-12-11 16:49:36'),(60,24,'assistant','您好，张三同学，您的校园卡余额为358.50元，目前状态正常。今天您有一节大学英语课，上课时间是第3-4节，地点在B203教室，由王老师授课。\n\n**行动建议：**\n1. 您可以前往校园卡充值页面进行充值，确保余额充足。\n2. 如果您需要查询更多课程信息，可以点击查看您的完整课表。','query_card_summary,query_today_courses',0,'2026-12-11 16:49:36','2026-12-11 16:49:36'),(61,25,'user','我今天一共有几节课？请把每节课的课程名、节次、教室都列出来',NULL,0,'2026-12-11 16:49:56','2026-12-11 16:49:56'),(62,25,'assistant','今天您有一节课，课程名是大学英语，节次为第3-4节，教室是B203。','query_today_courses',0,'2026-12-11 16:49:56','2026-12-11 16:49:56'),(63,26,'user','我今天的课表和校园卡余额分别是？',NULL,0,'2026-12-11 16:51:54','2026-12-11 16:51:54'),(64,26,'assistant','今天您的课程安排如下：\n- 课程名称：大学英语\n- 教室：B203\n- 上课时间：第3-4节\n\n校园卡余额为0.00元。请及时充值以确保正常使用。','query_today_courses,query_card_summary',0,'2026-12-11 16:51:54','2026-12-11 16:51:54'),(65,29,'user','???????????',NULL,0,'2026-12-11 20:03:03','2026-12-11 20:03:03'),(66,29,'assistant','您好！我是校园智慧生活App的AI校园助手，请问有什么可以帮助您的吗？','',0,'2026-12-11 20:03:03','2026-12-11 20:03:03'),(67,30,'user','????????',NULL,1,'2026-12-11 20:03:20','2026-12-11 20:07:28'),(68,30,'assistant','您好！我是校园智慧生活App的AI校园助手，请问有什么可以帮助您的吗？','',1,'2026-12-11 20:03:20','2026-12-11 20:07:28'),(69,31,'user','我本周有哪些课？',NULL,1,'2026-12-11 20:04:41','2026-12-11 20:07:28'),(70,31,'assistant','您本周的课程安排如下：\n\n- 周一：\n  - 软件工程，A101，1-2节，王老师\n  - 数据库原理，C402，5-6节，王老师\n\n- 周二：\n  - 计算机网络，A201，1-2节，王老师\n  - 操作系统，D407，5-6节，王老师\n\n- 周三：\n  - 软件测试技术，B203，3-4节，王老师\n  - 数据结构，C305，7-8节，王老师\n\n- 周四：\n  - 软件项目管理，B110，1-2节，王老师\n  - 编译原理，A301，7-8节，王老师\n\n- 周五：\n  - 大学英语，B203，3-4节，王老师\n\n请提前准备好相关教材和笔记，祝您学习顺利！','query_week_courses',1,'2026-12-11 20:04:41','2026-12-11 20:07:28'),(71,32,'user','我本周有哪些课？',NULL,0,'2026-12-11 21:31:47','2026-12-11 21:31:47'),(72,32,'assistant','您本周的课程安排如下：\n\n- 周一：\n  - 软件工程，A101教室，第1-2节\n  - 计算机组成原理，A305教室，第3-4节\n  - 数据库原理，C402教室，第5-6节\n\n- 周二：\n  - 数据结构，C305教室，第1-2节\n  - 计算机网络，A201教室，第1-2节\n  - 操作系统，D407教室，第5-6节\n\n- 周三：\n  - 操作系统，D407教室，第3-4节\n  - 软件测试技术，B203教室，第3-4节\n  - 数据结构，C305教室，第7-8节\n\n- 周四：\n  - 软件项目管理，B110教室，第1-2节\n  - 编译原理，A301教室，第7-8节\n\n- 周五：\n  - 大学英语，B203教室，第3-4节\n\n请合理安排时间，确保按时上课。','query_week_courses',0,'2026-12-11 21:31:47','2026-12-11 21:31:47'),(73,33,'user','我本周有哪些课？',NULL,0,'2026-12-12 13:29:16','2026-12-12 13:29:16'),(74,33,'assistant','您本周的课程安排如下：\n\n- 周一：\n  - 5-6节：数据库原理，地点：C402，教师：王老师\n\n- 周二：\n  - 1-2节：计算机网络，地点：A201，教师：王老师\n  - 3-4节：软件工程，地点：A101，教师：王老师\n  - 5-6节：操作系统，地点：D407，教师：王老师\n\n- 周三：\n  - 3-4节：软件测试技术，地点：B203，教师：王老师\n  - 7-8节：数据结构，地点：C305，教师：王老师\n\n- 周四：\n  - 1-2节：软件项目管理，地点：B110，教师：王老师\n  - 7-8节：编译原理，地点：A301，教师：王老师\n\n- 周五：\n  - 3-4节：大学英语，地点：B203，教师：王老师\n\n请注意上课时间和地点，确保准时参加。','query_week_courses',0,'2026-12-12 13:29:16','2026-12-12 13:29:16'),(75,34,'user','我本周有哪些课？',NULL,0,'2026-12-12 13:30:46','2026-12-12 13:30:46'),(76,34,'assistant','您本周的课程安排如下：\n\n- 周一：\n  - 5-6节：数据库原理，C402教室，王老师\n- 周二：\n  - 1-2节：计算机网络，A201教室，王老师\n  - 3-4节：软件工程，A101教室，王老师\n  - 5-6节：操作系统，D407教室，王老师\n- 周三：\n  - 3-4节：软件测试技术，B203教室，王老师\n  - 7-8节：数据结构，C305教室，王老师\n- 周四：\n  - 1-2节：软件项目管理，B110教室，王老师\n  - 7-8节：编译原理，A301教室，王老师\n- 周五：\n  - 3-4节：大学英语，B203教室，王老师\n\n请提前准备好相应的教材和笔记本，祝您学习顺利！','query_week_courses',0,'2026-12-12 13:30:46','2026-12-12 13:30:46'),(77,35,'user','我本周有哪些课？',NULL,0,'2026-12-12 14:29:00','2026-12-12 14:29:00'),(78,35,'assistant','您本周的课程安排如下：\n\n- 周一：\n  - 5-6节：数据库原理，C402，王老师\n- 周二：\n  - 1-2节：计算机网络，A201，王老师\n  - 3-4节：软件工程，A101，王老师\n  - 5-6节：操作系统，D407，王老师\n- 周三：\n  - 3-4节：软件测试技术，B203，王老师\n  - 7-8节：数据结构，C305，王老师\n- 周四：\n  - 1-2节：软件项目管理，B110，王老师\n  - 7-8节：编译原理，A301，王老师\n- 周五：\n  - 3-4节：大学英语，B203，王老师\n\n请提前做好准备，祝您学习顺利！','query_week_courses',0,'2026-12-12 14:29:00','2026-12-12 14:29:00'),(79,36,'user','今天我有课吗？',NULL,0,'2026-12-13 10:10:31','2026-12-13 10:10:31'),(80,36,'assistant','今天（2026年12月13日）您没有课程安排。如果您需要查看其他日期的课程安排，可以在App中查看您的课表。','query_today_courses',0,'2026-12-13 10:10:31','2026-12-13 10:10:31');
/*!40000 ALTER TABLE `chat_message` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `class_info`
--

DROP TABLE IF EXISTS `class_info`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `class_info` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `class_name` varchar(100) NOT NULL COMMENT '班级名称，如 2021级软件工程1班',
  `grade` varchar(50) NOT NULL COMMENT '年级，如 2021级',
  `major` varchar(100) NOT NULL COMMENT '专业',
  `college` varchar(100) DEFAULT NULL COMMENT '所属学院',
  `counselor` varchar(50) DEFAULT NULL COMMENT '辅导员姓名',
  `counselor_id` bigint DEFAULT NULL COMMENT '辅导员教师ID（teacher.id）',
  `remark` varchar(255) DEFAULT NULL COMMENT '备注',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删除 1-已删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_grade_major` (`grade`,`major`),
  KEY `idx_class_name` (`class_name`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='班级信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `class_info`
--

LOCK TABLES `class_info` WRITE;
/*!40000 ALTER TABLE `class_info` DISABLE KEYS */;
INSERT INTO `class_info` VALUES (1,'2021级软件工程','2021级','软件工程','计算机与软件工程学院','王老师',3,'由 grade+major 组合回填生成的初始班级',0,'2026-09-22 09:52:37','2026-12-10 21:41:40'),(2,'2021级计科1班','2021级','计算机科学与技术','计算机科学与技术学院','王老师',3,'由 grade+major 组合回填生成的初始班级',0,'2026-09-22 09:52:37','2026-12-10 21:41:40'),(6,'2021级人工智能','2021级','人工智能','人工智能学院','黄立新',12,'伴随 100 名学生批量导入（会话 #040）一并创建',0,'2026-09-23 00:06:00','2026-12-10 21:41:40'),(7,'2021级数据科学与大数据技术','2021级','数据科学与大数据技术','计算机与软件工程学院','李文轩',6,'伴随 100 名学生批量导入（会话 #040）一并创建',0,'2026-09-23 00:06:00','2026-12-10 21:41:40'),(8,'2021级网络工程','2021级','网络工程','计算机与软件工程学院','张建军',7,'伴随 100 名学生批量导入（会话 #040）一并创建',0,'2026-09-23 00:06:00','2026-12-10 21:41:40'),(9,'2021级信息安全','2021级','信息安全','网络空间安全学院','胡建平',19,'伴随 100 名学生批量导入（会话 #040）一并创建',0,'2026-09-23 00:06:00','2026-12-10 21:41:40'),(10,'2021级物联网工程','2021级','物联网工程','物联网工程学院','高丽娟',22,'伴随 100 名学生批量导入（会话 #040）一并创建',0,'2026-09-23 00:06:00','2026-12-10 21:41:40'),(11,'2021级数字媒体技术','2021级','数字媒体技术','数字媒体学院','谢子豪',24,'伴随 100 名学生批量导入（会话 #040）一并创建',0,'2026-09-23 00:06:00','2026-12-10 21:41:40');
/*!40000 ALTER TABLE `class_info` ENABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=513 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教室';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `classroom`
--

LOCK TABLES `classroom` WRITE;
/*!40000 ALTER TABLE `classroom` DISABLE KEYS */;
INSERT INTO `classroom` VALUES (1,'A101','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(2,'A102','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(3,'A103','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(4,'A104','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(5,'A105','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(6,'A106','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(7,'A107','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(8,'A108','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(9,'A109','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(10,'A110','教学楼1栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(11,'A201','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(12,'A202','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(13,'A203','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(14,'A204','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(15,'A205','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(16,'A206','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(17,'A207','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(18,'A208','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(19,'A209','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(20,'A210','教学楼1栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(21,'A301','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(22,'A302','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(23,'A303','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(24,'A304','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(25,'A305','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(26,'A306','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(27,'A307','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(28,'A308','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(29,'A309','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(30,'A310','教学楼1栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(31,'A401','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(32,'A402','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(33,'A403','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(34,'A404','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(35,'A405','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(36,'A406','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(37,'A407','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(38,'A408','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(39,'A409','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(40,'A410','教学楼1栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(41,'A501','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(42,'A502','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(43,'A503','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(44,'A504','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(45,'A505','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(46,'A506','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(47,'A507','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(48,'A508','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(49,'A509','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(50,'A510','教学楼1栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(51,'B101','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(52,'B102','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(53,'B103','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(54,'B104','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(55,'B105','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(56,'B106','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(57,'B107','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(58,'B108','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(59,'B109','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(60,'B110','教学楼2栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(61,'B201','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(62,'B202','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(63,'B203','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(64,'B204','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(65,'B205','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(66,'B206','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(67,'B207','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(68,'B208','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(69,'B209','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(70,'B210','教学楼2栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(71,'B301','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(72,'B302','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(73,'B303','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(74,'B304','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(75,'B305','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(76,'B306','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(77,'B307','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(78,'B308','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(79,'B309','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(80,'B310','教学楼2栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(81,'B401','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(82,'B402','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(83,'B403','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(84,'B404','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(85,'B405','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(86,'B406','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(87,'B407','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(88,'B408','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(89,'B409','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(90,'B410','教学楼2栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(91,'B501','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(92,'B502','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(93,'B503','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(94,'B504','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(95,'B505','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(96,'B506','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(97,'B507','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(98,'B508','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(99,'B509','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(100,'B510','教学楼2栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(101,'C101','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(102,'C102','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(103,'C103','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(104,'C104','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(105,'C105','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(106,'C106','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(107,'C107','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(108,'C108','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(109,'C109','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(110,'C110','教学楼3栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(111,'C201','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(112,'C202','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(113,'C203','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(114,'C204','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(115,'C205','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(116,'C206','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(117,'C207','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(118,'C208','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(119,'C209','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(120,'C210','教学楼3栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(121,'C301','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(122,'C302','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(123,'C303','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(124,'C304','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(125,'C305','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(126,'C306','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(127,'C307','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(128,'C308','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(129,'C309','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(130,'C310','教学楼3栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(131,'C401','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(132,'C402','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(133,'C403','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(134,'C404','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(135,'C405','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(136,'C406','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(137,'C407','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(138,'C408','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(139,'C409','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(140,'C410','教学楼3栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(141,'C501','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(142,'C502','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(143,'C503','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(144,'C504','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(145,'C505','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(146,'C506','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(147,'C507','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(148,'C508','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(149,'C509','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(150,'C510','教学楼3栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(151,'D101','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(152,'D102','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(153,'D103','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(154,'D104','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(155,'D105','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(156,'D106','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(157,'D107','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(158,'D108','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(159,'D109','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(160,'D110','教学楼4栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(161,'D201','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(162,'D202','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(163,'D203','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(164,'D204','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(165,'D205','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(166,'D206','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(167,'D207','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(168,'D208','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(169,'D209','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(170,'D210','教学楼4栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(171,'D301','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(172,'D302','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(173,'D303','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(174,'D304','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(175,'D305','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(176,'D306','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(177,'D307','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(178,'D308','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(179,'D309','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(180,'D310','教学楼4栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(181,'D401','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(182,'D402','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(183,'D403','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(184,'D404','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(185,'D405','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(186,'D406','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(187,'D407','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(188,'D408','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(189,'D409','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(190,'D410','教学楼4栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(191,'D501','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(192,'D502','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(193,'D503','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(194,'D504','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(195,'D505','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(196,'D506','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(197,'D507','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(198,'D508','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(199,'D509','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(200,'D510','教学楼4栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(201,'E101','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(202,'E102','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(203,'E103','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(204,'E104','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(205,'E105','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(206,'E106','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(207,'E107','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(208,'E108','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(209,'E109','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(210,'E110','教学楼5栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(211,'E201','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(212,'E202','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(213,'E203','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(214,'E204','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(215,'E205','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(216,'E206','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(217,'E207','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(218,'E208','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(219,'E209','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(220,'E210','教学楼5栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(221,'E301','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(222,'E302','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(223,'E303','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(224,'E304','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(225,'E305','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(226,'E306','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(227,'E307','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(228,'E308','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(229,'E309','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(230,'E310','教学楼5栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(231,'E401','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(232,'E402','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(233,'E403','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(234,'E404','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(235,'E405','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(236,'E406','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(237,'E407','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(238,'E408','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(239,'E409','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(240,'E410','教学楼5栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(241,'E501','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(242,'E502','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(243,'E503','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(244,'E504','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(245,'E505','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(246,'E506','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(247,'E507','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(248,'E508','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(249,'E509','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(250,'E510','教学楼5栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(251,'F101','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(252,'F102','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(253,'F103','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(254,'F104','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(255,'F105','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(256,'F106','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(257,'F107','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(258,'F108','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(259,'F109','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(260,'F110','教学楼6栋',1,60,'lecture',1,'2026-12-15 15:55:34'),(261,'F201','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(262,'F202','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(263,'F203','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(264,'F204','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(265,'F205','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(266,'F206','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(267,'F207','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(268,'F208','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(269,'F209','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(270,'F210','教学楼6栋',2,60,'lecture',1,'2026-12-15 15:55:34'),(271,'F301','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(272,'F302','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(273,'F303','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(274,'F304','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(275,'F305','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(276,'F306','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(277,'F307','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(278,'F308','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(279,'F309','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(280,'F310','教学楼6栋',3,60,'lecture',1,'2026-12-15 15:55:34'),(281,'F401','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(282,'F402','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(283,'F403','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(284,'F404','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(285,'F405','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(286,'F406','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(287,'F407','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(288,'F408','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(289,'F409','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(290,'F410','教学楼6栋',4,60,'lecture',1,'2026-12-15 15:55:34'),(291,'F501','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(292,'F502','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(293,'F503','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(294,'F504','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(295,'F505','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(296,'F506','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(297,'F507','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(298,'F508','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(299,'F509','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(300,'F510','教学楼6栋',5,60,'lecture',1,'2026-12-15 15:55:34'),(301,'G101','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(302,'G102','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(303,'G103','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(304,'G104','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(305,'G105','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(306,'G106','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(307,'G107','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(308,'G108','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(309,'G109','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(310,'G110','实验楼1栋',1,40,'lab',1,'2026-12-15 15:55:34'),(311,'G201','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(312,'G202','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(313,'G203','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(314,'G204','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(315,'G205','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(316,'G206','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(317,'G207','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(318,'G208','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(319,'G209','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(320,'G210','实验楼1栋',2,40,'lab',1,'2026-12-15 15:55:34'),(321,'G301','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(322,'G302','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(323,'G303','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(324,'G304','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(325,'G305','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(326,'G306','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(327,'G307','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(328,'G308','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(329,'G309','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(330,'G310','实验楼1栋',3,40,'lab',1,'2026-12-15 15:55:34'),(331,'G401','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(332,'G402','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(333,'G403','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(334,'G404','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(335,'G405','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(336,'G406','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(337,'G407','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(338,'G408','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(339,'G409','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(340,'G410','实验楼1栋',4,40,'lab',1,'2026-12-15 15:55:34'),(341,'G501','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(342,'G502','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(343,'G503','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(344,'G504','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(345,'G505','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(346,'G506','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(347,'G507','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(348,'G508','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(349,'G509','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(350,'G510','实验楼1栋',5,40,'lab',1,'2026-12-15 15:55:34'),(351,'H101','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(352,'H102','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(353,'H103','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(354,'H104','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(355,'H105','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(356,'H106','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(357,'H107','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(358,'H108','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(359,'H109','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(360,'H110','实验楼2栋',1,40,'lab',1,'2026-12-15 15:55:34'),(361,'H201','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(362,'H202','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(363,'H203','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(364,'H204','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(365,'H205','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(366,'H206','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(367,'H207','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(368,'H208','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(369,'H209','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(370,'H210','实验楼2栋',2,40,'lab',1,'2026-12-15 15:55:34'),(371,'H301','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(372,'H302','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(373,'H303','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(374,'H304','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(375,'H305','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(376,'H306','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(377,'H307','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(378,'H308','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(379,'H309','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(380,'H310','实验楼2栋',3,40,'lab',1,'2026-12-15 15:55:34'),(381,'H401','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(382,'H402','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(383,'H403','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(384,'H404','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(385,'H405','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(386,'H406','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(387,'H407','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(388,'H408','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(389,'H409','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(390,'H410','实验楼2栋',4,40,'lab',1,'2026-12-15 15:55:34'),(391,'H501','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(392,'H502','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(393,'H503','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(394,'H504','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(395,'H505','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(396,'H506','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(397,'H507','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(398,'H508','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(399,'H509','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34'),(400,'H510','实验楼2栋',5,40,'lab',1,'2026-12-15 15:55:34');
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
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='社团';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `club`
--

LOCK TABLES `club` WRITE;
/*!40000 ALTER TABLE `club` DISABLE KEYS */;
INSERT INTO `club` VALUES (6,'篮球社','体育健身','这个社长很懒，没有介绍',NULL,59,5,1,1,0,'2026-09-25 17:39:21','2026-09-25 17:39:21');
/*!40000 ALTER TABLE `club` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `club_creation_request`
--

DROP TABLE IF EXISTS `club_creation_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `club_creation_request` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `applicant_id` bigint NOT NULL COMMENT '申请人ID（student.id）',
  `club_name` varchar(100) NOT NULL COMMENT '拟成立社团名称',
  `category` varchar(50) DEFAULT NULL COMMENT '社团类别',
  `description` text COMMENT '社团简介',
  `logo` varchar(255) DEFAULT NULL COMMENT '社团Logo',
  `teacher_id` bigint NOT NULL COMMENT '指导教师ID（teacher.id）',
  `teacher_name` varchar(50) DEFAULT NULL COMMENT '指导教师姓名（冗余）',
  `reason` varchar(255) DEFAULT NULL COMMENT '申请理由',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
  `reviewer_id` bigint DEFAULT NULL COMMENT '审核人ID（admin.id）',
  `review_remark` varchar(255) DEFAULT NULL COMMENT '审核备注',
  `created_club_id` bigint DEFAULT NULL COMMENT '通过后成立的社团ID',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_applicant_id` (`applicant_id`),
  KEY `idx_status` (`status`),
  KEY `idx_teacher_id` (`teacher_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='社团创建申请';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `club_creation_request`
--

LOCK TABLES `club_creation_request` WRITE;
/*!40000 ALTER TABLE `club_creation_request` DISABLE KEYS */;
INSERT INTO `club_creation_request` VALUES (1,59,'篮球社','体育健身','这个社长很懒，没有介绍',NULL,5,'王明华','打篮球','approved',4,'',6,0,'2026-09-25 17:39:04','2026-09-25 17:39:04');
/*!40000 ALTER TABLE `club_creation_request` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `course_change_request`
--

DROP TABLE IF EXISTS `course_change_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `course_change_request` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `teacher_id` bigint NOT NULL COMMENT '申请教师ID（teacher.id）',
  `course_id` bigint NOT NULL COMMENT '授课课表ID（teacher_course.id）',
  `course_name` varchar(100) DEFAULT NULL COMMENT '课程名称（冗余，便于展示）',
  `old_day_of_week` int DEFAULT NULL COMMENT '原星期几：1-7',
  `old_start_section` int DEFAULT NULL COMMENT '原开始节次：1-12',
  `old_end_section` int DEFAULT NULL COMMENT '原结束节次：1-12',
  `old_classroom` varchar(100) DEFAULT NULL COMMENT '原教室',
  `new_day_of_week` int DEFAULT NULL COMMENT '新星期几：1-7',
  `new_start_section` int DEFAULT NULL COMMENT '新开始节次：1-12',
  `new_end_section` int DEFAULT NULL COMMENT '新结束节次：1-12',
  `new_classroom` varchar(100) DEFAULT NULL COMMENT '新教室',
  `reason` varchar(255) DEFAULT NULL COMMENT '申请理由',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
  `approver_id` bigint DEFAULT NULL COMMENT '审批人ID（admin.id）',
  `review_remark` varchar(255) DEFAULT NULL COMMENT '审批备注',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_teacher_id` (`teacher_id`),
  KEY `idx_course_id` (`course_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='调课申请表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course_change_request`
--

LOCK TABLES `course_change_request` WRITE;
/*!40000 ALTER TABLE `course_change_request` DISABLE KEYS */;
INSERT INTO `course_change_request` VALUES (1,3,44,'编译原理',4,7,8,'A301',5,7,8,'A301','无理由','rejected',1,'历史申请，管理员驳回',0,'2026-10-09 20:28:46','2026-12-11 21:13:15'),(2,3,37,'软件工程',1,1,2,'A101',2,3,4,'A101','教室设备检修','approved',4,'',0,'2026-12-12 13:08:24','2026-12-12 13:36:58'),(4,3,37,'软件工程',1,1,2,'A101',2,3,4,'A101','教室设备检修','pending',NULL,NULL,0,'2026-12-12 14:46:50','2026-12-12 14:46:50');
/*!40000 ALTER TABLE `course_change_request` ENABLE KEYS */;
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
-- Table structure for table `health_daily_record`
--

DROP TABLE IF EXISTS `health_daily_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `health_daily_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `record_date` date NOT NULL COMMENT '记录日期',
  `steps` int NOT NULL DEFAULT '0' COMMENT '步数',
  `sleep_minutes` int NOT NULL DEFAULT '0' COMMENT '睡眠时长（分钟）',
  `rest_heart_rate` int DEFAULT NULL COMMENT '静息心率（次/分）',
  `sport_minutes` int DEFAULT NULL COMMENT '运动时长（分钟）',
  `calories` int DEFAULT NULL COMMENT '消耗热量（千卡）',
  `data_source` varchar(20) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'manual' COMMENT '数据来源：manual/wearable/health_kit',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-正常 1-删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_health_user_date` (`user_id`,`record_date`),
  KEY `idx_health_user` (`user_id`,`record_date`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci COMMENT='每日健康生活数据';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `health_daily_record`
--

LOCK TABLES `health_daily_record` WRITE;
/*!40000 ALTER TABLE `health_daily_record` DISABLE KEYS */;
INSERT INTO `health_daily_record` VALUES (1,1,'2026-12-13',8092,493,73,55,2480,'wearable',0,'2026-12-13 11:58:15','2026-12-13 11:58:15'),(2,1,'2026-12-12',6381,554,69,73,2466,'wearable',0,'2026-12-13 11:58:15','2026-12-13 11:58:15'),(3,1,'2026-12-11',5243,357,81,0,2027,'wearable',0,'2026-12-13 11:58:15','2026-12-13 11:58:15'),(4,1,'2026-12-10',12757,447,75,0,2406,'wearable',0,'2026-12-13 11:58:15','2026-12-13 11:58:15'),(5,1,'2026-12-09',6009,384,72,0,1954,'wearable',0,'2026-12-13 11:58:15','2026-12-13 11:58:15'),(6,1,'2026-12-08',11214,439,75,0,2341,'wearable',0,'2026-12-13 11:58:15','2026-12-13 11:58:15'),(7,1,'2026-12-07',7401,472,79,38,2326,'wearable',0,'2026-12-13 11:58:15','2026-12-13 11:58:15'),(8,1,'2026-12-14',10599,419,72,0,2157,'wearable',0,'2026-12-14 21:40:13','2026-12-14 21:40:13');
/*!40000 ALTER TABLE `health_daily_record` ENABLE KEYS */;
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
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='资讯';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `news`
--

LOCK TABLES `news` WRITE;
/*!40000 ALTER TABLE `news` DISABLE KEYS */;
INSERT INTO `news` VALUES (1,'2026年春季学期开学典礼圆满举行','我校于3月1日隆重举行春季学期开学典礼，校长发表重要讲话。','春风送暖，万象更新。3月1日上午，我校2026年春季学期开学典礼在学校体育馆隆重举行。校长在致辞中回顾了过去一年学校取得的辉煌成就，并对新学期提出了殷切期望。全校师生代表共计2000余人参加了典礼。','campus',NULL,'校宣传部',1286,0,'2026-03-02 09:00:00',0,'2026-07-14 13:04:10','2026-09-28 03:21:21'),(2,'关于清明节放假安排的通知','根据国务院办公厅通知精神，现将清明节放假安排通知如下。','根据国务院办公厅通知精神，2026年清明节放假安排如下：4月4日至6日放假调休，共3天。请各部门做好值班安排，确保校园安全。','notice',NULL,'校办',2341,0,'2026-03-25 14:00:00',0,'2026-07-14 13:04:10','2026-09-23 00:38:38'),(3,'人工智能与未来教育学术报告会','我院将于近期举办人工智能与未来教育主题学术报告会，欢迎参加。','报告主题：人工智能与未来教育\n主讲人：王院士（清华大学）\n时间：2026年4月15日 14:00\n地点：信息楼报告厅\n\n报告将围绕人工智能技术在教育领域的最新应用展开，探讨未来教育的发展趋势。','academic',NULL,'计算机学院',860,0,'2026-04-10 10:00:00',0,'2026-07-14 13:04:10','2026-09-23 00:38:36'),(4,'2026届毕业生春季校园招聘会','我校将于4月20日举办2026届毕业生春季校园招聘会。','2026届毕业生春季校园招聘会将于4月20日在大学生活动中心举行，届时将有100余家知名企业参会，提供2000余个就业岗位。请毕业生提前准备简历，踊跃参加。','job',NULL,'就业指导中心',1569,0,'2026-04-12 16:00:00',0,'2026-07-14 13:04:10','2026-09-23 00:38:34'),(5,'图书馆开放时间调整通知','自5月1日起，图书馆开放时间调整为7:00-22:30。','为满足广大师生学习需求，自5月1日起，图书馆开放时间调整为7:00-22:30，周末正常开放。请相互转告。','notice',NULL,'图书馆',3431,0,'2026-04-28 09:30:00',0,'2026-07-14 13:04:10','2026-09-25 22:06:51'),(7,'放假','放假！！','一、放假时间\n9月25日（星期五）至10月7日（星期三）放假调休，共计13天。9月20日（星期日）、10月10日（星期六）上班。\n二、教学调课等安排\n9月20日（星期日）补上10月6日（星期二）的课，10月10日（星期六）补上10月7日（星期三）的课。','notice',NULL,'系统管理员',9,1,'2026-09-25 21:40:38',0,'2026-09-25 21:40:38','2026-11-13 10:57:19'),(8,'关于2026年寒假放假及返校安排的通知','寒假自2026年1月12日开始，2月28日返校报到，3月2日正式上课。','各学院、各部门：\n根据学校教学计划，2026年寒假安排如下：\n一、放假时间：2026年1月12日至2月27日。\n二、返校报到：2月28日至3月1日，学生凭校园卡返校住宿。\n三、正式上课：3月2日（第1教学周）。\n请同学们合理安排行程，离校前关闭宿舍水电，注意旅途安全。','notice',NULL,'系统管理员',2,1,'2026-12-11 08:30:00',0,'2026-12-11 21:14:26','2026-12-12 12:41:36'),(9,'第15教学周教学检查与期末考试安排说明','第15周开展课堂教学检查，第17周起进入期末考试周，考试安排以教务系统为准。','各教学单位：\n第15教学周（12月7日至12月11日）开展期中教学检查，重点检查课堂到课率与教学进度。\n期末考试周自第17周开始，具体场次与考场以教务系统发布为准。\n请任课教师按时提交课程考核方案，学生按班级课表参加考试。','academic',NULL,'系统管理员',0,1,'2026-12-10 15:00:00',0,'2026-12-11 21:14:26','2026-12-11 21:14:26'),(10,'2026年校园文化艺术节闭幕式圆满举行','历时两周的校园文化艺术节在校大学生活动中心闭幕，共吸引3000余名师生参与。','12月9日晚，2026年校园文化艺术节闭幕式在校大学生活动中心举行。\n本届艺术节共设置合唱、舞蹈、摄影、书法等12个展演单元，参与师生3000余人次。\n闭幕式上，校合唱团与各学院代表队带来了精彩演出，现场颁发了优秀组织奖与最佳表演奖。','campus',NULL,'系统管理员',0,1,'2026-12-09 19:20:00',0,'2026-12-11 21:14:26','2026-12-11 21:14:26'),(11,'2026届毕业生冬季双选会岗位信息发布','12月18日冬季双选会将在体育馆举行，首批86家企业、1200余个岗位已发布。','2026届毕业生冬季双选会定于12月18日9:00—15:00在体育馆举行。\n首批参会企业86家，提供软件开发、数据分析、智能制造等岗位1200余个。\n请毕业生提前在就业信息网投递简历，携带校园卡与学生证入场。','job',NULL,'系统管理员',0,1,'2026-12-08 10:00:00',0,'2026-12-11 21:14:26','2026-12-11 21:14:26'),(13,'关于2026年元旦放假安排的通知',NULL,'根据国务院办公厅通知，2026年元旦放假安排如下：1月1日至1月3日放假调休，共3天。1月4日（星期日）正常上班上课。请各学院提前做好教学安排与安全提示。','notice',NULL,'系统管理员',3,1,'2026-12-12 13:37:13',0,'2026-12-12 13:37:13','2026-12-13 10:10:04');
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
-- Table structure for table `student`
--

DROP TABLE IF EXISTS `student`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `student_id` varchar(20) NOT NULL COMMENT '学号',
  `password` varchar(100) NOT NULL COMMENT '密码（BCrypt 加密）',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  `college` varchar(100) DEFAULT NULL COMMENT '学院',
  `major` varchar(100) DEFAULT NULL COMMENT '专业',
  `grade` varchar(20) DEFAULT NULL COMMENT '年级',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像URL',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '账号状态：0-禁用 1-正常',
  `must_change_pwd` tinyint NOT NULL DEFAULT '0' COMMENT '首次登录需改密：0-否 1-是',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除：0-未删 1-已删',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `class_id` bigint DEFAULT NULL COMMENT '班级ID（class_info.id）',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_student_id` (`student_id`),
  KEY `idx_class_id` (`class_id`)
) ENGINE=InnoDB AUTO_INCREMENT=124 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student`
--

LOCK TABLES `student` WRITE;
/*!40000 ALTER TABLE `student` DISABLE KEYS */;
INSERT INTO `student` VALUES (1,'2021001001','$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','张三','软件工程','软件工程','2021级',NULL,'13900139000','test@update.local',1,0,0,'2026-07-14 13:04:10','2026-09-28 03:21:20',1),(2,'2021001002','$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','李四','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13800138001','lisi@campus.edu.cn',1,0,0,'2026-07-14 13:04:10','2026-09-22 09:52:37',2),(6,'2021001003','$2a$10$cwsPhIuPJ8QNW6DN1mE8NesdQD/IgUhZQNFzBHBRWyaL85kEuxaSS','王小明','计算机与软件工程学院','软件工程','2021级',NULL,'13800000003','2021001003@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(7,'2021001004','$2a$10$/NTCEwmveumNW9vvz12VluAlaN1m3PCvpDw4Dbti6olW6vV59O36e','李思远','计算机与软件工程学院','软件工程','2021级',NULL,'13800000004','2021001004@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(8,'2021001005','$2a$10$xEe0o8SuF2NQOo/ARswX6usjfzQA9.LDH3iRoqhEBpdvly0eFzdV2','张雨欣','计算机与软件工程学院','软件工程','2021级',NULL,'13800000005','2021001005@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(9,'2021001006','$2a$10$cHOxz0Dmfy3dO5kovjgDmexaOndnJEPXqocyjGH.r0EKEfSN4R2me','刘浩然','计算机与软件工程学院','软件工程','2021级',NULL,'13800000006','2021001006@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(10,'2021001007','$2a$10$VJ8NfGWv3yc49lx7K0X4eu90F1kgnVeUXea.rsIdu3bCWX105mtB6','陈嘉怡','计算机与软件工程学院','软件工程','2021级',NULL,'13800000007','2021001007@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(11,'2021001008','$2a$10$r14MXvW3GubYGk7Dnv3daeoUs7a.63Cuc92mFCAGKwHdZg49PrDOq','杨子墨','计算机与软件工程学院','软件工程','2021级',NULL,'13800000008','2021001008@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(12,'2021001009','$2a$10$W0WzaRHmu0iITMG7oe/eIepqUC2/5bbS7n.WZk8OmABrBVPMAoBHi','赵文博','计算机与软件工程学院','软件工程','2021级',NULL,'13800000009','2021001009@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(13,'2021001010','$2a$10$2X/ftYbKhyLDa0bC3QyijO3aMLdBolYBb7i6hh.t1NgyrpTzUdYwe','黄诗涵','计算机与软件工程学院','软件工程','2021级',NULL,'13800000010','2021001010@campus.edu.cn',1,1,0,'2026-09-21 23:36:04','2026-09-22 09:52:37',1),(14,'2021001011','$2a$10$gthFih4By4hOz3gJkEoqgeQeu37f7QDFsRU8rZPjxkSRgmd4zAOAW','周俊杰','计算机与软件工程学院','软件工程','2021级',NULL,'13800000011','2021001011@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(15,'2021001012','$2a$10$iV..cOyLE.JTR2nlQGp69OUSwtmaBEqDjr6KZhzS6mozyUOjbvBKC','吴佳琪','计算机与软件工程学院','软件工程','2021级',NULL,'13800000012','2021001012@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(16,'2021001013','$2a$10$2CummNsZKh2OD3a.aG6eve2rJ9iDEEybCru9wiHbyR7hlPimeUS2a','徐天宇','计算机与软件工程学院','软件工程','2021级',NULL,'13800000013','2021001013@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(17,'2021001014','$2a$10$9hWc9CAtmZmkcLaJ4PsDiuo0JlTWkWz7jLdhgUDKW0B848x779YSG','孙晓彤','计算机与软件工程学院','软件工程','2021级',NULL,'13800000014','2021001014@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(18,'2021001015','$2a$10$2TD00LqBcFlAdAMLF8QQV.fpLK4fYS.0QA6M7c2SK.Fb7XCk5N1cy','马一鸣','计算机与软件工程学院','软件工程','2021级',NULL,'13800000015','2021001015@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(19,'2021001016','$2a$10$xQgWEuYgnS0lq0/jjT8aweEYKX6Q2Ax5sufR92fJ48EDSWBOfgsCC','朱雅静','计算机与软件工程学院','软件工程','2021级',NULL,'13800000016','2021001016@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(20,'2021001017','$2a$10$Yj2FgcFPH0OquqLEkrnD8upEE3fevhjuoK9c2wsddk8eKNCiP5qLO','胡宸睿','计算机与软件工程学院','软件工程','2021级',NULL,'13800000017','2021001017@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(21,'2021001018','$2a$10$JV2Aa3o6yDv63wpfXLDNje.gaavERpjW3VYq5ViPlpxTTNz6kY0KO','郭若曦','计算机与软件工程学院','软件工程','2021级',NULL,'13800000018','2021001018@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 09:52:37',1),(22,'2021001019','$2a$10$EW4Zob/NynEdjWPYf8GmrOgxfl3qCtG3qfnk57rbKfxIHZo.dkeVe','林嘉豪','计算机与软件工程学院','软件工程','2021级',NULL,'13800000019','2021001019@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 10:12:38',1),(23,'2021001020','$2a$10$9.J54jMSSdXFRVDl9kjP4O/NENUES2LbaKtqI2Iw9LIter7J4ROU2','何欣怡','计算机与软件工程学院','软件工程','2021级',NULL,'13800000020','2021001020@campus.edu.cn',1,1,0,'2026-09-21 23:36:05','2026-09-22 10:12:38',1),(24,'2021001021','$2a$10$wX3cxEwSwYr2vHJyqkBwYOywWv6JdFaueV8JrUDCcQt6mTg33egfq','郑文博','计算机与软件工程学院','软件工程','2021级',NULL,'13801000021','2021001021@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-09-23 00:06:00',1),(25,'2021001022','$2a$10$s8ZPl7q55/6pcYk8o4XqH.DdFG1AwKKE7xu39uM699H6FRdmXnaV.','梁天宇','计算机与软件工程学院','软件工程','2021级',NULL,'13801000022','2021001022@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(26,'2021001023','$2a$10$Ne1gpS5US5nWKKgascbCKecD1Ye32kvNEhv1PrvB530VhPVTK4Daq','宋建国','计算机与软件工程学院','软件工程','2021级',NULL,'13801000023','2021001023@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(27,'2021001024','$2a$10$Qo1/pmxFR65mV3CiYnL5Xu4sdLRyRz3X5GlORqtPNK37ryzYqcZ.2','唐海燕','计算机与软件工程学院','软件工程','2021级',NULL,'13801000024','2021001024@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(28,'2021001025','$2a$10$IjAzxpVfMNJA6kCfYRMhkO7dSuAafwz1N954NrMxxDVIWaJ7ziYPK','许晓芸','计算机与软件工程学院','软件工程','2021级',NULL,'13801000025','2021001025@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(29,'2021001026','$2a$10$S7EyLRzBrHysrlfxUOm9Oeg7EoHpGERRoMDeL0wYaQwgS4ARzDdDq','韩昊天','计算机与软件工程学院','软件工程','2021级',NULL,'13801000026','2021001026@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(30,'2021001027','$2a$10$ac.K.OWAcv1pRvn6N9KJL.wT3bqYJOaix3Uf9qI4zRR6VkuaGfMEC','冯梓涵','计算机与软件工程学院','软件工程','2021级',NULL,'13801000027','2021001027@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(31,'2021001028','$2a$10$48k1C4cfjBJXSDh3vNolxeXhCDfDOTgFIel42lU7h.DoEtg2aYsGa','邓宸睿','计算机与软件工程学院','软件工程','2021级',NULL,'13801000028','2021001028@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(32,'2021001029','$2a$10$6r3rVDplX25wuGu.wOIe7eUmesPeW9Qf2C5aFDToq8zFipM4PLbRS','曹志强','计算机与软件工程学院','软件工程','2021级',NULL,'13801000029','2021001029@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(33,'2021001030','$2a$10$Z4cj3FzO3U/dhpVfNl3ACufyrreVStfSaKa2Xzl8mSDa/a4npogVm','彭国栋','计算机与软件工程学院','软件工程','2021级',NULL,'13801000030','2021001030@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(34,'2021001031','$2a$10$YNxyQV6zB9.fTlhb/I6J6O3lB1cgXJLODS1.J.6Vj//cWnf1U.uxm','曾梦琪','计算机与软件工程学院','软件工程','2021级',NULL,'13801000031','2021001031@campus.edu.cn',1,1,0,'2026-09-23 00:05:23','2026-09-23 00:06:00',1),(35,'2021001032','$2a$10$Phk0dMgwXCv7hvy1tzUUx.gsbLELJcSogOJOJAr6CwkLS2R3AgWw6','萧俊杰','计算机与软件工程学院','软件工程','2021级',NULL,'13801000032','2021001032@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',1),(36,'2021001033','$2a$10$YJX4JLhn7g97FAOQEbFsP.zSIxGGG0Wh7dnPvJnKwsiqkl3d2EBta','田若曦','计算机与软件工程学院','软件工程','2021级',NULL,'13801000033','2021001033@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',1),(37,'2021001034','$2a$10$dafdrWr4ZEgMNV1CWdud4Oj.oThEEvcUFX/.2zMltvo//jpNt7WXu','董思睿','计算机与软件工程学院','软件工程','2021级',NULL,'13801000034','2021001034@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',1),(38,'2021001035','$2a$10$.EX82Z5TFe/yVT5884NLieGkupE0GskTKV7yT4dPiQEUigFszbJxu','袁鹏飞','计算机与软件工程学院','软件工程','2021级',NULL,'13801000035','2021001035@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',1),(39,'2021001036','$2a$10$LJTJn/vb9z/9C9w/whad9eZ8HAjtuFTAD9NBC43ktLALDwHVA3RW.','潘慧敏','计算机与软件工程学院','软件工程','2021级',NULL,'13801000036','2021001036@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',1),(40,'2021001037','$2a$10$DoeimFTAMTg9zDINtub0T.mLyypXiXXFQfC79ukzIjIWrSmiOvmRW','蒋婉君','计算机与软件工程学院','软件工程','2021级',NULL,'13801000037','2021001037@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',1),(41,'2021001038','$2a$10$biCnd/sr8Rh0bWxBuXeMFeGZDDMIZFR1vySs7GH7bkfJZ8siCTfRa','蔡子墨','计算机与软件工程学院','软件工程','2021级',NULL,'13801000038','2021001038@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',1),(42,'2021002001','$2a$10$DGZqnPdEIr9o9Y/KTLGJmOZzSCCUSUyu2j/NPGzFA9seu0QDCw6O.','余欣怡','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000001','2021002001@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',2),(43,'2021002002','$2a$10$eadypbESK6QstKpmGaG0Qudv53QVsj0gkYkZiKmuI7YWY6Zan.yn.','于明华','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000002','2021002002@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',2),(44,'2021002003','$2a$10$Bzo5Fj3Wxn0RaItE5nz6/eDZSZBw8JxDmP1XTRUqEHbXcb7En2V2G','杜文轩','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000003','2021002003@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',2),(45,'2021002004','$2a$10$JfvM6xHWOfsLI/u01StEJ.E0rmBZIC3cusWQ5MXNHqZAVq5eCLTm6','叶建军','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000004','2021002004@campus.edu.cn',1,1,0,'2026-09-23 00:05:24','2026-09-23 00:06:00',2),(46,'2021002005','$2a$10$GO14ksYHy4JSgHmY697DIeyWjLPeMkBvRw6yHJbrupDy8TdaM3tmC','程雅雯','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000005','2021002005@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(47,'2021002006','$2a$10$qVeX2S4cHUrKhNd9fG.HWuacYTztBH8PENrKrF9B78mMQm/za5lNq','魏佳怡','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000006','2021002006@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(48,'2021002007','$2a$10$x/mHAupU3FBxbT.rNmmWSubgguxt5u9gLAP7CC78Vr7/WqeAVQYdS','苏晓彤','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000007','2021002007@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(49,'2021002008','$2a$10$zCNHiv29JT8NwPsoBHc47eY5XjBQM5ekfZ92hTtBoaylsoUh.6khy','吕晓东','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000008','2021002008@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(50,'2021002009','$2a$10$H/qu2xc4rQnUwyytYNSpie/WqbzVPML5yuOcvyFzpZpCNouKH8dZe','丁立新','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000009','2021002009@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(51,'2021002010','$2a$10$AwCfrCuGZlxt5Y2R.HAqyeT1TCQvmjk1pN7DQW9FcReMClDxfD64C','任振宇','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000010','2021002010@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(52,'2021002011','$2a$10$BNegVWMIYlO6zX6H2TssyOVM/7Q5HMkuig0csh/ff75EtF7sP7Dse','沈雨桐','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000011','2021002011@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(53,'2021002012','$2a$10$k3czcWgosH9iyRpLP0S0pOoLH49dPwAuNPTgPqvVUaEruX73C/X3C','王一鸣','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000012','2021002012@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(54,'2021002013','$2a$10$xZQ5qWbTeH91CZ0mtAVHqeOKPEB2k.7SiKeF86Prym6pvDNQyVc0O','李浩然','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000013','2021002013@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(55,'2021002014','$2a$10$jN9EKJLw7oCzeSs4ZA.sPeLH30km9RgdVo4YkD/wet2HJEHYD0vbu','张春霞','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000014','2021002014@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(56,'2021002015','$2a$10$jDBVkdvtQm6tEFYgB/JXLuthcM7YNpG/ZeVCPJQLFjrNmSqrwqdJu','刘晓峰','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000015','2021002015@campus.edu.cn',1,1,0,'2026-09-23 00:05:25','2026-09-23 00:06:00',2),(57,'2021002016','$2a$10$zrGoF46qW3pHLEWxRuK4SOiIc9QbmURu0acKgJ252nOjGVJd82.66','陈建平','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000016','2021002016@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',2),(58,'2021002017','$2a$10$ClexmDopLlPvNzpyJjQ67eYqV.ArnbV5HDoy9JK1qR0QZADDcS49S','杨诗涵','计算机科学与技术学院','计算机科学与技术','2021级',NULL,'13802000017','2021002017@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',2),(59,'2021002018','$2a$10$8yk7NSzmCq8qbCNvs6fpW.5Ss64UUnrR.qg23pBeqLlsty/sIrI0m','赵嘉豪','计算机科学与技术学院','计算机科学与技术','2021级','/uploads/avatar/av_s59_20260925164029ac7b.jpg','13802000018','2021002018@campus.edu.cn',1,0,0,'2026-09-23 00:05:26','2026-09-25 16:40:29',2),(60,'2021003001','$2a$10$iSCvV4VJuureBvOmrhGFHOmHrLhV20Xp1norDSjcmuRiEIVlQDoDG','黄宇轩','人工智能学院','人工智能','2021级',NULL,'13803000001','2021003001@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',6),(61,'2021003002','$2a$10$nIhlQAy.Y8ZRLOCxCOIqQe.lnKNCHXOmJHHRqNz2UVk3d0p./8Idq','周丽娟','人工智能学院','人工智能','2021级',NULL,'13803000002','2021003002@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',6),(62,'2021003003','$2a$10$UbEVB4d43YpuvJzunUdmBOQ5hGzxukXokT7T5yAYGV2Bg41.JlJr2','吴庆华','人工智能学院','人工智能','2021级',NULL,'13803000003','2021003003@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',6),(63,'2021003004','$2a$10$Ghyu9YBtY6nGAuYaE89zkOzFACNOLGQd3nU.UguwHkOjVcPYJ6OSi','徐子豪','人工智能学院','人工智能','2021级',NULL,'13803000004','2021003004@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',6),(64,'2021003005','$2a$10$TFchuTn7SDzk3uvKggEW..ICqdX0PUml1.oWrwovYtzy.bzHeuaWK','孙文博','人工智能学院','人工智能','2021级',NULL,'13803000005','2021003005@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',6),(65,'2021003006','$2a$10$Aq0U5uhTxWJ7rMAjwiTwmuV1gILI46veZr/paO8OfS.j9oiCDVCNi','马天宇','人工智能学院','人工智能','2021级',NULL,'13803000006','2021003006@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',6),(66,'2021003007','$2a$10$QdeQ4lKTopHaF/hQ.aK0i.kcmlQzUtefnCTBU7xi6rYZlPfeSIrLm','朱建国','人工智能学院','人工智能','2021级',NULL,'13803000007','2021003007@campus.edu.cn',1,1,0,'2026-09-23 00:05:26','2026-09-23 00:06:00',6),(67,'2021003008','$2a$10$6T/2B1Nk1c.khFO2ZmjYPeg0xKX3iXatGE1UDhTRRL0eI1ScRgxBa','胡海燕','人工智能学院','人工智能','2021级',NULL,'13803000008','2021003008@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',6),(68,'2021003009','$2a$10$7y38dZqhn6SwZFHEIfRYI.YRRkBmrtEtMq3rQeNPDk2eNkbabgWBK','郭晓芸','人工智能学院','人工智能','2021级',NULL,'13803000009','2021003009@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',6),(69,'2021003010','$2a$10$/sAgJMUvZMotZ7q9uw4M0OXSoXz1vXBsLyYb2xtMA2cPPPwnoFC9C','林昊天','人工智能学院','人工智能','2021级',NULL,'13803000010','2021003010@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',6),(70,'2021003011','$2a$10$C1lSKI3hm0oK1x0JQJTaOOkilKHiBPic5jsO0UhqCSu0Uur4FCzsC','何梓涵','人工智能学院','人工智能','2021级',NULL,'13803000011','2021003011@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',6),(71,'2021003012','$2a$10$XQZkLHsmh85dwn6doajxCe/.Sqj6QLszyYe9z6hlYNNpupsLU7RFa','高宸睿','人工智能学院','人工智能','2021级',NULL,'13803000012','2021003012@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',6),(72,'2021003013','$2a$10$pIGm4A0m8imlEIUSLGW5MuheTf.FjUCiyrKAwq7l.xSUXegTjmULe','罗志强','人工智能学院','人工智能','2021级',NULL,'13803000013','2021003013@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',6),(73,'2021003014','$2a$10$dwKzPJPVdnfY.bjzcqxayepvNTLV7szoJGH2ePRdPTy0L/f6Fsjxa','谢国栋','人工智能学院','人工智能','2021级',NULL,'13803000014','2021003014@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',6),(74,'2021004001','$2a$10$AI5cUQ04a2kIISUBXcHtQuyqdc1nSiOqCl/R1xJaIoMdmMkMdZaBG','郑梦琪','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000001','2021004001@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',7),(75,'2021004002','$2a$10$Y0ujL8w673U5BB7GbH7sTuZiwqnEIbocg5AiGLjjHqK5UmO/dPzke','梁俊杰','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000002','2021004002@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',7),(76,'2021004003','$2a$10$iJq8HAak6C1HhEl1/i98GOTabD0Qa9Fn4KF4gke/ilw0TOLQeaDY6','宋若曦','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000003','2021004003@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',7),(77,'2021004004','$2a$10$GCGkRk.dTRvWzOecl4KlI.MwjWTDtiQEdGM90/ksABtPcXAJC9/y6','唐思睿','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000004','2021004004@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',7),(78,'2021004005','$2a$10$q4fMJPPTMHBzO3laDiknm.STu48kDyLqSNTduCd3Ekk1XbY5M7z7a','许鹏飞','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000005','2021004005@campus.edu.cn',1,1,0,'2026-09-23 00:05:27','2026-09-23 00:06:00',7),(79,'2021004006','$2a$10$4YhMzpfvzSj2xV5xPhwOrug9rUo0r3qdA59mrXyyk1EiauD2BMYqW','韩慧敏','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000006','2021004006@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(80,'2021004007','$2a$10$b9Ur01X53QcJ1HclON.P.uQOVGF73zIJhKqdNTdm9tTsLzk5Vhjay','冯婉君','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000007','2021004007@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(81,'2021004008','$2a$10$r.bc1OvnbWxErmz8MUxXuuIYvsNEXojwm.1MMdE.2og9zmAII1hxe','邓子墨','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000008','2021004008@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(82,'2021004009','$2a$10$CisThGPXwg4U2xst4jZ0j.OFy6AcpBjkoCmkyQLn8SGdH8vLHaE/S','曹欣怡','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000009','2021004009@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(83,'2021004010','$2a$10$mfVnbt8qBu.1Ekxi5eD/WOLI2aGt9ieCniOqT11RPc.RL5vGpm1dC','彭明华','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000010','2021004010@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(84,'2021004011','$2a$10$xSSpTrgfOHSTqLfYwaCrPuq60nt9Y60.ysKHwal1JiNukbYbIAQpa','曾文轩','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000011','2021004011@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(85,'2021004012','$2a$10$92ehfhkNUE9KGQ.dbHT.EeC4WU3sgIz7.TuA5a1/d2Cswhue9IXe2','萧建军','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000012','2021004012@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(86,'2021004013','$2a$10$S1dKccF78192ARI3Vbzty.2J6mfYG/vHqTj.onWrbYAwgDyvDcP3e','田雅雯','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000013','2021004013@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(87,'2021004014','$2a$10$B/WNIBxCYcFHfOVJHz0Ub.4GiykZM1FnH6jSuGB7lm1698LJVyWny','董佳怡','计算机与软件工程学院','数据科学与大数据技术','2021级',NULL,'13804000014','2021004014@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',7),(88,'2021005001','$2a$10$2ZiA3poTjGdgzUzWbGuP0eEwKUXuJsihw.TEmJhO67zcK8p8kOGMO','袁晓彤','计算机与软件工程学院','网络工程','2021级',NULL,'13805000001','2021005001@campus.edu.cn',1,1,0,'2026-09-23 00:05:28','2026-09-23 00:06:00',8),(89,'2021005002','$2a$10$B9Pidf/uxJ/1vzou6D7I4ORerpCQV4VjU7K/reRfmrTLr3ZBX.Igu','潘晓东','计算机与软件工程学院','网络工程','2021级',NULL,'13805000002','2021005002@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(90,'2021005003','$2a$10$ZTIVXsn9k7EGccK37uyU3e6J4fDQFNcyDVxfCthU4t6.d/uvKhhpW','蒋立新','计算机与软件工程学院','网络工程','2021级',NULL,'13805000003','2021005003@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(91,'2021005004','$2a$10$N.Jpc3qUMKJrweg9xFeFb.XczRtv3ABv9EebwckB95PsqK/w8OdIq','蔡振宇','计算机与软件工程学院','网络工程','2021级',NULL,'13805000004','2021005004@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(92,'2021005005','$2a$10$Gjt4KNo4BLCaOp2bWiKlCOfubyRY6Ph5UZB8juwVNKZ2LWR7ywe0q','余雨桐','计算机与软件工程学院','网络工程','2021级',NULL,'13805000005','2021005005@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(93,'2021005006','$2a$10$Yn0pwON5U33Kzi187X5BpO1zU6hupis7k.NbFX8I1VwDs0vP22L.W','于一鸣','计算机与软件工程学院','网络工程','2021级',NULL,'13805000006','2021005006@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(94,'2021005007','$2a$10$kzDcS9g8oFBxOXydyxiMwuhNAX/oF2qlh7tM.9He1NvCZyzfn67ru','杜浩然','计算机与软件工程学院','网络工程','2021级',NULL,'13805000007','2021005007@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(95,'2021005008','$2a$10$olgKZT7NpcaBmqGfKW6KVud6C0XfjyvGGQD5qxj6FNtVhVVlE0v72','叶春霞','计算机与软件工程学院','网络工程','2021级',NULL,'13805000008','2021005008@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(96,'2021005009','$2a$10$tbDY5VJmQwHWvPvXjsnzjezNHiJb96xNxFxVgL4eLOUA3b420zXcm','程晓峰','计算机与软件工程学院','网络工程','2021级',NULL,'13805000009','2021005009@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(97,'2021005010','$2a$10$YfOS7FVQ15e16zh5GcXXsODmOYfntX34JuK5/jL9HKCcOxOpBZD8e','魏建平','计算机与软件工程学院','网络工程','2021级',NULL,'13805000010','2021005010@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(98,'2021005011','$2a$10$cZct2Q5p.oRgOW.5YpKKWu28VIwqiSEPnm663IOYHqUJVXCdz9BEu','苏诗涵','计算机与软件工程学院','网络工程','2021级',NULL,'13805000011','2021005011@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(99,'2021005012','$2a$10$tpyXZ.F1bMPpGJEnFuaUFe9Kdv04HlMY4/8kqM1KOFcVKrzVlBfk.','吕嘉豪','计算机与软件工程学院','网络工程','2021级',NULL,'13805000012','2021005012@campus.edu.cn',1,1,0,'2026-09-23 00:05:29','2026-09-23 00:06:00',8),(100,'2021006001','$2a$10$hazBshMptDhHDC/BQMtg5OvKWBRJ6F24pSYTPvoZtiyZwmVajq.o.','丁宇轩','网络空间安全学院','信息安全','2021级',NULL,'13806000001','2021006001@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(101,'2021006002','$2a$10$b.w7aSe4c2f9amgWKu1yAeaxBglgJa2xJwU.iWmqwcfkHTVbrVzLy','任丽娟','网络空间安全学院','信息安全','2021级',NULL,'13806000002','2021006002@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(102,'2021006003','$2a$10$1Do7Ibx7dDXgQNON5wNqoO4jnFGsddS/9D5Otn8Rw5PLlB9ZM9cl2','沈庆华','网络空间安全学院','信息安全','2021级',NULL,'13806000003','2021006003@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(103,'2021006004','$2a$10$XJmlY4jKQosDq17EiSt.ee3XQzaAoaJtW2Y.45DEUEChfb9yCg6Yi','王子豪','网络空间安全学院','信息安全','2021级',NULL,'13806000004','2021006004@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(104,'2021006005','$2a$10$ozS64SEVu.SK9WpwCcAZV.YLmMu8Bq.KxLl0piA/mUhF8EhJ8rZRe','李文博','网络空间安全学院','信息安全','2021级',NULL,'13806000005','2021006005@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(105,'2021006006','$2a$10$Q8UjiGNYxn54EYpT7c0V2.z9vlpreJKxcinylMQZeXFo7t46Vfbt6','张天宇','网络空间安全学院','信息安全','2021级',NULL,'13806000006','2021006006@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(106,'2021006007','$2a$10$CqPi7zgpGVCiXaSkFoKREOi/CX4wkNRJ39OEn/b1QO/l0Oss4NvQO','刘建国','网络空间安全学院','信息安全','2021级',NULL,'13806000007','2021006007@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(107,'2021006008','$2a$10$FLbyiQ8tDZ94gUQFK/9lzOP8bBOU1.puZzzi6GyjJi.wCaDAnO9LG','陈海燕','网络空间安全学院','信息安全','2021级',NULL,'13806000008','2021006008@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(108,'2021006009','$2a$10$cDnAKdpi.pSTbYsBnIWBueiOkhfbpFWsTp4Y04kZ5usdbvriNnFJG','杨晓芸','网络空间安全学院','信息安全','2021级',NULL,'13806000009','2021006009@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(109,'2021006010','$2a$10$HtaKx66o1.Iik04xVLvd9ueODnGk5FMNYmbGJChG0VXaKeBuCvu9m','赵昊天','网络空间安全学院','信息安全','2021级',NULL,'13806000010','2021006010@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(110,'2021006011','$2a$10$suOFU4eUbdj.5Lo2tob8FenVyL2VRnTdoMCGO2Atti/AjsR4gzIv2','黄梓涵','网络空间安全学院','信息安全','2021级',NULL,'13806000011','2021006011@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(111,'2021006012','$2a$10$O16mwhwQ.2uqPEPRMDYuXuTbUPr/O.GZITQcTf0DCfbOCv6sIAlLO','周宸睿','网络空间安全学院','信息安全','2021级',NULL,'13806000012','2021006012@campus.edu.cn',1,1,0,'2026-09-23 00:05:30','2026-09-23 00:06:00',9),(112,'2021007001','$2a$10$BRnhJexi9k1fa9tIS.A6SuT32fROcR2lgXGIuP030tBdr7XH9p4pm','吴志强','物联网工程学院','物联网工程','2021级',NULL,'13807000001','2021007001@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',10),(113,'2021007002','$2a$10$suqfO7A/HBObBJhv3LemQ.o.N/M5l9.s0p6hAn641UkaltHzpIZr.','徐国栋','物联网工程学院','物联网工程','2021级',NULL,'13807000002','2021007002@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',10),(114,'2021007003','$2a$10$RFFTnQHhZk9sHZ3FidY7PuAnFTWTL21R0Lrbn6s.codxvPOkLS9DW','孙梦琪','物联网工程学院','物联网工程','2021级',NULL,'13807000003','2021007003@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',10),(115,'2021007004','$2a$10$Ig5UKl4.HsAmuFGxoJZCheN.7MTE5ZrKuYzgrhRKaN5puwlb.DmYK','马俊杰','物联网工程学院','物联网工程','2021级',NULL,'13807000004','2021007004@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',10),(116,'2021007005','$2a$10$Pj7QVDZHRGsFOuZlGLnFsekogAABbch6zqlGD3MkIA3IsuOtlZlBe','朱若曦','物联网工程学院','物联网工程','2021级',NULL,'13807000005','2021007005@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',10),(117,'2021007006','$2a$10$g2UxVq9cGCXMbG.ZCJM4/uZ.rvB8m3vRtro/3KXq24ymQFCTunVUS','胡思睿','物联网工程学院','物联网工程','2021级',NULL,'13807000006','2021007006@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',10),(118,'2021008001','$2a$10$gOF2x4VgnMS/v8qnN1Dbv.dF3E2z3d1DJd.LW14lQVTM2a/2T.m5C','郭鹏飞','数字媒体学院','数字媒体技术','2021级',NULL,'13808000001','2021008001@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',11),(119,'2021008002','$2a$10$jxw2O0nfLio10eE5CNRfG.RxFbx.jRhqhGK2n4gEMhiDbuHCiZ0Ma','林慧敏','数字媒体学院','数字媒体技术','2021级',NULL,'13808000002','2021008002@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',11),(120,'2021008003','$2a$10$TLkZQVJokdRsQeuzK.QgJOZ.0oaJc8TCjL38kXVqjE/GQVW0U4BBu','何婉君','数字媒体学院','数字媒体技术','2021级',NULL,'13808000003','2021008003@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',11),(121,'2021008004','$2a$10$opCu35UeJk.ZDDDo/ZfMTu5ag.vi.EnNKxgnCvgj57P0c4m/ARzjK','高子墨','数字媒体学院','数字媒体技术','2021级',NULL,'13808000004','2021008004@campus.edu.cn',1,1,0,'2026-09-23 00:05:31','2026-09-23 00:06:00',11),(122,'2021008005','$2a$10$k64vmwmPWE3t8UoOpkTx7Omj5.OlfJrsk8YUq6wZb3lvjiG3lCpX6','罗欣怡','数字媒体学院','数字媒体技术','2021级',NULL,'13808000005','2021008005@campus.edu.cn',1,1,0,'2026-09-23 00:05:32','2026-09-23 00:06:00',11),(123,'2021008006','$2a$10$giIPTE9Tl/Iz9IRFaub0QeN5FY6B1T1STa0MstFK9XYWNaPGXQ0fy','谢明华','数字媒体学院','数字媒体技术','2021级',NULL,'13808000006','2021008006@campus.edu.cn',1,1,0,'2026-09-23 00:05:32','2026-09-23 00:06:00',11);
/*!40000 ALTER TABLE `student` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_activity_registration`
--

DROP TABLE IF EXISTS `student_activity_registration`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_activity_registration` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `activity_id` bigint NOT NULL COMMENT '活动ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `status` varchar(20) NOT NULL DEFAULT 'registered' COMMENT '状态：registered/checked_in/canceled',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `check_in_time` datetime DEFAULT NULL COMMENT '签到时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_activity_user` (`activity_id`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生活动报名';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_activity_registration`
--

LOCK TABLES `student_activity_registration` WRITE;
/*!40000 ALTER TABLE `student_activity_registration` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_activity_registration` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_attendance`
--

DROP TABLE IF EXISTS `student_attendance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_attendance` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `attend_date` date NOT NULL COMMENT '考勤日期',
  `status` varchar(20) NOT NULL COMMENT '状态：present/late/absent/leave',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `sign_method` varchar(20) DEFAULT NULL COMMENT '签到方式：gps/qrcode/gesture',
  `sign_time` datetime DEFAULT NULL COMMENT '签到时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_course_date` (`course_id`,`attend_date`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生考勤记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_attendance`
--

LOCK TABLES `student_attendance` WRITE;
/*!40000 ALTER TABLE `student_attendance` DISABLE KEYS */;
INSERT INTO `student_attendance` VALUES (1,1,1,'2026-07-14','present',0,'gps','2026-07-14 07:55:00','2026-07-23 18:05:52'),(2,1,2,'2026-07-14','absent',0,NULL,NULL,'2026-07-23 18:05:52'),(3,2,1,'2026-07-14','late',0,'qrcode','2026-07-14 08:15:00','2026-07-23 18:05:52'),(4,2,2,'2026-07-14','present',0,'gps','2026-07-14 07:50:00','2026-07-23 18:05:52'),(5,3,1,'2026-07-15','present',0,'gesture','2026-07-15 07:58:00','2026-07-23 18:05:52'),(6,3,2,'2026-07-15','leave',0,NULL,NULL,'2026-07-23 18:05:52'),(7,4,1,'2026-07-15','present',0,'gps','2026-07-15 08:00:00','2026-07-23 18:05:52'),(8,5,1,'2026-07-16','absent',0,NULL,NULL,'2026-07-23 18:05:52'),(9,5,2,'2026-07-16','present',0,'qrcode','2026-07-16 07:52:00','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `student_attendance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_borrow_record`
--

DROP TABLE IF EXISTS `student_borrow_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_borrow_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `book_id` bigint NOT NULL COMMENT '图书ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `borrow_time` datetime NOT NULL COMMENT '借阅时间',
  `due_time` datetime NOT NULL COMMENT '应还时间',
  `return_time` datetime DEFAULT NULL COMMENT '实际归还时间',
  `status` varchar(20) NOT NULL DEFAULT 'borrowing' COMMENT '状态：borrowing/returned/overdue',
  `renew_count` int NOT NULL DEFAULT '0' COMMENT '续借次数',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_book_id` (`book_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生借阅记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_borrow_record`
--

LOCK TABLES `student_borrow_record` WRITE;
/*!40000 ALTER TABLE `student_borrow_record` DISABLE KEYS */;
INSERT INTO `student_borrow_record` VALUES (1,1,1,'2026-06-01 10:00:00','2026-07-01 10:00:00','2026-06-28 15:30:00','returned',0,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,3,1,'2026-07-10 09:00:00','2026-08-10 09:00:00',NULL,'borrowing',1,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,4,2,'2026-06-15 14:00:00','2026-07-15 14:00:00','2026-07-12 16:00:00','returned',0,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,7,2,'2026-07-01 11:00:00','2026-08-01 11:00:00',NULL,'borrowing',0,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,2,1,'2026-05-01 08:00:00','2026-06-01 08:00:00',NULL,'overdue',2,0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `student_borrow_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_campus_card`
--

DROP TABLE IF EXISTS `student_campus_card`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_campus_card` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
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
) ENGINE=InnoDB AUTO_INCREMENT=124 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生校园卡';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_campus_card`
--

LOCK TABLES `student_campus_card` WRITE;
/*!40000 ALTER TABLE `student_campus_card` DISABLE KEYS */;
INSERT INTO `student_campus_card` VALUES (1,1,'62284800101234567890',508.50,'张三','normal',0,'2026-07-14 13:04:10','2026-12-12 14:32:05'),(2,2,'62284800101234567891',156.80,'李四','normal',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(6,6,'62280000000000000006',0.00,'王小明','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(7,7,'62280000000000000007',0.00,'李思远','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(8,8,'62280000000000000008',0.00,'张雨欣','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(9,9,'62280000000000000009',0.00,'刘浩然','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(10,10,'62280000000000000010',0.00,'陈嘉怡','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(11,11,'62280000000000000011',0.00,'杨子墨','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(12,12,'62280000000000000012',0.00,'赵文博','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(13,13,'62280000000000000013',0.00,'黄诗涵','inactive',0,'2026-09-21 23:36:04','2026-09-21 23:36:04'),(14,14,'62280000000000000014',0.00,'周俊杰','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(15,15,'62280000000000000015',0.00,'吴佳琪','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(16,16,'62280000000000000016',0.00,'徐天宇','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(17,17,'62280000000000000017',0.00,'孙晓彤','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(18,18,'62280000000000000018',0.00,'马一鸣','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(19,19,'62280000000000000019',0.00,'朱雅静','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(20,20,'62280000000000000020',0.00,'胡宸睿','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(21,21,'62280000000000000021',0.00,'郭若曦','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(22,22,'62280000000000000022',0.00,'林嘉豪','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(23,23,'62280000000000000023',0.00,'何欣怡','inactive',0,'2026-09-21 23:36:05','2026-09-21 23:36:05'),(24,24,'62280000000000000024',0.00,'郑文博','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(25,25,'62280000000000000025',0.00,'梁天宇','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(26,26,'62280000000000000026',0.00,'宋建国','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(27,27,'62280000000000000027',0.00,'唐海燕','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(28,28,'62280000000000000028',0.00,'许晓芸','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(29,29,'62280000000000000029',0.00,'韩昊天','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(30,30,'62280000000000000030',0.00,'冯梓涵','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(31,31,'62280000000000000031',0.00,'邓宸睿','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(32,32,'62280000000000000032',0.00,'曹志强','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(33,33,'62280000000000000033',0.00,'彭国栋','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(34,34,'62280000000000000034',0.00,'曾梦琪','inactive',0,'2026-09-23 00:05:23','2026-09-23 00:05:23'),(35,35,'62280000000000000035',0.00,'萧俊杰','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(36,36,'62280000000000000036',0.00,'田若曦','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(37,37,'62280000000000000037',0.00,'董思睿','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(38,38,'62280000000000000038',0.00,'袁鹏飞','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(39,39,'62280000000000000039',0.00,'潘慧敏','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(40,40,'62280000000000000040',0.00,'蒋婉君','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(41,41,'62280000000000000041',0.00,'蔡子墨','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(42,42,'62280000000000000042',0.00,'余欣怡','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(43,43,'62280000000000000043',0.00,'于明华','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(44,44,'62280000000000000044',0.00,'杜文轩','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(45,45,'62280000000000000045',0.00,'叶建军','inactive',0,'2026-09-23 00:05:24','2026-09-23 00:05:24'),(46,46,'62280000000000000046',0.00,'程雅雯','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(47,47,'62280000000000000047',0.00,'魏佳怡','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(48,48,'62280000000000000048',0.00,'苏晓彤','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(49,49,'62280000000000000049',0.00,'吕晓东','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(50,50,'62280000000000000050',0.00,'丁立新','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(51,51,'62280000000000000051',0.00,'任振宇','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(52,52,'62280000000000000052',0.00,'沈雨桐','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(53,53,'62280000000000000053',0.00,'王一鸣','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(54,54,'62280000000000000054',0.00,'李浩然','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(55,55,'62280000000000000055',0.00,'张春霞','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(56,56,'62280000000000000056',0.00,'刘晓峰','inactive',0,'2026-09-23 00:05:25','2026-09-23 00:05:25'),(57,57,'62280000000000000057',0.00,'陈建平','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(58,58,'62280000000000000058',0.00,'杨诗涵','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(59,59,'62280000000000000059',510.00,'赵嘉豪','normal',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(60,60,'62280000000000000060',0.00,'黄宇轩','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(61,61,'62280000000000000061',0.00,'周丽娟','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(62,62,'62280000000000000062',0.00,'吴庆华','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(63,63,'62280000000000000063',0.00,'徐子豪','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(64,64,'62280000000000000064',0.00,'孙文博','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(65,65,'62280000000000000065',0.00,'马天宇','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(66,66,'62280000000000000066',0.00,'朱建国','inactive',0,'2026-09-23 00:05:26','2026-09-23 00:05:26'),(67,67,'62280000000000000067',0.00,'胡海燕','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(68,68,'62280000000000000068',0.00,'郭晓芸','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(69,69,'62280000000000000069',0.00,'林昊天','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(70,70,'62280000000000000070',0.00,'何梓涵','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(71,71,'62280000000000000071',0.00,'高宸睿','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(72,72,'62280000000000000072',0.00,'罗志强','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(73,73,'62280000000000000073',0.00,'谢国栋','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(74,74,'62280000000000000074',0.00,'郑梦琪','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(75,75,'62280000000000000075',0.00,'梁俊杰','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(76,76,'62280000000000000076',0.00,'宋若曦','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(77,77,'62280000000000000077',0.00,'唐思睿','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(78,78,'62280000000000000078',0.00,'许鹏飞','inactive',0,'2026-09-23 00:05:27','2026-09-23 00:05:27'),(79,79,'62280000000000000079',0.00,'韩慧敏','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(80,80,'62280000000000000080',0.00,'冯婉君','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(81,81,'62280000000000000081',0.00,'邓子墨','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(82,82,'62280000000000000082',0.00,'曹欣怡','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(83,83,'62280000000000000083',0.00,'彭明华','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(84,84,'62280000000000000084',0.00,'曾文轩','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(85,85,'62280000000000000085',0.00,'萧建军','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(86,86,'62280000000000000086',0.00,'田雅雯','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(87,87,'62280000000000000087',0.00,'董佳怡','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(88,88,'62280000000000000088',0.00,'袁晓彤','inactive',0,'2026-09-23 00:05:28','2026-09-23 00:05:28'),(89,89,'62280000000000000089',0.00,'潘晓东','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(90,90,'62280000000000000090',0.00,'蒋立新','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(91,91,'62280000000000000091',0.00,'蔡振宇','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(92,92,'62280000000000000092',0.00,'余雨桐','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(93,93,'62280000000000000093',0.00,'于一鸣','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(94,94,'62280000000000000094',0.00,'杜浩然','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(95,95,'62280000000000000095',0.00,'叶春霞','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(96,96,'62280000000000000096',0.00,'程晓峰','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(97,97,'62280000000000000097',0.00,'魏建平','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(98,98,'62280000000000000098',0.00,'苏诗涵','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(99,99,'62280000000000000099',0.00,'吕嘉豪','inactive',0,'2026-09-23 00:05:29','2026-09-23 00:05:29'),(100,100,'62280000000000000100',0.00,'丁宇轩','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(101,101,'62280000000000000101',0.00,'任丽娟','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(102,102,'62280000000000000102',0.00,'沈庆华','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(103,103,'62280000000000000103',0.00,'王子豪','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(104,104,'62280000000000000104',0.00,'李文博','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(105,105,'62280000000000000105',0.00,'张天宇','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(106,106,'62280000000000000106',0.00,'刘建国','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(107,107,'62280000000000000107',0.00,'陈海燕','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(108,108,'62280000000000000108',0.00,'杨晓芸','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(109,109,'62280000000000000109',0.00,'赵昊天','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(110,110,'62280000000000000110',0.00,'黄梓涵','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(111,111,'62280000000000000111',0.00,'周宸睿','inactive',0,'2026-09-23 00:05:30','2026-09-23 00:05:30'),(112,112,'62280000000000000112',0.00,'吴志强','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(113,113,'62280000000000000113',0.00,'徐国栋','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(114,114,'62280000000000000114',0.00,'孙梦琪','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(115,115,'62280000000000000115',0.00,'马俊杰','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(116,116,'62280000000000000116',0.00,'朱若曦','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(117,117,'62280000000000000117',0.00,'胡思睿','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(118,118,'62280000000000000118',0.00,'郭鹏飞','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(119,119,'62280000000000000119',0.00,'林慧敏','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(120,120,'62280000000000000120',0.00,'何婉君','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(121,121,'62280000000000000121',0.00,'高子墨','inactive',0,'2026-09-23 00:05:31','2026-09-23 00:05:31'),(122,122,'62280000000000000122',0.00,'罗欣怡','inactive',0,'2026-09-23 00:05:32','2026-09-23 00:05:32'),(123,123,'62280000000000000123',0.00,'谢明华','inactive',0,'2026-09-23 00:05:32','2026-09-23 00:05:32');
/*!40000 ALTER TABLE `student_campus_card` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_card_record`
--

DROP TABLE IF EXISTS `student_card_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_card_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `card_id` bigint NOT NULL COMMENT '校园卡ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `amount` decimal(10,2) NOT NULL COMMENT '金额（正为充值，负为消费）',
  `type` varchar(10) NOT NULL COMMENT '类型：recharge/consume',
  `location` varchar(100) DEFAULT NULL COMMENT '地点',
  `description` varchar(255) DEFAULT NULL COMMENT '描述',
  `record_time` datetime NOT NULL COMMENT '记录时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_card_id` (`card_id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生校园卡消费记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_card_record`
--

LOCK TABLES `student_card_record` WRITE;
/*!40000 ALTER TABLE `student_card_record` DISABLE KEYS */;
INSERT INTO `student_card_record` VALUES (1,1,1,50.00,'recharge','线上充值','微信充值','2026-07-01 10:00:00',0,'2026-07-14 13:04:10'),(2,1,1,-12.50,'consume','第一食堂','午餐','2026-07-10 12:30:00',0,'2026-07-14 13:04:10'),(3,1,1,-8.00,'consume','第二食堂','晚餐','2026-07-10 18:15:00',0,'2026-07-14 13:04:10'),(4,1,1,-3.50,'consume','校园超市','饮料','2026-07-11 14:20:00',0,'2026-07-14 13:04:10'),(5,1,1,100.00,'recharge','线上充值','支付宝充值','2026-07-12 09:00:00',0,'2026-07-14 13:04:10'),(6,1,1,-15.00,'consume','图书馆咖啡厅','咖啡','2026-07-13 15:00:00',0,'2026-07-14 13:04:10'),(7,1,1,-6.00,'consume','第一食堂','早餐','2026-07-14 07:30:00',0,'2026-07-14 13:04:10'),(8,1,1,100.00,'recharge','线上充值','校园卡充值','2026-09-22 23:36:58',0,'2026-09-22 23:36:58'),(9,59,59,500.00,'recharge','线上充值','校园卡充值','2026-09-23 11:40:44',0,'2026-09-23 11:40:44'),(10,59,59,10.00,'recharge','线上充值','校园卡充值','2026-09-23 11:49:59',0,'2026-09-23 11:49:59'),(11,1,1,100.00,'recharge','线上充值','校园卡充值','2026-12-11 21:46:15',0,'2026-12-11 21:46:15'),(16,1,1,100.00,'recharge','线上充值','校园卡充值','2026-12-12 14:33:38',0,'2026-12-12 14:33:38'),(17,1,1,50.00,'recharge','线上充值','校园卡充值','2026-12-13 10:14:48',0,'2026-12-13 10:14:48');
/*!40000 ALTER TABLE `student_card_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_club_member`
--

DROP TABLE IF EXISTS `student_club_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_club_member` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `club_id` bigint NOT NULL COMMENT '社团ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `role` varchar(20) NOT NULL DEFAULT 'member' COMMENT '角色：leader/member',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `join_time` datetime DEFAULT NULL COMMENT '加入时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_club_user` (`club_id`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生社团成员';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_club_member`
--

LOCK TABLES `student_club_member` WRITE;
/*!40000 ALTER TABLE `student_club_member` DISABLE KEYS */;
INSERT INTO `student_club_member` VALUES (7,6,59,'president','approved',0,'2026-09-25 17:39:21','2026-09-25 17:39:21','2026-09-25 17:39:21'),(9,6,1,'member','pending',0,NULL,'2026-12-12 12:57:42','2026-12-12 12:57:42');
/*!40000 ALTER TABLE `student_club_member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_course`
--

DROP TABLE IF EXISTS `student_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_course` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_ref_id` bigint DEFAULT NULL COMMENT '对应授课课表ID（teacher_course.id）',
  `user_id` bigint NOT NULL COMMENT '学生ID',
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
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=70 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生课表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_course`
--

LOCK TABLES `student_course` WRITE;
/*!40000 ALTER TABLE `student_course` DISABLE KEYS */;
INSERT INTO `student_course` VALUES (1,NULL,1,'高等数学','王教授','A101',1,1,2,1,16,'#1890FF',4.0,'必修',1,'2026-07-14 13:04:10','2026-09-21 22:32:05'),(2,NULL,1,'大学英语','李老师','B203',2,3,4,1,16,'#52C41A',3.0,'必修',1,'2026-07-14 13:04:10','2026-09-21 22:32:05'),(3,NULL,1,'数据结构','张教授','C305',3,5,6,1,18,'#FAAD14',3.5,'专业必修',1,'2026-07-14 13:04:10','2026-09-21 22:32:05'),(4,NULL,1,'操作系统','刘教授','D407',4,7,8,1,18,'#722ED1',3.5,'专业必修',1,'2026-07-14 13:04:10','2026-09-21 22:32:05'),(5,NULL,1,'计算机网络','陈教授','A201',5,1,2,1,16,'#EB2F96',3.0,'专业必修',1,'2026-07-14 13:04:10','2026-09-21 22:32:05'),(6,NULL,1,'软件工程','赵教授','B110',1,5,6,1,18,'#13C2C2',3.0,'专业必修',1,'2026-07-14 13:04:10','2026-09-21 22:32:05'),(7,NULL,1,'数据库原理','孙教授','C402',3,1,2,1,16,'#FA8C16',3.0,'专业必修',1,'2026-07-14 13:04:10','2026-09-21 22:32:05'),(53,34,2,'计算机组成原理','王老师','A305',1,1,2,1,16,'#1890FF',4.0,'专业必修',0,'2026-09-21 22:26:34','2026-12-10 21:41:40'),(54,NULL,2,'离散数学','李教授','C201',1,3,4,1,16,'#13C2C2',4.0,'专业必修',0,'2026-09-21 22:26:34','2026-09-21 22:26:34'),(55,35,2,'数据结构','王老师','C305',2,1,2,1,18,'#52C41A',3.5,'专业必修',0,'2026-09-21 22:26:34','2026-12-10 21:41:40'),(56,NULL,2,'概率论与数理统计','刘老师','B104',2,5,6,1,16,'#FA8C16',3.0,'公共必修',0,'2026-09-21 22:26:34','2026-09-21 22:26:34'),(57,36,2,'操作系统','王老师','D407',3,3,4,1,18,'#FAAD14',3.5,'专业必修',0,'2026-09-21 22:26:34','2026-12-10 21:41:40'),(58,NULL,2,'计算机网络','陈老师','A201',4,1,2,1,16,'#722ED1',3.0,'专业必修',0,'2026-09-21 22:26:34','2026-09-21 22:26:34'),(59,NULL,2,'大学英语','赵老师','B203',4,5,6,1,16,'#EB2F96',3.0,'公共必修',0,'2026-09-21 22:26:34','2026-09-21 22:26:34'),(60,NULL,2,'马克思主义基本原理','孙老师','B501',5,3,4,1,16,'#2F54EB',3.0,'公共必修',0,'2026-09-21 22:26:34','2026-09-21 22:26:34'),(61,37,1,'软件工程','王老师','A101',2,3,4,1,16,'#1890FF',3.0,'专业必修',0,'2026-09-21 22:32:06','2026-12-12 13:22:32'),(62,38,1,'数据库原理','王老师','C402',1,5,6,1,16,'#13C2C2',3.0,'专业必修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40'),(63,39,1,'计算机网络','王老师','A201',2,1,2,1,16,'#52C41A',3.0,'专业必修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40'),(64,40,1,'操作系统','王老师','D407',2,5,6,1,18,'#FA8C16',3.5,'专业必修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40'),(65,41,1,'软件测试技术','王老师','B203',3,3,4,1,16,'#FAAD14',2.5,'专业选修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40'),(66,42,1,'数据结构','王老师','C305',3,7,8,1,18,'#722ED1',3.5,'专业必修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40'),(67,43,1,'软件项目管理','王老师','B110',4,1,2,1,16,'#EB2F96',2.0,'专业必修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40'),(68,44,1,'编译原理','王老师','A301',4,7,8,1,18,'#A0D911',3.0,'专业必修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40'),(69,45,1,'大学英语','王老师','B203',5,3,4,1,16,'#2F54EB',3.0,'公共必修',0,'2026-09-21 22:32:06','2026-12-10 21:41:40');
/*!40000 ALTER TABLE `student_course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_exam_seat`
--

DROP TABLE IF EXISTS `student_exam_seat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_exam_seat` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `exam_id` bigint NOT NULL COMMENT '考试ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `seat_no` varchar(20) DEFAULT NULL COMMENT '座位号',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_exam_user` (`exam_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生考试座位';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_exam_seat`
--

LOCK TABLES `student_exam_seat` WRITE;
/*!40000 ALTER TABLE `student_exam_seat` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_exam_seat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_feedback`
--

DROP TABLE IF EXISTS `student_feedback`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_feedback` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `type` varchar(20) NOT NULL COMMENT '类型：bug/suggestion/other',
  `content` text NOT NULL COMMENT '反馈内容',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系方式',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/processing/resolved',
  `reply` text COMMENT '回复内容',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生意见反馈';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_feedback`
--

LOCK TABLES `student_feedback` WRITE;
/*!40000 ALTER TABLE `student_feedback` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_feedback` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_grade`
--

DROP TABLE IF EXISTS `student_grade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_grade` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `course_name` varchar(100) NOT NULL COMMENT '课程名称',
  `course_code` varchar(30) DEFAULT NULL COMMENT '课程代码',
  `course_type` varchar(20) DEFAULT 'required' COMMENT '课程类型：required-必修/elective-选修',
  `semester` varchar(20) NOT NULL COMMENT '学期：如 2025-2026-1',
  `score` decimal(5,2) DEFAULT NULL COMMENT '成绩',
  `gpa` decimal(3,2) DEFAULT NULL COMMENT '绩点',
  `credit` decimal(3,1) DEFAULT NULL COMMENT '学分',
  `rank` int DEFAULT NULL COMMENT '班级排名',
  `status` varchar(20) NOT NULL DEFAULT 'normal' COMMENT '状态：normal/failed/makeup',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生成绩';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_grade`
--

LOCK TABLES `student_grade` WRITE;
/*!40000 ALTER TABLE `student_grade` DISABLE KEYS */;
INSERT INTO `student_grade` VALUES (1,1,'数据结构','CS2024','required','2025-2026-1',92.00,4.00,4.0,3,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(2,1,'计算机网络','CS3105','required','2025-2026-1',88.00,3.70,3.0,5,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(3,1,'操作系统','CS3201','required','2025-2026-1',85.00,3.30,4.0,8,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(4,1,'数据库原理','CS3210','required','2025-2026-1',78.00,2.70,3.5,12,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(5,1,'软件工程','SE3001','required','2025-2026-1',95.00,4.00,3.0,1,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(6,1,'人工智能导论','AI2001','elective','2025-2026-1',76.00,2.30,2.0,15,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(7,1,'大学英语(四)','EN2104','required','2025-2026-1',82.00,3.00,2.0,9,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(8,1,'高等数学(上)','MA1101','required','2024-2025-2',90.00,4.00,5.0,4,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(9,1,'线性代数','MA1201','required','2024-2025-2',87.00,3.70,3.0,6,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(10,1,'C语言程序设计','CS1001','required','2024-2025-2',91.00,4.00,4.0,2,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(11,1,'大学物理','PH1101','required','2024-2025-2',79.00,2.70,4.0,11,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(12,1,'影视鉴赏','AR1002','elective','2024-2025-2',88.00,3.70,1.5,5,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(13,2,'数据结构','CS2024','required','2025-2026-1',84.00,3.30,4.0,9,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(14,2,'计算机网络','CS3105','required','2025-2026-1',80.00,3.00,3.0,14,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(15,2,'软件工程','SE3001','required','2025-2026-1',90.00,4.00,3.0,3,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(16,2,'高等数学(上)','MA1101','required','2024-2025-2',72.00,2.00,5.0,20,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(17,2,'C语言程序设计','CS1001','required','2024-2025-2',86.00,3.70,4.0,7,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05'),(18,2,'创新创业实践','EB2001','elective','2024-2025-2',92.00,4.00,2.0,2,'normal','2026-09-28 03:19:05','2026-09-28 03:19:05');
/*!40000 ALTER TABLE `student_grade` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_homework_submission`
--

DROP TABLE IF EXISTS `student_homework_submission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_homework_submission` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `homework_id` bigint NOT NULL COMMENT '作业ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `content` text COMMENT '文字内容',
  `file_url` varchar(255) DEFAULT NULL COMMENT '文件URL',
  `submit_time` datetime DEFAULT NULL COMMENT '提交时间',
  `score` decimal(5,2) DEFAULT NULL COMMENT '得分',
  `comment` text COMMENT '教师评语',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/submitted/graded',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_homework_user` (`homework_id`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生作业提交';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_homework_submission`
--

LOCK TABLES `student_homework_submission` WRITE;
/*!40000 ALTER TABLE `student_homework_submission` DISABLE KEYS */;
INSERT INTO `student_homework_submission` VALUES (1,1,1,'已完成所有习题，详见附件。','/homework/1_1.pdf','2026-07-18 16:30:00',92.00,'解题思路清晰，步骤完整，个别计算需注意精度。','graded',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,2,1,'The Importance of Lifelong Learning\n\nIn today\'s rapidly changing world...',NULL,'2026-07-20 20:15:00',NULL,NULL,'submitted',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,3,1,'双向链表实现代码见附件。','/homework/3_1.zip','2026-07-17 10:00:00',88.00,'功能实现完整，代码风格良好，建议增加异常处理。','graded',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,4,2,'进程调度算法综述论文。','/homework/4_2.pdf','2026-07-24 18:00:00',NULL,NULL,'submitted',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,5,2,'聊天室程序源码见附件。','/homework/5_2.zip','2026-07-20 22:00:00',NULL,NULL,'pending',0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `student_homework_submission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_leave_application`
--

DROP TABLE IF EXISTS `student_leave_application`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_leave_application` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `course_id` bigint DEFAULT NULL COMMENT '课程ID',
  `course_name` varchar(100) DEFAULT NULL COMMENT '课程名称',
  `type` varchar(20) NOT NULL COMMENT '请假类型：personal/sick/official',
  `start_date` date NOT NULL COMMENT '开始日期',
  `end_date` date NOT NULL COMMENT '结束日期',
  `duration` int DEFAULT NULL COMMENT '请假天数',
  `reason` text NOT NULL COMMENT '请假原因',
  `attachment` varchar(255) DEFAULT NULL COMMENT '证明材料URL',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
  `review_remark` varchar(255) DEFAULT NULL COMMENT '审批备注',
  `teacher_id` bigint DEFAULT NULL COMMENT '审批教师ID（辅导员）',
  `counselor_id` bigint DEFAULT NULL COMMENT '辅导员教师ID（teacher.id）',
  `course_teacher_id` bigint DEFAULT NULL COMMENT '课程授课教师ID（teacher.id）',
  `approve_time` datetime DEFAULT NULL COMMENT '审批时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生请假申请';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_leave_application`
--

LOCK TABLES `student_leave_application` WRITE;
/*!40000 ALTER TABLE `student_leave_application` DISABLE KEYS */;
INSERT INTO `student_leave_application` VALUES (1,1,4,NULL,'sick','2026-07-15','2026-07-15',1,'感冒发烧，需要去医院就诊。','/leave_proof/1_1.jpg','approved',NULL,1,3,NULL,'2026-07-15 07:30:00',0,'2026-07-23 18:05:52','2026-12-10 21:41:40'),(2,2,5,NULL,'personal','2026-07-18','2026-07-19',2,'家中有事，需要回家处理。',NULL,'approved','',3,3,NULL,NULL,0,'2026-07-23 18:05:52','2026-12-10 21:41:40'),(3,1,2,NULL,'official','2026-07-20','2026-07-20',1,'代表学校参加省级大学生计算机竞赛。','/leave_proof/1_2.pdf','approved',NULL,1,3,NULL,'2026-07-19 16:00:00',0,'2026-07-23 18:05:52','2026-12-10 21:41:40'),(6,1,69,'大学英语','personal','2026-12-12','2026-12-12',1,'参加学科竞赛',NULL,'approved','',3,3,3,NULL,0,'2026-12-12 14:28:21','2026-12-12 14:28:21'),(7,1,69,'大学英语','personal','2026-12-12','2026-12-12',1,'参加学科竞赛',NULL,'approved','',3,3,3,NULL,0,'2026-12-12 14:52:06','2026-12-12 14:52:06');
/*!40000 ALTER TABLE `student_leave_application` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_login_device`
--

DROP TABLE IF EXISTS `student_login_device`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_login_device` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `device_name` varchar(100) DEFAULT NULL COMMENT '设备名称',
  `device_type` varchar(20) DEFAULT NULL COMMENT '设备类型',
  `login_ip` varchar(50) DEFAULT NULL COMMENT '登录IP',
  `login_time` datetime NOT NULL COMMENT '登录时间',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-已下线 1-在线',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生登录设备记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_login_device`
--

LOCK TABLES `student_login_device` WRITE;
/*!40000 ALTER TABLE `student_login_device` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_login_device` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_lost_found`
--

DROP TABLE IF EXISTS `student_lost_found`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_lost_found` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `type` varchar(10) NOT NULL COMMENT '类型：lost/found',
  `title` varchar(100) NOT NULL COMMENT '标题',
  `description` text COMMENT '描述',
  `location` varchar(200) DEFAULT NULL COMMENT '地点',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系方式',
  `category` varchar(30) DEFAULT NULL COMMENT '分类',
  `images` text COMMENT '图片URL，逗号分隔',
  `status` varchar(10) NOT NULL DEFAULT 'active' COMMENT '状态：active/completed',
  `event_time` datetime DEFAULT NULL COMMENT '事件发生时间',
  `publish_time` datetime NOT NULL COMMENT '发布时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生失物招领';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_lost_found`
--

LOCK TABLES `student_lost_found` WRITE;
/*!40000 ALTER TABLE `student_lost_found` DISABLE KEYS */;
INSERT INTO `student_lost_found` VALUES (1,1,'lost','丢失一张校园卡','在第一食堂附近丢失一张校园卡，卡号尾号6789，请拾到者联系，必有重谢！','第一食堂','13800138000','证件',NULL,'completed','2026-07-12 12:00:00','2026-07-12 14:00:00',1,'2026-07-14 13:04:10','2026-09-19 21:16:34'),(2,2,'found','拾到黑色钱包','在图书馆三楼自习室拾到一个黑色钱包，内有身份证和若干现金，请失主联系认领。','图书馆三楼','13800138001','其他',NULL,'active','2026-07-13 10:00:00','2026-07-13 11:00:00',0,'2026-07-14 13:04:10','2026-07-14 13:04:10'),(3,1,'lost','丢失黑色雨伞','7月10日下午在教学楼A栋到食堂的路上丢失一把黑色雨伞，长柄的。','教学楼A栋','13800138000','其他',NULL,'active','2026-07-10 16:00:00','2026-07-10 18:00:00',1,'2026-07-14 13:04:10','2026-09-19 21:16:36'),(4,2,'found','拾到蓝牙耳机','在操场跑步道旁拾到一只白色蓝牙耳机，airpods款式。','操场','13800138001','电子产品',NULL,'active','2026-07-11 07:00:00','2026-07-11 09:00:00',0,'2026-07-14 13:04:10','2026-07-14 13:04:10');
/*!40000 ALTER TABLE `student_lost_found` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_message`
--

DROP TABLE IF EXISTS `student_message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_message` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '接收学生ID',
  `sender_id` bigint DEFAULT NULL COMMENT '发送人ID',
  `sender_type` varchar(20) DEFAULT NULL COMMENT '发送人类型：SYSTEM/STUDENT/TEACHER',
  `type` varchar(30) NOT NULL COMMENT '类型：system/business/comment/like/private',
  `title` varchar(100) DEFAULT NULL COMMENT '标题',
  `content` text NOT NULL COMMENT '内容',
  `ref_type` varchar(30) DEFAULT NULL COMMENT '关联类型',
  `ref_id` bigint DEFAULT NULL COMMENT '关联ID',
  `is_read` tinyint NOT NULL DEFAULT '0' COMMENT '是否已读：0-未读 1-已读',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `read_time` datetime DEFAULT NULL COMMENT '阅读时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_read` (`user_id`,`is_read`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生消息';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_message`
--

LOCK TABLES `student_message` WRITE;
/*!40000 ALTER TABLE `student_message` DISABLE KEYS */;
INSERT INTO `student_message` VALUES (1,1,NULL,'SYSTEM','system','欢迎使用智慧校园','欢迎加入智慧校园，祝您使用愉快！',NULL,NULL,1,0,'2026-03-01 10:00:00','2026-07-23 18:05:52'),(2,1,2,'STUDENT','private','关于作业的问题','你好，请问数据结构作业的第三题怎么做？',NULL,NULL,1,0,'2026-07-15 14:00:00','2026-07-23 18:05:52'),(3,1,NULL,'SYSTEM','business','借阅即将到期提醒','您借阅的《代码整洁之道》将于7月20日到期，请及时归还或续借。','book',3,0,0,NULL,'2026-07-23 18:05:52'),(4,2,1,'STUDENT','private','周末一起吃饭吗','周末有空吗？一起去食堂吃饭讨论一下作业？',NULL,NULL,1,0,'2026-07-16 12:00:00','2026-07-23 18:05:52'),(5,2,NULL,'SYSTEM','system','缴费通知','您的学费缴纳截止日期为8月31日，请按时缴纳。','payment',1,0,0,NULL,'2026-07-23 18:05:52'),(6,1,NULL,'SYSTEM','business','活动报名成功','恭喜您成功报名\"摄影外拍活动\"，请按时参加。','activity',3,1,0,'2026-07-17 09:00:00','2026-07-23 18:05:52'),(7,1,NULL,'SYSTEM','comment','你的作业被批改了','您提交的高等数学作业已被批改，得分92分。','homework_submission',1,1,0,'2026-07-19 10:00:00','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `student_message` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_message_setting`
--

DROP TABLE IF EXISTS `student_message_setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_message_setting` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `msg_type` varchar(30) NOT NULL COMMENT '消息类型',
  `push_enabled` tinyint NOT NULL DEFAULT '1' COMMENT '是否推送：0-关 1-开',
  `dnd_start` time DEFAULT NULL COMMENT '免打扰开始时间',
  `dnd_end` time DEFAULT NULL COMMENT '免打扰结束时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_type` (`user_id`,`msg_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生消息推送设置';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_message_setting`
--

LOCK TABLES `student_message_setting` WRITE;
/*!40000 ALTER TABLE `student_message_setting` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_message_setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_news_comment`
--

DROP TABLE IF EXISTS `student_news_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_news_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `news_id` bigint NOT NULL COMMENT '资讯ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `content` text NOT NULL COMMENT '评论内容',
  `parent_id` bigint DEFAULT NULL COMMENT '父评论ID',
  `like_count` int NOT NULL DEFAULT '0' COMMENT '点赞数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-隐藏 1-正常',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_news_id` (`news_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生资讯评论';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_news_comment`
--

LOCK TABLES `student_news_comment` WRITE;
/*!40000 ALTER TABLE `student_news_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_news_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_news_favorite`
--

DROP TABLE IF EXISTS `student_news_favorite`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_news_favorite` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `news_id` bigint NOT NULL COMMENT '资讯ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_news_user` (`news_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生资讯收藏';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_news_favorite`
--

LOCK TABLES `student_news_favorite` WRITE;
/*!40000 ALTER TABLE `student_news_favorite` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_news_favorite` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_payment`
--

DROP TABLE IF EXISTS `student_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_payment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `payment_no` varchar(50) NOT NULL COMMENT '缴费单号',
  `type` varchar(30) NOT NULL COMMENT '类型：tuition/dormitory/textbook/other',
  `description` varchar(255) DEFAULT NULL COMMENT '缴费描述',
  `amount` decimal(10,2) NOT NULL COMMENT '缴费金额',
  `payment_method` varchar(20) DEFAULT NULL COMMENT '支付方式：wechat/alipay/bank/campus_card',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/paid/failed/refunded',
  `pay_time` datetime DEFAULT NULL COMMENT '支付时间',
  `transaction_id` varchar(100) DEFAULT NULL COMMENT '第三方交易号',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生缴费记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_payment`
--

LOCK TABLES `student_payment` WRITE;
/*!40000 ALTER TABLE `student_payment` DISABLE KEYS */;
INSERT INTO `student_payment` VALUES (1,1,'P202609010001','tuition','2026-2027学年学费',8500.00,'wechat','paid','2026-09-01 09:30:00','WX202609010001','秋季学期学费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,1,'P202609010002','dormitory','2026-2027学年住宿费',800.00,'wechat','paid','2026-09-01 09:35:00','WX202609010002','四人间住宿费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,2,'P202609010003','tuition','2026-2027学年学费',8500.00,'alipay','paid','2026-09-01 10:15:00','ALI202609010003','秋季学期学费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,1,'P202607150004','textbook','2026秋季教材费',350.00,'campus_card','paid','2026-07-15 14:20:00',NULL,'教材代收费',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,2,'P202608200005','tuition','2026-2027学年学费',8500.00,'bank','pending',NULL,NULL,'待支付',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(6,1,'P202607100006','other','校园卡充值',100.00,'wechat','paid','2026-07-10 16:00:00','WX202607100006','校园卡充值',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(7,2,'P202607120007','dormitory','2026-2027学年住宿费',800.00,'alipay','pending',NULL,NULL,'待支付',0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(8,1,'PAY20260928033544485','water','Water-2026-09',50.00,NULL,'completed','2026-09-28 03:35:45',NULL,'2026-09',0,'2026-09-28 03:35:44','2026-09-28 03:35:44');
/*!40000 ALTER TABLE `student_payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_post`
--

DROP TABLE IF EXISTS `student_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_post` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `content` text NOT NULL COMMENT '内容',
  `images` text COMMENT '图片URL，逗号分隔',
  `video_url` varchar(255) DEFAULT NULL COMMENT '视频URL',
  `topic` varchar(100) DEFAULT NULL COMMENT '话题',
  `anonymous` tinyint NOT NULL DEFAULT '0' COMMENT '是否匿名：0-实名 1-匿名',
  `like_count` int NOT NULL DEFAULT '0' COMMENT '点赞数',
  `comment_count` int NOT NULL DEFAULT '0' COMMENT '评论数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-隐藏 1-正常',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生校园广场动态';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_post`
--

LOCK TABLES `student_post` WRITE;
/*!40000 ALTER TABLE `student_post` DISABLE KEYS */;
INSERT INTO `student_post` VALUES (10,59,'放假快乐',NULL,NULL,NULL,0,1,1,1,'2026-09-25 21:42:38','2026-09-25 21:42:38'),(11,1,'happy newyear',NULL,NULL,'校园生活',0,1,0,1,'2026-09-25 21:48:42','2026-09-25 21:48:42'),(14,8,'图书馆三楼靠窗的位置下午三点光线最好，带着电脑来写课程设计效率翻倍。','http://10.0.2.2:8080/api/uploads/post/demo_lib_window.jpg,http://10.0.2.2:8080/api/uploads/post/demo_track_sunset.jpg',NULL,'学习打卡',0,6,4,1,'2026-12-11 14:20:00','2026-12-11 21:14:26'),(15,10,'今天在食堂二楼吃到新出的麻辣香锅，味道不错，就是排队有点久。',NULL,NULL,'校园生活',1,12,1,1,'2026-12-11 13:05:00','2026-12-11 21:14:26'),(16,13,'晚上八点操场夜跑五公里打卡，今天人特别多。','http://10.0.2.2:8080/api/uploads/post/demo_track_sunset.jpg',NULL,'运动日常',0,4,0,1,'2026-12-10 20:15:00','2026-12-11 21:14:26'),(19,1,'晚自习结束，操场路灯下的校园很安静。',NULL,NULL,'校园生活',1,0,0,1,'2026-12-12 15:13:49','2026-12-12 15:13:49');
/*!40000 ALTER TABLE `student_post` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_post_comment`
--

DROP TABLE IF EXISTS `student_post_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_post_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `post_id` bigint NOT NULL COMMENT '动态ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `content` text NOT NULL COMMENT '评论内容',
  `parent_id` bigint DEFAULT NULL COMMENT '父评论ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_post_id` (`post_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生动态评论';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_post_comment`
--

LOCK TABLES `student_post_comment` WRITE;
/*!40000 ALTER TABLE `student_post_comment` DISABLE KEYS */;
INSERT INTO `student_post_comment` VALUES (4,10,1,'一点都不快乐',NULL,'2026-09-25 21:50:41'),(6,14,13,'同感，靠窗的位置基本抢不到',NULL,'2026-12-11 14:35:00'),(7,14,21,'明天下午一起去占座',NULL,'2026-12-11 14:41:00'),(8,15,6,'我排了二十分钟，确实值',NULL,'2026-12-11 13:22:00'),(9,14,1,'图书馆的位置确实难抢',NULL,'2026-12-12 12:42:40'),(10,18,1,'图书馆的位置确实难抢',NULL,'2026-12-12 15:09:36'),(11,14,1,'图书馆的位置确实难抢',NULL,'2026-12-12 15:13:28');
/*!40000 ALTER TABLE `student_post_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_post_like`
--

DROP TABLE IF EXISTS `student_post_like`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_post_like` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `post_id` bigint NOT NULL COMMENT '动态ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_post_user` (`post_id`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生动态点赞';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_post_like`
--

LOCK TABLES `student_post_like` WRITE;
/*!40000 ALTER TABLE `student_post_like` DISABLE KEYS */;
INSERT INTO `student_post_like` VALUES (9,10,1,'2026-09-25 22:03:34'),(10,11,1,'2026-11-13 10:14:34');
/*!40000 ALTER TABLE `student_post_like` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_seat_reservation`
--

DROP TABLE IF EXISTS `student_seat_reservation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_seat_reservation` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `seat_id` bigint NOT NULL COMMENT '座位ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `reserve_date` date NOT NULL COMMENT '预约日期',
  `start_time` time NOT NULL COMMENT '开始时间',
  `end_time` time NOT NULL COMMENT '结束时间',
  `status` varchar(20) NOT NULL DEFAULT 'reserved' COMMENT '状态：reserved/checked_in/checked_out/canceled/violation',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `check_in_time` datetime DEFAULT NULL COMMENT '签到时间',
  `check_out_time` datetime DEFAULT NULL COMMENT '签退时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_seat_date` (`seat_id`,`reserve_date`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生座位预约';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_seat_reservation`
--

LOCK TABLES `student_seat_reservation` WRITE;
/*!40000 ALTER TABLE `student_seat_reservation` DISABLE KEYS */;
INSERT INTO `student_seat_reservation` VALUES (1,1,1,'2026-07-20','08:00:00','12:00:00','checked_out',0,'2026-07-20 08:05:00','2026-07-20 12:00:00','2026-07-23 18:05:52'),(2,3,2,'2026-07-20','13:00:00','18:00:00','checked_in',0,'2026-07-20 13:02:00',NULL,'2026-07-23 18:05:52'),(3,6,1,'2026-07-21','09:00:00','17:00:00','reserved',0,NULL,NULL,'2026-07-23 18:05:52'),(4,11,2,'2026-07-21','14:00:00','18:00:00','reserved',0,NULL,NULL,'2026-07-23 18:05:52'),(5,14,1,'2026-07-22','10:00:00','15:00:00','canceled',0,NULL,NULL,'2026-07-23 18:05:52');
/*!40000 ALTER TABLE `student_seat_reservation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_second_class_credit`
--

DROP TABLE IF EXISTS `student_second_class_credit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_second_class_credit` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `credit_type` varchar(30) NOT NULL COMMENT '类型：second_class/quality/labor',
  `amount` decimal(5,2) NOT NULL COMMENT '学分值',
  `source` varchar(100) DEFAULT NULL COMMENT '来源',
  `activity_id` bigint DEFAULT NULL COMMENT '关联活动ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学生第二课堂学分';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_second_class_credit`
--

LOCK TABLES `student_second_class_credit` WRITE;
/*!40000 ALTER TABLE `student_second_class_credit` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_second_class_credit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `student_study_course_member`
--

DROP TABLE IF EXISTS `student_study_course_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `student_study_course_member` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID',
  `user_id` bigint NOT NULL COMMENT '学生ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_course_user` (`course_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='学习课程成员';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `student_study_course_member`
--

LOCK TABLES `student_study_course_member` WRITE;
/*!40000 ALTER TABLE `student_study_course_member` DISABLE KEYS */;
/*!40000 ALTER TABLE `student_study_course_member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher`
--

DROP TABLE IF EXISTS `teacher`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `employee_id` varchar(20) NOT NULL COMMENT '工号',
  `password` varchar(100) NOT NULL COMMENT '密码（BCrypt 加密）',
  `name` varchar(50) NOT NULL COMMENT '姓名',
  `college` varchar(100) DEFAULT NULL COMMENT '学院',
  `title` varchar(50) DEFAULT NULL COMMENT '职称',
  `is_counselor` tinyint NOT NULL DEFAULT '0' COMMENT '是否辅导员：0-否 1-是',
  `avatar` varchar(255) DEFAULT NULL COMMENT '头像URL',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '账号状态：0-禁用 1-正常',
  `must_change_pwd` tinyint NOT NULL DEFAULT '0' COMMENT '首次登录需改密：0-否 1-是',
  `deleted` tinyint NOT NULL DEFAULT '0' COMMENT '逻辑删除',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_employee_id` (`employee_id`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher`
--

LOCK TABLES `teacher` WRITE;
/*!40000 ALTER TABLE `teacher` DISABLE KEYS */;
INSERT INTO `teacher` VALUES (3,'t001','$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka','王老师','计算机与软件工程学院','副教授',1,NULL,'13300001111',NULL,1,0,0,'2026-07-23 22:55:38','2026-12-10 21:41:40'),(5,'t002','$2a$10$ntN6xqEhNM5A.3exrxbKxen6UVEED5jrwKQ69yaiK3gBCqaZDnyVm','王明华','计算机与软件工程学院','教授',0,NULL,'13900000001','t002@campus.edu.cn',1,1,0,'2026-09-23 00:05:20','2026-09-23 00:05:20'),(6,'t003','$2a$10$OnbYilL94lZqWzMDu8OVGeaz021WBD6aqZEECVgDNiL1RrbUryvza','李文轩','计算机与软件工程学院','副教授',1,NULL,'13900000002','t003@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-12-10 21:41:40'),(7,'t004','$2a$10$VuG7wwHmh/k8u6LEy9iTbezmMBLbqnBscW6JIfn55yh1W.hZFzVAW','张建军','计算机与软件工程学院','讲师',1,NULL,'13900000003','t004@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-12-10 21:41:40'),(8,'t005','$2a$10$EABU9fQJoiNUWSb7M1XjSuWN2eBm9mgZUYlXgTWumIfFYQtHOgyGy','刘雅雯','计算机与软件工程学院','教授',0,NULL,'13900000004','t005@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(9,'t006','$2a$10$5svh1o/OSvL6nUb6XgH0wu6mL3Lbnmpl9jdPt3PKGH6.jB.i/QDC2','陈佳怡','计算机与软件工程学院','副教授',0,NULL,'13900000005','t006@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(10,'t007','$2a$10$IbUXWOvnw2x3O8wPYSyL0OnPt52ifxEPiZnc//qun0Eg.UhMPB6AS','杨晓彤','计算机与软件工程学院','讲师',0,NULL,'13900000006','t007@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(11,'t008','$2a$10$rswujqH91738HTy0u5T4/.WkkyifuWubgiCsZ8kuIdGUiLTGlj5sy','赵晓东','计算机与软件工程学院','教授',0,NULL,'13900000007','t008@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(12,'t009','$2a$10$IAsdZKnSHOT6lscTFoecUu5k1Q6DXkDnhlrqlMzBWwhuKvMUGu/xG','黄立新','人工智能学院','教授',1,NULL,'13900000008','t009@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-12-10 21:41:40'),(13,'t010','$2a$10$w8.H7FOA.MlryH3OoR8qxeg1tBG.ovkGRgggY46JH4y9E0z0FP4xS','周振宇','人工智能学院','副教授',0,NULL,'13900000009','t010@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(14,'t011','$2a$10$zT5ZWUohVnfhnep5/7ED1eQ/HyViA4pCFR8ik4bY4G8jZTFEom9B2','吴雨桐','人工智能学院','讲师',0,NULL,'13900000010','t011@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(15,'t012','$2a$10$Ra4bceQ0TpS8fXfntrzRPujdj1K70GbEiReJy7nuVfoHYOMN8Cec.','徐一鸣','人工智能学院','教授',0,NULL,'13900000011','t012@campus.edu.cn',1,1,0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(16,'t013','$2a$10$2FQ.xPjhJdb61ZhokixKUuNVjJt0mzqF3ru2c7z6iJFdVHpGV3BrO','孙浩然','计算机科学与技术学院','教授',0,NULL,'13900000012','t013@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(17,'t014','$2a$10$eEnG4s9t4mTWuZHXDcnh0eIwFy7w7uKmG4g9ngPHXLHLVWsDGoRru','马春霞','计算机科学与技术学院','副教授',0,NULL,'13900000013','t014@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(18,'t015','$2a$10$apTXB3ncsxNcblVvrgseSe1Ve22hvWZXF/ZAJGbZfGEiGnEgCqIde','朱晓峰','计算机科学与技术学院','教授',0,NULL,'13900000014','t015@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(19,'t016','$2a$10$Mo7iV/PPzfxDWC6ik3Bp3uamKuIbGJ8D2AeHCEh8J0jv6p8KPsQNO','胡建平','网络空间安全学院','副教授',1,NULL,'13900000015','t016@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-12-10 21:41:40'),(20,'t017','$2a$10$KJ.4fpUVbHGhqbekae8rBOn4o2R3bd86Rz8XqqhmdILObQPVKgCCO','郭诗涵','网络空间安全学院','讲师',0,NULL,'13900000016','t017@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(21,'t018','$2a$10$cKqjze4MnQrG4fq/PNkZmexLzyurJADDAKy9ZjeC57E/wCe5f5iDa','何宇轩','网络空间安全学院','副教授',0,NULL,'13900000017','t018@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(22,'t019','$2a$10$f/g4dEeRPweEEa1XfpYDvO1q.MLMeLiPYNCa08JNAdW8DJVncm4IC','高丽娟','物联网工程学院','副教授',1,NULL,'13900000018','t019@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-12-10 21:41:40'),(23,'t020','$2a$10$w98.2k99wqu4LM8bxIJGOuLD3miISCMaWB0MVIXdd/k68Q5pg4pbS','罗庆华','物联网工程学院','讲师',0,NULL,'13900000019','t020@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(24,'t021','$2a$10$7/fr9Gq9zQQ34iWR4M0RPusU3nGm65UVwy01pYfApKdUnX.h5LwCy','谢子豪','数字媒体学院','讲师',1,NULL,'13900000020','t021@campus.edu.cn',1,1,0,'2026-09-23 00:05:22','2026-12-10 21:41:40');
/*!40000 ALTER TABLE `teacher` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_activity_registration`
--

DROP TABLE IF EXISTS `teacher_activity_registration`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_activity_registration` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `activity_id` bigint NOT NULL COMMENT '活动ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `status` varchar(20) NOT NULL DEFAULT 'registered' COMMENT '状态：registered/checked_in/canceled',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `check_in_time` datetime DEFAULT NULL COMMENT '签到时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_activity_user` (`activity_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师活动报名';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_activity_registration`
--

LOCK TABLES `teacher_activity_registration` WRITE;
/*!40000 ALTER TABLE `teacher_activity_registration` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_activity_registration` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_borrow_record`
--

DROP TABLE IF EXISTS `teacher_borrow_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_borrow_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `book_id` bigint NOT NULL COMMENT '图书ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `borrow_time` datetime NOT NULL COMMENT '借阅时间',
  `due_time` datetime NOT NULL COMMENT '应还时间',
  `return_time` datetime DEFAULT NULL COMMENT '实际归还时间',
  `status` varchar(20) NOT NULL DEFAULT 'borrowing' COMMENT '状态：borrowing/returned/overdue',
  `renew_count` int NOT NULL DEFAULT '0' COMMENT '续借次数',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师借阅记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_borrow_record`
--

LOCK TABLES `teacher_borrow_record` WRITE;
/*!40000 ALTER TABLE `teacher_borrow_record` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_borrow_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_campus_card`
--

DROP TABLE IF EXISTS `teacher_campus_card`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_campus_card` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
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
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师校园卡';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_campus_card`
--

LOCK TABLES `teacher_campus_card` WRITE;
/*!40000 ALTER TABLE `teacher_campus_card` DISABLE KEYS */;
INSERT INTO `teacher_campus_card` VALUES (3,3,'62280000000000000003',0.00,'王老师','normal',0,'2026-08-18 21:01:44','2026-08-18 21:01:44'),(5,5,'62280000000000000005',0.00,'王明华','inactive',0,'2026-09-23 00:05:20','2026-09-23 00:05:20'),(6,6,'62280000000000000006',0.00,'李文轩','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(7,7,'62280000000000000007',0.00,'张建军','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(8,8,'62280000000000000008',0.00,'刘雅雯','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(9,9,'62280000000000000009',0.00,'陈佳怡','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(10,10,'62280000000000000010',0.00,'杨晓彤','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(11,11,'62280000000000000011',0.00,'赵晓东','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(12,12,'62280000000000000012',0.00,'黄立新','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(13,13,'62280000000000000013',0.00,'周振宇','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(14,14,'62280000000000000014',0.00,'吴雨桐','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(15,15,'62280000000000000015',0.00,'徐一鸣','inactive',0,'2026-09-23 00:05:21','2026-09-23 00:05:21'),(16,16,'62280000000000000016',0.00,'孙浩然','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(17,17,'62280000000000000017',0.00,'马春霞','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(18,18,'62280000000000000018',0.00,'朱晓峰','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(19,19,'62280000000000000019',0.00,'胡建平','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(20,20,'62280000000000000020',0.00,'郭诗涵','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(21,21,'62280000000000000021',0.00,'何宇轩','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(22,22,'62280000000000000022',0.00,'高丽娟','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(23,23,'62280000000000000023',0.00,'罗庆华','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22'),(24,24,'62280000000000000024',0.00,'谢子豪','inactive',0,'2026-09-23 00:05:22','2026-09-23 00:05:22');
/*!40000 ALTER TABLE `teacher_campus_card` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_card_record`
--

DROP TABLE IF EXISTS `teacher_card_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_card_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `card_id` bigint NOT NULL COMMENT '校园卡ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `amount` decimal(10,2) NOT NULL COMMENT '金额（正为充值，负为消费）',
  `type` varchar(10) NOT NULL COMMENT '类型：recharge/consume',
  `location` varchar(100) DEFAULT NULL COMMENT '地点',
  `description` varchar(255) DEFAULT NULL COMMENT '描述',
  `record_time` datetime NOT NULL COMMENT '记录时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师校园卡消费记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_card_record`
--

LOCK TABLES `teacher_card_record` WRITE;
/*!40000 ALTER TABLE `teacher_card_record` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_card_record` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_club_member`
--

DROP TABLE IF EXISTS `teacher_club_member`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_club_member` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `club_id` bigint NOT NULL COMMENT '社团ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `role` varchar(20) NOT NULL DEFAULT 'member' COMMENT '角色：advisor/member',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/approved/rejected',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `join_time` datetime DEFAULT NULL COMMENT '加入时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_club_user` (`club_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师社团成员';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_club_member`
--

LOCK TABLES `teacher_club_member` WRITE;
/*!40000 ALTER TABLE `teacher_club_member` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_club_member` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_course`
--

DROP TABLE IF EXISTS `teacher_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_course` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `name` varchar(100) NOT NULL COMMENT '课程名称',
  `classroom` varchar(100) DEFAULT NULL COMMENT '教室',
  `class_name` varchar(100) DEFAULT NULL COMMENT '授课班级',
  `day_of_week` int NOT NULL COMMENT '星期几：1-7',
  `start_section` int NOT NULL COMMENT '开始节次：1-12',
  `end_section` int NOT NULL COMMENT '结束节次：1-12',
  `week_start` int NOT NULL COMMENT '起始周',
  `week_end` int NOT NULL COMMENT '结束周',
  `color` varchar(20) DEFAULT '#1890FF' COMMENT '课程卡片颜色',
  `remark` varchar(255) DEFAULT NULL COMMENT '备注',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `class_id` bigint DEFAULT NULL COMMENT '授课班级ID（class_info.id）',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_class_id` (`class_id`)
) ENGINE=InnoDB AUTO_INCREMENT=46 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师授课课表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_course`
--

LOCK TABLES `teacher_course` WRITE;
/*!40000 ALTER TABLE `teacher_course` DISABLE KEYS */;
INSERT INTO `teacher_course` VALUES (34,3,'计算机组成原理','A305','2021级计科1班',5,1,2,1,16,'#1890FF','专业必修',0,'2026-09-21 22:26:34','2026-12-12 14:44:46',2),(35,3,'数据结构','C305','2021级计科1班',2,1,2,1,18,'#52C41A','专业必修',0,'2026-09-21 22:26:34','2026-09-22 09:52:37',2),(36,3,'操作系统','D407','2021级计科1班',3,3,4,1,18,'#FAAD14','专业必修',0,'2026-09-21 22:26:34','2026-09-22 09:52:37',2),(37,3,'软件工程','A101','2021级软件工程',1,1,2,1,16,'#1890FF','专业必修',0,'2026-09-21 22:32:06','2026-12-12 14:43:37',1),(38,3,'数据库原理','C402','2021级软件工程',1,5,6,1,16,'#13C2C2','专业必修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1),(39,3,'计算机网络','A201','2021级软件工程',2,1,2,1,16,'#52C41A','专业必修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1),(40,3,'操作系统','D407','2021级软件工程',2,5,6,1,18,'#FA8C16','专业必修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1),(41,3,'软件测试技术','B203','2021级软件工程',3,3,4,1,16,'#FAAD14','专业选修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1),(42,3,'数据结构','C305','2021级软件工程',3,7,8,1,18,'#722ED1','专业必修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1),(43,3,'软件项目管理','B110','2021级软件工程',4,1,2,1,16,'#EB2F96','专业必修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1),(44,3,'编译原理','A301','2021级软件工程',4,7,8,1,18,'#A0D911','专业必修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1),(45,3,'大学英语','B203','2021级软件工程',5,3,4,1,16,'#2F54EB','公共必修',0,'2026-09-21 22:32:06','2026-09-22 09:52:37',1);
/*!40000 ALTER TABLE `teacher_course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_course_material`
--

DROP TABLE IF EXISTS `teacher_course_material`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_course_material` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID(teacher_study_course.id)',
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
-- Dumping data for table `teacher_course_material`
--

LOCK TABLES `teacher_course_material` WRITE;
/*!40000 ALTER TABLE `teacher_course_material` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_course_material` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_feedback`
--

DROP TABLE IF EXISTS `teacher_feedback`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_feedback` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `type` varchar(20) NOT NULL COMMENT '类型：bug/suggestion/other',
  `content` text NOT NULL COMMENT '反馈内容',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系方式',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/processing/resolved',
  `reply` text COMMENT '回复内容',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师意见反馈';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_feedback`
--

LOCK TABLES `teacher_feedback` WRITE;
/*!40000 ALTER TABLE `teacher_feedback` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_feedback` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_homework`
--

DROP TABLE IF EXISTS `teacher_homework`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_homework` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `course_id` bigint NOT NULL COMMENT '课程ID',
  `teacher_id` bigint NOT NULL COMMENT '发布教师ID',
  `title` varchar(100) NOT NULL COMMENT '作业标题',
  `description` text COMMENT '作业描述',
  `submit_format` varchar(50) DEFAULT NULL COMMENT '提交格式：text/image/file',
  `start_time` datetime NOT NULL COMMENT '发布时间',
  `deadline` datetime NOT NULL COMMENT '截止时间',
  `total_score` decimal(5,2) DEFAULT '100.00' COMMENT '总分',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_course_id` (`course_id`),
  KEY `idx_teacher_id` (`teacher_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='作业';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_homework`
--

LOCK TABLES `teacher_homework` WRITE;
/*!40000 ALTER TABLE `teacher_homework` DISABLE KEYS */;
INSERT INTO `teacher_homework` VALUES (1,1,1,'高等数学第五章习题','完成课本第五章课后所有习题，重点复习多元函数微分学。','file','2026-07-10 00:00:00','2026-07-20 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(2,2,2,'英语写作练习','以\"The Importance of Lifelong Learning\"为题写一篇不少于300字的短文。','text','2026-07-12 00:00:00','2026-07-22 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(3,3,3,'数据结构实验：链表','使用C语言实现一个双向链表，并完成指定的增删改查操作。','file','2026-07-08 00:00:00','2026-07-18 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(4,4,4,'操作系统论文','撰写一篇关于进程调度算法的综述，不少于2000字。','file','2026-07-05 00:00:00','2026-07-25 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52'),(5,5,5,'网络编程作业','使用Socket实现一个简单的聊天室程序。','file','2026-07-11 00:00:00','2026-07-21 23:59:59',100.00,0,'2026-07-23 18:05:52','2026-07-23 18:05:52');
/*!40000 ALTER TABLE `teacher_homework` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_login_device`
--

DROP TABLE IF EXISTS `teacher_login_device`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_login_device` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `device_name` varchar(100) DEFAULT NULL COMMENT '设备名称',
  `device_type` varchar(20) DEFAULT NULL COMMENT '设备类型',
  `login_ip` varchar(50) DEFAULT NULL COMMENT '登录IP',
  `login_time` datetime NOT NULL COMMENT '登录时间',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-已下线 1-在线',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师登录设备记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_login_device`
--

LOCK TABLES `teacher_login_device` WRITE;
/*!40000 ALTER TABLE `teacher_login_device` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_login_device` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_lost_found`
--

DROP TABLE IF EXISTS `teacher_lost_found`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_lost_found` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `type` varchar(10) NOT NULL COMMENT '类型：lost/found',
  `title` varchar(100) NOT NULL COMMENT '标题',
  `description` text COMMENT '描述',
  `location` varchar(200) DEFAULT NULL COMMENT '地点',
  `contact` varchar(50) DEFAULT NULL COMMENT '联系方式',
  `category` varchar(30) DEFAULT NULL COMMENT '分类',
  `images` text COMMENT '图片URL，逗号分隔',
  `status` varchar(10) NOT NULL DEFAULT 'active' COMMENT '状态：active/completed',
  `event_time` datetime DEFAULT NULL COMMENT '事件发生时间',
  `publish_time` datetime NOT NULL COMMENT '发布时间',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师失物招领';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_lost_found`
--

LOCK TABLES `teacher_lost_found` WRITE;
/*!40000 ALTER TABLE `teacher_lost_found` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_lost_found` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_message`
--

DROP TABLE IF EXISTS `teacher_message`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_message` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '接收教师ID',
  `sender_id` bigint DEFAULT NULL COMMENT '发送人ID',
  `sender_type` varchar(20) DEFAULT NULL COMMENT '发送人类型：SYSTEM/STUDENT/TEACHER',
  `type` varchar(30) NOT NULL COMMENT '类型：system/business/comment/like/private',
  `title` varchar(100) DEFAULT NULL COMMENT '标题',
  `content` text NOT NULL COMMENT '内容',
  `ref_type` varchar(30) DEFAULT NULL COMMENT '关联类型',
  `ref_id` bigint DEFAULT NULL COMMENT '关联ID',
  `is_read` tinyint NOT NULL DEFAULT '0' COMMENT '是否已读：0-未读 1-已读',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `read_time` datetime DEFAULT NULL COMMENT '阅读时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_read` (`user_id`,`is_read`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师消息';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_message`
--

LOCK TABLES `teacher_message` WRITE;
/*!40000 ALTER TABLE `teacher_message` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_message` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_message_setting`
--

DROP TABLE IF EXISTS `teacher_message_setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_message_setting` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `msg_type` varchar(30) NOT NULL COMMENT '消息类型',
  `push_enabled` tinyint NOT NULL DEFAULT '1' COMMENT '是否推送：0-关 1-开',
  `dnd_start` time DEFAULT NULL COMMENT '免打扰开始时间',
  `dnd_end` time DEFAULT NULL COMMENT '免打扰结束时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_type` (`user_id`,`msg_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师消息推送设置';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_message_setting`
--

LOCK TABLES `teacher_message_setting` WRITE;
/*!40000 ALTER TABLE `teacher_message_setting` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_message_setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_news_comment`
--

DROP TABLE IF EXISTS `teacher_news_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_news_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `news_id` bigint NOT NULL COMMENT '资讯ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `content` text NOT NULL COMMENT '评论内容',
  `parent_id` bigint DEFAULT NULL COMMENT '父评论ID',
  `like_count` int NOT NULL DEFAULT '0' COMMENT '点赞数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-隐藏 1-正常',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_news_id` (`news_id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师资讯评论';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_news_comment`
--

LOCK TABLES `teacher_news_comment` WRITE;
/*!40000 ALTER TABLE `teacher_news_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_news_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_news_favorite`
--

DROP TABLE IF EXISTS `teacher_news_favorite`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_news_favorite` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `news_id` bigint NOT NULL COMMENT '资讯ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_news_user` (`news_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师资讯收藏';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_news_favorite`
--

LOCK TABLES `teacher_news_favorite` WRITE;
/*!40000 ALTER TABLE `teacher_news_favorite` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_news_favorite` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_payment`
--

DROP TABLE IF EXISTS `teacher_payment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_payment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `payment_no` varchar(50) NOT NULL COMMENT '缴费单号',
  `type` varchar(30) NOT NULL COMMENT '类型：utility/union/activity/other',
  `description` varchar(255) DEFAULT NULL COMMENT '缴费描述',
  `amount` decimal(10,2) NOT NULL COMMENT '缴费金额',
  `payment_method` varchar(20) DEFAULT NULL COMMENT '支付方式',
  `status` varchar(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending/paid/failed/refunded',
  `pay_time` datetime DEFAULT NULL COMMENT '支付时间',
  `transaction_id` varchar(100) DEFAULT NULL COMMENT '第三方交易号',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师缴费记录';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_payment`
--

LOCK TABLES `teacher_payment` WRITE;
/*!40000 ALTER TABLE `teacher_payment` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_payment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_post`
--

DROP TABLE IF EXISTS `teacher_post`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_post` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `content` text NOT NULL COMMENT '内容',
  `images` text COMMENT '图片URL，逗号分隔',
  `video_url` varchar(255) DEFAULT NULL COMMENT '视频URL',
  `topic` varchar(100) DEFAULT NULL COMMENT '话题',
  `anonymous` tinyint NOT NULL DEFAULT '0' COMMENT '是否匿名：0-实名 1-匿名',
  `like_count` int NOT NULL DEFAULT '0' COMMENT '点赞数',
  `comment_count` int NOT NULL DEFAULT '0' COMMENT '评论数',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态：0-隐藏 1-正常',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师校园广场动态';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_post`
--

LOCK TABLES `teacher_post` WRITE;
/*!40000 ALTER TABLE `teacher_post` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_post` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_post_comment`
--

DROP TABLE IF EXISTS `teacher_post_comment`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_post_comment` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `post_id` bigint NOT NULL COMMENT '动态ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `content` text NOT NULL COMMENT '评论内容',
  `parent_id` bigint DEFAULT NULL COMMENT '父评论ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_post_id` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师动态评论';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_post_comment`
--

LOCK TABLES `teacher_post_comment` WRITE;
/*!40000 ALTER TABLE `teacher_post_comment` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_post_comment` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_post_like`
--

DROP TABLE IF EXISTS `teacher_post_like`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_post_like` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `post_id` bigint NOT NULL COMMENT '动态ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_post_user` (`post_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师动态点赞';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_post_like`
--

LOCK TABLES `teacher_post_like` WRITE;
/*!40000 ALTER TABLE `teacher_post_like` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_post_like` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_seat_reservation`
--

DROP TABLE IF EXISTS `teacher_seat_reservation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_seat_reservation` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `seat_id` bigint NOT NULL COMMENT '座位ID',
  `user_id` bigint NOT NULL COMMENT '教师ID',
  `reserve_date` date NOT NULL COMMENT '预约日期',
  `start_time` time NOT NULL COMMENT '开始时间',
  `end_time` time NOT NULL COMMENT '结束时间',
  `status` varchar(20) NOT NULL DEFAULT 'reserved' COMMENT '状态：reserved/checked_in/checked_out/canceled/violation',
  `deleted` tinyint NOT NULL DEFAULT '0',
  `check_in_time` datetime DEFAULT NULL COMMENT '签到时间',
  `check_out_time` datetime DEFAULT NULL COMMENT '签退时间',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_seat_date` (`seat_id`,`reserve_date`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='教师座位预约';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teacher_seat_reservation`
--

LOCK TABLES `teacher_seat_reservation` WRITE;
/*!40000 ALTER TABLE `teacher_seat_reservation` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_seat_reservation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teacher_study_course`
--

DROP TABLE IF EXISTS `teacher_study_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teacher_study_course` (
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
-- Dumping data for table `teacher_study_course`
--

LOCK TABLES `teacher_study_course` WRITE;
/*!40000 ALTER TABLE `teacher_study_course` DISABLE KEYS */;
/*!40000 ALTER TABLE `teacher_study_course` ENABLE KEYS */;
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

-- Dump completed on 2026-12-15 18:01:50
