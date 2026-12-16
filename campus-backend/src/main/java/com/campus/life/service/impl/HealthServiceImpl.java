package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.ai.GlmClient;
import com.campus.life.common.BusinessException;
import com.campus.life.dto.HealthAdviceVO;
import com.campus.life.dto.HealthIssueVO;
import com.campus.life.dto.HealthRecordUpsertRequest;
import com.campus.life.dto.HealthRecordVO;
import com.campus.life.dto.HealthSummaryVO;
import com.campus.life.dto.WatchSleepScoreVO;
import com.campus.life.entity.HealthDailyRecord;
import com.campus.life.mapper.HealthDailyRecordMapper;
import com.campus.life.service.HealthService;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.concurrent.ThreadLocalRandom;

/**
 * 健康生活服务实现
 * <p>
 * 分析链路（双层）：
 * 1. 规则引擎：对步数/睡眠/静息心率/运动按阈值输出可解释的 good/info/warn 结论；
 * 2. AI 建议：把健康摘要 JSON + 规则结论交给 GLM，生成个性化自然语言生活建议。
 * <p>
 * 数据接入层：manual（手动录入）与 wearable（模拟穿戴数据）共用同一张表与同一分析链路，
 * 后续接入华为 Health Service Kit 只需新增数据源适配器写入本表。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class HealthServiceImpl implements HealthService {

    private static final Set<String> DATA_SOURCES = Set.of("manual", "wearable", "health_kit");

    /** 睡眠评分固定取最近 7 天数据，与查询的 days 参数无关 */
    private static final int SLEEP_SCORE_WINDOW_DAYS = 7;

    /** 计算睡眠规律性所需的最少有效记录天数 */
    private static final int SLEEP_REGULARITY_MIN_DAYS = 3;

    private static final double SLEEP_DURATION_WEIGHT = 0.7;

    private static final double SLEEP_REGULARITY_WEIGHT = 0.3;

    /** 手表端睡眠评分固定 7 天窗口 */
    private static final int WATCH_SLEEP_WINDOW_DAYS = 7;

    /** 手表端睡眠评分分项权重：时长 45% / 规律性 35% / 静息心率 20% */
    private static final double WATCH_DURATION_WEIGHT = 0.45;

    private static final double WATCH_REGULARITY_WEIGHT = 0.35;

    private static final double WATCH_HEART_RATE_WEIGHT = 0.2;

    private static final String ADVICE_SYSTEM_PROMPT =
            "你是校园健康生活顾问，面向大学生群体。请根据用户提供的生活数据摘要和规则分析结论，"
                    + "给出 3~5 条具体、可执行的个性化生活建议，每条一行、以序号开头，总字数不超过 300 字。"
                    + "要求：结合数据说话（引用具体数值）；建议贴合校园生活场景（课间、自习、宿舍作息等）；"
                    + "不要做医疗诊断，若数据明显异常只提醒咨询校医；语气友好自然。";

    private final HealthDailyRecordMapper healthDailyRecordMapper;
    private final GlmClient glmClient;

    // MARK: - 数据接入

    @Override
    public HealthRecordVO upsertRecord(Long userId, HealthRecordUpsertRequest request) {
        LocalDate date = request.getRecordDate();
        if (date.isAfter(LocalDate.now())) {
            throw new BusinessException("记录日期不能晚于今天");
        }

        String dataSource = request.getDataSource();
        if (dataSource == null || dataSource.isBlank() || !DATA_SOURCES.contains(dataSource)) {
            dataSource = "manual";
        }

        HealthDailyRecord record = healthDailyRecordMapper.selectOne(new LambdaQueryWrapper<HealthDailyRecord>()
                .eq(HealthDailyRecord::getUserId, userId)
                .eq(HealthDailyRecord::getRecordDate, date));
        if (record == null) {
            record = new HealthDailyRecord();
            record.setUserId(userId);
            record.setRecordDate(date);
        }
        record.setSteps(request.getSteps());
        record.setSleepMinutes(request.getSleepMinutes());
        record.setRestHeartRate(request.getRestHeartRate());
        record.setSportMinutes(request.getSportMinutes());
        record.setCalories(request.getCalories());
        record.setDataSource(dataSource);

        if (record.getId() == null) {
            healthDailyRecordMapper.insert(record);
        } else {
            healthDailyRecordMapper.updateById(record);
        }
        return toVO(record);
    }

    @Override
    public int generateMockData(Long userId, Integer days) {
        int rangeDays = normalizeDays(days);
        LocalDate today = LocalDate.now();
        int count = 0;
        for (int i = 0; i < rangeDays; i++) {
            LocalDate date = today.minusDays(i);
            HealthRecordUpsertRequest mock = buildMockRecord(date);
            upsertRecord(userId, mock);
            count++;
        }
        log.info("用户 {} 生成 {} 天模拟穿戴数据", userId, count);
        return count;
    }

    /**
     * 模拟一条符合真实穿戴设备量纲的数据（含工作日/周末作息差异）
     */
    private HealthRecordUpsertRequest buildMockRecord(LocalDate date) {
        ThreadLocalRandom random = ThreadLocalRandom.current();
        boolean weekend = date.getDayOfWeek().getValue() >= 6;

        int sleepMinutes = weekend
                ? random.nextInt(420, 580)
                : random.nextInt(330, 500);
        int steps = weekend
                ? random.nextInt(2500, 9000)
                : random.nextInt(4000, 13000);
        int sportMinutes = random.nextInt(10) < 4 ? random.nextInt(20, 80) : 0;
        int restHeartRate = Math.max(58, Math.min(95, 82 - sleepMinutes / 60 + random.nextInt(-4, 5)));
        int calories = 1800 + steps / 25 + sportMinutes * 6 + random.nextInt(-100, 101);

        HealthRecordUpsertRequest mock = new HealthRecordUpsertRequest();
        mock.setRecordDate(date);
        mock.setSteps(steps);
        mock.setSleepMinutes(sleepMinutes);
        mock.setRestHeartRate(restHeartRate);
        mock.setSportMinutes(sportMinutes);
        mock.setCalories(calories);
        mock.setDataSource("wearable");
        return mock;
    }

    // MARK: - 查询与规则分析

    @Override
    public HealthSummaryVO getSummary(Long userId, Integer days) {
        int rangeDays = normalizeDays(days);
        LocalDate startDate = LocalDate.now().minusDays(rangeDays - 1L);

        List<HealthDailyRecord> records = healthDailyRecordMapper.selectList(new LambdaQueryWrapper<HealthDailyRecord>()
                .eq(HealthDailyRecord::getUserId, userId)
                .ge(HealthDailyRecord::getRecordDate, startDate)
                .orderByDesc(HealthDailyRecord::getRecordDate));

        HealthSummaryVO summary = new HealthSummaryVO();
        summary.setDays(rangeDays);
        summary.setRecordDays(records.size());

        List<HealthRecordVO> voList = new ArrayList<>();
        for (HealthDailyRecord record : records) {
            voList.add(toVO(record));
        }
        summary.setRecords(voList);

        // 均值（步数/睡眠按 0 兜底参与均值，心率/运动只对有值的天数求均值）
        summary.setAvgSteps(avgOf(records, HealthDailyRecord::getSteps, true));
        summary.setAvgSleepMinutes(avgOf(records, HealthDailyRecord::getSleepMinutes, true));
        summary.setAvgRestHeartRate(avgOfNullable(records, HealthDailyRecord::getRestHeartRate));
        summary.setAvgSportMinutes(avgOfNullable(records, HealthDailyRecord::getSportMinutes));
        applySleepScore(summary, userId);

        summary.setIssues(analyze(summary, rangeDays));
        return summary;
    }

    /**
     * 睡眠评分：时长分（最近一次有效睡眠）× 0.7 + 规律性分（近 7 天睡眠时长标准差）× 0.3。
     * <p>
     * 近 7 天有效睡眠记录少于 3 天时规律性无法计算，评分与等级同时置为 null（不返回 0 分）。
     */
    private void applySleepScore(HealthSummaryVO summary, Long userId) {
        LocalDate startDate = LocalDate.now().minusDays(SLEEP_SCORE_WINDOW_DAYS - 1L);
        List<HealthDailyRecord> sleepRecords = healthDailyRecordMapper.selectList(
                new LambdaQueryWrapper<HealthDailyRecord>()
                        .eq(HealthDailyRecord::getUserId, userId)
                        .ge(HealthDailyRecord::getRecordDate, startDate)
                        .isNotNull(HealthDailyRecord::getSleepMinutes)
                        .orderByDesc(HealthDailyRecord::getRecordDate));

        List<Double> sleepHours = new ArrayList<>();
        for (HealthDailyRecord record : sleepRecords) {
            sleepHours.add(record.getSleepMinutes() / 60.0);
        }
        if (sleepHours.size() < SLEEP_REGULARITY_MIN_DAYS) {
            summary.setSleepScore(null);
            summary.setSleepScoreLevel(null);
            return;
        }

        int durationScore = sleepDurationScore(sleepHours.get(0));
        int regularityScore = sleepRegularityScore(sleepHours);
        int total = (int) Math.round(durationScore * SLEEP_DURATION_WEIGHT + regularityScore * SLEEP_REGULARITY_WEIGHT);
        summary.setSleepScore(total);
        summary.setSleepScoreLevel(sleepScoreLevel(total));
    }

    /**
     * 时长分：7~9 小时 100；6~7 或 9~10 小时 80；5~6 或 10~11 小时 60；其余 40
     */
    private int sleepDurationScore(double hours) {
        if (hours >= 7 && hours <= 9) {
            return 100;
        }
        if ((hours >= 6 && hours < 7) || (hours > 9 && hours <= 10)) {
            return 80;
        }
        if ((hours >= 5 && hours < 6) || (hours > 10 && hours <= 11)) {
            return 60;
        }
        return 40;
    }

    /**
     * 规律性分：近 7 天睡眠时长标准差 ≤0.5 小时 100、≤1 小时 80、≤1.5 小时 60，否则 40
     */
    private int sleepRegularityScore(List<Double> sleepHours) {
        double mean = 0;
        for (double hours : sleepHours) {
            mean += hours;
        }
        mean /= sleepHours.size();

        double variance = 0;
        for (double hours : sleepHours) {
            variance += (hours - mean) * (hours - mean);
        }
        double std = Math.sqrt(variance / sleepHours.size());

        if (std <= 0.5) {
            return 100;
        }
        if (std <= 1.0) {
            return 80;
        }
        if (std <= 1.5) {
            return 60;
        }
        return 40;
    }

    private String sleepScoreLevel(int score) {
        if (score >= 85) {
            return "EXCELLENT";
        }
        if (score >= 70) {
            return "GOOD";
        }
        if (score >= 55) {
            return "FAIR";
        }
        return "POOR";
    }

    // MARK: - 手表睡眠评分

    @Override
    public WatchSleepScoreVO getWatchSleepScore(Long userId) {
        LocalDate today = LocalDate.now();
        LocalDate startDate = today.minusDays(WATCH_SLEEP_WINDOW_DAYS - 1L);

        List<HealthDailyRecord> records = healthDailyRecordMapper.selectList(
                new LambdaQueryWrapper<HealthDailyRecord>()
                        .eq(HealthDailyRecord::getUserId, userId)
                        .ge(HealthDailyRecord::getRecordDate, startDate)
                        .le(HealthDailyRecord::getRecordDate, today)
                        .orderByDesc(HealthDailyRecord::getRecordDate));

        WatchSleepScoreVO vo = new WatchSleepScoreVO();
        vo.setWindowDays(WATCH_SLEEP_WINDOW_DAYS);
        vo.setCalculatedDate(today);

        // 有效睡眠：窗口内睡眠时长 > 0 的记录；保持日期倒序，首条即最近一次有效睡眠
        List<Double> sleepHours = new ArrayList<>();
        for (HealthDailyRecord record : records) {
            Integer minutes = record.getSleepMinutes();
            if (minutes != null && minutes > 0) {
                sleepHours.add(minutes / 60.0);
            }
        }
        vo.setValidDays(sleepHours.size());
        applyWatchHeartRate(vo, records, today);

        if (sleepHours.isEmpty()) {
            // 无有效睡眠记录：评分、等级与睡眠分项都保持 null，不返回 0 分
            vo.setDataCompleteness("LIMITED");
            return vo;
        }

        vo.setSleepHours(roundToOneDecimal(sleepHours.get(0)));
        vo.setDurationScore(sleepDurationScore(sleepHours.get(0)));
        if (sleepHours.size() >= SLEEP_REGULARITY_MIN_DAYS) {
            vo.setRegularityScore(sleepRegularityScore(sleepHours));
        }
        vo.setScore(weightedWatchScore(vo));
        vo.setLevel(vo.getScore() == null ? null : sleepScoreLevel(vo.getScore()));
        vo.setDataCompleteness(sleepHours.size() < SLEEP_REGULARITY_MIN_DAYS || vo.getBaselineHeartRate() == null
                ? "LIMITED" : "FULL");
        return vo;
    }

    /**
     * 心率分：窗口内排除当天、至少 3 天的静息心率均值为个人基线，当日与基线偏差越小得分越高。
     * 基线只用真实有值的天数计算，不补 0；当天没有静息心率时心率分为 null。
     */
    private void applyWatchHeartRate(WatchSleepScoreVO vo, List<HealthDailyRecord> records, LocalDate today) {
        Integer latestHeartRate = null;
        Integer todayHeartRate = null;
        long baselineSum = 0;
        int baselineDays = 0;

        for (HealthDailyRecord record : records) {
            Integer heartRate = record.getRestHeartRate();
            if (heartRate == null) {
                continue;
            }
            if (latestHeartRate == null) {
                latestHeartRate = heartRate;
            }
            if (record.getRecordDate().isEqual(today)) {
                todayHeartRate = heartRate;
            } else if (record.getRecordDate().isBefore(today)) {
                baselineSum += heartRate;
                baselineDays++;
            }
        }

        vo.setRestingHeartRate(latestHeartRate);
        if (baselineDays < SLEEP_REGULARITY_MIN_DAYS) {
            return;
        }
        int baseline = (int) Math.round((double) baselineSum / baselineDays);
        vo.setBaselineHeartRate(baseline);
        if (todayHeartRate != null) {
            vo.setHeartRateScore(heartRateScore(Math.abs(todayHeartRate - baseline)));
        }
    }

    /**
     * 心率分：偏差 ≤3 → 100、≤5 → 80、≤8 → 60，其余 40
     */
    private int heartRateScore(int deviation) {
        if (deviation <= 3) {
            return 100;
        }
        if (deviation <= 5) {
            return 80;
        }
        if (deviation <= 8) {
            return 60;
        }
        return 40;
    }

    /**
     * 按可用分项权重归一化加权：缺失分项剔除并重新归一化，不按 0 分或默认分参与
     */
    private Integer weightedWatchScore(WatchSleepScoreVO vo) {
        double weightedSum = 0;
        double weightSum = 0;

        if (vo.getDurationScore() != null) {
            weightedSum += vo.getDurationScore() * WATCH_DURATION_WEIGHT;
            weightSum += WATCH_DURATION_WEIGHT;
        }
        if (vo.getRegularityScore() != null) {
            weightedSum += vo.getRegularityScore() * WATCH_REGULARITY_WEIGHT;
            weightSum += WATCH_REGULARITY_WEIGHT;
        }
        if (vo.getHeartRateScore() != null) {
            weightedSum += vo.getHeartRateScore() * WATCH_HEART_RATE_WEIGHT;
            weightSum += WATCH_HEART_RATE_WEIGHT;
        }
        if (weightSum == 0) {
            return null;
        }
        return (int) Math.round(weightedSum / weightSum);
    }

    private double roundToOneDecimal(double value) {
        return Math.round(value * 10) / 10.0;
    }

    /**
     * 规则引擎：基于近 N 天均值输出可解释的健康结论
     */
    private List<HealthIssueVO> analyze(HealthSummaryVO summary, int rangeDays) {
        List<HealthIssueVO> issues = new ArrayList<>();

        Integer avgSteps = summary.getAvgSteps();
        if (avgSteps == null) {
            issues.add(new HealthIssueVO("数据完整性", "warn", "近 " + rangeDays + " 天还没有任何健康数据，请先录入数据或生成模拟穿戴数据"));
            return issues;
        }

        if (summary.getRecordDays() < rangeDays) {
            issues.add(new HealthIssueVO("数据完整性", "info",
                    "近 " + rangeDays + " 天有 " + summary.getRecordDays() + " 天记录，数据越完整分析越准确"));
        }

        // 步数（参考 WHO 建议的每日 6000+ 步）
        if (avgSteps < 4000) {
            issues.add(new HealthIssueVO("步数", "warn",
                    "日均步数仅 " + avgSteps + " 步，活动量明显不足，建议利用课间多走动、饭后散步，争取日均 6000 步以上"));
        } else if (avgSteps < 6000) {
            issues.add(new HealthIssueVO("步数", "info",
                    "日均步数 " + avgSteps + " 步，接近健康水平，可以再增加一些户外活动"));
        } else {
            issues.add(new HealthIssueVO("步数", "good", "日均步数 " + avgSteps + " 步，达到健康生活建议水平，继续保持"));
        }

        // 睡眠（参考大学生建议 7~9 小时）
        Integer avgSleep = summary.getAvgSleepMinutes();
        if (avgSleep != null) {
            int hours = avgSleep / 60;
            int minutes = avgSleep % 60;
            String sleepText = hours + "小时" + minutes + "分";
            if (avgSleep < 360) {
                issues.add(new HealthIssueVO("睡眠", "warn",
                        "日均睡眠仅 " + sleepText + "，长期不足会影响课堂状态与记忆力，建议尽量在 23:30 前入睡"));
            } else if (avgSleep < 420) {
                issues.add(new HealthIssueVO("睡眠", "info",
                        "日均睡眠 " + sleepText + "，略低于建议水平，可适当提前入睡"));
            } else if (avgSleep > 600) {
                issues.add(new HealthIssueVO("睡眠", "info",
                        "日均睡眠 " + sleepText + "，睡眠偏多，注意保持规律作息"));
            } else {
                issues.add(new HealthIssueVO("睡眠", "good", "日均睡眠 " + sleepText + "，作息良好，继续保持"));
            }
        }

        // 静息心率（成人正常范围 60~100，长期偏高需关注）
        Integer avgHeartRate = summary.getAvgRestHeartRate();
        if (avgHeartRate != null) {
            if (avgHeartRate > 95) {
                issues.add(new HealthIssueVO("静息心率", "warn",
                        "日均静息心率 " + avgHeartRate + " 次/分，偏高，建议关注休息与压力情况，必要时咨询校医"));
            } else if (avgHeartRate > 88) {
                issues.add(new HealthIssueVO("静息心率", "info",
                        "日均静息心率 " + avgHeartRate + " 次/分，略偏高，保证睡眠并适量运动有助改善"));
            } else {
                issues.add(new HealthIssueVO("静息心率", "good", "日均静息心率 " + avgHeartRate + " 次/分，处于良好区间"));
            }
        }

        // 运动（参考每周 150 分钟中等强度）
        Integer avgSport = summary.getAvgSportMinutes();
        if (avgSport != null) {
            if (avgSport < 30) {
                issues.add(new HealthIssueVO("运动", "info",
                        "日均运动 " + avgSport + " 分钟，低于建议水平，建议每周累计 150 分钟中等强度运动（如慢跑、球类）"));
            } else {
                issues.add(new HealthIssueVO("运动", "good", "日均运动 " + avgSport + " 分钟，运动量充足"));
            }
        }

        return issues;
    }

    // MARK: - AI 建议

    @Override
    public HealthAdviceVO getAdvice(Long userId, Integer days) {
        int rangeDays = normalizeDays(days);
        HealthSummaryVO summary = getSummary(userId, rangeDays);
        if (summary.getRecords().isEmpty()) {
            throw new BusinessException("暂无健康数据，请先录入或生成模拟穿戴数据后再获取建议");
        }

        HealthAdviceVO result = new HealthAdviceVO();
        result.setIssues(summary.getIssues());
        result.setAdvice(callGlmForAdvice(summary, rangeDays));
        return result;
    }

    private String callGlmForAdvice(HealthSummaryVO summary, int rangeDays) {
        ObjectNode payload = buildAdvicePayload(summary, rangeDays);

        ArrayNode messages = com.fasterxml.jackson.databind.node.JsonNodeFactory.instance.arrayNode();
        ObjectNode system = messages.addObject();
        system.put("role", "system");
        system.put("content", ADVICE_SYSTEM_PROMPT);
        ObjectNode user = messages.addObject();
        user.put("role", "user");
        user.put("content", "以下是我近 " + rangeDays + " 天的生活数据摘要与规则分析结论，请给出个性化生活建议：\n" + payload.toString());

        return GlmClient.getContent(glmClient.chatCompletion(messages, null));
    }

    /**
     * 组装给大模型的健康摘要（紧凑 JSON，控制 token）
     */
    private ObjectNode buildAdvicePayload(HealthSummaryVO summary, int rangeDays) {
        ObjectNode payload = com.fasterxml.jackson.databind.node.JsonNodeFactory.instance.objectNode();
        payload.put("统计天数", rangeDays);
        payload.put("有记录天数", summary.getRecordDays());
        payload.put("日均步数", summary.getAvgSteps());
        if (summary.getAvgSleepMinutes() != null) {
            payload.put("日均睡眠分钟", summary.getAvgSleepMinutes());
        }
        if (summary.getAvgRestHeartRate() != null) {
            payload.put("日均静息心率", summary.getAvgRestHeartRate());
        }
        if (summary.getAvgSportMinutes() != null) {
            payload.put("日均运动分钟", summary.getAvgSportMinutes());
        }

        // 近 3 天明细，便于模型结合趋势
        ArrayNode recent = payload.putArray("近三日明细");
        int limit = Math.min(3, summary.getRecords().size());
        for (int i = 0; i < limit; i++) {
            HealthRecordVO record = summary.getRecords().get(i);
            ObjectNode item = recent.addObject();
            item.put("日期", record.getRecordDate().toString());
            item.put("步数", record.getSteps());
            item.put("睡眠分钟", record.getSleepMinutes());
            if (record.getRestHeartRate() != null) {
                item.put("静息心率", record.getRestHeartRate());
            }
            if (record.getSportMinutes() != null) {
                item.put("运动分钟", record.getSportMinutes());
            }
        }

        ArrayNode issueArray = payload.putArray("规则分析结论");
        for (HealthIssueVO issue : summary.getIssues()) {
            ObjectNode item = issueArray.addObject();
            item.put("指标", issue.getName());
            item.put("等级", issue.getLevel());
            item.put("结论", issue.getMessage());
        }
        return payload;
    }

    // MARK: - 工具方法

    private int normalizeDays(Integer days) {
        if (days == null || days < 1) {
            return 7;
        }
        return Math.min(days, 30);
    }

    private HealthRecordVO toVO(HealthDailyRecord record) {
        HealthRecordVO vo = new HealthRecordVO();
        vo.setId(record.getId());
        vo.setRecordDate(record.getRecordDate());
        vo.setSteps(record.getSteps());
        vo.setSleepMinutes(record.getSleepMinutes());
        vo.setRestHeartRate(record.getRestHeartRate());
        vo.setSportMinutes(record.getSportMinutes());
        vo.setCalories(record.getCalories());
        vo.setDataSource(record.getDataSource());
        return vo;
    }

    private Integer avgOf(List<HealthDailyRecord> records,
                          java.util.function.Function<HealthDailyRecord, Integer> getter,
                          boolean zeroAsValid) {
        if (records.isEmpty()) {
            return null;
        }
        long sum = 0;
        for (HealthDailyRecord record : records) {
            Integer value = getter.apply(record);
            sum += value == null ? 0 : value;
        }
        // zeroAsValid=false 时跳过 0 值（用于可选字段），此处步数/睡眠 0 也计入均值
        if (!zeroAsValid && sum == 0) {
            return 0;
        }
        return (int) Math.round((double) sum / records.size());
    }

    private Integer avgOfNullable(List<HealthDailyRecord> records,
                                  java.util.function.Function<HealthDailyRecord, Integer> getter) {
        long sum = 0;
        int count = 0;
        for (HealthDailyRecord record : records) {
            Integer value = getter.apply(record);
            if (value != null) {
                sum += value;
                count++;
            }
        }
        if (count == 0) {
            return null;
        }
        return (int) Math.round((double) sum / count);
    }
}
