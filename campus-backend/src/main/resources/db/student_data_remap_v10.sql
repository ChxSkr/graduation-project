-- ==============================================================================
-- 学生/学院/专业/班级数据重构 v10（会话 #172，2026-12-15）
-- ------------------------------------------------------------------------------
-- 目标口径：
--   1. 学院 6 个：01 计算机学院 / 02 经济管理学院 / 03 外国语学院
--                  04 机械工程学院 / 05 数学与统计学院 / 06 艺术学院
--   2. 每学院 2 个专业，编号 1、2；每专业 2 个班，编号 1、2，共 24 个班
--   3. 年级统一 2020 级
--   4. 学号 = 2020 + 学院(2) + 专业(1) + 班级(1) + 座号(2)，共 10 位
--   5. 学生 480 人，每班 20 人；原 120 人保留 id/姓名/密码，重新分配并改学号
--   6. 不新增列、不改字段类型、不动索引
--
-- 引用关系结论（执行前已核查）：
--   业务表（课表/校园卡/请假/社团/动态/健康/AI 会话等）全部通过
--   user_id = student.id（bigint 主键）关联，没有表保存 student_id 字符串，
--   因此改学号不需要改这些表的 user_id；仅 student.email 中内嵌旧学号需要同步。
--
-- 备份：db-backup/campus_life_before_student_remap_20261215.sql
-- 可重复执行：事务包裹；学生按 id<=123 识别原始 120 人；新学生按唯一学号幂等插入
-- ==============================================================================

SET NAMES utf8mb4;
USE campus_life;

START TRANSACTION;

-- ------------------------------------------------------------------------------
-- 1. 重建班级字典：24 个班
--    id 规则：(学院编号-1)*4 + (专业编号-1)*2 + 班级编号
--    辅导员按学院分配（counselor_id 均为 teacher.is_counselor=1 的教师）
-- ------------------------------------------------------------------------------
DELETE FROM class_info;

INSERT INTO class_info
  (id, class_name, grade, major, college, counselor, counselor_id, remark, deleted)
VALUES
  ( 1, '2020级软件工程1班',           '2020级', '软件工程',             '计算机学院',     '王老师', 3,  '会话 #172 学院/专业/班级重构', 0),
  ( 2, '2020级软件工程2班',           '2020级', '软件工程',             '计算机学院',     '王老师', 3,  '会话 #172 学院/专业/班级重构', 0),
  ( 3, '2020级计算机科学与技术1班',   '2020级', '计算机科学与技术',     '计算机学院',     '王老师', 3,  '会话 #172 学院/专业/班级重构', 0),
  ( 4, '2020级计算机科学与技术2班',   '2020级', '计算机科学与技术',     '计算机学院',     '王老师', 3,  '会话 #172 学院/专业/班级重构', 0),
  ( 5, '2020级工商管理1班',           '2020级', '工商管理',             '经济管理学院',   '李文轩', 6,  '会话 #172 学院/专业/班级重构', 0),
  ( 6, '2020级工商管理2班',           '2020级', '工商管理',             '经济管理学院',   '李文轩', 6,  '会话 #172 学院/专业/班级重构', 0),
  ( 7, '2020级会计学1班',             '2020级', '会计学',               '经济管理学院',   '李文轩', 6,  '会话 #172 学院/专业/班级重构', 0),
  ( 8, '2020级会计学2班',             '2020级', '会计学',               '经济管理学院',   '李文轩', 6,  '会话 #172 学院/专业/班级重构', 0),
  ( 9, '2020级英语1班',               '2020级', '英语',                 '外国语学院',     '张建军', 7,  '会话 #172 学院/专业/班级重构', 0),
  (10, '2020级英语2班',               '2020级', '英语',                 '外国语学院',     '张建军', 7,  '会话 #172 学院/专业/班级重构', 0),
  (11, '2020级日语1班',               '2020级', '日语',                 '外国语学院',     '张建军', 7,  '会话 #172 学院/专业/班级重构', 0),
  (12, '2020级日语2班',               '2020级', '日语',                 '外国语学院',     '张建军', 7,  '会话 #172 学院/专业/班级重构', 0),
  (13, '2020级机械设计制造及其自动化1班', '2020级', '机械设计制造及其自动化', '机械工程学院', '黄立新', 12, '会话 #172 学院/专业/班级重构', 0),
  (14, '2020级机械设计制造及其自动化2班', '2020级', '机械设计制造及其自动化', '机械工程学院', '黄立新', 12, '会话 #172 学院/专业/班级重构', 0),
  (15, '2020级车辆工程1班',           '2020级', '车辆工程',             '机械工程学院',   '黄立新', 12, '会话 #172 学院/专业/班级重构', 0),
  (16, '2020级车辆工程2班',           '2020级', '车辆工程',             '机械工程学院',   '黄立新', 12, '会话 #172 学院/专业/班级重构', 0),
  (17, '2020级数学与应用数学1班',     '2020级', '数学与应用数学',       '数学与统计学院', '胡建平', 19, '会话 #172 学院/专业/班级重构', 0),
  (18, '2020级数学与应用数学2班',     '2020级', '数学与应用数学',       '数学与统计学院', '胡建平', 19, '会话 #172 学院/专业/班级重构', 0),
  (19, '2020级统计学1班',             '2020级', '统计学',               '数学与统计学院', '胡建平', 19, '会话 #172 学院/专业/班级重构', 0),
  (20, '2020级统计学2班',             '2020级', '统计学',               '数学与统计学院', '胡建平', 19, '会话 #172 学院/专业/班级重构', 0),
  (21, '2020级视觉传达设计1班',       '2020级', '视觉传达设计',         '艺术学院',       '高丽娟', 22, '会话 #172 学院/专业/班级重构', 0),
  (22, '2020级视觉传达设计2班',       '2020级', '视觉传达设计',         '艺术学院',       '高丽娟', 22, '会话 #172 学院/专业/班级重构', 0),
  (23, '2020级环境设计1班',           '2020级', '环境设计',             '艺术学院',       '高丽娟', 22, '会话 #172 学院/专业/班级重构', 0),
  (24, '2020级环境设计2班',           '2020级', '环境设计',             '艺术学院',       '高丽娟', 22, '会话 #172 学院/专业/班级重构', 0);

-- ------------------------------------------------------------------------------
-- 2. 教师学院替换：旧学院名全部替换为 6 个新学院，不新旧并存
--    6 位辅导员归入所带学院，其余教师按原方向并入对应新学院
-- ------------------------------------------------------------------------------
UPDATE teacher
SET college = CASE
    WHEN id = 6            THEN '经济管理学院'
    WHEN id = 7            THEN '外国语学院'
    WHEN id = 12           THEN '机械工程学院'
    WHEN id = 19           THEN '数学与统计学院'
    WHEN id IN (22, 24)    THEN '艺术学院'
    WHEN id = 23           THEN '机械工程学院'
    ELSE '计算机学院'
END;

-- ------------------------------------------------------------------------------
-- 3. 教师课表：旧班级 id/名称映射到新班级
--    原 2（2021级计科1班）→ 新 3（2020级计算机科学与技术1班）
--    原 1（2021级软件工程）→ 新 1（2020级软件工程1班）
-- ------------------------------------------------------------------------------
UPDATE teacher_course SET class_id = 3 WHERE class_id = 2;

UPDATE teacher_course tc
JOIN class_info ci ON ci.id = tc.class_id
SET tc.class_name = ci.class_name;

-- ------------------------------------------------------------------------------
-- 4. 原始 120 名学生（id <= 123）：按 id 顺序轮转分配到 24 个班
--    第 rn 人 → 班级 MOD(rn-1,24)+1，班内座号 FLOOR((rn-1)/24)+1（1~5）
--    例：张三 id=1、rn=1 → 计算机学院 专业1 班级1 座号01 → 2020011101
-- ------------------------------------------------------------------------------
UPDATE student s
JOIN (
    SELECT id, ROW_NUMBER() OVER (ORDER BY id) AS rn
    FROM student
    WHERE id <= 123
) o ON o.id = s.id
SET
    s.grade    = '2020级',
    s.class_id = MOD(o.rn - 1, 24) + 1,
    s.college  = CASE FLOOR(MOD(o.rn - 1, 24) / 4)
                     WHEN 0 THEN '计算机学院'
                     WHEN 1 THEN '经济管理学院'
                     WHEN 2 THEN '外国语学院'
                     WHEN 3 THEN '机械工程学院'
                     WHEN 4 THEN '数学与统计学院'
                     ELSE '艺术学院'
                 END,
    s.major    = CASE MOD(o.rn - 1, 24)
                     WHEN 0  THEN '软件工程'
                     WHEN 1  THEN '软件工程'
                     WHEN 2  THEN '计算机科学与技术'
                     WHEN 3  THEN '计算机科学与技术'
                     WHEN 4  THEN '工商管理'
                     WHEN 5  THEN '工商管理'
                     WHEN 6  THEN '会计学'
                     WHEN 7  THEN '会计学'
                     WHEN 8  THEN '英语'
                     WHEN 9  THEN '英语'
                     WHEN 10 THEN '日语'
                     WHEN 11 THEN '日语'
                     WHEN 12 THEN '机械设计制造及其自动化'
                     WHEN 13 THEN '机械设计制造及其自动化'
                     WHEN 14 THEN '车辆工程'
                     WHEN 15 THEN '车辆工程'
                     WHEN 16 THEN '数学与应用数学'
                     WHEN 17 THEN '数学与应用数学'
                     WHEN 18 THEN '统计学'
                     WHEN 19 THEN '统计学'
                     WHEN 20 THEN '视觉传达设计'
                     WHEN 21 THEN '视觉传达设计'
                     WHEN 22 THEN '环境设计'
                     ELSE '环境设计'
                 END,
    s.student_id = CONCAT(
        '2020',
        LPAD(FLOOR(MOD(o.rn - 1, 24) / 4) + 1, 2, '0'),
        FLOOR(MOD(MOD(o.rn - 1, 24), 4) / 2) + 1,
        MOD(MOD(o.rn - 1, 24), 2) + 1,
        LPAD(FLOOR((o.rn - 1) / 24) + 1, 2, '0')
    );

-- 原学生邮箱中的旧学号前缀同步为新学号（如 2021001003@campus.edu.cn）
UPDATE student
SET email = CONCAT(student_id, '@campus.edu.cn')
WHERE id <= 123
  AND email REGEXP '^20[0-9]{8}@campus[.]edu[.]cn$';

-- ------------------------------------------------------------------------------
-- 5. 补足 360 名新学生：每班 15 人，座号 06~20
--    密码统一 123456 的 BCrypt 密文（与现有 2021001001 张三一致）
--    首次登录改密 must_change_pwd = 1，与现有批量导入口径一致
--    n = 0..359；班级 = FLOOR(n/15)+1，座号 = MOD(n,15)+6
--    姓名 = 18 个姓氏 × 20 个名字，组合唯一
-- ------------------------------------------------------------------------------
INSERT INTO student
  (student_id, password, name, college, major, grade, avatar, phone, email,
   status, must_change_pwd, deleted, create_time, update_time, class_id)
WITH RECURSIVE seq AS (
    SELECT 0 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 359
)
SELECT
    x.student_id,
    '$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka',
    x.name,
    x.college,
    x.major,
    '2020级',
    NULL,
    x.phone,
    CONCAT(x.student_id, '@campus.edu.cn'),
    1, 1, 0, NOW(), NOW(),
    x.class_id
FROM (
    SELECT
        CONCAT(
            '2020',
            LPAD(FLOOR(FLOOR(n / 15) / 4) + 1, 2, '0'),
            FLOOR(MOD(FLOOR(n / 15), 4) / 2) + 1,
            MOD(FLOOR(n / 15), 2) + 1,
            LPAD(MOD(n, 15) + 6, 2, '0')
        ) AS student_id,
        CONCAT(
            CASE n DIV 20
                WHEN 0  THEN '赵' WHEN 1  THEN '钱' WHEN 2  THEN '孙'
                WHEN 3  THEN '李' WHEN 4  THEN '周' WHEN 5  THEN '吴'
                WHEN 6  THEN '郑' WHEN 7  THEN '王' WHEN 8  THEN '冯'
                WHEN 9  THEN '陈' WHEN 10 THEN '褚' WHEN 11 THEN '卫'
                WHEN 12 THEN '蒋' WHEN 13 THEN '沈' WHEN 14 THEN '韩'
                WHEN 15 THEN '杨' WHEN 16 THEN '朱' ELSE '秦'
            END,
            CASE n MOD 20
                WHEN 0  THEN '子涵' WHEN 1  THEN '浩然' WHEN 2  THEN '欣怡'
                WHEN 3  THEN '宇航' WHEN 4  THEN '雨桐' WHEN 5  THEN '梓萱'
                WHEN 6  THEN '俊杰' WHEN 7  THEN '思远' WHEN 8  THEN '嘉怡'
                WHEN 9  THEN '明轩' WHEN 10 THEN '诗涵' WHEN 11 THEN '一鸣'
                WHEN 12 THEN '文博' WHEN 13 THEN '晓彤' WHEN 14 THEN '天宇'
                WHEN 15 THEN '佳琪' WHEN 16 THEN '梦瑶' WHEN 17 THEN '志强'
                WHEN 18 THEN '慧敏' ELSE '国栋'
            END
        ) AS name,
        CONCAT('139', LPAD(10000000 + n, 8, '0')) AS phone,
        FLOOR(n / 15) + 1 AS class_id,
        CASE FLOOR(FLOOR(n / 15) / 4)
            WHEN 0 THEN '计算机学院'
            WHEN 1 THEN '经济管理学院'
            WHEN 2 THEN '外国语学院'
            WHEN 3 THEN '机械工程学院'
            WHEN 4 THEN '数学与统计学院'
            ELSE '艺术学院'
        END AS college,
        CASE FLOOR(FLOOR(n / 15) / 2)
            WHEN 0 THEN '软件工程'
            WHEN 1 THEN '计算机科学与技术'
            WHEN 2 THEN '工商管理'
            WHEN 3 THEN '会计学'
            WHEN 4 THEN '英语'
            WHEN 5 THEN '日语'
            WHEN 6 THEN '机械设计制造及其自动化'
            WHEN 7 THEN '车辆工程'
            WHEN 8 THEN '数学与应用数学'
            WHEN 9 THEN '统计学'
            WHEN 10 THEN '视觉传达设计'
            ELSE '环境设计'
        END AS major
    FROM seq
) x
ON DUPLICATE KEY UPDATE student.student_id = student.student_id;

COMMIT;

-- ==============================================================================
-- 6. 核验 SQL（执行后逐项检查）
-- ==============================================================================

-- 6.1 学生总数、学号唯一数、班级数
SELECT '学生总数' AS item, COUNT(*) AS val FROM student
UNION ALL SELECT '学号去重数', COUNT(DISTINCT student_id) FROM student
UNION ALL SELECT '班级总数', COUNT(*) FROM class_info
UNION ALL SELECT '学院数(学生)', COUNT(DISTINCT college) FROM student
UNION ALL SELECT '学院数(班级)', COUNT(DISTINCT college) FROM class_info
UNION ALL SELECT '2020级人数', COUNT(*) FROM student WHERE grade = '2020级'
UNION ALL SELECT '旧学号残留', COUNT(*) FROM student WHERE student_id LIKE '2021%';

-- 6.2 每班人数（应 24 行且全部 20）
SELECT class_id, COUNT(*) AS cnt
FROM student
GROUP BY class_id
ORDER BY class_id;

-- 6.3 学号格式校验（应 0；正则口径与规则一致）
SELECT COUNT(*) AS bad_student_id
FROM student
WHERE CHAR_LENGTH(student_id) <> 10
   OR student_id NOT REGEXP '^2020(0[1-6])([12])([12])(0[1-9]|1[0-9]|20)$';

-- 6.4 学院 / 专业 / 班级人数统计
SELECT college, major, COUNT(*) AS student_cnt, COUNT(DISTINCT class_id) AS class_cnt
FROM student
GROUP BY college, major
ORDER BY college, major;

SELECT c.college, c.class_name, COUNT(s.id) AS cnt
FROM class_info c
LEFT JOIN student s ON s.class_id = c.id
GROUP BY c.id, c.college, c.class_name
ORDER BY c.id;

-- 6.5 旧学院名残留（student / class_info / teacher 均应 0）
SELECT 'student' AS tbl, COUNT(*) AS old_names
FROM student
WHERE college NOT IN ('计算机学院','经济管理学院','外国语学院','机械工程学院','数学与统计学院','艺术学院')
UNION ALL
SELECT 'class_info', COUNT(*) FROM class_info
WHERE college NOT IN ('计算机学院','经济管理学院','外国语学院','机械工程学院','数学与统计学院','艺术学院')
UNION ALL
SELECT 'teacher', COUNT(*) FROM teacher
WHERE college NOT IN ('计算机学院','经济管理学院','外国语学院','机械工程学院','数学与统计学院','艺术学院');

-- 6.6 学生-班级一致性（应 0）
SELECT COUNT(*) AS mismatch
FROM student s
JOIN class_info c ON c.id = s.class_id
WHERE s.college <> c.college OR s.major <> c.major OR s.grade <> c.grade;

-- 6.7 学号与学院/专业/班级/座号编码一致性（应 0）
SELECT COUNT(*) AS code_mismatch
FROM student s
JOIN class_info c ON c.id = s.class_id
WHERE SUBSTRING(s.student_id, 5, 2) <> LPAD((c.id - 1) DIV 4 + 1, 2, '0')
   OR SUBSTRING(s.student_id, 7, 1) <> ((c.id - 1) MOD 4) DIV 2 + 1
   OR SUBSTRING(s.student_id, 8, 1) <> ((c.id - 1) MOD 2) + 1;

-- 6.8 必填字段空值（应 0）
SELECT COUNT(*) AS empty_fields
FROM student
WHERE student_id IS NULL OR student_id = ''
   OR password IS NULL OR password = ''
   OR name IS NULL OR name = ''
   OR college IS NULL OR college = ''
   OR major IS NULL OR major = ''
   OR grade IS NULL OR grade = ''
   OR class_id IS NULL;

-- 6.9 教师课表与班级映射（应 0 孤儿）
SELECT COUNT(*) AS teacher_course_orphan
FROM teacher_course tc
LEFT JOIN class_info c ON c.id = tc.class_id
WHERE c.id IS NULL OR tc.class_name <> c.class_name;

-- 6.10 学生业务数据引用孤儿检查（user_id → student.id）
SELECT 'student_course' AS tbl, COUNT(*) AS orphan FROM student_course
WHERE user_id NOT IN (SELECT id FROM student)
UNION ALL SELECT 'student_campus_card', COUNT(*) FROM student_campus_card
WHERE user_id NOT IN (SELECT id FROM student)
UNION ALL SELECT 'student_leave_application', COUNT(*) FROM student_leave_application
WHERE user_id NOT IN (SELECT id FROM student)
UNION ALL SELECT 'chat_conversation(STUDENT)', COUNT(*) FROM chat_conversation
WHERE user_type = 'STUDENT' AND user_id NOT IN (SELECT id FROM student)
UNION ALL SELECT 'student_club_member', COUNT(*) FROM student_club_member
WHERE user_id NOT IN (SELECT id FROM student)
UNION ALL SELECT 'student_post', COUNT(*) FROM student_post
WHERE user_id NOT IN (SELECT id FROM student)
UNION ALL SELECT 'health_daily_record', COUNT(*) FROM health_daily_record
WHERE user_id NOT IN (SELECT id FROM student);
