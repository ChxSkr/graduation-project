import { HealthApi } from '@campus/common';
import { HealthAdviceVO } from '@campus/common';
import { HealthRecordUpsertRequest } from '@campus/common';
import { HealthSummaryVO } from '@campus/common';
import { ApiError } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 健康生活 ViewModel
 * 页面以 @State 持有数据并绑定渲染，本类只负责 API 调用与错误处理。
 * 失败统一返回 null / false，并把后端错误文案暂存到 lastError，供页面直接提示
 * （例如 AI 建议接口在无数据时返回「暂无健康数据，请先录入…」）。
 */
export class HealthViewModel {
  private lastError: string = '';

  /** 最近一次调用的错误文案；成功调用后会被清空 */
  getLastError(): string {
    return this.lastError;
  }

  /** 查询近 N 天健康摘要（含规则分析结论）；失败返回 null */
  async loadSummary(days: number): Promise<HealthSummaryVO | null> {
    this.lastError = '';
    try {
      return await HealthApi.getSummary(days);
    } catch (e) {
      this.captureError(e, 'loadSummary');
      return null;
    }
  }

  /** 获取 AI 生活建议；成功返回建议文本，失败返回 null */
  async loadAdvice(days: number): Promise<HealthAdviceVO | null> {
    this.lastError = '';
    try {
      return await HealthApi.getAdvice(days);
    } catch (e) {
      this.captureError(e, 'loadAdvice');
      return null;
    }
  }

  /** 生成近 N 天模拟穿戴数据（演示用）；成功返回 true */
  async generateMock(days: number): Promise<boolean> {
    this.lastError = '';
    try {
      await HealthApi.generateMock(days);
      return true;
    } catch (e) {
      this.captureError(e, 'generateMock');
      return false;
    }
  }

  /** 保存手动录入数据；成功返回 true */
  async saveRecord(request: HealthRecordUpsertRequest): Promise<boolean> {
    this.lastError = '';
    try {
      await HealthApi.saveRecord(request);
      return true;
    } catch (e) {
      this.captureError(e, 'saveRecord');
      return false;
    }
  }

  private captureError(e: Object, action: string): void {
    const err = e as ApiError;
    const message: string = err?.message ?? '';
    this.lastError = message.length > 0 ? message : '网络异常，请稍后重试';
    Logger.error('HealthViewModel ' + action + ' failed: ' + this.lastError);
  }
}
