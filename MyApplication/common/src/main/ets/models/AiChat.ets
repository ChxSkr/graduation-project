/**
 * AI 校园助手相关模型
 */

/** AI 会话 */
export interface AiConversation {
  id: number;
  title: string;
  /** 是否置顶（置顶会话排在列表最前） */
  pinned?: boolean;
  createTime?: string;
  updateTime?: string;
}

/** AI 聊天消息（role: user-用户 / assistant-AI） */
export interface AiChatMessage {
  id: number;
  conversationId: number;
  role: string;
  content: string;
  /** 本条 assistant 回复实际调用的工具名（如 query_today_courses） */
  toolNames?: string[];
  createTime?: string;
}

/** 发消息响应 */
export interface AiChatResult {
  conversationId: number;
  reply: string;
  /** 本轮回复调用的工具名列表（前端展示「已查询课表」等标签） */
  toolNames?: string[];
}
