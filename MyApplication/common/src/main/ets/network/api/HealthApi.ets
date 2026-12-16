import { HttpClient } from '../HttpClient';
import { HealthAdviceVO, HealthRecordUpsertRequest, HealthRecordVO, HealthSummaryVO, WatchSleepScoreVO } from '../../models/Health';

/**
 * 健康生活相关 API（数据接入 / 摘要与规则分析 / AI 建议）
 */
export class HealthApi {
  /** 保存/更新某天的健康数据（手动录入，同一天重复提交即覆盖） */
  static saveRecord(request: HealthRecordUpsertRequest): Promise<HealthRecordVO> {
    return HttpClient.post<HealthRecordVO>('/health/record', JSON.parse(JSON.stringify(request)));
  }

  /** 查询近 N 天健康数据摘要（含规则引擎分析结论），days 1~30 */
  static getSummary(days: number): Promise<HealthSummaryVO> {
    const params: Record<string, Object> = { 'days': days as Object };
    return HttpClient.get<HealthSummaryVO>('/health/summary', params);
  }

  /**
   * 手表端专用睡眠评分（含时长 / 规律性 / 心率分项与数据完整度）
   * JWT 由 HttpClient 统一注入；评分不可计算时 score 为 null，调用方需回退展示
   */
  static getWatchSleepScore(): Promise<WatchSleepScoreVO> {
    return HttpClient.get<WatchSleepScoreVO>('/health/sleep-score/watch');
  }

  /** 生成近 N 天模拟穿戴设备数据（演示/联调用），返回提示文案 */
  static generateMock(days: number): Promise<string> {
    return HttpClient.post<string>(`/health/mock/generate?days=${days}`, {});
  }

  /** 获取 AI 生活建议（规则结论 + GLM 生成个性化建议） */
  static getAdvice(days: number): Promise<HealthAdviceVO> {
    const params: Record<string, Object> = { 'days': days as Object };
    return HttpClient.get<HealthAdviceVO>('/health/advice', params);
  }
}
