import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CourseApi } from '@campus/common';
import { Logger } from '@campus/common';
import { Course } from '@campus/common';

/**
 * 课程详情页
 * 展示课程详细信息，支持编辑和删除
 */
@Component
export struct CourseDetailPage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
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

  // 跳转编辑页
  private goEdit(): void {
    router.pushUrl({
      url: 'pages/schedule/AddCoursePage',
      params: { id: this.courseId }
    });
  }

  // 确认删除
  private confirmDelete(): void {
    AlertDialog.show({
      title: '删除课程',
      message: '确定要删除这门课程吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: ColorConstants.IOS_RED,
        action: () => this.deleteCourse()
      }
    });
  }

  // 删除课程
  private async deleteCourse(): Promise<void> {
    try {
      await CourseApi.remove(Number(this.courseId));
      CommonUtil.showToast('删除成功');
      router.back();
    } catch (e) {
      Logger.error('删除课程失败: ' + JSON.stringify(e));
      CommonUtil.showToast('删除失败');
    }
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
      Row() {
        Text('编辑')
          .fontSize(15)
          .fontColor(ColorConstants.PRIMARY)
          .margin({ right: 12 })
          .onClick(() => this.goEdit())
        Text('删除')
          .fontSize(15)
          .fontColor(ColorConstants.IOS_RED)
          .onClick(() => this.confirmDelete())
      }
      .width(100)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 16 })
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
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16, right: 16 })

        // 教师信息
        this.InfoItem('任课教师', this.course.teacher || '未设置')

        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16, right: 16 })

        // 教室
        this.InfoItem('上课教室', this.course.classroom || '未设置')

        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16, right: 16 })

        // 学分
        this.InfoItem('学分', this.course.credit.toString())

        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16, right: 16 })

        // 上课时间
        this.InfoItem('上课时间', this.getDayText(this.course.dayOfWeek) + ' ' + this.getSectionText(this.course.startSection, this.course.endSection))

        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16, right: 16 })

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
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
