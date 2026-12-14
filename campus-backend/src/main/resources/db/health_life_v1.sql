-- 健康生活模块：穿戴设备/手动录入的每日生活数据 + 规则与 AI 分析
-- 可重复执行；执行前建议备份 campus_life 库
-- 数据来源设计（统一数据接入层，Health Kit 作为后续真实数据源适配器）：
--   manual     手动录入
--   wearable   模拟穿戴设备数据（演示/联调）
--   health_kit 华为 Health Service Kit（预留，真机适配后启用）

DROP PROCEDURE IF EXISTS campus_health_v1;
DELIMITER //
CREATE PROCEDURE campus_health_v1()
BEGIN
  CREATE TABLE IF NOT EXISTS health_daily_record (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    record_date DATE NOT NULL COMMENT '记录日期',
    steps INT NOT NULL DEFAULT 0 COMMENT '步数',
    sleep_minutes INT NOT NULL DEFAULT 0 COMMENT '睡眠时长（分钟）',
    rest_heart_rate INT NULL COMMENT '静息心率（次/分）',
    sport_minutes INT NULL COMMENT '运动时长（分钟）',
    calories INT NULL COMMENT '消耗热量（千卡）',
    data_source VARCHAR(20) NOT NULL DEFAULT 'manual' COMMENT '数据来源：manual/wearable/health_kit',
    deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0-正常 1-删除',
    create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_health_user_date (user_id, record_date),
    KEY idx_health_user (user_id, record_date)
  ) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '每日健康生活数据';
END //
DELIMITER ;

CALL campus_health_v1();
DROP PROCEDURE IF EXISTS campus_health_v1;

SELECT 'HEALTH MIGRATION OK' AS result,
       COUNT(*) AS table_exists
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'health_daily_record';
