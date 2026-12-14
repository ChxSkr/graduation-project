import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { IconConstants } from '@campus/common';

/**
 * 时间线节点类型
 */
type NodeType = 'exam' | 'holiday' | 'start';

/**
 * 时间线节点数据结构
 */
interface TimelineNode {
  date: string;
  title: string;
  icon: ResourceStr;
  type: NodeType;
}

/**
 * 校历查询页
 * 展示学期信息、月份切换及重要节点时间线
 */
@Component
export struct CalendarPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State currentYear: number = 2025;
  @State currentMonth: number = 1;

  // 学期信息
  private readonly semesterName: string = '2024-2025学年第二学期';
  private readonly semesterStart: string = '2025-02-24';
  private readonly semesterEnd: string = '2025-07-06';
  private readonly totalWeeks: number = 20;
  private readonly currentWeek: number = 12;

  // 重要节点时间线 mock 数据
  private readonly timelineNodes: TimelineNode[] = [
    { date: '02-24', title: '春季学期开学', icon: IconConstants.GRADUATION, type: 'start' },
    { date: '04-04', title: '清明节假期', icon: IconConstants.TREE, type: 'holiday' },
    { date: '04-15', title: '期中考试', icon: IconConstants.EXAM, type: 'exam' },
    { date: '05-01', title: '劳动节假期', icon: IconConstants.TREE, type: 'holiday' },
    { date: '06-10', title: '端午节假期', icon: IconConstants.FLAG, type: 'holiday' },
    { date: '06-20', title: '期末考试周', icon: IconConstants.LIBRARY, type: 'exam' },
    { date: '07-06', title: '暑假开始', icon: IconConstants.SUN, type: 'holiday' }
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

  // 获取节点类型颜色
  private getNodeTypeColor(type: NodeType): string {
    if (type === 'exam') {
      return ColorConstants.IOS_RED;
    } else if (type === 'holiday') {
      return ColorConstants.IOS_GREEN;
    } else {
      return ColorConstants.IOS_BLUE;
    }
  }

  // 获取节点类型文本
  private getNodeTypeText(type: NodeType): string {
    if (type === 'exam') {
      return '考试';
    } else if (type === 'holiday') {
      return '假期';
    } else {
      return '重要';
    }
  }

  // 获取学期进度百分比
  private getSemesterProgress(): number {
    return Math.round(this.currentWeek / this.totalWeeks * 100);
  }

  // 获取月份显示文本
  private getMonthText(): string {
    return this.currentYear + '年' + this.currentMonth + '月';
  }

  // MARK: - 交互方法
  private onPrevMonth(): void {
    if (this.currentMonth === 1) {
      this.currentMonth = 12;
      this.currentYear -= 1;
    } else {
      this.currentMonth -= 1;
    }
  }

  private onNextMonth(): void {
    if (this.currentMonth === 12) {
      this.currentMonth = 1;
      this.currentYear += 1;
    } else {
      this.currentMonth += 1;
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('校历查询')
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

  // MARK: - 学期信息卡片
  @Builder
  SemesterInfoCard() {
    Column({ space: 14 }) {
      // 学期名称
      Row() {
        Image(IconConstants.CALENDAR)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .margin({ right: 8 });
        Text(this.semesterName)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
      }
      .width('100%');

      // 起止日期
      Row() {
        Column({ space: 4 }) {
          Text('开始日期')
            .fontSize(11)
            .fontColor(this.getTextTertiary());
          Text(this.semesterStart)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextSecondary());
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);

        Column({ space: 4 }) {
          Text('结束日期')
            .fontSize(11)
            .fontColor(this.getTextTertiary());
          Text(this.semesterEnd)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextSecondary());
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);

        Column({ space: 4 }) {
          Text('总周数')
            .fontSize(11)
            .fontColor(this.getTextTertiary());
          Text(this.totalWeeks + '周')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextSecondary());
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%');

      // 进度条
      Column({ space: 6 }) {
        Row() {
          Text('学期进度')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .layoutWeight(1);
          Text('第' + this.currentWeek + '周 / ' + this.totalWeeks + '周')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(ColorConstants.PRIMARY);
        }
        .width('100%');

        // 进度条
        Stack({ alignContent: Alignment.Start }) {
          // 背景轨道
          Column()
            .width('100%')
            .height(8)
            .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
            .borderRadius(4);
          // 进度填充
          Column()
            .width(this.getSemesterProgress() + '%')
            .height(8)
            .linearGradient({
              direction: GradientDirection.Right,
              colors: [
                [ColorConstants.PRIMARY, 0],
                [ColorConstants.TEAL, 1]
              ]
            })
            .borderRadius(4);
        }
        .width('100%')
        .height(8);
      }
      .width('100%');
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 月份切换
  @Builder
  MonthSwitcher() {
    Row() {
      // 上一月
      Row() {
        Image(IconConstants.CHEVRON_LEFT)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(ColorConstants.PRIMARY);
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onPrevMonth());

      // 月份显示
      Text(this.getMonthText())
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      // 下一月
      Row() {
        Image(IconConstants.CHEVRON_RIGHT)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(ColorConstants.PRIMARY);
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onNextMonth());
    }
    .width('100%')
    .height(48)
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 时间线节点项
  @Builder
  TimelineNodeItem(node: TimelineNode, isLast: boolean) {
    Row() {
      // 左侧：时间线轴（圆点 + 连接线）
      Column() {
        // 圆点
        Stack() {
          Image(node.icon)
            .width(14)
            .height(14)
            .objectFit(ImageFit.Contain);
        }
        .width(32)
        .height(32)
        .backgroundColor(this.getNodeTypeColor(node.type) + '22')
        .borderRadius(16)
        .border({ width: 2, color: this.getNodeTypeColor(node.type) })
        .alignContent(Alignment.Center);

        // 连接线
        if (!isLast) {
          Column()
            .width(2)
            .layoutWeight(1)
            .backgroundColor(this.getDividerColor());
        }
      }
      .width(32)
      .height('100%')
      .alignItems(HorizontalAlign.Center);

      // 右侧：内容
      Column({ space: 6 }) {
        // 日期 + 类型标签
        Row() {
          Text(node.date)
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getNodeTypeColor(node.type))
            .layoutWeight(1);

          Text(this.getNodeTypeText(node.type))
            .fontSize(10)
            .fontColor('#FFFFFF')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .backgroundColor(this.getNodeTypeColor(node.type))
            .borderRadius(8);
        }
        .width('100%');

        // 标题
        Text(node.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .width('100%');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 12, top: 4, bottom: isLast ? 0 : 16 });
    }
    .width('100%')
    .alignItems(VerticalAlign.Top);
  }

  // MARK: - 时间线列表
  @Builder
  TimelineSection() {
    Column({ space: 0 }) {
      // 标题
      Row() {
        Text('重要节点')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
      }
      .width('100%')
      .margin({ bottom: 12 });

      // 时间线节点列表
      ForEach(this.timelineNodes, (node: TimelineNode, index: number) => {
        this.TimelineNodeItem(node, index === this.timelineNodes.length - 1);
      }, (node: TimelineNode) => node.date + node.title)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 图例说明
  @Builder
  LegendSection() {
    Row() {
      // 考试
      Row({ space: 6 }) {
        Circle()
          .width(10)
          .height(10)
          .fill(ColorConstants.IOS_RED);
        Text('考试')
          .fontSize(12)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center);

      // 假期
      Row({ space: 6 }) {
        Circle()
          .width(10)
          .height(10)
          .fill(ColorConstants.IOS_GREEN);
        Text('假期')
          .fontSize(12)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center);

      // 重要节点
      Row({ space: 6 }) {
        Circle()
          .width(10)
          .height(10)
          .fill(ColorConstants.IOS_BLUE);
        Text('重要')
          .fontSize(12)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center);
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  build() {
    Column() {
      this.NavBar();

      Scroll() {
        Column({ space: 12 }) {
          // 学期信息卡片
          this.SemesterInfoCard();

          // 月份切换
          this.MonthSwitcher();

          // 时间线列表
          this.TimelineSection();

          // 图例说明
          this.LegendSection();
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
