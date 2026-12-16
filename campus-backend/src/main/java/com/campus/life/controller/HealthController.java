package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.HealthAdviceVO;
import com.campus.life.dto.HealthRecordUpsertRequest;
import com.campus.life.dto.HealthRecordVO;
import com.campus.life.dto.HealthSummaryVO;
import com.campus.life.dto.WatchSleepScoreVO;
import com.campus.life.service.HealthService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 健康生活控制器
 * 路径前缀：/health
 */
@RestController
@RequestMapping("/health")
@RequiredArgsConstructor
public class HealthController {

    private final HealthService healthService;

    /**
     * 保存/更新某天的健康数据（手动录入，同一天重复提交即覆盖）
     * POST /api/health/record
     */
    @PostMapping("/record")
    public Result<HealthRecordVO> saveRecord(@Valid @RequestBody HealthRecordUpsertRequest request) {
        return Result.success(healthService.upsertRecord(UserContext.getUserId(), request), "保存成功");
    }

    /**
     * 查询近 N 天健康数据摘要（含规则引擎分析结论与睡眠评分）
     * GET /api/health/summary?days=7
     */
    @GetMapping("/summary")
    public Result<HealthSummaryVO> getSummary(@RequestParam(required = false, defaultValue = "7") Integer days) {
        return Result.success(healthService.getSummary(UserContext.getUserId(), days));
    }

    /**
     * 手表专用睡眠评分（固定 7 天窗口：时长 45% + 规律性 35% + 静息心率 20%）
     * GET /api/health/sleep-score/watch
     */
    @GetMapping("/sleep-score/watch")
    public Result<WatchSleepScoreVO> getWatchSleepScore() {
        return Result.success(healthService.getWatchSleepScore(UserContext.getUserId()));
    }

    /**
     * 生成近 N 天模拟穿戴设备数据（演示/联调用）
     * POST /api/health/mock/generate?days=7
     */
    @PostMapping("/mock/generate")
    public Result<String> generateMockData(@RequestParam(required = false, defaultValue = "7") Integer days) {
        int count = healthService.generateMockData(UserContext.getUserId(), days);
        return Result.success("已生成近 " + count + " 天模拟穿戴数据", "生成成功");
    }

    /**
     * 获取 AI 生活建议（规则结论 + GLM 生成个性化建议）
     * GET /api/health/advice?days=7
     */
    @GetMapping("/advice")
    public Result<HealthAdviceVO> getAdvice(@RequestParam(required = false, defaultValue = "7") Integer days) {
        return Result.success(healthService.getAdvice(UserContext.getUserId(), days));
    }
}
