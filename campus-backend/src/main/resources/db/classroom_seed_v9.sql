-- ============================================================
-- 教室基础数据导入（400 间）
-- 目标表：campus_life.classroom（不改表结构、不加列、不改索引）
-- 覆盖范围：教学楼 1~6 栋 + 实验楼 1~2 栋，每栋 5 层，每层 10 间
-- 唯一约束：uk_name(name)，本脚本依赖该唯一键实现幂等
--
-- 命名规则（沿用课程数据里已有的 A101 风格）：
--   教室名称 name = 楼栋字母 + 楼层(1位) + 序号(2位)
--     例：A101 = A 栋 1 层 01 室；H510 = H 栋 5 层 10 室
--   每层序号 01~10，因此 1 层为 101~110，5 层为 501~510
--   楼栋字母映射：A~F = 教学楼 1~6 栋，G~H = 实验楼 1~2 栋
--   building 字段同时写入中文楼栋名，便于直接阅读与按楼栋统计
--
-- 字段取值：
--   floor    = 1~5
--   capacity = 教学楼 60，实验楼 40
--   type     = 教学楼 lecture，实验楼 lab
--   status   = 1（空闲）
--
-- 幂等：ON DUPLICATE KEY UPDATE id = id，重复执行不新增、不覆盖已有行
-- 执行：mysql --host=127.0.0.1 --port=3306 --user=root -p campus_life < classroom_seed_v9.sql
-- 备份：db-backup/classroom_backup_20261215.sql（导入前导出，原表 0 行）
-- ============================================================

USE `campus_life`;

START TRANSACTION;

INSERT INTO `classroom` (`name`, `building`, `floor`, `capacity`, `type`, `status`)
WITH RECURSIVE `seq` (`n`) AS (
    SELECT 0
    UNION ALL
    SELECT `n` + 1 FROM `seq` WHERE `n` < 399
)
SELECT
    CONCAT(CHAR(65 + FLOOR(`n` / 50)), FLOOR((`n` % 50) / 10) + 1, LPAD(`n` % 10 + 1, 2, '0')),
    CASE WHEN FLOOR(`n` / 50) < 6
         THEN CONCAT('教学楼', FLOOR(`n` / 50) + 1, '栋')
         ELSE CONCAT('实验楼', FLOOR(`n` / 50) - 5, '栋')
    END,
    FLOOR((`n` % 50) / 10) + 1,
    CASE WHEN FLOOR(`n` / 50) < 6 THEN 60 ELSE 40 END,
    CASE WHEN FLOOR(`n` / 50) < 6 THEN 'lecture' ELSE 'lab' END,
    1
FROM `seq`
ON DUPLICATE KEY UPDATE `id` = `id`;

COMMIT;

-- 校验 1：总数与去重
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT `name`) AS distinct_names FROM `classroom`;

-- 校验 2：各楼栋数量
SELECT `building`, COUNT(*) AS room_count, MIN(`floor`) AS min_floor, MAX(`floor`) AS max_floor
FROM `classroom` GROUP BY `building` ORDER BY MIN(`id`);

-- 校验 3：各楼层数量
SELECT `floor`, COUNT(*) AS room_count FROM `classroom` GROUP BY `floor` ORDER BY `floor`;

-- 校验 4：空字段检查（期望全部为 0）
SELECT
    SUM(`name` IS NULL OR `name` = '')         AS empty_name,
    SUM(`building` IS NULL OR `building` = '') AS empty_building,
    SUM(`floor` IS NULL)                       AS null_floor,
    SUM(`capacity` IS NULL)                    AS null_capacity,
    SUM(`type` IS NULL OR `type` = '')         AS empty_type,
    SUM(`status` IS NULL)                      AS null_status
FROM `classroom`;

-- 校验 5：样例
SELECT * FROM `classroom` WHERE `name` IN ('A101','A110','C305','F510','G101','H510') ORDER BY `name`;
