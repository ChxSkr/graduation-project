import router from '@ohos.router';
import { Logger } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CourseApi } from '@campus/common';
import { LeaveApi } from '@campus/common';
import { Course } from '@campus/common';
import { DateUtil } from '@campus/common';
import { WindowUtil } from '@campus/common';

/**
 * 教师工作台（教师端 Tab1）
 * 紫色教师主题：问候区 + 今日授课 + 快捷入口（课表/作业/审批[待审数]/成绩导入-待开放）
 */
@Component
export struct TeacherHomePage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userName') userName: string = '';
  @StorageLink('studentId') studentId: string = '';
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;

  @State todayCourses: Course[] = [];
  @State pendingLeaveCount: number = 0;
  @State loadingCourses: boolean = true;
  @State todayDate: string = '';

  // 教师端紫色主题色板（与登录页教师主题呼应）
  private readonly themeStart: string = '#251453';
  private readonly themeEnd: string = '#4E2B9B';
  private readonly themeAccent: string = '#8B6CE6';

  // 课次时间映射
  private readonly sectionStartTimes: string[] = [
    '', '08:00', '08:55', '10:00', '10:55', '14:00', '14:55',
    '16:00', '16:55', '19:00', '19:55', '20:50', '21:45'
  ];
  private readonly sectionEndTimes: string[] = [
    '', '08:45', '09:40', '10:45', '11:40', '14:45', '15:40',
    '16:45', '17:40', '19:45', '20:40', '21:35', '22:30'
  ];

  // MARK: - 沉浸式系统栏（本页顶部为深紫渐变底，状态栏图标需用浅色/白）
  aboutToAppear(): void {
    WindowUtil.setStatusBarContentColor(true);
    this.refreshDate();
    this.loadTodayCourses();
    this.loadPendingLeave();
  }

  aboutToDisappear(): void {
    WindowUtil.setStatusBarContentColor(false);
  }

  // MARK: - 颜色辅助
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
  }

  private async loadTodayCourses(): Promise<void> {
    this.loadingCourses = true;
    try {
      const now = new Date();
      const dayOfWeek = now.getDay() === 0 ? 7 : now.getDay();
      // 周次统一由 DateUtil 计算（春/秋季学期自动切换），避免各处口径不一致
      this.todayCourses = await CourseApi.listByDay(dayOfWeek, DateUtil.getCurrentWeek());
    } catch (e) {
      Logger.error('TeacherHomePage loadTodayCourses failed: ' + JSON.stringify(e));
      this.todayCourses = [];
    } finally {
      this.loadingCourses = false;
    }
  }

  private async loadPendingLeave(): Promise<void> {
    try {
      const list = await LeaveApi.listTeacherLeaves('pending');
      this.pendingLeaveCount = list.length;
    } catch (e) {
      Logger.error('TeacherHomePage loadPendingLeave failed: ' + JSON.stringify(e));
      this.pendingLeaveCount = 0;
    }
  }

  // MARK: - 交互
  private switchTab(index: number): void {
    AppStorage.setOrCreate('teacherTargetTab', index);
  }

  private onEntryClick(id: string): void {
    if (id === 'schedule') {
      this.switchTab(1);
    } else if (id === 'homework') {
      // 作业功能未开发，入口保留仅提示
      CommonUtil.showToast('功能未开发');
    } else if (id === 'approval') {
      this.switchTab(3);
    } else if (id === 'grade') {
      CommonUtil.showToast('成绩导入功能待开放');
    }
  }

  private onAiAssistantClick(): void {
    router.pushUrl({ url: 'pages/ai/AiChatPage' }).catch((e: Object) => {
      Logger.error('跳转 AI 助手页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private sectionToTime(start: number, end: number): string {
    const s = this.sectionStartTimes[start] ?? '';
    const e = this.sectionEndTimes[end] ?? '';
    return `${s} - ${e}`;
  }

  // MARK: - 顶部问候区（教师紫色渐变）
  @Builder
  HeaderArea() {
    Column() {
      Row() {
        Column({ space: 8 }) {
          Text('你好，' + (this.userName || '老师'))
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF');
          Text(this.todayDate)
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.85)');
          Text('工号：' + (this.studentId || '—'))
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.75)');
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Image(IconConstants.TEACHER)
          .width(48)
          .height(48)
          .padding(10)
          .objectFit(ImageFit.Contain)
          .fillColor('#FFFFFF')
          .backgroundColor('rgba(255, 255, 255, 0.2)')
          .borderRadius(24);
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 48 + this.statusBarHeight, bottom: 20 })
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [this.themeStart, 0],
        [this.themeEnd, 1]
      ]
    })
    .border({ width: 0, color: ColorConstants.TRANSPARENT })
  }

  // MARK: - 今日授课
  @Builder
  TodayCourseCard() {
    Column({ space: 0 }) {
      Row() {
        Text('今日授课')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        if (this.todayCourses.length > 0) {
          Text('共 ' + this.todayCourses.length + ' 门')
            .fontSize(12)
            .fontColor(this.getTextTertiary());
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 8 });

      if (this.todayCourses.length === 0) {
        Column({ space: 8 }) {
          Image(IconConstants.CALENDAR)
            .width(36)
            .height(36)
            .objectFit(ImageFit.Contain)
            .margin({ top: 12, bottom: 4 });
          Text(this.loadingCourses ? '加载中...' : '今日没有授课')
            .fontSize(14)
            .fontColor(this.getTextTertiary());
          if (!this.loadingCourses) {
            Text('可以安排教学准备工作')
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
            Column()
              .width(3)
              .height(36)
              .backgroundColor(course.color || this.themeAccent)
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

  // MARK: - 快捷入口（2x2，审批带待审徽标）
  @Builder
  QuickEntryItem(icon: ResourceStr, name: string, gradient: [string, string], badge: string, id: string) {
    Column({ space: 8 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        Stack() {
          Image(icon)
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
            [gradient[0], 0],
            [gradient[1], 1]
          ]
        })
        .shadow({
          radius: 8,
          color: gradient[0] + '40',
          offsetX: 0,
          offsetY: 3
        });

        if (badge.length > 0) {
          Text(badge)
            .fontSize(10)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
            .constraintSize({ minWidth: 16 })
            .height(16)
            .textAlign(TextAlign.Center)
            .backgroundColor(ColorConstants.ERROR)
            .borderRadius(8)
            .margin({ top: -3, right: -3 });
        }
      }

      Text(name)
        .fontSize(12)
        .fontColor(this.getTextSecondary())
        .maxLines(1);
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.onEntryClick(id));
  }

  @Builder
  QuickEntrySection() {
    Column({ space: 0 }) {
      Text('快捷入口')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 4 });

      Row() {
        this.QuickEntryItem(IconConstants.CALENDAR, '我的课表', ['#4E2B9B', '#8B6CE6'], '', 'schedule');
        this.QuickEntryItem(IconConstants.DOCUMENT, '作业管理', ['#7A3E9D', '#B46AE0'], '', 'homework');
      }
      .width('100%')
      .padding({ left: 10, right: 10 });

      Row() {
        this.QuickEntryItem(IconConstants.CHECK_CIRCLE, '请假审批', ['#C0392B', '#E67E22'], this.pendingLeaveCount > 0 ? String(this.pendingLeaveCount) : '', 'approval');
        this.QuickEntryItem(IconConstants.CHART, '成绩导入', ['#2F6FB0', '#3FA9A8'], '', 'grade');
      }
      .width('100%')
      .padding({ left: 10, right: 10, bottom: 6 });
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
    Stack({ alignContent: Alignment.BottomEnd }) {
      Scroll() {
        Column({ space: 0 }) {
          this.HeaderArea();
          Column({ space: 16 }) {
            this.TodayCourseCard();
            this.QuickEntrySection();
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
      .backgroundColor(this.getBgPage())
      .align(Alignment.Top);

      // AI 校园助手浮动入口
      this.AiFab();
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - AI 助手浮动入口（教师紫色主题）
  @Builder
  AiFab() {
    Column({ space: 3 }) {
      Image(IconConstants.ROBOT)
        .width(22)
        .height(22)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White);

      Text('校园助手')
        .fontSize(10)
        .fontColor(Color.White);
    }
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .linearGradient({
      direction: GradientDirection.RightBottom,
      colors: [
        [this.themeStart, 0],
        [this.themeAccent, 1]
      ]
    })
    .borderRadius(24)
    .shadow({
      radius: 12,
      color: 'rgba(78, 43, 155, 0.35)',
      offsetX: 0,
      offsetY: 4
    })
    .margin({ right: 16, bottom: 104 })
    .onClick(() => this.onAiAssistantClick());
  }
}