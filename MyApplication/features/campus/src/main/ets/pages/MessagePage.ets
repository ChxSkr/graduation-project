import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';

// 消息数据接口
interface MessageItem {
  id: string;
  category: string; // 'system' | 'comment' | 'message'
  icon: ResourceStr;
  title: string;
  content: string;
  time: string;
  unread: boolean;
}

@Component
export struct MessagePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  // 当前选中的分类
  @State currentCategory: string = 'all';
  // 消息列表
  @State messageList: MessageItem[] = [];
  // 过滤后的消息列表
  @State filteredList: MessageItem[] = [];

  // 颜色辅助方法
  private getTextPrimary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_PRIMARY : ColorConstants.TEXT_PRIMARY;
  }

  private getTextSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_SECONDARY : ColorConstants.TEXT_SECONDARY;
  }

  private getTextTertiary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_TERTIARY : ColorConstants.TEXT_TERTIARY;
  }

  private getBgPage(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_PAGE : ColorConstants.BG_PAGE;
  }

  private getBgCard(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_CARD : ColorConstants.BG_CARD;
  }

  private getDividerColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER;
  }

  aboutToAppear() {
    this.initMockData();
    this.updateFilteredList();
  }

  // 初始化mock数据（7条消息）
  private initMockData(): void {
    this.messageList = [
      {
        id: '1',
        category: 'system',
        icon: IconConstants.CARD,
        title: '校园卡充值成功',
        content: '您于今日10:23充值校园卡100元，当前余额245.50元',
        time: '10:30',
        unread: true
      },
      {
        id: '2',
        category: 'system',
        icon: IconConstants.LIBRARY,
        title: '图书馆座位预约提醒',
        content: '您预约的三楼A区12号座位将在30分钟后到期，如需续座请及时操作',
        time: '09:15',
        unread: true
      },
      {
        id: '3',
        category: 'comment',
        icon: IconConstants.CHAT,
        title: '失物招领新评论',
        content: '同学你好，我好像在教学楼二楼捡到了你描述的钥匙，请联系我',
        time: '昨天',
        unread: true
      },
      {
        id: '4',
        category: 'comment',
        icon: IconConstants.LIKE,
        title: '动态收到回复',
        content: '李同学回复了你的校园广场动态：这个活动很有意思，怎么报名？',
        time: '昨天',
        unread: false
      },
      {
        id: '5',
        category: 'message',
        icon: IconConstants.EMAIL,
        title: '王老师',
        content: '同学，本周五的论文初稿请按时提交到我的邮箱，注意格式要求',
        time: '周三',
        unread: true
      },
      {
        id: '6',
        category: 'message',
        icon: IconConstants.EXAM,
        title: '学习委员',
        content: '下周一数据结构课程调到下午第三节，请注意安排时间',
        time: '周二',
        unread: false
      },
      {
        id: '7',
        category: 'system',
        icon: IconConstants.LOCK,
        title: '密码修改成功',
        content: '您的账号密码于2026-07-20 14:00修改成功，如非本人操作请联系管理员',
        time: '07-20',
        unread: false
      }
    ];
  }

  // 根据当前分类更新过滤列表
  private updateFilteredList(): void {
    if (this.currentCategory === 'all') {
      this.filteredList = this.messageList;
    } else {
      this.filteredList = this.messageList.filter((item: MessageItem) => item.category === this.currentCategory);
    }
  }

  // 切换分类
  private switchCategory(category: string): void {
    this.currentCategory = category;
    this.updateFilteredList();
  }

  // 全部已读
  private markAllRead(): void {
    for (let i = 0; i < this.messageList.length; i++) {
      this.messageList[i].unread = false;
    }
    this.messageList = [...this.messageList];
    this.updateFilteredList();
    CommonUtil.showToast('已全部标为已读');
  }

  // 点击消息
  private onMessageClick(item: MessageItem): void {
    // 在原列表中找到对应项并标记为已读
    for (let i = 0; i < this.messageList.length; i++) {
      if (this.messageList[i].id === item.id) {
        this.messageList[i].unread = false;
        break;
      }
    }
    this.messageList = [...this.messageList];
    this.updateFilteredList();
    CommonUtil.showToast('已查看：' + item.title);
  }

  @Builder
  CategoryTab(title: string, category: string) {
    Text(title)
      .fontSize(14)
      .fontWeight(this.currentCategory === category ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(this.currentCategory === category ? ColorConstants.PRIMARY : this.getTextSecondary())
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .borderRadius(16)
      .backgroundColor(this.currentCategory === category ? 'rgba(10, 89, 247, 0.1)' : ColorConstants.TRANSPARENT)
      .onClick(() => {
        this.switchCategory(category);
      })
  }

  @Builder
  MessageRow(item: MessageItem, isLast: boolean) {
    Column() {
      Row() {
        // 左侧图标
        Image(item.icon)
          .width(48)
          .height(48)
          .objectFit(ImageFit.Contain)
          .padding(11)
          .borderRadius(12)
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)

        // 中间内容
        Column() {
          Row() {
            Text(item.title)
              .fontSize(16)
              .fontWeight(item.unread ? FontWeight.Bold : FontWeight.Regular)
              .fontColor(item.unread ? this.getTextPrimary() : this.getTextSecondary())
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(item.time)
              .fontSize(12)
              .fontColor(this.getTextTertiary())
          }
          .width('100%')

          Text(item.content)
            .fontSize(13)
            .fontColor(this.getTextTertiary())
            .margin({ top: 4 })
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 12 })

        // 未读红点
        if (item.unread) {
          Row()
            .width(8)
            .height(8)
            .borderRadius(4)
            .backgroundColor(ColorConstants.IOS_RED)
            .margin({ left: 8 })
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .onClick(() => {
        this.onMessageClick(item);
      })

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 76 })
      }
    }
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        BackButton()

        Text('消息中心')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('全部已读')
          .fontSize(14)
          .fontColor(ColorConstants.PRIMARY)
          .width(60)
          .textAlign(TextAlign.End)
          .onClick(() => {
            this.markAllRead();
          })
      }
      .width('100%')
      .height(56 + this.statusBarHeight)
      .padding({ left: 16, right: 16, top: this.statusBarHeight })
      .backgroundColor(this.getBgPage())

      // 内容区域
      Scroll() {
        Column() {
          // 分类标签横向滚动
          Scroll() {
            Row() {
              this.CategoryTab('全部', 'all')
              this.CategoryTab('系统通知', 'system')
              this.CategoryTab('评论回复', 'comment')
              this.CategoryTab('私信', 'message')
            }
            .padding({ left: 16, right: 16 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .margin({ top: 12, bottom: 8 })
          .align(Alignment.Start)

          // 消息列表
          if (this.filteredList.length > 0) {
            Column() {
              ForEach(this.filteredList, (item: MessageItem, index: number) => {
                this.MessageRow(item, index === this.filteredList.length - 1)
              }, (item: MessageItem) => item.id)
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .clip(true)
            .margin({ left: 16, right: 16, bottom: 20 })
          } else {
            // 空状态
            Column() {
              Image(IconConstants.EMPTY)
                .width(48)
                .height(48)
                .objectFit(ImageFit.Contain)
              Text('暂无消息')
                .fontSize(15)
                .fontColor(this.getTextTertiary())
                .margin({ top: 12 })
            }
            .width('100%')
            .padding({ top: 80, bottom: 80 })
            .justifyContent(FlexAlign.Center)
          }
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
