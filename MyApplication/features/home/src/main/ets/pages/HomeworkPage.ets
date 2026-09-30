import { Logger } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CourseApi } from '@campus/common';
import { HomeworkApi } from '@campus/common';
import { Course } from '@campus/common';
import { HomeworkVO } from '@campus/common';
import { HomeworkCreateRequest } from '@campus/common';

/**
 * 作业管理（教师端 Tab3）
 * 选择课程 → 查看该课程作业（含提交数）→ 新建作业
 */
@Component
export struct HomeworkPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State courses: Course[] = [];
  @State selectedCourseId: string = '';
  @State homeworks: HomeworkVO[] = [];
  @State loading: boolean = true;

  // 新建作业表单
  @State showCreate: boolean = false;
  @State title: string = '';
  @State content: string = '';
  @State type: string = 'assignment';
  @State deadline: string = '';
  @State creating: boolean = false;

  private readonly types: string[] = ['assignment', 'paper', 'report'];

  aboutToAppear(): void {
    this.loadCourses();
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

  private typeName(t: string): string {
    if (t === 'paper') return '论文';
    if (t === 'report') return '实验报告';
    return '平时作业';
  }

  private async loadCourses(): Promise<void> {
    try {
      this.courses = await CourseApi.list();
      if (this.courses.length > 0) {
        this.selectedCourseId = this.courses[0].id;
        this.loadHomeworks();
      } else {
        this.homeworks = [];
        this.loading = false;
      }
    } catch (e) {
      Logger.error('HomeworkPage loadCourses failed: ' + JSON.stringify(e));
      this.courses = [];
      this.loading = false;
    }
  }

  private async loadHomeworks(): Promise<void> {
    if (!this.selectedCourseId) {
      this.homeworks = [];
      this.loading = false;
      return;
    }
    this.loading = true;
    try {
      this.homeworks = await HomeworkApi.listCourseHomeworks(Number(this.selectedCourseId));
    } catch (e) {
      Logger.error('HomeworkPage loadHomeworks failed: ' + JSON.stringify(e));
      this.homeworks = [];
    } finally {
      this.loading = false;
    }
  }

  private selectCourse(id: string): void {
    if (this.selectedCourseId === id) return;
    this.selectedCourseId = id;
    this.loadHomeworks();
  }

  private async doCreate(): Promise<void> {
    if (this.title.trim().length === 0) {
      CommonUtil.showToast('请输入作业标题');
      return;
    }
    if (this.content.trim().length === 0) {
      CommonUtil.showToast('请输入作业内容');
      return;
    }
    if (this.deadline.trim().length === 0) {
      CommonUtil.showToast('请输入截止时间（YYYY-MM-DD HH:mm）');
      return;
    }
    const course = this.courses.find((c: Course) => c.id === this.selectedCourseId);
    this.creating = true;
    try {
      const req: HomeworkCreateRequest = {
        courseId: this.selectedCourseId,
        courseName: course?.name ?? '',
        title: this.title.trim(),
        content: this.content.trim(),
        type: this.type,
        deadline: this.deadline.trim().replace(' ', 'T')
      };
      await HomeworkApi.createHomework(req);
      CommonUtil.showToast('作业发布成功');
      this.showCreate = false;
      this.title = '';
      this.content = '';
      this.deadline = '';
      this.type = 'assignment';
      this.loadHomeworks();
    } catch (e) {
      Logger.error('HomeworkPage doCreate failed: ' + JSON.stringify(e));
      CommonUtil.showToast('发布失败，请重试');
    } finally {
      this.creating = false;
    }
  }

  // MARK: - 课程选择条
  @Builder
  CourseSelector() {
    Column({ space: 8 }) {
      Text('选择课程')
        .fontSize(13)
        .fontColor(this.getTextTertiary())
        .width('100%')
        .padding({ left: 4 });
      Row() {
        ForEach(this.courses, (course: Course, index: number) => {
          Text(course.name)
            .fontSize(13)
            .fontColor(this.selectedCourseId === course.id ? '#FFFFFF' : this.getTextSecondary())
            .fontWeight(this.selectedCourseId === course.id ? FontWeight.Medium : FontWeight.Normal)
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .backgroundColor(this.selectedCourseId === course.id ? ColorConstants.PRIMARY : this.getBgCard())
            .borderRadius(16)
            .margin({ right: 8 })
            .onClick(() => this.selectCourse(course.id));
        }, (course: Course) => course.id)
      }
      .width('100%')
      .padding({ right: 4 })
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 14, bottom: 4 });
  }

  // MARK: - 作业列表
  @Builder
  HomeworkList() {
    Column({ space: 0 }) {
      Row() {
        Text('课程作业')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Text('共 ' + this.homeworks.length + ' 项')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 8 });

      if (this.homeworks.length === 0) {
        Column({ space: 8 }) {
          Image(IconConstants.DOCUMENT)
            .width(36)
            .height(36)
            .objectFit(ImageFit.Contain)
            .margin({ top: 12, bottom: 4 });
          Text(this.loading ? '加载中...' : '该课程暂无作业')
            .fontSize(14)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 16, bottom: 24 });
      } else {
        ForEach(this.homeworks, (hw: HomeworkVO, index: number) => {
          Column() {
            Row() {
              Column({ space: 4 }) {
                Text(hw.title)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.getTextPrimary());
                Text(this.typeName(hw.type) + ' · ' + (hw.status === 'closed' ? '已结束' : '已发布'))
                  .fontSize(11)
                  .fontColor(this.getTextTertiary());
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1);

              Text('提交 ' + (hw.submissionCount ?? 0))
                .fontSize(12)
                .fontColor(ColorConstants.PRIMARY)
                .fontWeight(FontWeight.Medium);
            }
            .width('100%');

            Text(hw.content)
              .fontSize(12)
              .fontColor(this.getTextSecondary())
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
              .margin({ top: 6 });
            Text('截止 ' + this.formatDeadline(hw.deadline))
              .fontSize(11)
              .fontColor(this.getTextTertiary())
              .width('100%')
              .margin({ top: 6 });
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor(this.getBgCard())
          .borderRadius(14)
          .margin({ top: 10 });

        }, (hw: HomeworkVO, index: number) => hw.id + index)
      }
    }
    .width('100%')
  }

  private formatDeadline(deadline: string): string {
    if (!deadline) return '';
    return deadline.length >= 16 ? deadline.substring(0, 16).replace('T', ' ') : deadline;
  }

  // MARK: - 新建作业浮层表单
  @Builder
  CreateSheet() {
    Column({ space: 14 }) {
      Text('发布新作业')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.getTextPrimary())
        .width('100%');

      TextInput({ placeholder: '作业标题', text: this.title })
        .fontSize(14)
        .placeholderColor(this.getTextTertiary())
        .width('100%')
        .onChange((v: string) => { this.title = v; });

      TextArea({ placeholder: '作业内容', text: this.content })
        .fontSize(14)
        .placeholderColor(this.getTextTertiary())
        .width('100%')
        .height(90)
        .onChange((v: string) => { this.content = v; });

      Row() {
        ForEach(this.types, (t: string, index: number) => {
          Text(this.typeName(t))
            .fontSize(13)
            .fontColor(this.type === t ? '#FFFFFF' : this.getTextSecondary())
            .fontWeight(this.type === t ? FontWeight.Medium : FontWeight.Normal)
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .backgroundColor(this.type === t ? ColorConstants.PRIMARY : this.getBgCard())
            .borderRadius(16)
            .margin({ right: 8 })
            .onClick(() => { this.type = t; });
        }, (t: string) => t)
      }
      .width('100%');

      TextInput({ placeholder: '截止时间 YYYY-MM-DD HH:mm', text: this.deadline })
        .fontSize(14)
        .placeholderColor(this.getTextTertiary())
        .width('100%')
        .onChange((v: string) => { this.deadline = v; });

      Row({ space: 12 }) {
        Text('取消')
          .fontSize(15)
          .fontColor(this.getTextSecondary())
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .padding({ top: 12, bottom: 12 })
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .onClick(() => { this.showCreate = false; });

        Text(this.creating ? '发布中...' : '发布')
          .fontSize(15)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .padding({ top: 12, bottom: 12 })
          .backgroundColor(ColorConstants.PRIMARY)
          .borderRadius(12)
          .onClick(() => {
            if (!this.creating) { this.doCreate(); }
          });
      }
      .width('100%')
      .margin({ top: 4 });
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.getBgPage())
    .borderRadius(24)
  }

  build() {
    Stack() {
      Column() {
        Column() {
          Text('作业管理')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text('发布与查看课程作业')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.85)')
            .margin({ top: 4 });
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 48, bottom: 20 })
        .linearGradient({
          direction: GradientDirection.Right,
          colors: [
            ['#4E2B9B', 0],
            ['#8B6CE6', 1]
          ]
        });

        Scroll() {
          Column() {
            this.CourseSelector();
            this.HomeworkList();
          }
          .width('100%')
          .padding({ left: 0, right: 0, top: 4, bottom: 108 })
          .alignItems(HorizontalAlign.Center);
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage())
      .padding({ top: this.statusBarHeight });

      // FAB 新建作业
      Row() {
        Image(IconConstants.EDIT)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor('#FFFFFF');
        Text('新建作业')
          .fontSize(15)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
          .margin({ left: 6 });
      }
      .padding({ left: 18, right: 18, top: 12, bottom: 12 })
      .backgroundColor(ColorConstants.PRIMARY)
      .borderRadius(24)
      .shadow({
        radius: 16,
        color: 'rgba(10, 89, 247, 0.35)',
        offsetX: 0,
        offsetY: 6
      })
      .position({ x: '55%', y: '86%' })
      .translate({ x: 0, y: 0 })
      .onClick(() => { this.showCreate = true; })
      .enabled(true)

      // 新建作业浮层（半透明遮罩 + 表单）
      if (this.showCreate) {
        Column({ space: 0 }) {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0, 0, 0, 0.35)')
            .onClick(() => { this.showCreate = false; });
          this.CreateSheet();
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.End);
      }
    }
    .width('100%')
    .height('100%')
  }
}