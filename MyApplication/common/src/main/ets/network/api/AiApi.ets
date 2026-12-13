import { HttpClient } from '../HttpClient';
import { AiChatMessage, AiChatResult, AiConversation } from '../../models/AiChat';

/**
 * AI 校园助手相关 API
 */
export class AiApi {
  /** 发送消息并获取 AI 回复（conversationId 为空表示新建会话） */
  static chat(conversationId: number | null, message: string): Promise<AiChatResult> {
    return HttpClient.post<AiChatResult>('/ai/chat', JSON.stringify({
      conversationId: conversationId,
      message: message
    }));
  }

  /** 会话列表（按更新时间倒序） */
  static conversations(): Promise<AiConversation[]> {
    return HttpClient.get<AiConversation[]>('/ai/conversations');
  }

  /** 某会话的消息历史（按时间正序） */
  static messages(conversationId: number): Promise<AiChatMessage[]> {
    return HttpClient.get<AiChatMessage[]>(`/ai/conversations/${conversationId}/messages`);
  }

  /** 置顶 / 取消置顶会话 */
  static pin(id: number, pinned: boolean): Promise<void> {
    return HttpClient.put<void>(`/ai/conversations/${id}/pin?pinned=${pinned}`);
  }

  /** 删除会话（级联删除消息） */
  static deleteConversation(id: number): Promise<void> {
    return HttpClient.delete<void>(`/ai/conversations/${id}`);
  }
}
