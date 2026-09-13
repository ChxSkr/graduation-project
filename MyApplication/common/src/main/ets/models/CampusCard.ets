export interface CardInfo {
  cardNo: string;
  balance: number;
  userName: string;
  status: 'inactive' | 'normal' | 'frozen' | 'lost';
  /** 开卡时间（后端返回 yyyy-MM-dd HH:mm:ss） */
  createTime?: string;
}

export interface ConsumptionRecord {
  id: string;
  amount: number;
  type: 'recharge' | 'consume';
  location: string;
  time: string;
  description?: string;
}
