import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { CourseApi } from '@campus/common';
import { Logger } from '@campus/common';
import { Course } from '@campus/common';
import { AppConstants } from '@campus/common';
import { IconConstants } from '@campus/common';

// 单日渲染项（课程块或空格）
interface DayRenderItem {
  section: number;
  course: Course;
  hasCourse: boolean;
  span: number;
}

/**
 * 课表页面（Tab页）
 * 课表由系统管理员统一导入：学生仅可查看，教师可对上课时间 / 上课地点发起调课申请
 */
@Component
export struct SchedulePage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userType') userType: string = '';
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @State currentWeek: number = 1;
  @State courses: Course[] = [];
  @State isLoading: boolean = false;

  private sectionHeight: number = 56;
  private weekDays: string[] = ['一', '二', '三', '四', '五', '六', '日'];
  private sectionList: number[] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];
  private dayList: number[] = [1, 2, 3, 4, 5, 6, 7];

  // 空课程占位
  private emptyCourse: Course = {
    id: '', name: '', teacher: '', classroom: '',
    dayOfWeek: 1, startSection: 1, endSection: 1,
    weekStart: 1, weekEnd: 1, color: '', credit: 0
  };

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

  // 获取今天是星期几 (1-7, 1=周一)
  private getTodayOfWeek(): number {
    const day = new Date().getDay();
    return day === 0 ? 7 : day;
  }

  aboutToAppear(): void {
    this.loadCourses();
  }

  // 加载当前周课程
  private async loadCourses(): Promise<void> {
    this.isLoading = true;
    try {
      const list = await CourseApi.listByWeek(this.currentWeek);
      this.courses = list;
      Logger.info('加载第' + this.currentWeek + '周课程，共' + list.length + '门');
    } catch (e) {
      Logger.error('加载课程失败: ' + JSON.stringify(e));
      CommonUtil.showToast('加载课程失败');
    } finally {
      this.isLoading = false;
    }
  }

  private prevWeek(): void {
    if (this.currentWeek > 1) {
      this.currentWeek--;
      this.loadCourses();
    }
  }

  private nextWeek(): void {
    if (this.currentWeek < AppConstants.DEFAULT_TOTAL_WEEKS) {
      this.currentWeek++;
      this.loadCourses();
    }
  }

  // 获取某天某节次开始的课程
  private getCourseAt(day: number, section: number): Course | null {
    for (const c of this.courses) {
      if (c.dayOfWeek === day && c.startSection === section) {
        return c;
      }
    }
    return null;
  }

  // 获取某天的渲染项列表（课程块与空格交替）
  private getDayRenderItems(day: number): DayRenderItem[] {
    const items: DayRenderItem[] = [];
    let section = 1;
    while (section <= AppConstants.DEFAULT_DAILY_SECTIONS) {
      const course = this.getCourseAt(day, section);
      if (course) {
        items.push({
          section: section, course: course, hasCourse: true,
          span: course.endSection - course.startSection + 1
        });
        section = course.endSection + 1;
      } else {
        items.push({ section: section, course: this.emptyCourse, hasCourse: false, span: 1 });
        section++;
      }
    }
    return items;
  }

  // 是否为教师端
  private isTeacher(): boolean {
    return this.userType === 'TEACHER';
  }

  private onCourseClick(course: Course): void {
    router.pushUrl({
      url: 'pages/schedule/CourseDetailPage',
      params: { id: course.id }
    });
  }

  private goMyChangeRequests(): void {
    router.pushUrl({ url: 'pages/schedule/CourseChangeListPage' });
  }

  // MARK: - 构建器

  @Builder
  WeekSwitcher() {
    Row() {
      Row() {
        Image(IconConstants.CHEVRON_LEFT)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor(this.currentWeek > 1 ? ColorConstants.PRIMARY : this.getTextTertiary());
      }
      .width(44)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.prevWeek())

      Text(`第${this.currentWeek}周`)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)

      Row() {
        Image(IconConstants.CHEVRON_RIGHT)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor(this.currentWeek < AppConstants.DEFAULT_TOTAL_WEEKS ? ColorConstants.PRIMARY : this.getTextTertiary());
      }
      .width(44)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.nextWeek())
    }
    .width('100%')
    .height(44)
  }

  @Builder
  DayHeaderCell(day: number) {
    Column() {
      Text('周' + this.weekDays[day - 1])
        .fontSize(13)
        .fontWeight(day === this.getTodayOfWeek() ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(day === this.getTodayOfWeek() ? ColorConstants.PRIMARY : this.getTextSecondary())
    }
    .layoutWeight(1)
    .height(40)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  TimeAxisCell(section: number) {
    Column() {
      Text(section.toString())
        .fontSize(11)
        .fontColor(this.getTextTertiary())
    }
    .width(32)
    .height(this.sectionHeight)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  CourseBlock(course: Course, span: number) {
    Column() {
      Text(course.name)
        .fontSize(11)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .textAlign(TextAlign.Center)
        .lineHeight(14)

      Text(course.classroom)
        .fontSize(9)
        .fontColor('rgba(255, 255, 255, 0.85)')
        .margin({ top: 2 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('92%')
    .height(span * this.sectionHeight - 4)
    .padding({ left: 4, right: 4, top: 4, bottom: 4 })
    .backgroundColor(course.color)
    .borderRadius(8)
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.onCourseClick(course))
  }

  @Builder
  EmptyCell() {
    Column()
      .width('100%')
      .height(this.sectionHeight)
  }

  @Builder
  DayColumn(day: number) {
    Column() {
      ForEach(this.getDayRenderItems(day), (item: DayRenderItem) => {
        if (item.hasCourse) {
          this.CourseBlock(item.course, item.span)
        } else {
          this.EmptyCell()
        }
      }, (item: DayRenderItem) => `${day}_${item.section}_${item.hasCourse ? item.course.id : 'empty'}`)
    }
    .width('100%')
    .height(AppConstants.DEFAULT_DAILY_SECTIONS * this.sectionHeight)
    .backgroundColor(day === this.getTodayOfWeek() ? 'rgba(10, 89, 247, 0.04)' : ColorConstants.TRANSPARENT)
    .layoutWeight(1)
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        // 标题
        Text('我的课表')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .width('100%')
          .padding({ left: 16, top: 12, bottom: 4 })

        // 周切换
        this.WeekSwitcher()

        // 表头行
        Row() {
          Column()
            .width(32)
            .height(40)
          Row() {
            ForEach(this.dayList, (day: number) => {
              this.DayHeaderCell(day)
            }, (day: number) => day.toString())
          }
          .layoutWeight(1)
        }
        .width('100%')
        .backgroundColor(this.getBgCard())

        // 课表网格（可滚动）
        Scroll() {
          Row() {
            // 左侧时间轴
            Column() {
              ForEach(this.sectionList, (section: number) => {
                this.TimeAxisCell(section)
              }, (section: number) => section.toString())
            }
            .width(32)
            .backgroundColor(this.getBgCard())

            // 7天课程列
            // 注意：此处不使用 ForEach 遍历 dayList —— dayList 为常量数组，ForEach 数据源恒定，
            // 状态 courses 异步回填后其子节点会被复用而不重新渲染，导致课表课程块不显示。
            // 直接调用 @Builder 可保证组件重渲染时重新读取 courses。
            Row() {
              this.DayColumn(1)
              this.DayColumn(2)
              this.DayColumn(3)
              this.DayColumn(4)
              this.DayColumn(5)
              this.DayColumn(6)
              this.DayColumn(7)
            }
            .layoutWeight(1)
          }
          .width('100%')
          .padding({ bottom: 80 })
        }
        .layoutWeight(1)
        .backgroundColor(this.getBgPage())
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage())
      .padding({ top: this.statusBarHeight })

      // 教师端：查看调课申请记录入口（学生端为纯只读，无底部操作）
      if (this.isTeacher()) {
        Button('我的调课申请')
          .width(140)
          .height(44)
          .borderRadius(22)
          .backgroundColor(ColorConstants.PRIMARY)
          .fontColor('#FFFFFF')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 88 })
          .onClick(() => this.goMyChangeRequests())
      }
    }
    .width('100%')
    .height('100%')
  }
}
