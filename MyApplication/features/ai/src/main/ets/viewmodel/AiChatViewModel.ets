import { AiApi } from '@campus/common';
import { AiChatMessage } from '@campus/common';
import { AiChatResult } from '@campus/common';
import { AiConversation } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { UserInfo } from '@campus/common';
import { Logger } from '@campus/common';
import { ApiError } from '@campus/common';

/**
 * AI 校园助手 ViewModel
 * 持有当前会话 id，负责发消息、历史会话管理与错误处理。
 * 会话 id 为 null 表示尚未创建会话，首轮发送后由后端返回。
 * <p>
 * 历史记录策略：会话数据由服务端永久保存（多设备登录同一账号自动同步）；
 * 同时在设备本地缓存会话列表，历史面板打开时先展示缓存、再从服务端刷新。
 */
@Observed
export class AiChatViewModel {
  conversationId: number | null = null;

  /** 本地缓存 key（按账号隔离，避免同机切换账号串数据） */
  private historyCacheKey: string = AiChatViewModel.buildCacheKey();

  /** 按登录身份生成缓存 key（userType + userId） */
  private static buildCacheKey(): string {
    const raw = PreferencesUtil.getString(PrefKeys.USER_INFO, '');
    if (raw.length === 0) {
      return 'ai_chat_history_guest';
    }
    try {
      const user = JSON.parse(raw) as UserInfo;
      return `ai_chat_history_${user.userType ?? 'USER'}_${user.id}`;
    } catch (e) {
      return 'ai_chat_history_guest';
    }
  }

  /**
   * 发送一条消息并获取 AI 回复
   * @returns 成功返回 AiChatResult；失败返回 null（错误已记录日志）
   */
  async send(message: string): Promise<AiChatResult | null> {
    try {
      const result = await AiApi.chat(this.conversationId, message);
      this.conversationId = result.conversationId;
      return result;
    } catch (e) {
      this.handleApiError(e, 'send');
      return null;
    }
  }

  /** 重置为全新会话（清空本地会话 id，历史消息由页面自行清空） */
  reset(): void {
    this.conversationId = null;
  }

  // MARK: - 历史会话

  /** 读取设备本地缓存的历史会话列表（离线/秒开用） */
  loadCachedHistory(): AiConversation[] {
    return PreferencesUtil.getArray<AiConversation>(this.historyCacheKey, []);
  }

  /**
   * 从服务端拉取历史会话列表并更新本地缓存（多设备同步入口）
   * @returns 成功返回最新列表；失败返回 null（保留旧缓存展示）
   */
  async fetchHistory(): Promise<AiConversation[] | null> {
    try {
      const list = await AiApi.conversations();
      PreferencesUtil.putArray(this.historyCacheKey, list);
      return list;
    } catch (e) {
      this.handleApiError(e, 'fetchHistory');
      return null;
    }
  }

  /** 从服务端加载某会话的消息明细 */
  async loadMessages(conversationId: number): Promise<AiChatMessage[] | null> {
    try {
      return await AiApi.messages(conversationId);
    } catch (e) {
      this.handleApiError(e, 'loadMessages');
      return null;
    }
  }

  /** 置顶 / 取消置顶会话（服务端排序，调用方刷新列表即可拿到新顺序） */
  async pinConversation(id: number, pinned: boolean): Promise<boolean> {
    try {
      await AiApi.pin(id, pinned);
      return true;
    } catch (e) {
      this.handleApiError(e, 'pinConversation');
      return false;
    }
  }

  /** 删除会话（服务端级联删除消息，并同步移除本地缓存） */
  async deleteConversation(id: number): Promise<boolean> {
    try {
      await AiApi.deleteConversation(id);
      const rest = this.loadCachedHistory().filter((c: AiConversation) => c.id !== id);
      PreferencesUtil.putArray(this.historyCacheKey, rest);
      return true;
    } catch (e) {
      this.handleApiError(e, 'deleteConversation');
      return false;
    }
  }

  /** 恢复历史会话：设置当前会话 id（页面据此继续在该会话中对话） */
  restoreConversation(id: number): void {
    this.conversationId = id;
  }

  /**
   * 统一错误处理
   */
  private handleApiError(e: Object, methodName: string): void {
    const err = e as ApiError;
    Logger.error(`${methodName} failed: code=${err?.code ?? 'unknown'} msg=${err?.message ?? JSON.stringify(e)}`);
  }
}
