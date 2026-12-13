package com.campus.life.dto;

import lombok.Data;

import java.util.List;

/**
 * 健康数据摘要（近 N 天记录 + 均值 + 规则引擎分析结论）
 */
@Data
public class HealthSummaryVO {

    /** 统计天数 */
    private Integer days;

    /** 实际有记录的天数 */
    private Integer recordDays;

    /** 每日记录（按日期倒序） */
    private List<HealthRecordVO> records;

    /** 日均步数 */
    private Integer avgSteps;

    /** 日均睡眠时长（分钟） */
    private Integer avgSleepMinutes;

    /** 日均静息心率（次/分），无数据为 null */
    private Integer avgRestHeartRate;

    /** 日均运动时长（分钟），无数据为 null */
    private Integer avgSportMinutes;

    /** 规则引擎分析结论 */
    private List<HealthIssueVO> issues;
}
