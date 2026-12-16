import { ApiError, HealthApi, HealthSummaryVO, Logger, WatchSleepScoreVO } from '@campus/common';

/**
 * 健康首页加载结果
 * code：0-成功；401-登录过期；-1-网络异常；其它为后端业务/HTTP 错误码
 */
export interface WearableSummaryResult {
  code: number;
  message: string;
  summary: HealthSummaryVO | null;
}

/**
 * 手表端专用睡眠评分加载结果
 * 与摘要结果分开返回，页面在失败时静默回退到摘要里的 sleepScore，不影响主数据错误态。
 */
export interface WearableSleepScoreResult {
  code: number;
  message: string;
  sleepScore: WatchSleepScoreVO | null;
}

/**
 * 手表端健康数据 ViewModel
 * 复用手机端同一套 /health 接口（JWT 由 common 的 HttpClient 统一注入），
 * 只在结果上补充错误码，供页面区分「登录过期 / 网络异常 / 业务失败」三种错误态。
 */
export class WearableHealthViewModel {

  /** 查询近 N 天健康摘要（含今日指标与规则结论） */
  async loadSummary(days: number): Promise<WearableSummaryResult> {
    try {
      const summary: HealthSummaryVO = await HealthApi.getSummary(days);
      return { code: 0, message: '', summary: summary };
    } catch (e) {
      const err = e as ApiError;
      const code: number = err?.code ?? -1;
      const message: string = err?.message ?? '数据加载失败';
      Logger.error('WearableHealthViewModel loadSummary failed: ' + message);
      return { code: code, message: message, summary: null };
    }
  }

  /** 查询手表端专用睡眠评分（含分项构成）；失败时返回错误码，页面静默回退 */
  async loadWatchSleepScore(): Promise<WearableSleepScoreResult> {
    try {
      const score: WatchSleepScoreVO = await HealthApi.getWatchSleepScore();
      return { code: 0, message: '', sleepScore: score };
    } catch (e) {
      const err = e as ApiError;
      const code: number = err?.code ?? -1;
      const message: string = err?.message ?? '睡眠评分加载失败';
      Logger.warn('WearableHealthViewModel loadWatchSleepScore failed: ' + message);
      return { code: code, message: message, sleepScore: null };
    }
  }
}
