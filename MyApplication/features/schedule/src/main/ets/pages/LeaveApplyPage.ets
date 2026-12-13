import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CourseApi } from '@campus/common';
import { LeaveApi } from '@campus/common';
import { LeaveApplyRequest } from '@campus/common';
import { LeaveVO } from '@campus/common';
import { Course } from '@campus/common';
import { DateUtil } from '@campus/common';
import { ApiError } from '@campus/common';
import { Logger } from '@campus/common';

/** 请假类型选项 */
interface LeaveTypeItem {
  key: string;
  label: string;
}

/**
 * 请假申请页（学生端）
 * 选择课程 / 请假类型 / 起止日期并填写原因，提交后可在本页查看自己的申请记录
 */
@Component
export struct LeaveApplyPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State courses: Course[] = [];
  @State selectedCourseIndex: number = -1;
  @State leaveType: string = 'personal';
  @State startDate: Date = new Date();
  @State endDate: Date = new Date();
  @State reason: string = '';
  @State isSubmitting: boolean = false;
  @State myLeaves: LeaveVO[] = [];
  @State loadingRecords: boolean = false;

  @State showCoursePicker: boolean = false;
  @State showStartPicker: boolean = false;
  @State showEndPicker: boolean = false;

  private readonly leaveTypes: LeaveTypeItem[] = [
    { key: 'personal', label: '事假' },
    { key: 'sick', label: '病假' },
    { key: 'official', label: '公务假' }
  ];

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

  aboutToAppear(): void {
    this.loadCourses();
    this.loadMyLeaves();
  }

  private async loadCourses(): Promise<void> {
    try {
      this.courses = await CourseApi.list();
      if (this.courses.length > 0 && this.selectedCourseIndex < 0) {
        this.selectedCourseIndex = 0;
      }
    } catch (e) {
      Logger.error('LeaveApplyPage loadCourses failed: ' + JSON.stringify(e));
      this.courses = [];
    }
  }

  private async loadMyLeaves(): Promise<void> {
    this.loadingRecords = true;
    try {
      this.myLeaves = await LeaveApi.getMyLeaves();
    } catch (e) {
      Logger.error('LeaveApplyPage loadMyLeaves failed: ' + JSON.stringify(e));
      this.myLeaves = [];
    } finally {
      this.loadingRecords = false;
    }
  }

  // MARK: - 表单逻辑

  private selectedCourse(): Course | null {
    if (this.selectedCourseIndex < 0 || this.selectedCourseIndex >= this.courses.length) {
      return null;
    }
    return this.courses[this.selectedCourseIndex];
  }

  private selectedCourseName(): string {
    const course = this.selectedCourse();
    return course ? course.name : '请选择课程';
  }

  /** 请假天数（含首尾两天） */
  private getDuration(): number {
    const start = new Date(this.startDate.getFullYear(), this.startDate.getMonth(), this.startDate.getDate());
    const end = new Date(this.endDate.getFullYear(), this.endDate.getMonth(), this.endDate.getDate());
    const days = Math.floor((end.getTime() - start.getTime()) / (24 * 60 * 60 * 1000)) + 1;
    return days > 0 ? days : 0;
  }

  private typeName(t: string): string {
    if (t === 'sick') return '病假';
    if (t === 'official') return '公务假';
    return '事假';
  }

  private statusName(s: string): string {
    if (s === 'approved') return '已通过';
    if (s === 'rejected') return '已驳回';
    return '待审批';
  }

  private statusColor(s: string): string {
    if (s === 'approved') return '#16A34A';
    if (s === 'rejected') return '#DC2626';
    return '#D97706';
  }

  private async submit(): Promise<void> {
    if (this.isSubmitting) {
      return;
    }
    const course = this.selectedCourse();
    if (!course) {
      CommonUtil.showToast('请选择请假课程');
      return;
    }
    if (this.getDuration() <= 0) {
      CommonUtil.showToast('结束日期不能早于开始日期');
      return;
    }
    if (!this.reason.trim()) {
      CommonUtil.showToast('请填写请假原因');
      return;
    }

    this.isSubmitting = true;
    const request: LeaveApplyRequest = {
      courseId: Number(course.id),
      courseName: course.name,
      type: this.leaveType,
      reason: this.reason.trim(),
      startDate: DateUtil.formatDate(this.startDate),
      endDate: DateUtil.formatDate(this.endDate),
      duration: this.getDuration()
    };
    try {
      await LeaveApi.applyLeave(request);
      CommonUtil.showToast('请假申请已提交，等待辅导员审批');
      this.reason = '';
      this.startDate = new Date();
      this.endDate = new Date();
      await this.loadMyLeaves();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('LeaveApplyPage submit failed: ' + JSON.stringify(e));
      CommonUtil.showToast(err && err.message ? err.message : '提交失败，请稍后重试');
    } finally {
      this.isSubmitting = false;
    }
  }

  // MARK: - 构建器

  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('请假申请')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Blank().width(40)
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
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

  @Builder
  CourseRow() {
    Row() {
      Text('请假课程')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(88)

      Text(this.selectedCourseName())
        .fontSize(15)
        .fontColor(this.getTextSecondary())
        .layoutWeight(1)
        .textAlign(TextAlign.End)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Image(IconConstants.CHEVRON_RIGHT)
        .width(14)
        .height(14)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
        .margin({ left: 6 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => { this.showCoursePicker = true; })
  }

  @Builder
  StartDateRow() {
    Row() {
      Text('开始日期')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(88)

      Text(DateUtil.formatDate(this.startDate))
        .fontSize(15)
        .fontColor(this.getTextSecondary())
        .layoutWeight(1)
        .textAlign(TextAlign.End)

      Image(IconConstants.CHEVRON_RIGHT)
        .width(14)
        .height(14)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
        .margin({ left: 6 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => { this.showStartPicker = true; })
  }

  @Builder
  EndDateRow() {
    Row() {
      Text('结束日期')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(88)

      Text(DateUtil.formatDate(this.endDate))
        .fontSize(15)
        .fontColor(this.getTextSecondary())
        .layoutWeight(1)
        .textAlign(TextAlign.End)

      Image(IconConstants.CHEVRON_RIGHT)
        .width(14)
        .height(14)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
        .margin({ left: 6 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => { this.showEndPicker = true; })
  }

  @Builder
  DurationRow() {
    Row() {
      Text('请假天数')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(88)

      Text(this.getDuration() + ' 天')
        .fontSize(15)
        .fontColor(this.getTextSecondary())
        .layoutWeight(1)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
  }

  @Builder
  TypeSelector() {
    Row() {
      Text('请假类型')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(88)

      Row({ space: 8 }) {
        ForEach(this.leaveTypes, (item: LeaveTypeItem) => {
          Text(item.label)
            .fontSize(13)
            .fontColor(this.leaveType === item.key ? '#FFFFFF' : this.getTextSecondary())
            .fontWeight(this.leaveType === item.key ? FontWeight.Medium : FontWeight.Normal)
            .padding({ left: 16, right: 16, top: 7, bottom: 7 })
            .backgroundColor(this.leaveType === item.key ? ColorConstants.PRIMARY : this.getBgPage())
            .borderRadius(16)
            .onClick(() => { this.leaveType = item.key; })
        }, (item: LeaveTypeItem) => item.key)
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  ApplyForm() {
    Column() {
      // 课程与时间
      Column() {
        this.CardTitle('请假信息')
        this.CourseRow()
        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
        this.TypeSelector()
        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
        this.StartDateRow()
        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
        this.EndDateRow()
        Divider().color(this.getDividerColor()).margin({ left: 16, right: 16 })
        this.DurationRow()
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .margin({ left: 16, right: 16, top: 12 })
      .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })

      // 请假原因
      Column() {
        this.CardTitle('请假原因')
        TextArea({ text: this.reason, placeholder: '请说明请假原因（必填）' })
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

      // 提交按钮
      Text(this.isSubmitting ? '提交中...' : '提交申请')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .width('100%')
        .textAlign(TextAlign.Center)
        .padding({ top: 14, bottom: 14 })
        .backgroundColor(this.isSubmitting ? ColorConstants.TEXT_TERTIARY : ColorConstants.PRIMARY)
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: 16 })
        .onClick(() => this.submit())

      Text('提交后需等待任课教师审批，请留意审批结果')
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .width('100%')
        .margin({ left: 16, right: 16, top: 10 })
    }
    .width('100%')
  }

  @Builder
  RecordsSection() {
    Column() {
      Row() {
        Text('我的请假记录')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1)
        if (this.myLeaves.length > 0) {
          Text('共 ' + this.myLeaves.length + ' 条')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 22, bottom: 4 })

      if (this.myLeaves.length === 0) {
        Column({ space: 8 }) {
          Image(IconConstants.CLIPBOARD)
            .width(32)
            .height(32)
            .objectFit(ImageFit.Contain)
            .margin({ top: 12, bottom: 2 })
          Text(this.loadingRecords ? '加载中...' : '暂无请假记录')
            .fontSize(14)
            .fontColor(this.getTextTertiary())
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 16, bottom: 24 })
        .backgroundColor(this.getBgCard())
        .borderRadius(12)
        .margin({ left: 16, right: 16, top: 8 })
      } else {
        ForEach(this.myLeaves, (item: LeaveVO, index: number) => {
          Column({ space: 8 }) {
            Row() {
              Text((item.courseName || '未知课程') + ' · ' + this.typeName(item.type))
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.getTextPrimary())
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(this.statusName(item.status))
                .fontSize(11)
                .fontColor(this.statusColor(item.status))
                .fontWeight(FontWeight.Medium)
            }
            .width('100%')

            Text(item.startDate + ' ~ ' + item.endDate + ' · ' + (item.duration ?? 0) + ' 天')
              .fontSize(11)
              .fontColor(this.getTextTertiary())
              .width('100%')

            Text('原因：' + (item.reason || '无') + (item.reviewRemark ? '（审批备注：' + item.reviewRemark + '）' : ''))
              .fontSize(12)
              .fontColor(this.getTextSecondary())
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .margin({ left: 16, right: 16, top: 10 })
        }, (item: LeaveVO, index: number) => item.id + index)
      }
    }
    .width('100%')
  }

  // MARK: - 弹层

  @Builder
  CoursePickerDialog() {
    Column() {
      Column() {
        Row() {
          Text('选择请假课程')
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .layoutWeight(1)
          Text('关闭')
            .fontSize(14)
            .fontColor(this.getTextSecondary())
            .onClick(() => { this.showCoursePicker = false; })
        }
        .width('100%')
        .padding({ bottom: 12 })

        if (this.courses.length === 0) {
          Text('暂无可选课程，请确认课表已导入')
            .fontSize(14)
            .fontColor(this.getTextTertiary())
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ top: 20, bottom: 20 })
        } else {
          Scroll() {
            Column() {
              ForEach(this.courses, (course: Course, index: number) => {
                Row() {
                  Column({ space: 3 }) {
                    Text(course.name)
                      .fontSize(15)
                      .fontColor(this.getTextPrimary())
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text((course.teacher || '未知教师') + ' · ' + (course.classroom || '未排教室'))
                      .fontSize(11)
                      .fontColor(this.getTextTertiary())
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  if (this.selectedCourseIndex === index) {
                    Image(IconConstants.CHECK)
                      .width(18)
                      .height(18)
                      .objectFit(ImageFit.Contain)
                      .fillColor(ColorConstants.PRIMARY)
                  }
                }
                .width('100%')
                .padding({ top: 12, bottom: 12 })
                .onClick(() => {
                  this.selectedCourseIndex = index;
                  this.showCoursePicker = false;
                })

                if (index < this.courses.length - 1) {
                  Divider().color(this.getDividerColor())
                }
              }, (course: Course, index: number) => course.id + index)
            }
            .width('100%')
          }
          .width('100%')
          .constraintSize({ maxHeight: 360 })
          .scrollBar(BarState.Off)
          .align(Alignment.Top)
        }
      }
      .width('86%')
      .padding(20)
      .backgroundColor(this.getBgCard())
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0, 0, 0, 0.4)')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  DatePickerDialog(isStart: boolean) {
    Column() {
      Column() {
        Text(isStart ? '选择开始日期' : '选择结束日期')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ bottom: 8 })

        DatePicker({
          start: new Date(2024, 0, 1),
          end: new Date(2030, 11, 31),
          selected: isStart ? this.startDate : this.endDate
        })
          .onDateChange((value: Date) => {
            if (isStart) {
              this.startDate = value;
            } else {
              this.endDate = value;
            }
          })

        Row() {
          Text('取消')
            .fontSize(15)
            .fontColor(this.getTextSecondary())
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .padding({ top: 12, bottom: 4 })
            .onClick(() => {
              if (isStart) {
                this.showStartPicker = false;
              } else {
                this.showEndPicker = false;
              }
            })

          Divider()
            .vertical(true)
            .height(20)
            .color(this.getDividerColor())

          Text('确定')
            .fontSize(15)
            .fontColor(ColorConstants.PRIMARY)
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .padding({ top: 12, bottom: 4 })
            .onClick(() => {
              if (isStart) {
                this.showStartPicker = false;
              } else {
                this.showEndPicker = false;
              }
            })
        }
        .width('100%')
      }
      .width('90%')
      .padding(16)
      .backgroundColor(this.getBgCard())
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0, 0, 0, 0.4)')
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Stack() {
      Column() {
        this.NavBar()

        Scroll() {
          Column() {
            this.ApplyForm()
            this.RecordsSection()
          }
          .width('100%')
          .padding({ top: 2, bottom: 40 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage())

      if (this.showCoursePicker) {
        this.CoursePickerDialog()
      }
      if (this.showStartPicker) {
        this.DatePickerDialog(true)
      }
      if (this.showEndPicker) {
        this.DatePickerDialog(false)
      }
    }
    .width('100%')
    .height('100%')
  }
}
