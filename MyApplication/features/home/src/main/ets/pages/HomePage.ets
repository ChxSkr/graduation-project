import router from '@ohos.router';
import { ColorConstants, GradientColor } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { Logger } from '@campus/common';
import { CardApi } from '@campus/common';
import { CourseApi } from '@campus/common';
import { HealthApi } from '@campus/common';
import { HealthSummaryVO } from '@campus/common';
import { NewsApi } from '@campus/common';
import { CardInfo } from '@campus/common';
import { Course } from '@campus/common';
import { NewsItem } from '@campus/common';
import { ApiError } from '@campus/common';
import { DateUtil } from '@campus/common';
import { WindowUtil } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';

/**
 * 首页（Tab 页面）
 * 顶部问候区 + 校园卡余额卡片（主视觉锚点）+ 今日课程 + 快捷入口 + 资讯预览
 * 所有数据来自后端 API，无 mock 数据
 */
@Component
export struct HomePage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userName') userName: string = '';
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;

  @State cardInfo: CardInfo | null = null;
  @State todayCourses: Course[] = [];
  @State healthSummary: HealthSummaryVO | null = null;
  @State newsList: NewsItem[] = [];
  @State todayDate: string = '';
  @State currentWeek: number = 1;
  @State loadingCourses: boolean = true;
  @State loadingNews: boolean = true;

  // 首页可自定义模块卡片（数量不固定，可为 0；默认顺序与原首页一致：
  // 校园卡余额 / 今日课程 / 快捷入口 / 校园资讯），持久化在 Preferences（PrefKeys.HOME_CARD_IDS）
  @State cardIds: string[] = DEFAULT_HOME_CARD_IDS.slice();
  @State isEditMode: boolean = false;
  @State pickerVisible: boolean = false;
  @State pickerIndex: number = -1;
  private dragFromIndex: number = -1;
  // 拖拽经过的目标卡片下标（用于插入指示 / 落点高亮）
  @State dragOverIndex: number = -1;

  // 可用模块目录（id 与 CardSlot 的渲染分支一一对应；route 为空表示入口保留但不跳转）
  private readonly moduleCatalog: HomeCardModule[] = [
    { id: 'card', name: '校园卡', icon: IconConstants.CARD, route: 'pages/card/CardPage', desc: '余额查询与消费明细' },
    { id: 'schedule', name: '课表', icon: IconConstants.CALENDAR, route: 'pages/schedule/SchedulePage', desc: '查看本周课程安排' },
    { id: 'quick', name: '快捷入口', icon: IconConstants.MORE, route: '', desc: '常用功能一键直达' },
    { id: 'news', name: '资讯', icon: IconConstants.NEWS, route: '', desc: '校园最新资讯预览' },
    { id: 'lostfound', name: '失物招领', icon: IconConstants.SEARCH, route: 'pages/lostfound/LostFoundPage', desc: '查看失物与招领信息' },
    { id: 'square', name: '广场', icon: IconConstants.PLAZA, route: '', desc: '功能暂未开放' },
    { id: 'club', name: '社团', icon: IconConstants.CLUB, route: 'pages/club/ClubPage', desc: '社团活动与加入申请' },
    { id: 'leave', name: '请假', icon: IconConstants.CLIPBOARD, route: 'pages/schedule/LeaveApplyPage', desc: '提交请假申请' },
    { id: 'grade', name: '成绩', icon: IconConstants.CHART, route: 'pages/grade/GradePage', desc: '查看课程成绩' },
    { id: 'health', name: '健康生活', icon: IconConstants.ACTIVITY, route: 'pages/health/HealthPage', desc: '步数与睡眠记录' }
  ];

  // 快捷入口配置（2行4列）
  private quickEntries: QuickEntryConfig[] = [
    { name: '校园卡', icon: IconConstants.CARD, route: 'pages/card/CardPage' },
    { name: '课表', icon: IconConstants.CALENDAR, route: 'pages/schedule/SchedulePage' },
    { name: '成绩', icon: IconConstants.CHART, route: 'pages/grade/GradePage' },
    { name: '图书馆', icon: IconConstants.LIBRARY, route: '' },
    { name: '学习', icon: IconConstants.STUDY, route: 'pages/study/StudyPage' },
    { name: '消息', icon: IconConstants.CHAT, route: 'pages/message/MessagePage' },
    { name: '社团', icon: IconConstants.CLUB, route: 'pages/club/ClubPage' },
    { name: '更多', icon: IconConstants.MORE, route: 'pages/home/MoreServicesPage' }
  ];

  // 课次时间映射（1-12 节）
  private readonly sectionStartTimes: string[] = [
    '', '08:00', '08:55', '10:00', '10:55', '14:00', '14:55',
    '16:00', '16:55', '19:00', '19:55', '20:50', '21:45'
  ];
  private readonly sectionEndTimes: string[] = [
    '', '08:45', '09:40', '10:45', '11:40', '14:45', '15:40',
    '16:45', '17:40', '19:45', '20:40', '21:35', '22:30'
  ];

  // MARK: - 沉浸式系统栏（本页顶部为深色内容底，状态栏图标需用浅色/白）
  aboutToAppear(): void {
    // 本页顶部是页面底色（无渐变头），图标明暗跟随主题：浅色模式深色图标、深色模式白色图标
    WindowUtil.setStatusBarContentColor(this.isDarkMode);
    this.loadCardConfig();
    this.refreshDate();
    this.loadCardInfo();
    this.loadTodayCourses();
    this.loadNewsPreview();
    this.loadHealthSummary();
  }

  aboutToDisappear(): void {
    WindowUtil.setStatusBarContentColor(false);
  }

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

  // MARK: - 数据加载
  private refreshDate(): void {
    const now = new Date();
    const weekDays = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    this.todayDate = `${now.getMonth() + 1}月${now.getDate()}日 ${weekDays[now.getDay()]}`;
    // 周次统一由 DateUtil 计算（春/秋季学期自动切换），避免各处口径不一致
    this.currentWeek = DateUtil.getCurrentWeek();
  }

  private async loadCardInfo(): Promise<void> {
    try {
      this.cardInfo = await CardApi.getInfo();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('HomePage loadCardInfo failed: ' + (err?.message ?? JSON.stringify(e)));
    }
  }

  private async loadTodayCourses(): Promise<void> {
    this.loadingCourses = true;
    try {
      const now = new Date();
      // JS getDay: 0=周日...6=周六，转为 1=周一...7=周日
      const dayOfWeek = now.getDay() === 0 ? 7 : now.getDay();
      this.todayCourses = await CourseApi.listByDay(dayOfWeek, this.currentWeek);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('HomePage loadTodayCourses failed: ' + (err?.message ?? JSON.stringify(e)));
      this.todayCourses = [];
    } finally {
      this.loadingCourses = false;
    }
  }

  private async loadHealthSummary(): Promise<void> {
    try {
      this.healthSummary = await HealthApi.getSummary(7);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('HomePage loadHealthSummary failed: ' + (err?.message ?? JSON.stringify(e)));
      this.healthSummary = null;
    }
  }

  private async loadNewsPreview(): Promise<void> {
    this.loadingNews = true;
    try {
      this.newsList = await NewsApi.latest(undefined, 3);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('HomePage loadNewsPreview failed: ' + (err?.message ?? JSON.stringify(e)));
      this.newsList = [];
    } finally {
      this.loadingNews = false;
    }
  }

  // MARK: - 首页卡片自定义（增删 / 顺序 / 替换 / 持久化）
  private loadCardConfig(): void {
    // 用原始字符串读取以区分「从未配置」(空串 -> 默认四卡) 与「用户主动删到 0 张」("[]")
    const raw = PreferencesUtil.getString(PrefKeys.HOME_CARD_IDS, '');
    if (raw.length === 0) {
      this.cardIds = DEFAULT_HOME_CARD_IDS.slice();
      return;
    }
    let saved: string[] = [];
    try {
      saved = JSON.parse(raw) as string[];
    } catch (e) {
      Logger.error('HomePage loadCardConfig parse failed: ' + JSON.stringify(e));
      saved = DEFAULT_HOME_CARD_IDS.slice();
    }
    // 兼容旧版本：旧配置就是 4 个 id 的字符串数组，normalize 后原样保留
    this.cardIds = this.normalizeCardIds(saved);
  }

  /**
   * 校验本地配置：去重、过滤未知 id，允许 0 ~ 模块总数的任意张数
   * （不再强制补齐 4 张，用户删空后重启仍保持 0 张）
   */
  private normalizeCardIds(ids: string[]): string[] {
    const result: string[] = [];
    for (let i = 0; i < ids.length; i++) {
      const id = ids[i];
      if (result.length < this.moduleCatalog.length && this.findModule(id) !== undefined
        && result.indexOf(id) < 0) {
        result.push(id);
      }
    }
    return result;
  }

  private findModule(id: string): HomeCardModule | undefined {
    for (let i = 0; i < this.moduleCatalog.length; i++) {
      if (this.moduleCatalog[i].id === id) return this.moduleCatalog[i];
    }
    return undefined;
  }

  private getModule(id: string): HomeCardModule {
    const found = this.findModule(id);
    return found !== undefined ? found : this.moduleCatalog[0];
  }

  private getModuleIndex(id: string): number {
    for (let i = 0; i < this.moduleCatalog.length; i++) {
      if (this.moduleCatalog[i].id === id) return i;
    }
    return 0;
  }

  private saveCardConfig(): void {
    PreferencesUtil.putArray<string>(PrefKeys.HOME_CARD_IDS, this.cardIds);
  }

  private enterEditMode(): void {
    if (this.isEditMode) return;
    this.isEditMode = true;
  }

  private exitEditMode(): void {
    this.isEditMode = false;
    this.closePicker();
  }

  private moveCard(from: number, to: number): void {
    const size = this.cardIds.length;
    if (from === to || from < 0 || to < 0 || from >= size || to >= size) return;
    const next: string[] = this.cardIds.slice();
    const moved: string = next[from];
    next.splice(from, 1);
    next.splice(to, 0, moved);
    this.cardIds = next;
    this.saveCardConfig();
  }

  private openPicker(index: number): void {
    this.pickerIndex = index;
    this.pickerVisible = true;
  }

  // 添加卡片：pickerIndex = -1 表示追加模式
  private openAddPicker(): void {
    this.enterEditMode();
    if (this.availableModules().length === 0) {
      CommonUtil.showToast('所有模块都已添加');
      return;
    }
    this.pickerIndex = -1;
    this.pickerVisible = true;
  }

  private closePicker(): void {
    this.pickerVisible = false;
    this.pickerIndex = -1;
  }

  private availableModules(): HomeCardModule[] {
    const list: HomeCardModule[] = [];
    for (let i = 0; i < this.moduleCatalog.length; i++) {
      const module = this.moduleCatalog[i];
      if (this.cardIds.indexOf(module.id) < 0) list.push(module);
    }
    return list;
  }

  private applyReplace(moduleId: string): void {
    // pickerIndex < 0：添加模式，其余为替换指定槽位
    if (this.pickerIndex < 0) {
      this.addCard(moduleId);
      return;
    }
    if (this.pickerIndex >= this.cardIds.length) {
      this.closePicker();
      return;
    }
    const next: string[] = this.cardIds.slice();
    next[this.pickerIndex] = moduleId;
    this.cardIds = next;
    this.saveCardConfig();
    const name = this.getModule(moduleId).name;
    this.closePicker();
    CommonUtil.showToast('已更换为「' + name + '」');
  }

  private addCard(moduleId: string): void {
    if (this.findModule(moduleId) === undefined || this.cardIds.indexOf(moduleId) >= 0) {
      this.closePicker();
      return;
    }
    const next: string[] = this.cardIds.slice();
    next.push(moduleId);
    this.cardIds = next;
    this.saveCardConfig();
    const name = this.getModule(moduleId).name;
    this.closePicker();
    CommonUtil.showToast('已添加「' + name + '」');
  }

  private removeCard(index: number): void {
    if (index < 0 || index >= this.cardIds.length) return;
    const name = this.getModule(this.cardIds[index]).name;
    const next: string[] = this.cardIds.slice();
    next.splice(index, 1);
    this.cardIds = next;
    this.saveCardConfig();
    CommonUtil.showToast('已删除「' + name + '」');
  }

  private resetCardConfig(): void {
    this.cardIds = DEFAULT_HOME_CARD_IDS.slice();
    PreferencesUtil.remove(PrefKeys.HOME_CARD_IDS);
    CommonUtil.showToast('已恢复默认卡片');
  }

  private openModule(module: HomeCardModule): void {
    // 入口保留但功能未开发（如校园广场），仅提示不跳转
    if (module.route.length === 0) {
      CommonUtil.showToast('功能未开发');
      return;
    }
    router.pushUrl({ url: module.route }).catch((e: Object) => {
      Logger.error('跳转 ' + module.route + ' 失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // MARK: - 交互方法
  private onCardClick(): void {
    router.pushUrl({ url: 'pages/card/CardPage' }).catch((e: Object) => {
      Logger.error('跳转校园卡页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onRechargeClick(): void {
    router.pushUrl({ url: 'pages/card/RechargePage' }).catch((e: Object) => {
      Logger.error('跳转充值页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onRecordClick(): void {
    router.pushUrl({ url: 'pages/card/RecordPage' }).catch((e: Object) => {
      Logger.error('跳转消费记录页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onHealthCardClick(): void {
    router.pushUrl({ url: 'pages/health/HealthPage' }).catch((e: Object) => {
      Logger.error('跳转健康生活页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onEntryClick(entry: QuickEntryConfig): void {
    // 页面已下线的入口保留按钮，仅提示不跳转
    if (entry.route.length === 0) {
      CommonUtil.showToast('功能未开放');
      return;
    }
    router.pushUrl({ url: entry.route }).catch((e: Object) => {
      Logger.error('跳转 ' + entry.route + ' 失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onNewsMoreClick(): void {
    AppStorage.setOrCreate('homeTargetTab', 1);
  }

  private onNewsItemClick(id: string): void {
    router.pushUrl({ url: 'pages/news/NewsDetailPage', params: { id: id } }).catch((e: Object) => {
      Logger.error('跳转资讯详情失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onAiAssistantClick(): void {
    router.pushUrl({ url: 'pages/ai/AiChatPage' }).catch((e: Object) => {
      Logger.error('跳转 AI 助手页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // MARK: - 渐变色
  private getEntryGradient(index: number): GradientColor {
    const gradients = ColorConstants.QUICK_ENTRY_GRADIENTS;
    return gradients[index % gradients.length];
  }

  // 课次转时间字符串
  private sectionToTime(start: number, end: number): string {
    const s = this.sectionStartTimes[start] ?? '';
    const e = this.sectionEndTimes[end] ?? '';
    return `${s} - ${e}`;
  }

  // MARK: - 顶部问候区（透明设计，融入页面背景）
  @Builder
  HeaderArea() {
    Row() {
      Column({ space: 8 }) {
        Text('你好，' + (this.userName || '同学'))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary());
        Text(this.todayDate)
          .fontSize(13)
          .fontColor(this.getTextSecondary());
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      // 头像
      Image(IconConstants.PERSON)
        .width(48)
        .height(48)
        .padding(10)
        .objectFit(ImageFit.Contain)
        .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
        .borderRadius(24);
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 48 + this.statusBarHeight, bottom: 20 });
  }

  // MARK: - 校园卡余额卡片（主视觉锚点）
  @Builder
  BalanceCard() {
    Column({ space: 16 }) {
      // 余额信息行
      Row() {
        Column({ space: 6 }) {
          Text('校园卡余额')
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.9)');
          Row({ space: 4 }) {
            Text('¥')
              .fontSize(16)
              .fontColor('#FFFFFF');
            Text(this.cardInfo ? CommonUtil.formatMoney(this.cardInfo.balance) : '--.--')
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF');
          }
          .alignItems(VerticalAlign.Bottom);

          Text(this.cardInfo ? CommonUtil.maskCardNo(this.cardInfo.cardNo) : '点击查看详情')
            .fontSize(12)
            .fontColor('rgba(255, 255, 255, 0.8)')
            .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Image(IconConstants.CHEVRON_RIGHT)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor('rgba(255, 255, 255, 0.85)');
      }
      .width('100%')
      .onClick(() => this.onCardClick());

      // 内联快捷操作（充值 / 明细）
      Row({ space: 10 }) {
        Text('充值')
          .fontSize(13)
          .fontColor('#FFFFFF')
          .padding({ left: 16, right: 16, top: 7, bottom: 7 })
          .backgroundColor('rgba(255, 255, 255, 0.22)')
          .borderRadius(16)
          .onClick(() => this.onRechargeClick());

        Text('明细')
          .fontSize(13)
          .fontColor('#FFFFFF')
          .padding({ left: 16, right: 16, top: 7, bottom: 7 })
          .backgroundColor('rgba(255, 255, 255, 0.22)')
          .borderRadius(16)
          .onClick(() => this.onRecordClick());
      }
      .width('100%');
    }
    .width('100%')
    .padding(20)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [
        [ColorConstants.PRIMARY_GRADIENT_START, 0],
        [ColorConstants.PRIMARY_GRADIENT_END, 1]
      ]
    })
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: 'rgba(10, 89, 247, 0.25)',
      offsetX: 0,
      offsetY: 6
    });
  }

  // MARK: - 今日课程卡片
  @Builder
  TodayCourseCard() {
    Column({ space: 0 }) {
      Row() {
        Text('今日课程')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        if (this.todayCourses.length > 0) {
          Text('共 ' + this.todayCourses.length + ' 节')
            .fontSize(12)
            .fontColor(this.getTextTertiary());
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 8 });

      if (this.todayCourses.length === 0) {
        // 空状态
        Column({ space: 8 }) {
          Image(IconConstants.ACTIVITY)
            .width(36)
            .height(36)
            .objectFit(ImageFit.Contain)
            .margin({ top: 12, bottom: 4 });
          Text(this.loadingCourses ? '加载中...' : '今日没有课程')
            .fontSize(14)
            .fontColor(this.getTextTertiary());
          if (!this.loadingCourses) {
            Text('享受空闲时光吧')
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
            // 左侧色条
            Column()
              .width(3)
              .height(36)
              .backgroundColor(course.color || ColorConstants.COURSE_COLORS[index % ColorConstants.COURSE_COLORS.length])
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

  // MARK: - 单个快捷入口
  @Builder
  QuickEntryItemBuilder(entry: QuickEntryConfig, index: number) {
    Column({ space: 8 }) {
      Stack() {
        Image(entry.icon)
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
          [this.getEntryGradient(index).start, 0],
          [this.getEntryGradient(index).end, 1]
        ]
      })
      .shadow({
        radius: 8,
        color: this.getEntryGradient(index).start + '40',
        offsetX: 0,
        offsetY: 3
      });

      Text(entry.name)
        .fontSize(12)
        .fontColor(this.getTextSecondary())
        .maxLines(1);
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.onEntryClick(entry));
  }

  // MARK: - 快捷入口网格（2行4列，每项等宽均分）
  @Builder
  QuickEntrySection() {
    Column({ space: 0 }) {
      Text('快捷入口')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 4 });

      // 第一行
      Row() {
        ForEach(this.quickEntries.slice(0, 4), (entry: QuickEntryConfig, index: number) => {
          this.QuickEntryItemBuilder(entry, index);
        }, (entry: QuickEntryConfig) => entry.name)
      }
      .width('100%')
      .padding({ left: 10, right: 10 });

      // 第二行
      Row() {
        ForEach(this.quickEntries.slice(4, 8), (entry: QuickEntryConfig, index: number) => {
          this.QuickEntryItemBuilder(entry, index + 4);
        }, (entry: QuickEntryConfig) => entry.name + '2')
      }
      .width('100%')
      .padding({ left: 10, right: 10, bottom: 6 });
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: 'rgba(20, 40, 90, 0.40)',
      offsetX: 0,
      offsetY: 4
    });
  }

  // MARK: - 首页卡片自定义（编辑态 / 拖拽 / 替换面板）
  @Builder
  CardEditBar(id: string, index: number) {
    Row({ space: 8 }) {
      Image(IconConstants.LIST)
        .width(14)
        .height(14)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary());

      Text(this.getModule(id).name)
        .fontSize(12)
        .fontColor(this.getTextSecondary())
        .layoutWeight(1);

      // 拖拽落点反馈：拖到哪张卡片上，就在该卡片操作条上提示
      if (this.dragOverIndex === index && this.dragFromIndex !== index) {
        Text('松开插入到这里')
          .fontSize(11)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor('rgba(10, 89, 247, 0.12)')
          .borderRadius(10);
      } else {
        Text('按住拖动排序')
          .fontSize(11)
          .fontColor(this.getTextTertiary());
      }

      Text('更换')
        .fontSize(11)
        .fontColor(Color.White)
        .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        .backgroundColor(ColorConstants.PRIMARY)
        .borderRadius(10)
        .onClick(() => this.openPicker(index));
    }
    .width('100%')
    .padding({ left: 6, right: 6 });
  }

  // 拖拽时跟随手指的浮层
  @Builder
  DragPreview(id: string) {
    Row({ space: 8 }) {
      Image(this.getModule(id).icon)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White);

      Text(this.getModule(id).name)
        .fontSize(13)
        .fontColor(Color.White);
    }
    .padding({ left: 14, right: 14, top: 10, bottom: 10 })
    .backgroundColor(ColorConstants.PRIMARY)
    .borderRadius(12)
    .shadow({ radius: 12, color: 'rgba(10, 89, 247, 0.35)', offsetX: 0, offsetY: 4 });
  }

  // 单个卡片槽位：编辑态下叠加操作条，支持长按拖拽排序 / 更换 / 左上角删除
  @Builder
  CardSlot(id: string, index: number) {
    Column({ space: 8 }) {
      if (this.isEditMode) {
        this.CardEditBar(id, index);
      }

      Stack({ alignContent: Alignment.TopStart }) {
        Column() {
          if (id === 'card') {
            this.BalanceCard();
          } else if (id === 'schedule') {
            this.TodayCourseCard();
          } else if (id === 'quick') {
            this.QuickEntrySection();
          } else if (id === 'news') {
            this.NewsPreviewSection();
          } else {
            this.ModuleSummaryCard(this.getModule(id));
          }
        }
        .width('100%')
        // 编辑态屏蔽卡片内部点击，避免误跳转
        .enabled(!this.isEditMode);

        // 左上角删除图标（小圆形叉号，悬在卡片左上角，不遮挡标题与正文；
        // 单击才删除，长按拖动不会触发 onClick）
        if (this.isEditMode) {
          Stack() {
            Image(IconConstants.CLOSE)
              .width(10)
              .height(10)
              .objectFit(ImageFit.Contain)
              .fillColor(Color.White);
          }
          .width(20)
          .height(20)
          .borderRadius(10)
          .backgroundColor(ColorConstants.ERROR)
          .shadow({ radius: 4, color: 'rgba(0, 0, 0, 0.20)', offsetX: 0, offsetY: 1 })
          .margin({ left: -4, top: -4 })
          .onClick(() => this.removeCard(index));
        }
      }
      .width('100%');
    }
    .width('100%')
    .padding(this.isEditMode ? { left: 6, right: 6, top: 6, bottom: 6 } : { left: 0, right: 0, top: 0, bottom: 0 })
    .borderRadius(20)
    // 落点反馈：被拖拽的卡片变淡（抬起态），经过的目标卡片高亮为实线边框 + 浅蓝底
    .opacity(this.dragFromIndex === index ? 0.55 : 1)
    .backgroundColor(this.dragOverIndex === index && this.dragFromIndex !== index
      ? 'rgba(10, 89, 247, 0.06)' : Color.Transparent)
    .border({
      width: this.isEditMode ? (this.dragOverIndex === index && this.dragFromIndex !== index ? 2 : 1) : 0,
      color: ColorConstants.PRIMARY,
      style: this.dragOverIndex === index && this.dragFromIndex !== index ? BorderStyle.Solid : BorderStyle.Dashed
    })
    .parallelGesture(
      LongPressGesture({ repeat: false, duration: 400 })
        .onAction(() => this.enterEditMode())
    )
    .draggable(this.isEditMode)
    .onDragStart(() => {
      this.dragFromIndex = index;
      this.dragOverIndex = -1;
      const info: DragItemInfo = {
        builder: () => {
          this.DragPreview(id);
        },
        extraInfo: id
      };
      return info;
    })
    .onDragEnter(() => {
      if (this.isEditMode && this.dragFromIndex !== index) {
        this.dragOverIndex = index;
      }
    })
    .onDragLeave(() => {
      if (this.dragOverIndex === index) {
        this.dragOverIndex = -1;
      }
    })
    .onDragEnd(() => {
      this.dragOverIndex = -1;
    })
    .onDrop(() => {
      if (this.dragFromIndex >= 0) {
        this.moveCard(this.dragFromIndex, index);
        this.dragFromIndex = -1;
      }
      this.dragOverIndex = -1;
    });
  }

  // 非默认模块的通用卡片（失物招领 / 广场 / 社团 / 请假 / 成绩 / 健康等）
  @Builder
  ModuleSummaryCard(module: HomeCardModule) {
    Row({ space: 12 }) {
      Stack() {
        Image(module.icon)
          .width(22)
          .height(22)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White);
      }
      .width(44)
      .height(44)
      .borderRadius(14)
      .linearGradient({
        direction: GradientDirection.RightBottom,
        colors: [
          [this.getEntryGradient(this.getModuleIndex(module.id)).start, 0],
          [this.getEntryGradient(this.getModuleIndex(module.id)).end, 1]
        ]
      })
      .shadow({
        radius: 8,
        color: this.getEntryGradient(this.getModuleIndex(module.id)).start + '40',
        offsetX: 0,
        offsetY: 3
      });

      Column({ space: 4 }) {
        Text(module.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary());
        Text(module.desc)
          .fontSize(11)
          .fontColor(this.getTextTertiary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Image(IconConstants.CHEVRON_RIGHT)
        .width(16)
        .height(16)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 })
    .onClick(() => this.openModule(module));
  }

  @Builder
  EditBanner() {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text('编辑首页卡片')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);

        Text('＋ 添加')
          .fontSize(12)
          .fontColor(Color.White)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor(ColorConstants.PRIMARY)
          .borderRadius(12)
          .onClick(() => this.openAddPicker());

        Text('恢复默认')
          .fontSize(12)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor('rgba(10, 89, 247, 0.10)')
          .borderRadius(12)
          .onClick(() => this.resetCardConfig());

        Text('完成')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .borderRadius(12)
          .onClick(() => this.exitEditMode());
      }
      .width('100%');

      Text('长按卡片拖动可调整顺序（拖到目标卡片上松开即可插入）；「更换」替换模块，点左上角 × 删除卡片（可减到 0 张）')
        .fontSize(11)
        .fontColor(this.getTextTertiary())
        .width('100%');
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_CARD : '#E8F0FF')
    .borderRadius(12);
  }

  // 0 张卡片时的空状态引导（文案 + 添加入口）
  @Builder
  EmptyCardState() {
    Column({ space: 10 }) {
      Image(IconConstants.LIST)
        .width(36)
        .height(36)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
        .margin({ top: 6 });

      Text('还没有首页卡片')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());

      Text('可以添加校园卡、课表、资讯、失物招领等模块，随时在底部「自定义首页」调整')
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .textAlign(TextAlign.Center)
        .padding({ left: 16, right: 16 });

      Text('＋ 添加卡片')
        .fontSize(13)
        .fontColor(Color.White)
        .padding({ left: 18, right: 18, top: 9, bottom: 9 })
        .backgroundColor(ColorConstants.PRIMARY)
        .borderRadius(18)
        .margin({ top: 4 })
        .onClick(() => this.openAddPicker());
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 20, bottom: 24 })
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 });
  }

  // 页面最底部的自定义入口（居中，避开右下角 AI 悬浮按钮与底部 TabBar）
  @Builder
  BottomCustomEntry() {
    Row() {
      Row({ space: 6 }) {
        Image(IconConstants.SETTINGS)
          .width(14)
          .height(14)
          .objectFit(ImageFit.Contain)
          .fillColor(this.isEditMode ? ColorConstants.PRIMARY : this.getTextTertiary());

        Text(this.isEditMode ? '完成编辑' : '自定义首页')
          .fontSize(12)
          .fontColor(this.isEditMode ? ColorConstants.PRIMARY : this.getTextSecondary());
      }
      .justifyContent(FlexAlign.Center)
      .padding({ left: 18, right: 18, top: 10, bottom: 10 })
      .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_CARD : '#FFFFFF')
      .borderRadius(20)
      .border({
        width: 0.5,
        color: this.isEditMode ? ColorConstants.PRIMARY : this.getDividerColor()
      })
      .shadow({ radius: 10, color: 'rgba(20, 40, 90, 0.10)', offsetX: 0, offsetY: 3 })
      .onClick(() => {
        if (this.isEditMode) {
          this.exitEditMode();
        } else {
          this.enterEditMode();
        }
      });
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .margin({ top: 4 });
  }

  // 模块替换面板（底部弹层，选项为当前 4 张卡片之外的已实现模块）
  @Builder
  ModulePickerSheet() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.45)')
        .onClick(() => this.closePicker());

      Column({ space: 14 }) {
        Row() {
          Column({ space: 3 }) {
            Text(this.pickerIndex >= 0 ? '更换模块' : '添加模块')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary());
            Text(this.pickerIndex >= 0 && this.pickerIndex < this.cardIds.length
              ? '替换「' + this.getModule(this.cardIds[this.pickerIndex]).name + '」'
              : '选择要添加到首页的模块')
              .fontSize(12)
              .fontColor(this.getTextTertiary());
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1);

          Text('取消')
            .fontSize(13)
            .fontColor(this.getTextSecondary())
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
            .borderRadius(12)
            .onClick(() => this.closePicker());
        }
        .width('100%');

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.availableModules(), (module: HomeCardModule) => {
            Column({ space: 8 }) {
              Stack() {
                Image(module.icon)
                  .width(22)
                  .height(22)
                  .objectFit(ImageFit.Contain)
                  .fillColor(Color.White);
              }
              .width(44)
              .height(44)
              .borderRadius(14)
              .linearGradient({
                direction: GradientDirection.RightBottom,
                colors: [
                  [this.getEntryGradient(this.getModuleIndex(module.id)).start, 0],
                  [this.getEntryGradient(this.getModuleIndex(module.id)).end, 1]
                ]
              });

              Text(module.name)
                .fontSize(11)
                .fontColor(this.getTextSecondary())
                .maxLines(1);
            }
            .width('25%')
            .padding({ top: 8, bottom: 8 })
            .alignItems(HorizontalAlign.Center)
            .onClick(() => this.applyReplace(module.id));
          }, (module: HomeCardModule) => module.id)
        }
        .width('100%');
      }
      .width('100%')
      // 底部预留悬浮 TabBar 的高度，避免最后一排模块选项被 TabBar 遮挡
      .padding({ left: 16, right: 16, top: 16, bottom: 110 })
      .backgroundColor(this.getBgCard())
      .borderRadius({ topLeft: 20, topRight: 20 });
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - 今日健康概览卡（有数据才展示，点击进入健康生活页）
  @Builder
  HealthCard() {
    if (this.healthSummary !== null && this.healthSummary.records.length > 0) {
      Row({ space: 14 }) {
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Image(IconConstants.ACTIVITY)
              .width(16)
              .height(16)
              .objectFit(ImageFit.Contain)
              .fillColor(ColorConstants.SUCCESS);
            Text('今日健康')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary());
          }
          .alignItems(VerticalAlign.Center);

          Text(this.healthSummary.issues.length > 0
            ? this.healthSummary.issues[0].message : '点击查看健康生活详情')
            .fontSize(11)
            .fontColor(this.getTextTertiary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1);

        Row({ space: 12 }) {
          Column({ space: 2 }) {
            Text(`${this.healthSummary.records[0].steps}`)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary());
            Text('步数')
              .fontSize(10)
              .fontColor(this.getTextTertiary());
          }
          .alignItems(HorizontalAlign.Center);

          Column({ space: 2 }) {
            Text(`${Math.round(this.healthSummary.records[0].sleepMinutes / 60)}h`)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary());
            Text('睡眠')
              .fontSize(10)
              .fontColor(this.getTextTertiary());
          }
          .alignItems(HorizontalAlign.Center);
        }
        .alignItems(VerticalAlign.Center);

        Image(IconConstants.CHEVRON_RIGHT)
          .width(14)
          .height(14)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary());
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .backgroundColor(this.getBgCard())
      .borderRadius(16)
      .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 })
      .onClick(() => this.onHealthCardClick());
    }
  }

  // MARK: - 资讯预览
  @Builder
  NewsPreviewSection() {
    Column({ space: 0 }) {
      Row() {
        Text('校园资讯')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Row({ space: 4 }) {
          Text('更多')
            .fontSize(12)
            .fontColor(ColorConstants.PRIMARY)

          Image(IconConstants.CHEVRON_RIGHT)
            .width(12)
            .height(12)
            .objectFit(ImageFit.Contain)
            .fillColor(ColorConstants.PRIMARY)
        }
        .alignItems(VerticalAlign.Center)
        // 放大点击热区，避免文字过小导致难以点中
        .padding({ left: 10, right: 4, top: 6, bottom: 6 })
        .onClick(() => this.onNewsMoreClick());
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 8 });

      if (this.newsList.length === 0) {
        Column({ space: 4 }) {
          Text(this.loadingNews ? '加载中...' : '暂无资讯')
            .fontSize(13)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 16, bottom: 18 });
      } else {
        ForEach(this.newsList, (item: NewsItem, index: number) => {
          Row() {
            Text('•')
              .fontSize(16)
              .fontColor(ColorConstants.PRIMARY)
              .margin({ right: 8 });
            Text(item.title)
              .fontSize(14)
              .fontColor(this.getTextSecondary())
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1);
            Image(IconConstants.CHEVRON_RIGHT)
              .width(11)
              .height(11)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextTertiary());
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
          .onClick(() => this.onNewsItemClick(item.id));

          if (index < this.newsList.length - 1) {
            Divider()
              .color(this.getDividerColor())
              .strokeWidth(0.5)
              .margin({ left: 16, right: 16 });
          }
        }, (item: NewsItem, index: number) => item.id + index)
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

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Scroll() {
      Column({ space: 0 }) {
        // 顶部问候区
        this.HeaderArea();

        // 内容区
        Column({ space: 16 }) {
          if (this.isEditMode) {
            this.EditBanner();
          }

          // 可自定义模块卡片（数量 / 顺序 / 内容持久化在 Preferences）
          ForEach(this.cardIds, (id: string, index: number) => {
            this.CardSlot(id, index);
          }, (id: string) => id)

          // 0 张卡片时给出空状态引导，避免整页空白
          if (this.cardIds.length === 0) {
            this.EmptyCardState();
          }

          this.HealthCard();

          // 自定义入口放在页面最底部（居中，避开 AI 悬浮按钮与 TabBar）
          this.BottomCustomEntry();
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

      // AI 校园助手浮动入口（编辑态隐藏，避免遮挡拖拽/更换操作）
      if (!this.isEditMode) {
        this.AiFab();
      }

      // 模块替换底部弹层
      if (this.pickerVisible) {
        this.ModulePickerSheet();
      }
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - AI 助手浮动入口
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
        [ColorConstants.PRIMARY_GRADIENT_START, 0],
        [ColorConstants.PRIMARY_GRADIENT_END, 1]
      ]
    })
    .borderRadius(24)
    .shadow({
      radius: 12,
      color: 'rgba(10, 89, 247, 0.3)',
      offsetX: 0,
      offsetY: 4
    })
    .margin({ right: 16, bottom: 104 })
    .onClick(() => this.onAiAssistantClick());
  }
}

/**
 * 快捷入口配置（内部类型）
 */
interface QuickEntryConfig {
  name: string;
  icon: ResourceStr;
  route: string;
}

/**
 * 首页可配置模块（内部类型）
 * route 为空表示非跳转型卡片（快捷入口 / 资讯预览由页面内 Builder 渲染）
 */
interface HomeCardModule {
  id: string;
  name: string;
  icon: ResourceStr;
  route: string;
  desc: string;
}

// 默认四个卡片：与原首页展示保持一致
const DEFAULT_HOME_CARD_IDS: string[] = ['card', 'schedule', 'quick', 'news'];
