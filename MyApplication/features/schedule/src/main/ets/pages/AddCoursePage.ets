import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CourseApi, CourseParams } from '@campus/common';
import { Logger } from '@campus/common';
import { Course } from '@campus/common';
import { AppConstants } from '@campus/common';
import { IconConstants } from '@campus/common';

/**
 * 添加/编辑课程页
 * 新增模式：填写课程信息并保存
 * 编辑模式：预填课程信息，修改后保存
 */
@Component
export struct AddCoursePage {
  @StorageLink('darkMode') isDarkMode: boolean = false;

  // 表单字段
  @State name: string = '';
  @State teacher: string = '';
  @State classroom: string = '';
  @State credit: string = '';
  @State dayOfWeek: number = 1;
  @State startSection: number = 1;
  @State endSection: number = 2;
  @State weekStart: number = 1;
  @State weekEnd: number = 16;
  @State selectedColorIndex: number = 0;
  @State remark: string = '';

  // 状态
  @State isEditMode: boolean = false;
  @State courseId: string = '';
  @State isSaving: boolean = false;
  @State isLoading: boolean = false;

  private weekDays: string[] = ['一', '二', '三', '四', '五', '六', '日'];
  private dayList: number[] = [1, 2, 3, 4, 5, 6, 7];
  private sectionList: number[] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
  private weekList: number[] = [
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
    11, 12, 13, 14, 15, 16, 17, 18, 19, 20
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

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params && params.id) {
      this.isEditMode = true;
      this.courseId = params.id;
      this.loadDetail();
    }
  }

  // 编辑模式加载课程详情预填表单
  private async loadDetail(): Promise<void> {
    this.isLoading = true;
    try {
      const detail = await CourseApi.detail(Number(this.courseId));
      this.name = detail.name;
      this.teacher = detail.teacher;
      this.classroom = detail.classroom;
      this.credit = detail.credit.toString();
      this.dayOfWeek = detail.dayOfWeek;
      this.startSection = detail.startSection;
      this.endSection = detail.endSection;
      this.weekStart = detail.weekStart;
      this.weekEnd = detail.weekEnd;
      this.remark = detail.remark ?? '';
      // 匹配颜色索引
      const colorIndex = ColorConstants.COURSE_COLORS.indexOf(detail.color);
      this.selectedColorIndex = colorIndex >= 0 ? colorIndex : 0;
    } catch (e) {
      Logger.error('加载课程详情失败: ' + JSON.stringify(e));
      CommonUtil.showToast('加载失败');
    } finally {
      this.isLoading = false;
    }
  }

  // 表单验证
  private validateForm(): boolean {
    if (!this.name.trim()) {
      CommonUtil.showToast('请输入课程名称');
      return false;
    }
    if (this.startSection > this.endSection) {
      CommonUtil.showToast('开始节次不能大于结束节次');
      return false;
    }
    if (this.weekStart > this.weekEnd) {
      CommonUtil.showToast('开始周次不能大于结束周次');
      return false;
    }
    return true;
  }

  // 保存课程
  private async save(): Promise<void> {
    if (!this.validateForm()) {
      return;
    }
    if (this.isSaving) {
      return;
    }
    this.isSaving = true;

    const params: CourseParams = {
      name: this.name.trim(),
      teacher: this.teacher.trim(),
      classroom: this.classroom.trim(),
      dayOfWeek: this.dayOfWeek,
      startSection: this.startSection,
      endSection: this.endSection,
      weekStart: this.weekStart,
      weekEnd: this.weekEnd,
      color: ColorConstants.COURSE_COLORS[this.selectedColorIndex],
      credit: Number(this.credit) || 0,
      remark: this.remark.trim()
    };

    try {
      if (this.isEditMode) {
        await CourseApi.update(Number(this.courseId), params);
        CommonUtil.showToast('修改成功');
      } else {
        await CourseApi.add(params);
        CommonUtil.showToast('添加成功');
      }
      router.back();
    } catch (e) {
      Logger.error('保存课程失败: ' + JSON.stringify(e));
      CommonUtil.showToast('保存失败');
    } finally {
      this.isSaving = false;
    }
  }

  // MARK: - 构建器

  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text(this.isEditMode ? '编辑课程' : '新增课程')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Text(this.isSaving ? '保存中' : '保存')
        .fontSize(15)
        .fontColor(this.isSaving ? this.getTextTertiary() : ColorConstants.PRIMARY)
        .width(60)
        .textAlign(TextAlign.End)
        .onClick(() => this.save())
    }
    .width('100%')
    .height(56)
    .padding({ left: 8, right: 16 })
    .backgroundColor(this.getBgCard())
  }

  @Builder
  FormCardTitle(title: string) {
    Text(title)
      .fontSize(14)
      .fontColor(this.getTextSecondary())
      .width('100%')
      .padding({ left: 16, top: 14, bottom: 6 })
  }

  @Builder
  TextInputItem(label: string, value: string, placeholder: string, onChange: (val: string) => void) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80)
      TextInput({ text: value, placeholder: placeholder })
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .backgroundColor(ColorConstants.TRANSPARENT)
        .textAlign(TextAlign.End)
        .onChange((val: string) => onChange(val))
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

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
            .fontColor(this.dayOfWeek === day ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.dayOfWeek === day ? ColorConstants.PRIMARY : this.getBgPage())
            .borderRadius(8)
            .width(28)
            .height(28)
            .textAlign(TextAlign.Center)
            .margin({ right: 6 })
            .onClick(() => { this.dayOfWeek = day; })
        }, (day: number) => day.toString())
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  SectionSelector(label: string, currentValue: number, onSelect: (val: number) => void) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80)
      Row() {
        ForEach(this.sectionList, (section: number) => {
          Text(section.toString())
            .fontSize(12)
            .fontColor(currentValue === section ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(currentValue === section ? ColorConstants.PRIMARY : this.getBgPage())
            .borderRadius(6)
            .width(22)
            .height(22)
            .textAlign(TextAlign.Center)
            .margin({ right: 3 })
            .onClick(() => onSelect(section))
        }, (section: number) => section.toString())
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  WeekSelector(label: string, currentValue: number, onSelect: (val: number) => void) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80)
      Scroll() {
        Row() {
          ForEach(this.weekList, (week: number) => {
            Text(week.toString())
              .fontSize(12)
              .fontColor(currentValue === week ? '#FFFFFF' : this.getTextSecondary())
              .backgroundColor(currentValue === week ? ColorConstants.PRIMARY : this.getBgPage())
              .borderRadius(6)
              .width(22)
              .height(22)
              .textAlign(TextAlign.Center)
              .margin({ right: 4 })
              .onClick(() => onSelect(week))
          }, (week: number) => week.toString())
        }
        .height(28)
      }
      .layoutWeight(1)
      .height(28)
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  ColorSelector() {
    Row() {
      Text('颜色')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80)
      Row() {
        ForEach(ColorConstants.COURSE_COLORS, (color: string, index: number) => {
          Stack() {
            Column()
              .width(28)
              .height(28)
              .borderRadius(14)
              .backgroundColor(color)
            if (index === this.selectedColorIndex) {
              Image(IconConstants.CHECK)
                .width(14)
                .height(14)
                .objectFit(ImageFit.Contain)
                .fillColor('#FFFFFF')
            }
          }
          .width(28)
          .height(28)
          .margin({ right: 8 })
          .onClick(() => { this.selectedColorIndex = index; })
        }, (color: string, index: number) => color + index)
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  RemarkInput() {
    Column() {
      Text('备注')
        .fontSize(14)
        .fontColor(this.getTextSecondary())
        .width('100%')
        .padding({ left: 16, top: 14, bottom: 6 })
      TextArea({ text: this.remark, placeholder: '请输入备注信息（选填）' })
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .height(80)
        .padding({ left: 12, right: 12 })
        .backgroundColor(this.getBgPage())
        .borderRadius(8)
        .margin({ left: 16, right: 16, bottom: 16 })
        .onChange((val: string) => { this.remark = val; })
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 12 })
    .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })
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

  @Builder
  FormContent() {
    Column() {
      // 基本信息卡片
      Column() {
        this.FormCardTitle('基本信息')
        this.BasicInfoContent()
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })

      // 上课时间卡片
      Column() {
        this.FormCardTitle('上课时间')
        this.TimeInfoContent()
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })

      // 颜色选择卡片
      Column() {
        this.FormCardTitle('课程颜色')
        this.ColorContent()
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })

      // 备注卡片
      this.RemarkInput()
    }
    .width('100%')
    .padding({ bottom: 32 })
  }

  @Builder
  BasicInfoContent() {
    Column() {
      this.TextInputItem('课程名称', this.name, '请输入课程名称', (val: string) => { this.name = val; })
      Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
      this.TextInputItem('任课教师', this.teacher, '请输入教师姓名', (val: string) => { this.teacher = val; })
      Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
      this.TextInputItem('上课教室', this.classroom, '请输入教室', (val: string) => { this.classroom = val; })
      Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
      this.TextInputItem('学分', this.credit, '请输入学分', (val: string) => { this.credit = val; })
    }
  }

  @Builder
  TimeInfoContent() {
    Column() {
      this.DaySelector()
      Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
      this.SectionSelector('开始节次', this.startSection, (val: number) => { this.startSection = val; })
      Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
      this.SectionSelector('结束节次', this.endSection, (val: number) => { this.endSection = val; })
      Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
      this.WeekSelector('开始周次', this.weekStart, (val: number) => { this.weekStart = val; })
      Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
      this.WeekSelector('结束周次', this.weekEnd, (val: number) => { this.weekEnd = val; })
    }
  }

  @Builder
  ColorContent() {
    Column() {
      this.ColorSelector()
    }
  }

  build() {
    Column() {
      this.NavBar()

      if (this.isLoading) {
        this.LoadingView()
      } else {
        Scroll() {
          this.FormContent()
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
