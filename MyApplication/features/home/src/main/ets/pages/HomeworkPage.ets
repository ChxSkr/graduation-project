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
  // 沉浸式下手势条高度：底部 TabBar 叠在内容之上，悬浮按钮必须整体让开，
  // 否则会被 tab 栏压住（同 SquarePage#fabBottom / SchedulePage#actionBottom）
  @StorageProp('bottomAvoidHeight') bottomAvoidHeight: number = 0;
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

  /**
   * 底部 TabBar 对内容的实际占用高度（vp）：玻璃胶囊 46 + 上下内边距 6+6 + 底部外边距 4 = 62。
   * ⚠️ 底部栏实际是 `SegmentedTabBar`（不是 50vp 的 `GlassTabBar`），与 `SquarePage` / `SchedulePage`
   * 保持同一口径；改 `SegmentedTabBar` 的 `margin.bottom` 时必须同步本常量。
   */
  private readonly TAB_BAR_OCCUPY: number = 62;
  /** FAB 底边与 TabBar 玻璃上缘之间保留的间隙（vp） */
  private readonly FAB_TAB_GAP: number = 20;
  /** FAB 高度（vp），仅用于计算列表底部留白 */
  private readonly FAB_HEIGHT: number = 46;
  /** 列表底部留白超出「FAB 顶边」的额外余量（vp） */
  private readonly LIST_EXTRA_GAP: number = 16;
  /**
   * 新建作业浮层的进出场动画时长（毫秒）。
   * 遮罩淡入淡出与表单上滑共用同一时长与曲线；同 SquarePage 的 SEARCH_ANIM_DURATION 口径。
   */
  private readonly SHEET_ANIM_DURATION: number = 240;
  /** 表单入场起始位移（vp）：从下方滑入的初始偏移 */
  private readonly SHEET_ENTER_OFFSET: number = 260;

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

  /** 主色的 12% 透明底（ArkUI 的 8 位 hex 是 #AARRGGBB，字符串拼 alpha 会出错，改用 rgba） */
  private getPrimarySoftBg(): string {
    return this.isDarkMode ? 'rgba(91, 155, 255, 0.18)' : 'rgba(10, 89, 247, 0.12)';
  }

  // MARK: - 课程下拉数据
  /** Select 的选项列表：索引与 courses 严格一一对应，value 取课程名 */
  private courseOptions(): SelectOption[] {
    const options: SelectOption[] = [];
    this.courses.forEach((course: Course) => {
      options.push({ value: course.name });
    });
    return options;
  }

  /** 当前选中课程在 courses 中的下标；找不到时回落到 0，避免 Select 显示为空 */
  private selectedCourseIndex(): number {
    for (let i = 0; i < this.courses.length; i++) {
      if (this.courses[i].id === this.selectedCourseId) {
        return i;
      }
    }
    return 0;
  }

  /** 下拉框显示文案：取当前课程名，无课程时给占位文案 */
  private selectedCourseName(): string {
    for (let i = 0; i < this.courses.length; i++) {
      if (this.courses[i].id === this.selectedCourseId) {
        return this.courses[i].name;
      }
    }
    return this.courses.length > 0 ? this.courses[0].name : '暂无课程';
  }

  // MARK: - 尺寸计算
  /**
   * 悬浮按钮距屏幕底部的距离。
   * 本页始终作为教师端底部 Tab 页（`Index.TeacherContentArea`），底部栏是「叠加」在内容之上的
   * （沉浸式全屏），必须同时让开手势条与 TabBar 本体 —— 用百分比 `position` 会按整页高度取值、
   * 直接落到 tab 栏下面。
   */
  private fabBottom(): number {
    return this.bottomAvoidHeight + this.TAB_BAR_OCCUPY + this.FAB_TAB_GAP;
  }

  /** 列表底部留白：≥ FAB 距底 + 高度 + 余量，否则最后一条作业会被悬浮按钮压住 */
  private listBottom(): number {
    return this.fabBottom() + this.FAB_HEIGHT + this.LIST_EXTRA_GAP;
  }

  // MARK: - 浮层开合
  /**
   * 打开「新建作业」浮层。
   * 用 animateTo 包裹状态变更，让遮罩淡入与表单上滑共用同一时长与曲线，
   * 避免生硬跳变（同 SquarePage#enterSearch 的做法）。
   */
  private openCreate(): void {
    animateTo({ duration: this.SHEET_ANIM_DURATION, curve: Curve.Friction }, () => {
      this.showCreate = true;
    });
  }

  /** 关闭浮层：点遮罩 / 取消 / 发布成功三处共用，保证退场动画一致 */
  private closeCreate(): void {
    animateTo({ duration: this.SHEET_ANIM_DURATION, curve: Curve.Friction }, () => {
      this.showCreate = false;
    });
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
      this.closeCreate();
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
      // 课程下拉选择框：课程数再多也只占一行，展开列表由系统菜单承载（不受滚动容器裁切与层级影响）
      Select(this.courseOptions())
        .selected(this.selectedCourseIndex())
        .value(this.selectedCourseName())
        .font({ size: 14, weight: FontWeight.Medium })
        .fontColor(this.getTextPrimary())
        .selectedOptionFont({ size: 14, weight: FontWeight.Medium })
        .selectedOptionFontColor(ColorConstants.PRIMARY)
        .selectedOptionBgColor(this.getPrimarySoftBg())
        .optionFont({ size: 14 })
        .optionFontColor(this.getTextSecondary())
        .optionBgColor(this.getBgCard())
        .width('100%')
        .height(36)
        .padding({ left: 14, right: 14 })
        .backgroundColor(this.getBgCard())
        .borderRadius(12)
        .onSelect((index: number) => { this.selectCourse(this.courses[index].id); })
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
          .onClick(() => this.closeCreate());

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
    // 入场自下方滑入 + 淡入（动画参数由 openCreate()/closeCreate() 的 animateTo 驱动）
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: this.SHEET_ENTER_OFFSET })))
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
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
          .padding({ left: 0, right: 0, top: 4, bottom: this.listBottom() })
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
      // 右下角锚定：让开「手势条 + TabBar 本体」，不再用百分比 position（会被 tab 栏压住）
      .margin({ right: 20, bottom: this.fabBottom() })
      .onClick(() => this.openCreate())

      // 新建作业浮层（半透明遮罩 + 表单）
      if (this.showCreate) {
        Column({ space: 0 }) {
          // 遮罩必须用 layoutWeight 占据「表单之上的剩余空间」：
          // 若写成 height('100%') 会把整屏高度吃光，把下方表单挤出可视区裁掉（只剩遮罩可见）
          Column()
            .width('100%')
            .layoutWeight(1)
            .backgroundColor('rgba(0, 0, 0, 0.35)')
            .onClick(() => this.closeCreate())
            // 遮罩只做淡入淡出，与表单上滑节奏一致
            .transition(TransitionEffect.OPACITY);
          this.CreateSheet();
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.End)
        // 底部 TabBar 层级在页面之上（遮罩盖不住它），浮层须抬到 tab 栏上缘，
        // 否则表单底部的「取消 / 发布」会被 tab 栏压住
        .padding({ bottom: this.bottomAvoidHeight + this.TAB_BAR_OCCUPY });
      }
    }
    .width('100%')
    .height('100%')
  }
}