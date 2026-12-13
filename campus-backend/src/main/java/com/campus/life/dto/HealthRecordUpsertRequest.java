package com.campus.life.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.time.LocalDate;

/**
 * 健康数据录入/更新请求（同一天重复提交即覆盖更新）
 */
@Data
public class HealthRecordUpsertRequest {

    @NotNull(message = "记录日期不能为空")
    private LocalDate recordDate;

    @NotNull(message = "步数不能为空")
    @Min(value = 0, message = "步数不能为负数")
    @Max(value = 100000, message = "步数超出合理范围")
    private Integer steps;

    /** 睡眠时长（分钟） */
    @NotNull(message = "睡眠时长不能为空")
    @Min(value = 0, message = "睡眠时长不能为负数")
    @Max(value = 1440, message = "睡眠时长不能超过 24 小时")
    private Integer sleepMinutes;

    /** 静息心率（次/分），可选 */
    @Min(value = 30, message = "静息心率超出合理范围")
    @Max(value = 220, message = "静息心率超出合理范围")
    private Integer restHeartRate;

    /** 运动时长（分钟），可选 */
    @Min(value = 0, message = "运动时长不能为负数")
    @Max(value = 1440, message = "运动时长不能超过 24 小时")
    private Integer sportMinutes;

    /** 消耗热量（千卡），可选 */
    @Min(value = 0, message = "消耗热量不能为负数")
    @Max(value = 20000, message = "消耗热量超出合理范围")
    private Integer calories;

    /** 数据来源：manual/wearable，缺省 manual */
    private String dataSource;
}
