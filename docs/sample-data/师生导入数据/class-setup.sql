-- ============================================================
-- 班级配置：为「师生导入数据」中的 100 名学生建班并分班
-- 前置：已通过 POST /api/admin/users/import 导入 20 名教师 + 100 名学生
-- 说明：本脚本等价于走管理端接口（POST /admin/class 与 /admin/class/{id}/students）的批量版本，
--       班级 ID 由自增生成，故分班用「年级 + 专业」关联而非硬编码 ID。
-- 幂等：重复执行不会重复建班（按班级名判重）、不会重复分班（class_id IS NULL 限定）
-- ============================================================

-- ---------- 1. 新建 6 个班级（软件工程 / 计算机科学与技术 复用既有班级，故不重复创建） ----------
INSERT INTO class_info (class_name, grade, major, college, counselor, remark)
SELECT * FROM (
  SELECT '2021级人工智能'             AS class_name, '2021级' AS grade, '人工智能'             AS major, '人工智能学院'         AS college, '黄立新' AS counselor, '伴随 100 名学生批量导入（会话 #040）一并创建' AS remark
  UNION ALL SELECT '2021级数据科学与大数据技术', '2021级', '数据科学与大数据技术', '计算机与软件工程学院', '李文轩', '伴随 100 名学生批量导入（会话 #040）一并创建'
  UNION ALL SELECT '2021级网络工程',             '2021级', '网络工程',             '计算机与软件工程学院', '张建军', '伴随 100 名学生批量导入（会话 #040）一并创建'
  UNION ALL SELECT '2021级信息安全',             '2021级', '信息安全',             '网络空间安全学院',     '胡建平', '伴随 100 名学生批量导入（会话 #040）一并创建'
  UNION ALL SELECT '2021级物联网工程',           '2021级', '物联网工程',           '物联网工程学院',       '高丽娟', '伴随 100 名学生批量导入（会话 #040）一并创建'
  UNION ALL SELECT '2021级数字媒体技术',         '2021级', '数字媒体技术',         '数字媒体学院',         '谢子豪', '伴随 100 名学生批量导入（会话 #040）一并创建'
) t
WHERE NOT EXISTS (
  SELECT 1 FROM class_info c WHERE c.class_name = t.class_name AND c.deleted = 0
);

-- ---------- 2. 按「年级 + 专业」分班（仅处理尚未分班的学生） ----------
UPDATE student s
  JOIN class_info c
    ON c.grade = s.grade AND c.major = s.major AND c.deleted = 0
   SET s.class_id = c.id
 WHERE s.deleted = 0
   AND s.class_id IS NULL;

-- ---------- 3. 校验：各班级人数与未分班数 ----------
SELECT c.id, c.class_name, c.grade, c.major, c.college, c.counselor,
       COUNT(s.id) AS 人数
  FROM class_info c
  LEFT JOIN student s ON s.class_id = c.id AND s.deleted = 0
 WHERE c.deleted = 0
 GROUP BY c.id
 ORDER BY c.id;

SELECT COUNT(*) AS 未分班学生数 FROM student WHERE deleted = 0 AND class_id IS NULL;

-- ============================================================
-- 预期结果（本次实际执行结果，经接口核验一致）：
--   id=1  2021级软件工程                37 人（19 既有 + 18 新导入）
--   id=2  2021级计科1班                 19 人（ 1 既有 + 18 新导入）
--   id=6  2021级人工智能                14 人
--   id=7  2021级数据科学与大数据技术     14 人
--   id=8  2021级网络工程                12 人
--   id=9  2021级信息安全                12 人
--   id=10 2021级物联网工程               6 人
--   id=11 2021级数字媒体技术             6 人
--   合计 120 人；未分班 0
-- ============================================================
