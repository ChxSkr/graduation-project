import { HttpClient } from '../HttpClient';
import { CardInfo, ConsumptionRecord } from '../../models/CampusCard';

/**
 * 校园卡相关 API
 */
export class CardApi {
  /** 获取卡信息 */
  static getInfo(): Promise<CardInfo> {
    return HttpClient.get<CardInfo>('/card/info');
  }

  /** 充值 */
  static recharge(amount: number, channel?: string, description?: string): Promise<CardInfo> {
    const params: Record<string, Object> = {
      'amount': amount as Object,
      'channel': (channel || '') as Object,
      'description': (description || '') as Object
    };
    return HttpClient.post<CardInfo>('/card/recharge', params);
  }

  /** 激活校园卡 */
  static activate(): Promise<CardInfo> {
    return HttpClient.post<CardInfo>('/card/activate');
  }

  /** 消费 */
  static consume(amount: number, location: string, description?: string): Promise<CardInfo> {
    const params: Record<string, Object> = {
      'amount': amount as Object,
      'location': location as Object,
      'description': (description || '') as Object
    };
    return HttpClient.post<CardInfo>('/card/consume', params);
  }

  /** 挂失 / 解挂 */
  static toggleLost(): Promise<CardInfo> {
    return HttpClient.put<CardInfo>('/card/toggleLost');
  }

  /**
   * 消费记录列表
   *
   * ⚠️ 后端 `GET /card/records` 返回的字段名是 `recordTime`（ISO 字符串，如 `2026-09-22T23:36:58`），
   *    与前端模型 `ConsumptionRecord.time` 不一致；此处统一归一化，调用方拿到的就是标准前端模型，
   *    避免各页面各自适配（否则 `record.time` 恒为 undefined，记录会被静默丢弃）。
   */
  static async listRecords(type?: string): Promise<ConsumptionRecord[]> {
    const params: Record<string, Object> = {
      'type': (type || 'all') as Object
    };
    const rawList = await HttpClient.get<RawCardRecord[]>('/card/records', params);
    const list: ConsumptionRecord[] = [];
    if (!rawList) {
      return list;
    }
    for (const raw of rawList) {
      list.push(CardApi.toConsumptionRecord(raw));
    }
    return list;
  }

  /** 月度统计 */
  static monthlySummary(): Promise<MonthlySummary[]> {
    return HttpClient.get<MonthlySummary[]>('/card/monthlySummary');
  }

  // MARK: - 私有归一化方法

  /** 后端单条流水 → 前端消费记录模型 */
  private static toConsumptionRecord(raw: RawCardRecord): ConsumptionRecord {
    const record: ConsumptionRecord = {
      id: String(raw.id),
      amount: Number(raw.amount),
      type: CardApi.toRecordType(raw.type),
      location: raw.location ? raw.location : '',
      time: CardApi.toDisplayTime(raw.recordTime ? raw.recordTime : ''),
      description: raw.description ? raw.description : ''
    };
    return record;
  }

  /** 流水类型收敛为前端联合类型 */
  private static toRecordType(raw: string): 'recharge' | 'consume' {
    return raw === 'recharge' ? 'recharge' : 'consume';
  }

  /**
   * 时间归一化：`2026-09-22T23:36:58` → `2026-09-22 23:36`
   * 已是 `yyyy-MM-dd HH:mm(:ss)` 的（如 mock 数据）原样截断，保证列表与月份分组取值一致。
   */
  private static toDisplayTime(raw: string): string {
    if (!raw) {
      return '';
    }
    const normalized: string = raw.indexOf('T') >= 0 ? raw.replace('T', ' ') : raw;
    return normalized.length >= 16 ? normalized.substring(0, 16) : normalized;
  }
}

/**
 * 后端 `GET /card/records` 原始返回结构（字段名与前端模型不同，仅在本文件内部使用）
 */
interface RawCardRecord {
  id: number;
  cardId?: number;
  userId?: number;
  /** 金额（正=充值，负=消费） */
  amount: number;
  /** recharge / consume */
  type: string;
  location?: string;
  description?: string;
  /** 记录时间，ISO 格式字符串 */
  recordTime?: string;
  createTime?: string;
}

export interface MonthlySummary {
  month: string;
  totalRecharge: number;
  totalConsume: number;
}
