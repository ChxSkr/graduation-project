import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { AiChatMessage } from '@campus/common';
import { AiConversation } from '@campus/common';
import { AiChatViewModel } from '../viewmodel/AiChatViewModel';

/** 聊天消息项（不可变：更新时整体替换数组，确保 UI 刷新） */
interface ChatItem {
  role: string; // 'user' | 'assistant'
  content: string;
  toolNames: string[];
}

/**
 * AI 校园助手对话页
 * 用户消息右侧蓝色气泡 / AI 回复左侧白色气泡（附工具调用标签），
 * 空会话时展示建议词条，底部输入栏发送。
 * 右上角「历史会话」入口：列表先读设备本地缓存、再同步服务端（多设备登录同一账号自动同步），
 * 点选任一会话可回载消息继续对话，也可删除。
 */
@Component
export struct AiChatPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  private viewModel: AiChatViewModel = new AiChatViewModel();
  private scroller: Scroller = new Scroller();

  @State chatMessages: ChatItem[] = [];
  @State isSending: boolean = false;
  @State inputText: string = '';
  @State showHistory: boolean = false;
  @State historyList: AiConversation[] = [];
  @State isLoadingHistory: boolean = false;

  // 建议词条（首轮对话时展示，点击即发送）
  private readonly suggestions: string[] = [
    '今天我有课吗？',
    '这个月我花了多少钱？',
    '帮我找一下钥匙',
    '近期有什么活动？'
  ];

  // MARK: - 颜色辅助方法
  private getTextPrimary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_PRIMARY : ColorConstants.TEXT_PRIMARY;
  }

  private getTextSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_SECONDARY : ColorConstants.TEXT_SECONDARY;
  }

  private getBgPage(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_PAGE : ColorConstants.BG_PAGE;
  }

  private getBgCard(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_CARD : ColorConstants.BG_CARD;
  }

  private getBgSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY;
  }

  // MARK: - 工具名转中文标签
  private toolLabel(name: string): string {
    switch (name) {
      case 'query_today_courses':
        return '查询今日课表';
      case 'query_week_courses':
        return '查询周课表';
      case 'query_card_summary':
        return '查询校园卡消费';
      case 'search_lost_found':
        return '搜索失物招领';
      case 'list_activities':
        return '查询校园活动';
      case 'search_books':
        return '检索图书馆藏书';
      case 'query_free_seats':
        return '查询自习室空位';
      case 'count_unread_messages':
        return '查询未读消息';
      default:
        return name;
    }
  }

  // MARK: - 交互
  private async sendMessage(text: string): Promise<void> {
    const content = text.trim();
    if (content.length === 0 || this.isSending) {
      return;
    }
    // 立即追加用户气泡
    this.chatMessages = this.chatMessages.concat([{ role: 'user', content: content, toolNames: [] }]);
    this.inputText = '';
    this.isSending = true;
    this.scrollToBottom();

    const result = await this.viewModel.send(content);
    this.isSending = false;
    if (result) {
      this.chatMessages = this.chatMessages.concat([{
        role: 'assistant',
        content: result.reply,
        toolNames: result.toolNames ?? []
      }]);
    } else {
      CommonUtil.showToast('助手暂时无法回复，请稍后再试');
    }
    this.scrollToBottom();
  }

  private startNewConversation(): void {
    if (this.isSending) {
      return;
    }
    this.viewModel.reset();
    this.chatMessages = [];
    this.showHistory = false;
  }

  // MARK: - 历史会话

  /** 打开历史面板：先展示设备本地缓存，再从服务端同步最新列表 */
  private openHistory(): void {
    this.showHistory = true;
    this.historyList = this.viewModel.loadCachedHistory();
    this.refreshHistory();
  }

  private async refreshHistory(): Promise<void> {
    this.isLoadingHistory = true;
    const list = await this.viewModel.fetchHistory();
    this.isLoadingHistory = false;
    if (list !== null) {
      this.historyList = list;
    }
  }

  /** 回载历史会话消息，继续在该会话中对话 */
  private async openConversation(conv: AiConversation): Promise<void> {
    if (this.isSending) {
      return;
    }
    const msgs = await this.viewModel.loadMessages(conv.id);
    if (msgs === null) {
      CommonUtil.showToast('加载失败，请稍后再试');
      return;
    }
    this.viewModel.restoreConversation(conv.id);
    this.chatMessages = msgs.map((m: AiChatMessage): ChatItem => {
      return { role: m.role, content: m.content, toolNames: m.toolNames ?? [] };
    });
    this.showHistory = false;
    this.scrollToBottom();
  }

  /** 置顶 / 取消置顶会话 */
  private async pinConversation(conv: AiConversation): Promise<void> {
    const target = !(conv.pinned ?? false);
    const ok = await this.viewModel.pinConversation(conv.id, target);
    if (!ok) {
      CommonUtil.showToast('操作失败，请稍后再试');
      return;
    }
    CommonUtil.showToast(target ? '已置顶' : '已取消置顶');
    await this.refreshHistory();
  }

  /** 删除历史会话（若删除的是当前会话，同步清空对话区） */
  private async removeConversation(conv: AiConversation): Promise<void> {
    const ok = await this.viewModel.deleteConversation(conv.id);
    if (!ok) {
      CommonUtil.showToast('删除失败，请稍后再试');
      return;
    }
    if (this.viewModel.conversationId === conv.id) {
      this.startNewConversation();
    }
    this.historyList = this.historyList.filter((c: AiConversation) => c.id !== conv.id);
    CommonUtil.showToast('已删除');
  }

  /** 后端时间格式 yyyy-MM-dd'T'HH:mm:ss → yyyy-MM-dd HH:mm */
  private formatTime(iso: string | undefined): string {
    if (iso === undefined || iso.length < 16) {
      return '';
    }
    return iso.substring(0, 16).replace('T', ' ');
  }

  private scrollToBottom(): void {
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 80);
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Column({ space: 2 }) {
        Text('校园助手')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary());
        Text('AI 智能问答 · 数据实时查询')
          .fontSize(11)
          .fontColor(this.getTextSecondary());
      }
      .alignItems(HorizontalAlign.Center)
      .layoutWeight(1);

      Text(this.showHistory ? '返回对话' : '历史会话')
        .fontSize(13)
        .fontColor(ColorConstants.PRIMARY)
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .borderRadius(14)
        .backgroundColor(ColorConstants.TRANSPARENT)
        .onClick(() => {
          if (this.showHistory) {
            this.showHistory = false;
          } else {
            this.openHistory();
          }
        });
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgPage());
  }

  // MARK: - 工具调用标签
  @Builder
  ToolTags(toolNames: string[]) {
    if (toolNames.length > 0) {
      Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
        ForEach(toolNames, (name: string) => {
          Row({ space: 4 }) {
            Circle()
              .width(5)
              .height(5)
              .fill(ColorConstants.TEAL);
            Text(this.toolLabel(name))
              .fontSize(11)
              .fontColor(ColorConstants.TEAL);
          }
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(10)
          .backgroundColor(ColorConstants.TEAL_SOFT)
          .margin({ right: 6, bottom: 4 });
        }, (name: string) => name)
      }
      .width('100%');
    }
  }

  // MARK: - 单条消息气泡
  @Builder
  MessageBubble(item: ChatItem) {
    Row() {
      if (item.role === 'user') {
        Blank();
        Text(item.content)
          .fontSize(15)
          .fontColor(Color.White)
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .backgroundColor(ColorConstants.PRIMARY)
          .borderRadius(16)
          .constraintSize({ maxWidth: '78%' });
      } else {
        Image(IconConstants.ROBOT)
          .width(32)
          .height(32)
          .padding(6)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White)
          .linearGradient({
            direction: GradientDirection.RightBottom,
            colors: [
              [ColorConstants.PRIMARY_GRADIENT_START, 0],
              [ColorConstants.PRIMARY_GRADIENT_END, 1]
            ]
          })
          .borderRadius(16);

        Column({ space: 6 }) {
          this.ToolTags(item.toolNames);
          Text(item.content)
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .padding({ left: 14, right: 14, top: 10, bottom: 10 })
            .backgroundColor(this.getBgCard())
            .borderRadius(16)
            .constraintSize({ maxWidth: '78%' });
        }
        .alignItems(HorizontalAlign.Start)
        .constraintSize({ maxWidth: '82%' })
        .margin({ left: 8 });

        Blank();
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Bottom);
  }

  // MARK: - 正在思考占位气泡
  @Builder
  ThinkingBubble() {
    Row() {
      Image(IconConstants.ROBOT)
        .width(32)
        .height(32)
        .padding(6)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [
            [ColorConstants.PRIMARY_GRADIENT_START, 0],
            [ColorConstants.PRIMARY_GRADIENT_END, 1]
          ]
        })
        .borderRadius(16);

      Row({ space: 6 }) {
        LoadingProgress()
          .width(16)
          .height(16)
          .color(ColorConstants.PRIMARY);
        Text('正在思考…')
          .fontSize(14)
          .fontColor(this.getTextSecondary());
      }
      .padding({ left: 14, right: 14, top: 12, bottom: 12 })
      .backgroundColor(this.getBgCard())
      .borderRadius(16)
      .margin({ left: 8 });

      Blank();
    }
    .width('100%')
    .alignItems(VerticalAlign.Bottom);
  }

  // MARK: - 欢迎语 + 建议词条
  @Builder
  WelcomeArea() {
    Column({ space: 16 }) {
      Image(IconConstants.ROBOT)
        .width(72)
        .height(72)
        .padding(16)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [
            [ColorConstants.PRIMARY_GRADIENT_START, 0],
            [ColorConstants.PRIMARY_GRADIENT_END, 1]
          ]
        })
        .borderRadius(36)
        .margin({ top: 40 })
        .shadow({
          radius: 16,
          color: 'rgba(10, 89, 247, 0.25)',
          offsetX: 0,
          offsetY: 6
        });

      Text('你好，我是校园助手')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());

      Text('可以问我课表、消费、失物招领、活动、图书馆等问题')
        .fontSize(13)
        .fontColor(this.getTextSecondary())
        .textAlign(TextAlign.Center);

      Column({ space: 10 }) {
        ForEach(this.suggestions, (tip: string) => {
          Text(tip)
            .fontSize(14)
            .fontColor(ColorConstants.PRIMARY)
            .padding({ left: 16, right: 16, top: 9, bottom: 9 })
            .backgroundColor(this.getBgCard())
            .borderRadius(18)
            .border({
              width: 0.5,
              color: this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER
            })
            .onClick(() => {
              this.sendMessage(tip);
            });
        }, (tip: string) => tip)
      }
      .alignItems(HorizontalAlign.Center)
      .margin({ top: 8 });
    }
    .width('90%')
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 底部输入栏
  @Builder
  InputBar() {
    Row({ space: 10 }) {
      TextInput({
        text: this.inputText,
        placeholder: '输入你的问题…'
      })
        .placeholderColor(this.getTextSecondary())
        .placeholderFont({ size: 14 })
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .backgroundColor(this.getBgSecondary())
        .borderRadius(20)
        .height(40)
        .layoutWeight(1)
        .onChange((value: string) => {
          this.inputText = value;
        })
        .onSubmit(() => {
          this.sendMessage(this.inputText);
        });

      Text(this.isSending ? '…' : '发送')
        .fontSize(14)
        .fontColor(Color.White)
        .textAlign(TextAlign.Center)
        .width(56)
        .height(40)
        .backgroundColor(this.isSending ? ColorConstants.TEXT_TERTIARY : ColorConstants.PRIMARY)
        .borderRadius(20)
        .onClick(() => {
          this.sendMessage(this.inputText);
        });
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 + 12 });
  }

  // MARK: - 历史会话面板
  @Builder
  HistoryPanel() {
    Column() {
      // 面板操作行：标题 + 新对话入口（原「新对话」按钮迁移至此）
      Row() {
        Text('历史会话')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary());

        Blank();

        Text('+ 新对话')
          .fontSize(13)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(ColorConstants.TRANSPARENT)
          .onClick(() => this.startNewConversation());
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 });

      Divider()
        .color(this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER)
        .strokeWidth(0.5);

      if (this.isLoadingHistory) {
        Row({ space: 8 }) {
          LoadingProgress()
            .width(16)
            .height(16)
            .color(ColorConstants.PRIMARY);
          Text('正在同步历史会话…')
            .fontSize(13)
            .fontColor(this.getTextSecondary());
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 16, bottom: 8 });
      }

      if (this.historyList.length === 0 && !this.isLoadingHistory) {
        Column({ space: 10 }) {
          Image(IconConstants.ROBOT)
            .width(56)
            .height(56)
            .objectFit(ImageFit.Contain)
            .opacity(0.4)
            .margin({ top: 60 });
          Text('暂无历史会话')
            .fontSize(15)
            .fontColor(this.getTextSecondary());
          Text('点击右上角「+ 新对话」开启第一条对话')
            .fontSize(12)
            .fontColor(this.getTextSecondary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center);
      } else {
        Scroll() {
          Column() {
            ForEach(this.historyList, (conv: AiConversation) => {
              Row({ space: 12 }) {
                Column({ space: 4 }) {
                  Row({ space: 6 }) {
                    if (conv.pinned ?? false) {
                      Image(IconConstants.STAR_FILL)
                        .width(14)
                        .height(14)
                        .objectFit(ImageFit.Contain)
                        .fillColor(ColorConstants.ORANGE_BRIGHT)
                        .margin({ top: 2 });
                    }
                    Text(conv.title)
                      .fontSize(15)
                      .fontColor(this.getTextPrimary())
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis });
                  }
                  .alignItems(VerticalAlign.Center);

                  Text(this.formatTime(conv.updateTime))
                    .fontSize(11)
                    .fontColor(this.getTextSecondary());
                }
                .alignItems(HorizontalAlign.Start)
                .constraintSize({ maxWidth: '80%' })
                .layoutWeight(1);

                Image(conv.pinned ?? false ? IconConstants.STAR : IconConstants.STAR_FILL)
                  .width(18)
                  .height(18)
                  .objectFit(ImageFit.Contain)
                  .fillColor(conv.pinned ?? false ? this.getTextSecondary() : ColorConstants.ORANGE_BRIGHT)
                  .padding(2)
                  .onClick(() => {
                    this.pinConversation(conv);
                  });

                Image(IconConstants.DELETE)
                  .width(18)
                  .height(18)
                  .objectFit(ImageFit.Contain)
                  .fillColor(this.getTextSecondary())
                  .padding(2)
                  .onClick(() => {
                    this.removeConversation(conv);
                  });
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 14, bottom: 14 })
              .onClick(() => {
                this.openConversation(conv);
              });
            }, (conv: AiConversation) => conv.id.toString())
          }
          .width('100%')
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }

  build() {
    Column() {
      this.NavBar();

      Divider()
        .color(this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER)
        .strokeWidth(0.5);

      if (this.showHistory) {
        this.HistoryPanel();
      } else {
        // 消息列表（空会话时展示欢迎区 + 建议词条）
        Scroll(this.scroller) {
          Column() {
            if (this.chatMessages.length === 0) {
              this.WelcomeArea();
            } else {
              ForEach(this.chatMessages, (item: ChatItem) => {
                this.MessageBubble(item);
              }, (item: ChatItem, index: number) => index + '-' + item.role)
            }

            if (this.isSending) {
              this.ThinkingBubble();
            }

            // 底部留白
            Column()
              .height(12);
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 16 });
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Bottom);

        Divider()
          .color(this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER)
          .strokeWidth(0.5);

        this.InputBar();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
