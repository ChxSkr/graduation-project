import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CourseApi } from '@campus/common';
import { CourseChangeApi } from '@campus/common';
import { CourseChangeApplyRequest } from '@campus/common';
import { Logger } from '@campus/common';
import { Course } from '@campus/common';

/**
 * 调课申请页（教师端）
 * 针对某门授课课程，申请更改上课时间 / 上课地点，提交后由管理员审批
 */
@Component
export struct CourseChangeApplyPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State course: Course | null = null;
  @State courseId: string = '';
  @State isLoading: boolean = false;
  @State isSubmitting: boolean = false;

  // 表单字段
  @State newDayOfWeek: number = 1;
  @State newStartSection: number = 1;
  @State newEndSection: number = 2;
  @State newClassroom: string = '';
  @State reason: string = '';

  private weekDays: string[] = ['一', '二', '三', '四', '五', '六', '日'];
  private dayList: number[] = [1, 2, 3, 4, 5, 6, 7];
  private sectionList: number[] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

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

  // 加载课程详情并预填表单（默认与原课表一致）
  private async loadDetail(): Promise<void> {
    this.isLoading = true;
    try {
      const detail = await CourseApi.detail(Number(this.courseId));
      this.course = detail;
      this.newDayOfWeek = detail.dayOfWeek;
      this.newStartSection = detail.startSection;
      this.newEndSection = detail.endSection;
      this.newClassroom = detail.classroom ?? '';
    } catch (e) {
      Logger.error('调课申请加载课程失败: ' + JSON.stringify(e));
      CommonUtil.showToast('加载失败');
    } finally {
      this.isLoading = false;
    }
  }

  // 校验表单
  private validate(): boolean {
    if (this.newStartSection > this.newEndSection) {
      CommonUtil.showToast('开始节次不能大于结束节次');
      return false;
    }
    if (!this.reason.trim()) {
      CommonUtil.showToast('请填写调课理由');
      return false;
    }
    if (!this.course) {
      return false;
    }
    const daySame = this.newDayOfWeek === this.course.dayOfWeek;
    const sectionSame = this.newStartSection === this.course.startSection
      && this.newEndSection === this.course.endSection;
    const classroomSame = this.newClassroom.trim() === (this.course.classroom ?? '').trim();
    if (daySame && sectionSame && classroomSame) {
      CommonUtil.showToast('调课内容与原课表一致');
      return false;
    }
    return true;
  }

  // 提交调课申请
  private async submit(): Promise<void> {
    if (!this.validate() || this.isSubmitting) {
      return;
    }
    this.isSubmitting = true;
    const params: CourseChangeApplyRequest = {
      courseId: Number(this.courseId),
      newDayOfWeek: this.newDayOfWeek,
      newStartSection: this.newStartSection,
      newEndSection: this.newEndSection,
      newClassroom: this.newClassroom.trim(),
      reason: this.reason.trim()
    };
    try {
      await CourseChangeApi.apply(params);
      CommonUtil.showToast('申请已提交，待管理员审批');
      router.back();
    } catch (e) {
      Logger.error('提交调课申请失败: ' + JSON.stringify(e));
      CommonUtil.showToast('提交失败，请稍后重试');
    } finally {
      this.isSubmitting = false;
    }
  }

  private getDayText(day: number): string {
    return '周' + this.weekDays[day - 1];
  }

  private getSectionText(start: number, end: number): string {
    return `第${start}-${end}节`;
  }

  // MARK: - 构建器

  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('申请调课')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Text(this.isSubmitting ? '提交中' : '提交')
        .fontSize(15)
        .fontColor(this.isSubmitting ? this.getTextTertiary() : ColorConstants.PRIMARY)
        .width(60)
        .textAlign(TextAlign.End)
        .onClick(() => this.submit())
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 8, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard())
  }

  @Builder
  CardTitle(title: string) {
    Text(title)
      .fontSize(14)
      .fontColor(this.getTextSecondary())
      .width('100%')
      .padding({ left: 16, top: 14, bottom: 6 })
  }

  // 当前课表信息
  @Builder
  CurrentInfoCard() {
    if (this.course) {
      Column() {
        this.CardTitle('当前课表')
        Row() {
          Text('课程')
            .fontSize(15)
            .fontColor(this.getTextSecondary())
            .width(80)
          Text(this.course.name)
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .layoutWeight(1)
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })

        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })

        Row() {
          Text('上课时间')
            .fontSize(15)
            .fontColor(this.getTextSecondary())
            .width(80)
          Text(this.getDayText(this.course.dayOfWeek) + ' ' + this.getSectionText(this.course.startSection, this.course.endSection))
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .layoutWeight(1)
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 10 })

        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })

        Row() {
          Text('上课地点')
            .fontSize(15)
            .fontColor(this.getTextSecondary())
            .width(80)
          Text(this.course.classroom || '未设置')
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .layoutWeight(1)
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 16 })
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })
    }
  }

  // 星期选择
  @Builder
  DaySelector() {
    Row() {
      Text('星期')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80)
      Row() {
        ForEach(this.dayList, (day: number) => {
          Text(this.weekDays[day - 1])
            .fontSize(13)
            .fontColor(this.newDayOfWeek === day ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.newDayOfWeek === day ? ColorConstants.PRIMARY : this.getBgPage())
            .borderRadius(8)
            .width(28)
            .height(28)
            .textAlign(TextAlign.Center)
            .margin({ right: 6 })
            .onClick(() => { this.newDayOfWeek = day; })
        }, (day: number) => day.toString())
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  // 节次选择（field: start / end）
  @Builder
  SectionSelector(field: string) {
    Row() {
      Text(field === 'start' ? '开始节次' : '结束节次')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80)
      Scroll() {
        Row() {
          ForEach(this.sectionList, (section: number) => {
            Text(section.toString())
              .fontSize(12)
              .fontColor(this.currentSection(field) === section ? '#FFFFFF' : this.getTextSecondary())
              .backgroundColor(this.currentSection(field) === section ? ColorConstants.PRIMARY : this.getBgPage())
              .borderRadius(6)
              .width(24)
              .height(24)
              .textAlign(TextAlign.Center)
              .margin({ right: 4 })
              .onClick(() => this.selectSection(field, section))
          }, (section: number) => field + section.toString())
        }
        .height(28)
      }
      .layoutWeight(1)
      .height(28)
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .align(Alignment.Start)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  private currentSection(field: string): number {
    return field === 'start' ? this.newStartSection : this.newEndSection;
  }

  private selectSection(field: string, section: number): void {
    if (field === 'start') {
      this.newStartSection = section;
    } else {
      this.newEndSection = section;
    }
  }

  // 表单内容
  @Builder
  ApplyForm() {
    Column() {
      // 调整后时间
      Column() {
        this.CardTitle('调整后上课时间')
        this.DaySelector()
        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
        this.SectionSelector('start')
        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
        this.SectionSelector('end')
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })

      // 调整后地点
      Column() {
        this.CardTitle('调整后上课地点')
        Row() {
          Text('教室')
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .width(80)
          TextInput({ text: this.newClassroom, placeholder: '请输入新的上课教室' })
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .layoutWeight(1)
            .backgroundColor(ColorConstants.TRANSPARENT)
            .textAlign(TextAlign.End)
            .onChange((val: string) => { this.newClassroom = val; })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 16 })
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })

      // 调课理由
      Column() {
        this.CardTitle('调课理由')
        TextArea({ text: this.reason, placeholder: '请说明调课原因（必填）' })
          .fontSize(15)
          .fontColor(this.getTextPrimary())
          .width('100%')
          .height(96)
          .padding({ left: 12, right: 12 })
          .backgroundColor(this.getBgPage())
          .borderRadius(8)
          .margin({ left: 16, right: 16, bottom: 16 })
          .onChange((val: string) => { this.reason = val; })
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })

      Text('提交后需等待系统管理员审批，通过后课表自动更新')
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .width('100%')
        .margin({ left: 16, right: 16, top: 12 })
    }
    .width('100%')
    .padding({ bottom: 32 })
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
            this.CurrentInfoCard()
            this.ApplyForm()
          }
          .width('100%')
        }
        .layoutWeight(1)
        .backgroundColor(this.getBgPage())
        .align(Alignment.Top)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
