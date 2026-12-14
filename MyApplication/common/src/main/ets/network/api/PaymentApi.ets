import { HttpClient } from '../HttpClient';

/**
 * 水电缴费相关 API
 */
export class PaymentApi {
  /** 创建缴费记录 */
  static create(type: string, title: string, amount: number, period: string): Promise<PaymentVO> {
    const params: Record<string, Object> = {
      'type': type as Object,
      'title': title as Object,
      'amount': amount as Object,
      'period': period as Object
    };
    return HttpClient.post<PaymentVO>('/payments', params);
  }

  /** 完成缴费 */
  static complete(id: number): Promise<PaymentVO> {
    return HttpClient.post<PaymentVO>('/payments/' + id + '/complete');
  }
}

/**
 * 缴费记录
 */
export interface PaymentVO {
  id: number;
  type: string;
  title: string;
  amount: number;
  period: string;
  status: string;
  userName: string;
  createTime?: string;
  payTime?: string;
}
