import router from '@ohos.router';
import { ColorConstants, GradientColor } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { IconConstants } from '@campus/common';

/**
 * 功能入口项数据结构
 */
interface LibraryEntry {
  icon: ResourceStr;
  name: string;
  colorIndex: number;
}

/**
 * 新书推荐数据结构
 */
interface NewBook {
  icon: ResourceStr;
  title: string;
  author: string;
}

/**
 * 借阅到期提醒数据结构
 */
interface DueReminder {
  title: string;
  dueDate: string;
  daysLeft: number;
}

/**
 * 图书馆首页
 * 提供馆藏检索、借阅记录、座位预约等功能入口
 */
@Component
export struct LibraryPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State searchInput: string = '';

  // 功能入口数据（2行4列）
  private readonly entries: LibraryEntry[] = [
    { icon: IconConstants.SEARCH, name: '馆藏检索', colorIndex: 0 },
    { icon: IconConstants.LIBRARY, name: '借阅记录', colorIndex: 1 },
    { icon: IconConstants.SEAT, name: '座位预约', colorIndex: 2 },
    { icon: IconConstants.MAP, name: '楼层导览', colorIndex: 3 },
    { icon: IconConstants.DOCUMENT, name: '文献传递', colorIndex: 4 },
    { icon: IconConstants.NEW, name: '新书推荐', colorIndex: 5 },
    { icon: IconConstants.ALARM, name: '到期提醒', colorIndex: 6 },
    { icon: IconConstants.CHART, name: '阅读统计', colorIndex: 7 }
  ];

  // 新书推荐 mock 数据
  private readonly newBooks: NewBook[] = [
    { icon: IconConstants.BOOK, title: '三体', author: '刘慈欣' },
    { icon: IconConstants.BOOK, title: '人类简史', author: '尤瓦尔·赫拉利' },
    { icon: IconConstants.BOOK, title: '深度学习', author: 'Ian Goodfellow' },
    { icon: IconConstants.BOOK, title: '沉默的大多数', author: '王小波' },
    { icon: IconConstants.BOOK, title: '百年孤独', author: '加西亚·马尔克斯' }
  ];

  // 借阅到期提醒 mock 数据
  private readonly dueReminders: DueReminder[] = [
    { title: '高等数学（第七版）', dueDate: '2025-02-15', daysLeft: 3 },
    { title: '大学英语精读', dueDate: '2025-02-18', daysLeft: 6 },
    { title: '数据结构与算法分析', dueDate: '2025-02-22', daysLeft: 10 }
  ];

  // MARK: - 颜色辅助方法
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

  // 获取渐变色
  private getGradient(index: number): GradientColor {
    const gradients = ColorConstants.QUICK_ENTRY_GRADIENTS;
    return gradients[index % gradients.length];
  }

  // 获取到期提醒颜色
  private getDueColor(daysLeft: number): string {
    if (daysLeft <= 3) {
      return ColorConstants.IOS_RED;
    } else if (daysLeft <= 6) {
      return ColorConstants.IOS_ORANGE;
    } else {
      return ColorConstants.IOS_GREEN;
    }
  }

  // MARK: - 交互方法
  private onEntryClick(name: string): void {
    CommonUtil.showToast(name + '功能开发中');
  }

  private onSearchInput(val: string): void {
    this.searchInput = val;
  }

  private onSearchConfirm(): void {
    if (this.searchInput.trim()) {
      CommonUtil.showToast('搜索: ' + this.searchInput);
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('图书馆')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Blank().width(40);
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 搜索栏
  @Builder
  SearchBar() {
    Row() {
      Image(IconConstants.SEARCH)
        .width(14)
        .height(14)
        .objectFit(ImageFit.Contain)
        .margin({ right: 8 });

      TextInput({ placeholder: '搜索书名、作者、ISBN', text: this.searchInput })
        .fontSize(14)
        .placeholderColor(this.getTextTertiary())
        .backgroundColor(ColorConstants.TRANSPARENT)
        .layoutWeight(1)
        .onChange((val: string) => this.onSearchInput(val))
        .onSubmit(() => this.onSearchConfirm());
    }
    .width('100%')
    .height(40)
    .padding({ left: 12, right: 12 })
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
    .borderRadius(20);
  }

  // MARK: - 状态概览卡片
  @Builder
  StatusOverview() {
    Row() {
      // 当前借阅数
      Column({ space: 6 }) {
        Text('3')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorConstants.PRIMARY);
        Text('当前借阅')
          .fontSize(11)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center);

      // 分隔线
      Column()
        .width(0.5)
        .height(36)
        .backgroundColor(this.getDividerColor());

      // 即将逾期数
      Column({ space: 6 }) {
        Text('1')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorConstants.IOS_ORANGE);
        Text('即将逾期')
          .fontSize(11)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center);

      // 分隔线
      Column()
        .width(0.5)
        .height(36)
        .backgroundColor(this.getDividerColor());

      // 座位预约状态
      Column({ space: 6 }) {
        Text('已预约')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorConstants.IOS_GREEN);
        Text('座位预约')
          .fontSize(11)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 功能入口网格项
  @Builder
  EntryItem(entry: LibraryEntry) {
    Column() {
      // 图标容器
      Stack() {
        Image(entry.icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White)
      }
      .width(48)
      .height(48)
      .borderRadius(14)
      .linearGradient({
        direction: GradientDirection.RightBottom,
        colors: [
          [this.getGradient(entry.colorIndex).start, 0],
          [this.getGradient(entry.colorIndex).end, 1]
        ]
      })
      .shadow({
        radius: 8,
        color: this.getGradient(entry.colorIndex).start + '44',
        offsetX: 0,
        offsetY: 3
      });

      // 入口名称
      Text(entry.name)
        .fontSize(11.5)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .margin({ top: 8 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.onEntryClick(entry.name));
  }

  // MARK: - 功能入口网格
  @Builder
  EntryGrid() {
    Grid() {
      ForEach(this.entries, (entry: LibraryEntry) => {
        GridItem() {
          this.EntryItem(entry);
        }
      }, (entry: LibraryEntry) => entry.name)
    }
    .columnsTemplate('1fr 1fr 1fr 1fr')
    .rowsGap(8)
    .columnsGap(4)
    .width('100%')
    .padding({ top: 12, bottom: 12, left: 8, right: 8 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 新书推荐项
  @Builder
  NewBookItem(book: NewBook) {
    Column({ space: 8 }) {
      // 书籍封面占位
      Stack() {
        Image(book.icon)
          .width(40)
          .height(40)
          .objectFit(ImageFit.Contain);
      }
      .width(90)
      .height(120)
      .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
      .borderRadius(8)
      .alignContent(Alignment.Center);

      // 书名
      Text(book.title)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(90)
        .textAlign(TextAlign.Center);

      // 作者
      Text(book.author)
        .fontSize(11)
        .fontColor(this.getTextTertiary())
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width(90)
        .textAlign(TextAlign.Center);
    }
    .width(90)
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 新书推荐横滑列表
  @Builder
  NewBookSection() {
    Column({ space: 12 }) {
      // 标题
      Row() {
        Text('新书推荐')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Row({ space: 2 }) {
          Text('更多')
            .fontSize(13)
            .fontColor(ColorConstants.PRIMARY);

          Image(IconConstants.CHEVRON_RIGHT)
            .width(9)
            .height(9)
            .objectFit(ImageFit.Contain)
            .fillColor(ColorConstants.PRIMARY);
        }
        .alignItems(VerticalAlign.Center)
        .onClick(() => this.onEntryClick('新书推荐'));
      }
      .width('100%');

      // 横滑列表
      Scroll() {
        Row({ space: 14 }) {
          ForEach(this.newBooks, (book: NewBook) => {
            this.NewBookItem(book);
          }, (book: NewBook) => book.title)
        }
        .padding({ left: 2, right: 2 });
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .align(Alignment.Start);
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 借阅到期提醒项
  @Builder
  DueReminderItem(reminder: DueReminder) {
    Row() {
      // 书籍图标
      Image(IconConstants.LIBRARY)
        .width(20)
        .height(20)
        .objectFit(ImageFit.Contain)
        .margin({ right: 12 });

      // 书名 + 到期日期
      Column({ space: 4 }) {
        Text(reminder.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%');

        Text('到期日期: ' + reminder.dueDate)
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      // 剩余天数标签
      Text('剩' + reminder.daysLeft + '天')
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .padding({ left: 8, right: 8, top: 4, bottom: 4 })
        .backgroundColor(this.getDueColor(reminder.daysLeft))
        .borderRadius(10);
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
    .borderRadius(10);
  }

  // MARK: - 借阅到期提醒列表
  @Builder
  DueReminderSection() {
    Column({ space: 12 }) {
      // 标题
      Row() {
        Text('借阅到期提醒')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Row({ space: 2 }) {
          Text('查看全部')
            .fontSize(13)
            .fontColor(ColorConstants.PRIMARY);

          Image(IconConstants.CHEVRON_RIGHT)
            .width(9)
            .height(9)
            .objectFit(ImageFit.Contain)
            .fillColor(ColorConstants.PRIMARY);
        }
        .alignItems(VerticalAlign.Center)
        .onClick(() => this.onEntryClick('到期提醒'));
      }
      .width('100%');

      // 提醒列表
      Column({ space: 8 }) {
        ForEach(this.dueReminders, (reminder: DueReminder) => {
          this.DueReminderItem(reminder);
        }, (reminder: DueReminder) => reminder.title)
      }
      .width('100%');
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  build() {
    Column() {
      this.NavBar();

      Scroll() {
        Column({ space: 12 }) {
          // 搜索栏
          this.SearchBar();

          // 状态概览卡片
          this.StatusOverview();

          // 功能入口网格
          this.EntryGrid();

          // 新书推荐
          this.NewBookSection();

          // 借阅到期提醒
          this.DueReminderSection();
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 24 });
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
