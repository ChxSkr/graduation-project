import router from '@ohos.router';
import { ColorConstants, GradientColor } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CourseApi } from '@campus/common';
import { Course } from '@campus/common';
import { DateUtil } from '@campus/common';
import { Logger } from '@campus/common';
import { ApiError } from '@campus/common';

/**
 * 功能入口项数据结构
 */
interface StudyEntry {
  icon: ResourceStr;
  name: string;
  colorIndex: number;
  badge: string;
}

/**
 * 课程展示数据结构
 * 由真实课表（GET /course/list 返回的 Course[]）按课程名聚合而来
 */
interface CourseInfo {
  name: string;
  teacher: string;
  classroom: string;
  /** 教学进度 0-100：已进行周次 / 课程总周次 */
  progress: number;
  /** 课程色值，取自课表 color 字段 */
  color: string;
  /** 学分 */
  credit: number;
  /** 上课时间描述，如「周一 第1-2节 · 第1-16周」 */
  scheduleText: string;
}

/**
 * 待办事项数据结构
 */
interface TodoItem {
  title: string;
  deadline: string;
  priority: 'high' | 'medium' | 'low';
}

/**
 * 学习管理首页
 * 提供课程、作业、考勤等功能入口及课程进度、待办事项展示
 */
@Component
export struct StudyPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  /** 我的课程：来自真实课表接口 */
  @State courses: CourseInfo[] = [];
  @State loadingCourses: boolean = true;
  @State courseLoadFailed: boolean = false;
  /** 当前教学周（用于计算教学进度） */
  @State currentWeek: number = 1;

  // 功能入口数据（2行4列，带 badge）
  private readonly entries: StudyEntry[] = [
    { icon: IconConstants.BOOK, name: '我的课程', colorIndex: 0, badge: '' },
    { icon: IconConstants.EXAM, name: '作业', colorIndex: 1, badge: '3' },
    { icon: IconConstants.CHECK_CIRCLE, name: '考勤', colorIndex: 2, badge: '1' },
    { icon: IconConstants.CLIPBOARD, name: '测验', colorIndex: 3, badge: '2' },
    { icon: IconConstants.CHAT, name: '讨论区', colorIndex: 4, badge: '' },
    { icon: IconConstants.QUESTION, name: '答疑', colorIndex: 5, badge: '' },
    { icon: IconConstants.CHART, name: '统计', colorIndex: 6, badge: '' },
    { icon: IconConstants.FOLDER, name: '资料', colorIndex: 7, badge: '' }
  ];

  // MARK: - 生命周期
  aboutToAppear(): void {
    this.loadCourses();
  }

  // MARK: - 数据加载

  /**
   * 加载真实课表课程
   * 数据源：GET /api/course/list —— 学生返回 student_course，教师返回 teacher_course
   */
  private async loadCourses(): Promise<void> {
    this.loadingCourses = true;
    this.courseLoadFailed = false;
    try {
      this.currentWeek = DateUtil.getCurrentWeek();
      const list: Course[] = await CourseApi.list();
      this.courses = this.buildCourseList(list, this.currentWeek);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('StudyPage loadCourses failed: ' + (err?.message ?? JSON.stringify(e)));
      this.courses = [];
      this.courseLoadFailed = true;
    } finally {
      this.loadingCourses = false;
    }
  }

  /**
   * 将课表原始数据按课程名聚合为展示结构
   * 同一门课一周多次上课时只保留一条（取首次排课信息）
   */
  private buildCourseList(list: Course[], week: number): CourseInfo[] {
    const result: CourseInfo[] = [];
    const seenNames: string[] = [];
    for (let i = 0; i < list.length; i++) {
      const item: Course = list[i];
      if (seenNames.indexOf(item.name) >= 0) {
        continue;
      }
      seenNames.push(item.name);
      const creditValue: number = item.credit ? item.credit : 0;
      const palette: string[] = ColorConstants.COURSE_COLORS;
      const colorValue: string = item.color ? item.color : palette[result.length % palette.length];
      const info: CourseInfo = {
        name: item.name,
        teacher: item.teacher ? item.teacher : '',
        classroom: item.classroom ? item.classroom : '',
        progress: this.calcProgress(item, week),
        color: colorValue,
        credit: creditValue,
        scheduleText: this.buildScheduleText(item)
      };
      result.push(info);
    }
    return result;
  }

  /** 教学进度 0-100：已进行周次 / 课程总周次 */
  private calcProgress(course: Course, week: number): number {
    const totalWeeks: number = course.weekEnd - course.weekStart + 1;
    if (totalWeeks <= 0) {
      return 0;
    }
    let elapsed: number = week - course.weekStart + 1;
    if (elapsed < 0) {
      elapsed = 0;
    }
    if (elapsed > totalWeeks) {
      elapsed = totalWeeks;
    }
    return Math.round(elapsed * 100 / totalWeeks);
  }

  /** 上课时间描述，如「周一 第1-2节 · 第1-16周」 */
  private buildScheduleText(course: Course): string {
    const dayNames: string[] = ['', '周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    let dayText: string = '';
    if (course.dayOfWeek >= 1 && course.dayOfWeek <= 7) {
      dayText = dayNames[course.dayOfWeek];
    }
    return dayText + ' 第' + course.startSection + '-' + course.endSection
      + '节 · 第' + course.weekStart + '-' + course.weekEnd + '周';
  }

  /** 标题右侧的课程摘要，如「第12周 · 共9门」 */
  private courseSummaryText(): string {
    if (this.loadingCourses || this.courses.length === 0) {
      return '';
    }
    return '第' + this.currentWeek + '周 · 共' + this.courses.length + '门';
  }

  // 待办事项 mock 数据
  private readonly todos: TodoItem[] = [
    { title: '高等数学 第七章习题', deadline: '明天 23:59', priority: 'high' },
    { title: '英语作文 My Dream', deadline: '后天 23:59', priority: 'medium' },
    { title: '数据结构 实验报告三', deadline: '1月20日 23:59', priority: 'low' }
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

  // 获取渐变色
  private getGradient(index: number): GradientColor {
    const gradients = ColorConstants.QUICK_ENTRY_GRADIENTS;
    return gradients[index % gradients.length];
  }

  // 获取优先级颜色
  private getPriorityColor(priority: string): string {
    if (priority === 'high') {
      return ColorConstants.IOS_RED;
    } else if (priority === 'medium') {
      return ColorConstants.IOS_ORANGE;
    } else {
      return ColorConstants.IOS_GREEN;
    }
  }

  // 获取优先级文本
  private getPriorityText(priority: string): string {
    if (priority === 'high') {
      return '紧急';
    } else if (priority === 'medium') {
      return '一般';
    } else {
      return '普通';
    }
  }

  // MARK: - 交互方法
  private onEntryClick(name: string): void {
    // 根据功能名称跳转到对应页面
    let route: string = '';
    if (name === '我的课程') {
      route = 'pages/schedule/SchedulePage';
    } else if (name === '讨论区' || name === '作业') {
      // 校园广场 / 作业功能未开发，入口保留仅提示
      CommonUtil.showToast('功能未开发');
      return;
    } else if (name === '考勤') {
      // 考勤功能未开放，入口保留仅提示
      CommonUtil.showToast('功能未开放');
      return;
    } else if (name === '统计') {
      route = 'pages/grade/GradePage';
    } else if (name === '资料') {
      // 图书馆页面已下线，入口保留但不再跳转
      CommonUtil.showToast('功能未开放');
      return;
    }

    if (route.length > 0) {
      router.pushUrl({ url: route }).catch((e: Object) => {
        CommonUtil.showToast('页面跳转失败');
      });
    } else {
      CommonUtil.showToast(name + '功能开发中');
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('学习管理')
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

  // MARK: - 功能入口网格项
  @Builder
  EntryItem(entry: StudyEntry) {
    Column() {
      // 图标容器（带 badge）
      Stack({ alignContent: Alignment.TopEnd }) {
        Stack() {
          Image(entry.icon)
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .fillColor(Color.White)
        }
        .width(48)
        .height(48)
        .borderRadius(14)
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [
            [this.getGradient(entry.colorIndex).start, 0],
            [this.getGradient(entry.colorIndex).end, 1]
          ]
        })
        .shadow({
          radius: 8,
          color: this.getGradient(entry.colorIndex).start + '44',
          offsetX: 0,
          offsetY: 3
        });

        // Badge 数字角标
        if (entry.badge.length > 0) {
          Text(entry.badge)
            .fontSize(10)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Medium)
            .padding({ left: 5, right: 5, top: 2, bottom: 2 })
            .constraintSize({ minWidth: 16 })
            .height(16)
            .textAlign(TextAlign.Center)
            .backgroundColor(ColorConstants.IOS_RED)
            .borderRadius(8)
            .margin({ top: -3, right: -3 });
        }
      }

      // 入口名称
      Text(entry.name)
        .fontSize(11.5)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .margin({ top: 8 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .justifyContent(FlexAlign.Center)
    .onClick(() => this.onEntryClick(entry.name));
  }

  // MARK: - 功能入口网格
  @Builder
  EntryGrid() {
    Grid() {
      ForEach(this.entries, (entry: StudyEntry) => {
        GridItem() {
          this.EntryItem(entry);
        }
      }, (entry: StudyEntry) => entry.name)
    }
    .columnsTemplate('1fr 1fr 1fr 1fr')
    .rowsGap(8)
    .columnsGap(4)
    .width('100%')
    .padding({ top: 12, bottom: 12, left: 8, right: 8 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 课程列表项
  @Builder
  CourseCard(course: CourseInfo) {
    Row() {
      // 左侧课程色块（取自课表真实 color）
      Stack() {
        Image(IconConstants.BOOK)
          .width(22)
          .height(22)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White)
      }
      .width(48)
      .height(48)
      .borderRadius(12)
      .backgroundColor(course.color)
      .shadow({
        radius: 8,
        color: 'rgba(20, 40, 90, 0.18)',
        offsetX: 0,
        offsetY: 3
      })
      .margin({ right: 12 });

      // 右侧课程信息
      Column({ space: 6 }) {
        // 课程名 + 学分
        Row() {
          Text(course.name)
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1);

          if (course.credit > 0) {
            Text(course.credit + '学分')
              .fontSize(10.5)
              .fontColor(course.color)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
              .borderRadius(6)
              .margin({ left: 6 });
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);

        // 教师 + 教室
        Row() {
          Row({ space: 4 }) {
            Image(IconConstants.TEACHER)
              .width(12)
              .height(12)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextSecondary());

            Text(course.teacher.length > 0 ? course.teacher : '待定')
              .fontSize(12)
              .fontColor(this.getTextSecondary());
          }
          .alignItems(VerticalAlign.Center);

          Text('·')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .margin({ left: 6, right: 6 });

          Row({ space: 4 }) {
            Image(IconConstants.LOCATION)
              .width(12)
              .height(12)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextSecondary());

            Text(course.classroom.length > 0 ? course.classroom : '未排教室')
              .fontSize(12)
              .fontColor(this.getTextSecondary())
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1);
          }
          .layoutWeight(1)
          .alignItems(VerticalAlign.Center);
        }
        .width('100%');

        // 上课时间
        Text(course.scheduleText)
          .fontSize(11.5)
          .fontColor(this.getTextTertiary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%');

        // 教学进度条
        Row() {
          // 进度条背景
          Stack({ alignContent: Alignment.Start }) {
            // 背景轨道
            Column()
              .width('100%')
              .height(6)
              .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
              .borderRadius(3);
            // 进度填充
            Column()
              .width(course.progress + '%')
              .height(6)
              .backgroundColor(course.color)
              .borderRadius(3);
          }
          .layoutWeight(1)
          .height(6);

          // 进度百分比
          Text(course.progress + '%')
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextSecondary())
            .margin({ left: 8 });
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
    .borderRadius(10);
  }

  // MARK: - 我的课程列表
  @Builder
  CourseSection() {
    Column({ space: 12 }) {
      // 标题
      Row() {
        Text('我的课程')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary());

        Text(this.courseSummaryText())
          .fontSize(11.5)
          .fontColor(this.getTextTertiary())
          .margin({ left: 8 })
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Row({ space: 2 }) {
          Text('全部')
            .fontSize(13)
            .fontColor(ColorConstants.PRIMARY);

          Image(IconConstants.CHEVRON_RIGHT)
            .width(9)
            .height(9)
            .objectFit(ImageFit.Contain)
            .fillColor(ColorConstants.PRIMARY);
        }
        .alignItems(VerticalAlign.Center)
        .onClick(() => this.onEntryClick('我的课程'));
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);

      if (this.loadingCourses) {
        // 加载中
        Column({ space: 8 }) {
          LoadingProgress()
            .width(26)
            .height(26)
            .color(ColorConstants.PRIMARY);

          Text('课表加载中...')
            .fontSize(13)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 14, bottom: 18 });
      } else if (this.courses.length === 0) {
        // 空状态 / 失败
        Column({ space: 6 }) {
          Image(IconConstants.BOOK)
            .width(34)
            .height(34)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary())
            .margin({ top: 10, bottom: 4 });

          Text(this.courseLoadFailed ? '课表加载失败，请稍后重试' : '暂无课程，请联系教务导入课表')
            .fontSize(13)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 14, bottom: 20 });
      } else {
        // 真实课表课程列表
        Column({ space: 8 }) {
          ForEach(this.courses, (course: CourseInfo) => {
            this.CourseCard(course);
          }, (course: CourseInfo) => course.name)
        }
        .width('100%');
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  // MARK: - 待办事项项
  @Builder
  TodoCard(todo: TodoItem) {
    Row() {
      // 优先级标签
      Text(this.getPriorityText(todo.priority))
        .fontSize(11)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .backgroundColor(this.getPriorityColor(todo.priority))
        .borderRadius(8)
        .margin({ right: 10 });

      // 待办内容
      Column({ space: 4 }) {
        Text(todo.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%');

        Row({ space: 4 }) {
          Image(IconConstants.ALARM)
            .width(12)
            .height(12)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getPriorityColor(todo.priority));

          Text('截止: ' + todo.deadline)
            .fontSize(12)
            .fontColor(this.getPriorityColor(todo.priority));
        }
        .alignItems(VerticalAlign.Center);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      // 右侧箭头
      Image(IconConstants.CHEVRON_RIGHT)
        .width(17)
        .height(17)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary());
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
    .borderRadius(10);
  }

  // MARK: - 待办事项列表
  @Builder
  TodoSection() {
    Column({ space: 12 }) {
      // 标题
      Row() {
        Text('待办事项')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Text('作业(3)')
          .fontSize(13)
          .fontColor(ColorConstants.IOS_RED)
          .onClick(() => this.onEntryClick('作业'));
      }
      .width('100%');

      // 待办列表
      Column({ space: 8 }) {
        ForEach(this.todos, (todo: TodoItem) => {
          this.TodoCard(todo);
        }, (todo: TodoItem) => todo.title)
      }
      .width('100%');
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12);
  }

  build() {
    Column() {
      this.NavBar();

      Scroll() {
        Column({ space: 12 }) {
          // 功能入口网格
          this.EntryGrid();

          // 我的课程列表
          this.CourseSection();

          // 待办事项列表
          this.TodoSection();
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
