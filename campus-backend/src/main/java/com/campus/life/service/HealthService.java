package com.campus.life.service;

import com.campus.life.dto.HealthAdviceVO;
import com.campus.life.dto.HealthRecordUpsertRequest;
import com.campus.life.dto.HealthRecordVO;
import com.campus.life.dto.HealthSummaryVO;
import com.campus.life.dto.WatchSleepScoreVO;

/**
 * 健康生活服务：数据接入（录入/模拟穿戴数据）+ 规则分析 + AI 建议
 */
public interface HealthService {

    /**
     * 保存/更新某天的健康数据（同一天重复提交即覆盖）
     */
    HealthRecordVO upsertRecord(Long userId, HealthRecordUpsertRequest request);

    /**
     * 查询近 N 天健康数据摘要（含规则引擎分析结论与睡眠评分）
     */
    HealthSummaryVO getSummary(Long userId, Integer days);

    /**
     * 手表端睡眠评分（固定 7 天窗口：时长 45% + 规律性 35% + 静息心率 20%）
     */
    WatchSleepScoreVO getWatchSleepScore(Long userId);

    /**
     * 生成近 N 天模拟穿戴设备数据（演示/联调用，同一天已有记录则覆盖）
     *
     * @return 生成记录条数
     */
    int generateMockData(Long userId, Integer days);

    /**
     * 获取 AI 生活建议（规则结论 + 健康摘要交给 GLM 生成个性化建议）
     */
    HealthAdviceVO getAdvice(Long userId, Integer days);
}
