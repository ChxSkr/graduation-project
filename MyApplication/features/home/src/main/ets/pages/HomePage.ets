import router from '@ohos.router';
import { ColorConstants, GradientColor } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { Logger } from '@campus/common';
import { CardApi } from '@campus/common';
import { CourseApi } from '@campus/common';
import { NewsApi } from '@campus/common';
import { CardInfo } from '@campus/common';
import { Course } from '@campus/common';
import { NewsItem } from '@campus/common';
import { ApiError } from '@campus/common';

/**
 * 首页（Tab 页面）
 * 顶部问候区 + 校园卡余额卡片（主视觉锚点）+ 今日课程 + 快捷入口 + 资讯预览
 * 所有数据来自后端 API，无 mock 数据
 */
@Component
export struct HomePage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userName') userName: string = '';

  @State cardInfo: CardInfo | null = null;
  @State todayCourses: Course[] = [];
  @State newsList: NewsItem[] = [];
  @State todayDate: string = '';
  @State currentWeek: number = 1;
  @State loadingCourses: boolean = true;
  @State loadingNews: boolean = true;

  // 快捷入口配置（2行4列）
  private quickEntries: QuickEntryConfig[] = [
    { name: '校园卡', icon: IconConstants.CARD, route: 'pages/card/CardPage' },
    { name: '课表', icon: IconConstants.CALENDAR, route: 'pages/schedule/SchedulePage' },
    { name: '成绩', icon: IconConstants.CHART, route: 'pages/grade/GradePage' },
    { name: '图书馆', icon: IconConstants.LIBRARY, route: 'pages/library/LibraryPage' },
    { name: '学习', icon: IconConstants.STUDY, route: 'pages/study/StudyPage' },
    { name: '消息', icon: IconConstants.CHAT, route: 'pages/message/MessagePage' },
    { name: '社团', icon: IconConstants.CLUB, route: 'pages/club/ClubPage' },
    { name: '更多', icon: IconConstants.MORE, route: 'pages/home/MoreServicesPage' }
  ];

  // 课次时间映射（1-12 节）
  private readonly sectionStartTimes: string[] = [
    '', '08:00', '08:55', '10:00', '10:55', '14:00', '14:55',
    '16:00', '16:55', '19:00', '19:55', '20:50', '21:45'
  ];
  private readonly sectionEndTimes: string[] = [
    '', '08:45', '09:40', '10:45', '11:40', '14:45', '15:40',
    '16:45', '17:40', '19:45', '20:40', '21:35', '22:30'
  ];

  aboutToAppear(): void {
    this.refreshDate();
    this.loadCardInfo();
    this.loadTodayCourses();
    this.loadNewsPreview();
  }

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

  // MARK: - 数据加载
  private refreshDate(): void {
    const now = new Date();
    const weekDays = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    this.todayDate = `${now.getMonth() + 1}月${now.getDate()}日 ${weekDays[now.getDay()]}`;
    this.currentWeek = this.calcCurrentWeek(now);
  }

  // 根据当前日期推算学期周次（春季学期 2 月起 / 秋季学期 8 月起，1-20 周）
  private calcCurrentWeek(now: Date): number {
    const year = now.getFullYear();
    const month = now.getMonth() + 1;
    let semesterStart: Date;
    if (month >= 8 || month === 1) {
      semesterStart = new Date(year, 7, 1); // 秋季 8 月 1 日
    } else {
      semesterStart = new Date(year, 1, 15); // 春季 2 月 15 日
    }
    const diffMs = now.getTime() - semesterStart.getTime();
    const weekMs = 7 * 24 * 60 * 60 * 1000;
    const week = Math.floor(diffMs / weekMs) + 1;
    if (week < 1) return 1;
    if (week > 20) return 20;
    return week;
  }

  private async loadCardInfo(): Promise<void> {
    try {
      this.cardInfo = await CardApi.getInfo();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('HomePage loadCardInfo failed: ' + (err?.message ?? JSON.stringify(e)));
    }
  }

  private async loadTodayCourses(): Promise<void> {
    this.loadingCourses = true;
    try {
      const now = new Date();
      // JS getDay: 0=周日...6=周六，转为 1=周一...7=周日
      const dayOfWeek = now.getDay() === 0 ? 7 : now.getDay();
      this.todayCourses = await CourseApi.listByDay(dayOfWeek, this.currentWeek);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('HomePage loadTodayCourses failed: ' + (err?.message ?? JSON.stringify(e)));
      this.todayCourses = [];
    } finally {
      this.loadingCourses = false;
    }
  }

  private async loadNewsPreview(): Promise<void> {
    this.loadingNews = true;
    try {
      this.newsList = await NewsApi.latest(undefined, 3);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('HomePage loadNewsPreview failed: ' + (err?.message ?? JSON.stringify(e)));
      this.newsList = [];
    } finally {
      this.loadingNews = false;
    }
  }

  // MARK: - 交互方法
  private onCardClick(): void {
    router.pushUrl({ url: 'pages/card/CardPage' }).catch((e: Object) => {
      Logger.error('跳转校园卡页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onRechargeClick(): void {
    router.pushUrl({ url: 'pages/card/RechargePage' }).catch((e: Object) => {
      Logger.error('跳转充值页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onRecordClick(): void {
    router.pushUrl({ url: 'pages/card/RecordPage' }).catch((e: Object) => {
      Logger.error('跳转消费记录页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onEntryClick(entry: QuickEntryConfig): void {
    router.pushUrl({ url: entry.route }).catch((e: Object) => {
      Logger.error('跳转 ' + entry.route + ' 失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onNewsMoreClick(): void {
    AppStorage.setOrCreate('homeTargetTab', 1);
  }

  private onNewsItemClick(id: string): void {
    router.pushUrl({ url: 'pages/news/NewsDetailPage', params: { id: id } }).catch((e: Object) => {
      Logger.error('跳转资讯详情失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // MARK: - 渐变色
  private getEntryGradient(index: number): GradientColor {
    const gradients = ColorConstants.QUICK_ENTRY_GRADIENTS;
    return gradients[index % gradients.length];
  }

  // 课次转时间字符串
  private sectionToTime(start: number, end: number): string {
    const s = this.sectionStartTimes[start] ?? '';
    const e = this.sectionEndTimes[end] ?? '';
    return `${s} - ${e}`;
  }

  // MARK: - 顶部问候区（透明设计，融入页面背景）
  @Builder
  HeaderArea() {
    Row() {
      Column({ space: 8 }) {
        Text('你好，' + (this.userName || '同学'))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary());
        Text(this.todayDate)
          .fontSize(13)
          .fontColor(this.getTextSecondary());
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 头像
      Image(IconConstants.PERSON)
        .width(48)
        .height(48)
        .padding(10)
        .objectFit(ImageFit.Contain)
        .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
        .borderRadius(24);
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 48, bottom: 20 });
  }

  // MARK: - 校园卡余额卡片（主视觉锚点）
  @Builder
  BalanceCard() {
    Column({ space: 16 }) {
      // 余额信息行
      Row() {
        Column({ space: 6 }) {
          Text('校园卡余额')
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.9)');
          Row({ space: 4 }) {
            Text('¥')
              .fontSize(16)
              .fontColor('#FFFFFF');
            Text(this.cardInfo ? CommonUtil.formatMoney(this.cardInfo.balance) : '--.--')
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF');
          }
          .alignItems(VerticalAlign.Bottom);

          Text(this.cardInfo ? CommonUtil.maskCardNo(this.cardInfo.cardNo) : '点击查看详情')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Image(IconConstants.CHEVRON_RIGHT)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor('rgba(255, 255, 255, 0.85)');
      }
      .width('100%')
      .onClick(() => this.onCardClick());

      // 内联快捷操作（充值 / 明细）
      Row({ space: 10 }) {
        Text('充值')
          .fontSize(13)
          .fontColor('#FFFFFF')
          .padding({ left: 16, right: 16, top: 7, bottom: 7 })
          .backgroundColor('rgba(255, 255, 255, 0.22)')
          .borderRadius(16)
          .onClick(() => this.onRechargeClick());

        Text('明细')
          .fontSize(13)
          .fontColor('#FFFFFF')
          .padding({ left: 16, right: 16, top: 7, bottom: 7 })
          .backgroundColor('rgba(255, 255, 255, 0.22)')
          .borderRadius(16)
          .onClick(() => this.onRecordClick());
      }
      .width('100%');
    }
    .width('100%')
    .padding(20)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [
        [ColorConstants.PRIMARY_GRADIENT_START, 0],
        [ColorConstants.PRIMARY_GRADIENT_END, 1]
      ]
    })
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: 'rgba(10, 89, 247, 0.25)',
      offsetX: 0,
      offsetY: 6
    });
  }

  // MARK: - 今日课程卡片
  @Builder
  TodayCourseCard() {
    Column({ space: 0 }) {
      Row() {
        Text('今日课程')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        if (this.todayCourses.length > 0) {
          Text('共 ' + this.todayCourses.length + ' 节')
            .fontSize(12)
            .fontColor(this.getTextTertiary());
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 8 });

      if (this.todayCourses.length === 0) {
        // 空状态
        Column({ space: 8 }) {
          Image(IconConstants.ACTIVITY)
            .width(36)
            .height(36)
            .objectFit(ImageFit.Contain)
            .margin({ top: 12, bottom: 4 });
          Text(this.loadingCourses ? '加载中...' : '今日没有课程')
            .fontSize(14)
            .fontColor(this.getTextTertiary());
          if (!this.loadingCourses) {
            Text('享受空闲时光吧')
              .fontSize(13)
              .fontColor(this.getTextTertiary());
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 16, bottom: 24 });
      } else {
        ForEach(this.todayCourses, (course: Course, index: number) => {
          Row() {
            // 左侧色条
            Column()
              .width(3)
              .height(36)
              .backgroundColor(course.color || ColorConstants.COURSE_COLORS[index % ColorConstants.COURSE_COLORS.length])
              .borderRadius(2)
              .margin({ right: 10 });

            Column({ space: 3 }) {
              Text(course.name)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.getTextPrimary());
              Text(this.sectionToTime(course.startSection, course.endSection) + ' · ' + (course.classroom || '未排教室'))
                .fontSize(11)
                .fontColor(this.getTextTertiary());
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1);
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 9, bottom: 9 });

          if (index < this.todayCourses.length - 1) {
            Divider()
              .color(this.getDividerColor())
              .strokeWidth(0.5)
              .margin({ left: 16, right: 16 });
          }
        }, (course: Course, index: number) => course.id + index)
      }
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: 'rgba(20, 40, 90, 0.08)',
      offsetX: 0,
      offsetY: 4
    });
  }

  // MARK: - 单个快捷入口
  @Builder
  QuickEntryItemBuilder(entry: QuickEntryConfig, index: number) {
    Column({ space: 8 }) {
      Stack() {
        Image(entry.icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White);
      }
      .width(48)
      .height(48)
      .borderRadius(16)
      .linearGradient({
        direction: GradientDirection.RightBottom,
        colors: [
          [this.getEntryGradient(index).start, 0],
          [this.getEntryGradient(index).end, 1]
        ]
      })
      .shadow({
        radius: 8,
        color: this.getEntryGradient(index).start + '40',
        offsetX: 0,
        offsetY: 3
      });

      Text(entry.name)
        .fontSize(12)
        .fontColor(this.getTextSecondary())
        .maxLines(1);
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.onEntryClick(entry));
  }

  // MARK: - 快捷入口网格（2行4列，每项等宽均分）
  @Builder
  QuickEntrySection() {
    Column({ space: 0 }) {
      Text('快捷入口')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 4 });

      // 第一行
      Row() {
        ForEach(this.quickEntries.slice(0, 4), (entry: QuickEntryConfig, index: number) => {
          this.QuickEntryItemBuilder(entry, index);
        }, (entry: QuickEntryConfig) => entry.name)
      }
      .width('100%')
      .padding({ left: 10, right: 10 });

      // 第二行
      Row() {
        ForEach(this.quickEntries.slice(4, 8), (entry: QuickEntryConfig, index: number) => {
          this.QuickEntryItemBuilder(entry, index + 4);
        }, (entry: QuickEntryConfig) => entry.name + '2')
      }
      .width('100%')
      .padding({ left: 10, right: 10, bottom: 6 });
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: 'rgba(20, 40, 90, 0.40)',
      offsetX: 0,
      offsetY: 4
    });
  }

  // MARK: - 资讯预览
  @Builder
  NewsPreviewSection() {
    Column({ space: 0 }) {
      Row() {
        Text('校园资讯')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Row({ space: 4 }) {
          Text('更多')
            .fontSize(12)
            .fontColor(ColorConstants.PRIMARY)

          Image(IconConstants.CHEVRON_RIGHT)
            .width(12)
            .height(12)
            .objectFit(ImageFit.Contain)
            .fillColor(ColorConstants.PRIMARY)
        }
        .alignItems(VerticalAlign.Center)
        .onClick(() => this.onNewsMoreClick());
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 8 });

      if (this.newsList.length === 0) {
        Column({ space: 4 }) {
          Text(this.loadingNews ? '加载中...' : '暂无资讯')
            .fontSize(13)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 16, bottom: 18 });
      } else {
        ForEach(this.newsList, (item: NewsItem, index: number) => {
          Row() {
            Text('•')
              .fontSize(16)
              .fontColor(ColorConstants.PRIMARY)
              .margin({ right: 8 });
            Text(item.title)
              .fontSize(14)
              .fontColor(this.getTextSecondary())
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1);
            Image(IconConstants.CHEVRON_RIGHT)
              .width(11)
              .height(11)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextTertiary());
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
          .onClick(() => this.onNewsItemClick(item.id));

          if (index < this.newsList.length - 1) {
            Divider()
              .color(this.getDividerColor())
              .strokeWidth(0.5)
              .margin({ left: 16, right: 16 });
          }
        }, (item: NewsItem, index: number) => item.id + index)
      }
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: 'rgba(20, 40, 90, 0.08)',
      offsetX: 0,
      offsetY: 4
    });
  }

  build() {
    Scroll() {
      Column({ space: 0 }) {
        // 顶部问候区
        this.HeaderArea();

        // 内容区
        Column({ space: 16 }) {
          this.BalanceCard();
          this.TodayCourseCard();
          this.QuickEntrySection();
          this.NewsPreviewSection();
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 16, bottom: 108 });
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center);
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}

/**
 * 快捷入口配置（内部类型）
 */
interface QuickEntryConfig {
  name: string;
  icon: ResourceStr;
  route: string;
}
