package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

/**
 * 每日健康生活数据实体（穿戴设备 / 手动录入）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("health_daily_record")
public class HealthDailyRecord extends BaseEntity {

    /** 用户ID */
    private Long userId;

    /** 记录日期 */
    private LocalDate recordDate;

    /** 步数 */
    private Integer steps;

    /** 睡眠时长（分钟） */
    private Integer sleepMinutes;

    /** 静息心率（次/分） */
    private Integer restHeartRate;

    /** 运动时长（分钟） */
    private Integer sportMinutes;

    /** 消耗热量（千卡） */
    private Integer calories;

    /** 数据来源：manual-手动录入，wearable-模拟穿戴设备，health_kit-华为健康服务（预留） */
    private String dataSource;
}
