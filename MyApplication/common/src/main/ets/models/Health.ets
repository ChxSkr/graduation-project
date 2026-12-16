/**
 * 健康生活相关模型（每日生活数据 + 规则分析结论 + AI 建议）
 * 数据来源：manual-手动录入 / wearable-模拟穿戴设备 / health_kit-华为健康服务（预留）
 */

/** 每日健康记录 VO */
export interface HealthRecordVO {
  id: number;
  /** 记录日期 YYYY-MM-DD */
  recordDate: string;
  /** 步数 */
  steps: number;
  /** 睡眠时长（分钟） */
  sleepMinutes: number;
  /** 静息心率（次/分），可能为空 */
  restHeartRate?: number;
  /** 运动时长（分钟），可能为空 */
  sportMinutes?: number;
  /** 消耗热量（千卡），可能为空 */
  calories?: number;
  /** 数据来源：manual/wearable/health_kit */
  dataSource: string;
}

/** 规则引擎分析结论项 */
export interface HealthIssueVO {
  /** 指标名：步数/睡眠/静息心率/运动/数据完整性 */
  name: string;
  /** 等级：good-良好，info-提示，warn-预警 */
  level: string;
  /** 结论描述与建议 */
  message: string;
}

/** 健康数据摘要（近 N 天记录 + 均值 + 规则结论） */
export interface HealthSummaryVO {
  /** 统计天数 */
  days: number;
  /** 实际有记录的天数 */
  recordDays: number;
  /** 每日记录（按日期倒序） */
  records: HealthRecordVO[];
  /** 日均步数 */
  avgSteps: number;
  /** 日均睡眠时长（分钟） */
  avgSleepMinutes: number;
  /** 日均静息心率（次/分），无数据为空 */
  avgRestHeartRate?: number;
  /** 日均运动时长（分钟），无数据为空 */
  avgSportMinutes?: number;
  /** 睡眠评分（0~100），无评分为空 */
  sleepScore?: number | null;
  /** 睡眠评分等级：EXCELLENT / GOOD / FAIR / POOR，无评分为空 */
  sleepScoreLevel?: string | null;
  /** 规则引擎分析结论 */
  issues: HealthIssueVO[];
}

/**
 * 手表端专用睡眠评分（GET /health/sleep-score/watch）
 *
 * 与健康摘要里的 sleepScore 不同，这里额外给出三个分项得分与数据完整度，
 * 供手表设置页展示「评分构成」。分项缺失（如无静息心率）时为 null，调用方按「--」展示。
 */
export interface WatchSleepScoreVO {
  /** 综合睡眠评分 0~100，数据不足或无法计算时为 null */
  score?: number | null;
  /** 评分等级：EXCELLENT / GOOD / FAIR / POOR，无评分时为 null */
  level?: string | null;
  /** 时长分项得分 0~100，可为 null */
  durationScore?: number | null;
  /** 规律性分项得分 0~100，可为 null */
  regularityScore?: number | null;
  /** 静息心率分项得分 0~100，缺少心率数据时为 null */
  heartRateScore?: number | null;
  /** 睡眠时长（小时），可为 null */
  sleepHours?: number | null;
  /** 静息心率（次/分），可为 null */
  restingHeartRate?: number | null;
  /** 个人静息心率基线（次/分），可为 null */
  baselineHeartRate?: number | null;
  /** 统计窗口天数（后端固定返回 7） */
  windowDays?: number | null;
  /** 参与计算的有效天数 */
  validDays: number;
  /** 数据完整度：FULL / LIMITED */
  dataCompleteness?: string | null;
  /** 计算日期 YYYY-MM-DD */
  calculatedDate?: string | null;
}

/** AI 生活建议（规则结论 + GLM 生成文本） */
export interface HealthAdviceVO {
  issues: HealthIssueVO[];
  advice: string;
}

/** 健康数据录入/更新请求（同一天重复提交即覆盖） */
export interface HealthRecordUpsertRequest {
  /** 记录日期 YYYY-MM-DD */
  recordDate: string;
  steps: number;
  /** 睡眠时长（分钟） */
  sleepMinutes: number;
  /** 静息心率（次/分），可选 */
  restHeartRate?: number;
  /** 运动时长（分钟），可选 */
  sportMinutes?: number;
  /** 消耗热量（千卡），可选 */
  calories?: number;
  /** 数据来源：manual/wearable，缺省 manual */
  dataSource?: string;
}
