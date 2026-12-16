package com.campus.life.dto;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Data;

import java.time.LocalDate;

/**
 * 手表端睡眠评分 VO
 * <p>
 * 手表表盘空间有限，只返回评分聚合结果，不返回每日明细。
 * 无法计算的分项一律为 null，客户端需按 null 展示兜底，不能当 0 分处理。
 */
@Data
public class WatchSleepScoreVO {

    /** 综合睡眠评分（0~100）；窗口内无有效睡眠记录时为 null */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private Integer score;

    /** 评分等级：EXCELLENT / GOOD / FAIR / POOR；与 score 同时为 null */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private String level;

    /** 时长分（权重 45%），无有效睡眠记录时为 null */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private Integer durationScore;

    /** 规律性分（权重 35%），有效睡眠不足 3 天时为 null */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private Integer regularityScore;

    /** 心率分（权重 20%），当日无静息心率或心率基线不足 3 天时为 null */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private Integer heartRateScore;

    /** 最近一次有效睡眠时长（小时，保留 1 位小数） */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private Double sleepHours;

    /** 最近一次静息心率（次/分） */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private Integer restingHeartRate;

    /** 个人静息心率基线（窗口内排除当天、至少 3 天的均值） */
    @JsonInclude(JsonInclude.Include.ALWAYS)
    private Integer baselineHeartRate;

    /** 统计窗口天数（固定 7） */
    private Integer windowDays;

    /** 窗口内有效睡眠天数（睡眠时长 > 0） */
    private Integer validDays;

    /** 数据完整度：FULL / LIMITED（有效睡眠不足 3 天或心率基线缺失为 LIMITED） */
    private String dataCompleteness;

    /** 计算日期 */
    private LocalDate calculatedDate;
}
