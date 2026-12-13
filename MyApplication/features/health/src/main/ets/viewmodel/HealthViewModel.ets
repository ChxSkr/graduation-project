import { HealthApi } from '@campus/common';
import { HealthAdviceVO } from '@campus/common';
import { HealthRecordUpsertRequest } from '@campus/common';
import { HealthSummaryVO } from '@campus/common';
import { ApiError } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 健康生活 ViewModel
 * 页面以 @State 持有数据并绑定渲染，本类只负责 API 调用与错误处理。
 * 失败统一返回 null / false（错误已记录日志，由页面 Toast 提示）。
 */
export class HealthViewModel {

  /** 查询近 N 天健康摘要（含规则分析结论）；失败返回 null */
  async loadSummary(days: number): Promise<HealthSummaryVO | null> {
    try {
      return await HealthApi.getSummary(days);
    } catch (e) {
      this.logError(e, 'loadSummary');
      return null;
    }
  }

  /** 获取 AI 生活建议；成功返回建议文本，失败返回 null */
  async loadAdvice(days: number): Promise<HealthAdviceVO | null> {
    try {
      return await HealthApi.getAdvice(days);
    } catch (e) {
      this.logError(e, 'loadAdvice');
      return null;
    }
  }

  /** 生成近 N 天模拟穿戴数据（演示用）；成功返回 true */
  async generateMock(days: number): Promise<boolean> {
    try {
      await HealthApi.generateMock(days);
      return true;
    } catch (e) {
      this.logError(e, 'generateMock');
      return false;
    }
  }

  /** 保存手动录入数据；成功返回 true */
  async saveRecord(request: HealthRecordUpsertRequest): Promise<boolean> {
    try {
      await HealthApi.saveRecord(request);
      return true;
    } catch (e) {
      this.logError(e, 'saveRecord');
      return false;
    }
  }

  private logError(e: Object, action: string): void {
    const err = e as ApiError;
    Logger.error('HealthViewModel ' + action + ' failed: ' + (err?.message ?? JSON.stringify(e)));
  }
}
