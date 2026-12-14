package com.campus.life.dto;

import lombok.Data;

import java.time.LocalDate;

/**
 * 每日健康数据 VO
 */
@Data
public class HealthRecordVO {

    private Long id;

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

    /** 数据来源：manual/wearable/health_kit */
    private String dataSource;
}
