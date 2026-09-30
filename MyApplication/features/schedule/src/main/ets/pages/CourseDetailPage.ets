import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CourseApi } from '@campus/common';
import { Logger } from '@campus/common';
import { Course } from '@campus/common';

/**
 * 课程详情页
 * 展示课程详细信息：学生只读；教师可对上课时间 / 上课地点发起调课申请
 */
@Component
export struct CourseDetailPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userType') userType: string = '';
  @State course: Course | null = null;
  @State isLoading: boolean = false;
  @State courseId: string = '';

  private weekDays: string[] = ['一', '二', '三', '四', '五', '六', '日'];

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

  // 是否为教师端
  private isTeacher(): boolean {
    return this.userType === 'TEACHER';
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params && params.id) {
      this.courseId = params.id;
      this.loadDetail();
    }
  }

  // 加载课程详情
  private async loadDetail(): Promise<void> {
    this.isLoading = true;
    try {
      const detail = await CourseApi.detail(Number(this.courseId));
      this.course = detail;
      Logger.info('加载课程详情: ' + detail.name);
    } catch (e) {
      Logger.error('加载课程详情失败: ' + JSON.stringify(e));
      CommonUtil.showToast('加载失败');
    } finally {
      this.isLoading = false;
    }
  }

  // 跳转调课申请页（仅教师）
  private goApplyChange(): void {
    router.pushUrl({
      url: 'pages/schedule/CourseChangeApplyPage',
      params: { id: this.courseId }
    });
  }

  // 获取星期几文本
  private getDayText(day: number): string {
    return '周' + this.weekDays[day - 1];
  }

  // 获取节次文本
  private getSectionText(start: number, end: number): string {
    return `第${start}-${end}节`;
  }

  // 获取周次文本
  private getWeekText(start: number, end: number): string {
    return `第${start}-${end}周`;
  }

  // MARK: - 构建器

  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('课程详情')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Column()
        .width(60)
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 8, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard())
  }

  @Builder
  ColorTag() {
    if (this.course) {
      Row() {
        Column()
          .width(12)
          .height(12)
          .borderRadius(6)
          .backgroundColor(this.course.color)
        Text(this.course.color)
          .fontSize(13)
          .fontColor(this.getTextSecondary())
          .margin({ left: 8 })
      }
      .width('100%')
      .padding({ left: 16, top: 12, bottom: 12 })
    }
  }

  @Builder
  InfoItem(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(this.getTextSecondary())
        .width(80)
      Text(value)
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  cardDivider() {
    Divider()
      .color(this.getDividerColor())
      .margin({ left: 16, right: 16 })
  }

  @Builder
  InfoCard() {
    if (this.course) {
      Column() {
        // 课程名称
        Text(this.course.name)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .width('100%')
          .padding({ left: 16, top: 20, bottom: 8 })

        // 颜色标签
        this.ColorTag()

        // 分隔线
        this.cardDivider()

        // 任课教师（仅学生课表 student_course 返回该字段）
        if (this.course.teacher) {
          this.InfoItem('任课教师', this.course.teacher)
          this.cardDivider()
        }

        // 授课班级（仅教师课表 teacher_course 返回该字段）
        if (this.course.className) {
          this.InfoItem('授课班级', this.course.className)
          this.cardDivider()
        }

        // 教室
        this.InfoItem('上课教室', this.course.classroom || '未设置')

        this.cardDivider()

        // 学分（仅学生课表返回；教师课表无该字段，需判空避免 toString 崩溃）
        if (this.course.credit !== undefined && this.course.credit !== null) {
          this.InfoItem('学分', this.course.credit.toString())
          this.cardDivider()
        }

        // 上课时间
        this.InfoItem('上课时间', this.getDayText(this.course.dayOfWeek) + ' ' + this.getSectionText(this.course.startSection, this.course.endSection))

        this.cardDivider()

        // 周次
        this.InfoItem('起止周', this.getWeekText(this.course.weekStart, this.course.weekEnd))
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 16 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })
    }
  }

  @Builder
  RemarkCard() {
    if (this.course && this.course.remark) {
      Column() {
        Text('备注')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextSecondary())
          .width('100%')
          .padding({ left: 16, top: 16, bottom: 8 })

        Text(this.course.remark)
          .fontSize(15)
          .fontColor(this.getTextPrimary())
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 16 })
          .lineHeight(22)
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 16 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })
    }
  }

  @Builder
  LoadingView() {
    Column() {
      Text('加载中...')
        .fontSize(15)
        .fontColor(this.getTextTertiary())
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      this.NavBar()

      if (this.isLoading) {
        this.LoadingView()
      } else {
        Scroll() {
          Column() {
            this.InfoCard()
            this.RemarkCard()
          }
          .width('100%')
          .padding({ bottom: 32 })
        }
        .layoutWeight(1)
        .backgroundColor(this.getBgPage())
        .align(Alignment.Top)
      }

      // 教师端：发起调课申请（学生端只读，无任何写操作入口）
      if (this.isTeacher() && this.course) {
        Row() {
          Button('申请调课')
            .width('100%')
            .height(46)
            .borderRadius(23)
            .backgroundColor(ColorConstants.PRIMARY)
            .fontColor('#FFFFFF')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .onClick(() => this.goApplyChange())
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 16 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
