import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { PostApi, PostItem, PostListParams } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { ApiError } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 校园广场页
 *
 * 动态数据全部来自后端 `/post/list`（按当前登录身份在学生 / 教师两套表之间派发），
 * 页面内不再保留任何 mock 数据：库中无数据时展示空状态。
 *
 * 顶部为「标题 + 搜索横条」：点击横条后覆盖层展开盖满顶栏，下方帖子列表整体让位给
 * 「最近搜索」面板；输入关键词（防抖）或回车后走后端 `/post/list?keyword=` 查询并展示结果。
 * 搜索历史持久化在 Preferences，仅在「回车提交 / 点击历史项」时记录 —— 防抖查询逐字触发，
 * 若也记录会把 h / ha / hap 这类半成品写进历史。
 *
 * 发布入口为右下角悬浮按钮；作为 Tab 页时必须让开底部 TabBar 的**全部**占用
 * （`bottomAvoidHeight` + `TAB_BAR_OCCUPY`），否则会被 tab 栏盖住 —— 详见 `fabBottom()`。
 *
 * 顶栏须自行让开 `statusBarHeight`（沉浸式全屏下窗口铺到屏幕物理顶边），Tab 形态与路由形态一致。
 * 话题由用户在发布页自行填写，顶部固定话题仅作快捷筛选。
 *
 * 双形态：isTabPage=true 作为底部 Tab 页（大标题无返回键）；false 作为路由页（返回键 + 标题）
 */
@Component
export struct SquarePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  // 沉浸式下手势条高度（EntryAbility 量取写入）。底部 TabBar 被压在内容之上，
  // 其实际离屏高度 = 手势条 + TabBar 自身占用，FAB 必须整体让开，否则会被 tab 栏盖住。
  @StorageProp('bottomAvoidHeight') bottomAvoidHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  // Tab 页形态标记：底部 Tab 直挂时传 true，路由跳转（更多服务 / 个人中心入口）保持 false
  @Prop isTabPage: boolean = false;
  @State currentTopic: string = '全部';
  @State posts: PostItem[] = [];
  @State isLoading: boolean = false;
  /** 顶部是否处于搜索态（标题行整体切换为搜索框） */
  @State isSearching: boolean = false;
  /** 搜索关键词，走后端 keyword 参数对内容与话题模糊匹配 */
  @State keyword: string = '';
  /** 最近搜索记录（新→旧），持久化在 Preferences，冷启动可恢复 */
  @State searchHistory: string[] = [];
  /** 搜索防抖定时器句柄，-1 表示无待执行任务 */
  private searchTimer: number = -1;
  /**
   * 加载中被丢弃的刷新请求，当前请求结束后补跑一次。
   * 场景：刷新信号（点赞 / 评论 / 发布）或快速切换话题撞上正在进行的加载，
   * 否则这次刷新会被 isLoading 守卫直接吞掉，界面停留在旧数据。
   */
  private pendingReload: boolean = false;
  /**
   * 发布 / 评论页提交成功后自增该计数，广场页据此静默刷新列表。
   * 用 AppStorage 计数而非路由回调，是因为广场作为 Tab 子组件拿不到 onPageShow。
   */
  @StorageLink('postRefreshTick') @Watch('onRefreshTick') refreshTick: number = 0;

  // 话题快捷筛选（发布时话题由用户自由填写，此处仅提供常用项，非必选）
  private readonly topics: string[] = ['全部', '校园生活', '学习交流', '美食分享', '运动健身', '求职就业'];
  // 单次拉取条数（校园广场为轻量信息流，暂不做分页加载）
  private readonly PAGE_SIZE: number = 50;
  /** 搜索输入防抖间隔（毫秒），避免逐字敲击时连续请求后端 */
  private readonly SEARCH_DEBOUNCE: number = 350;
  /** 搜索关键词最大长度 */
  private readonly MAX_KEYWORD: number = 30;
  /** 右下角悬浮发布按钮直径（vp） */
  private readonly FAB_SIZE: number = 56;
  /**
   * 底部 TabBar 对内容的实际占用高度（vp）。
   *
   * ⚠️ 底部栏的实际实现是 `SegmentedTabBar`（`common/components/SegmentedTabBar.ets`），
   * 不是 `GlassTabBar`（后者在本工程是死代码，从未被挂载）。其占用为：
   * 玻璃胶囊 46 + 上下内边距 6+6 + 底部外边距 **4** = **62**，
   * 之外还要叠加 `bottomAvoidHeight`（手势条）。
   * ⚠️ 底部外边距 2026-10-01 由 12 收到 4（底栏整体下移 8vp），改 `SegmentedTabBar` 的
   * `margin.bottom` 时必须同步本常量，否则 FAB 与 tab 栏之间会多出 8vp 空隙。
   * 曾把这里写成 72（按 50vp 的 GlassTabBar 估算）→ FAB 下半部分被 tab 栏压住约 49% 直径。
   */
  private readonly TAB_BAR_OCCUPY: number = 62;
  /** FAB 底边与 TabBar 玻璃上缘之间保留的间隙（vp） */
  private readonly FAB_TAB_GAP: number = 20;
  /** 路由页形态（无底部 TabBar）下 FAB 距屏幕底距离（vp） */
  private readonly FAB_BOTTOM_PAGE: number = 28;
  /** 列表底部留白超出「FAB 顶边」的额外余量（vp） */
  private readonly LIST_EXTRA_GAP: number = 16;
  /** 非搜索态下，顶部搜索横条占顶栏的宽度比例 */
  private readonly SEARCH_PILL_WIDTH: string = '46%';
  /** 搜索历史存储键与最多保留条数 */
  private readonly HISTORY_KEY: string = 'post_search_history';
  private readonly MAX_HISTORY: number = 10;
  /** 展开/收起搜索的动画时长（毫秒） */
  private readonly SEARCH_ANIM_DURATION: number = 240;

  aboutToAppear(): void {
    this.loadSearchHistory();
    this.loadPosts();
  }

  aboutToDisappear(): void {
    if (this.searchTimer !== -1) {
      clearTimeout(this.searchTimer);
      this.searchTimer = -1;
    }
  }

  // MARK: - 数据加载
  private onRefreshTick(): void {
    Logger.info('收到广场刷新信号 tick=' + this.refreshTick.toString());
    this.loadPosts();
  }

  private async loadPosts(): Promise<void> {
    if (this.isLoading) {
      // 不直接丢弃，标记为待补跑（见 pendingReload 注释）
      this.pendingReload = true;
      return;
    }
    this.isLoading = true;
    try {
      const kw = this.keyword.trim();
      const params: PostListParams = {
        current: 1,
        size: this.PAGE_SIZE,
        topic: this.currentTopic,
        keyword: kw.length > 0 ? kw : undefined
      };
      const page = await PostApi.list(params);
      this.posts = page.records ? page.records : [];
      Logger.info('广场动态加载完成: ' + this.posts.length + ' 条'
        + (kw.length > 0 ? '（关键词：' + kw + '）' : ''));
    } catch (e) {
      const err = e as ApiError;
      this.posts = [];
      Logger.error('广场动态加载失败: ' + JSON.stringify(err));
      CommonUtil.showToast(err.message ? err.message : '加载失败，请稍后重试');
    } finally {
      this.isLoading = false;
      if (this.pendingReload) {
        this.pendingReload = false;
        this.loadPosts();
      }
    }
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

  private getBgSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY;
  }

  private getDividerColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER;
  }

  /** 主色的 12% 透明底（ArkUI 的 8 位 hex 是 #AARRGGBB，字符串拼 alpha 会出错，改用 rgba） */
  private getPrimarySoftBg(): string {
    return this.isDarkMode ? 'rgba(91, 155, 255, 0.18)' : 'rgba(10, 89, 247, 0.12)';
  }

  // MARK: - 尺寸计算
  /**
   * FAB 距屏幕底部的距离。
   * Tab 页形态下底部栏是「叠加」在内容之上的（`Index.StudentContentArea` 用
   * `Stack(Alignment.Bottom)`），且窗口是沉浸式的 —— 必须同时让开手势条与 TabBar 本体。
   */
  private fabBottom(): number {
    if (this.isTabPage) {
      return this.bottomAvoidHeight + this.TAB_BAR_OCCUPY + this.FAB_TAB_GAP;
    }
    return this.FAB_BOTTOM_PAGE;
  }

  /**
   * 列表底部留白：≥ FAB 距底 + 直径 + 余量。
   * 否则最后一条卡片会被右下角悬浮发布按钮（以及其下方的 TabBar）压住。
   */
  private listBottom(): number {
    return this.fabBottom() + this.FAB_SIZE + this.LIST_EXTRA_GAP;
  }

  // MARK: - 交互方法
  private onTopicChange(topic: string): void {
    if (this.currentTopic === topic) {
      return;
    }
    this.currentTopic = topic;
    this.loadPosts();
  }

  // MARK: - 搜索
  /**
   * 进入搜索态：顶部搜索横条展开覆盖整行，下方切换为「最近搜索」面板。
   * 用 animateTo 包裹状态变更，让覆盖条与面板的 transition 共用同一时长与曲线，避免生硬跳变。
   */
  private enterSearch(): void {
    animateTo({ duration: this.SEARCH_ANIM_DURATION, curve: Curve.Friction }, () => {
      this.isSearching = true;
    });
  }

  /** 退出搜索态：清空关键词并恢复完整列表 */
  private exitSearch(): void {
    animateTo({ duration: this.SEARCH_ANIM_DURATION, curve: Curve.Friction }, () => {
      this.isSearching = false;
    });
    this.keyword = '';
    this.loadPosts();
  }

  // MARK: - 搜索历史
  private loadSearchHistory(): void {
    this.searchHistory = PreferencesUtil.getArray<string>(this.HISTORY_KEY, []);
  }

  /**
   * 记录一次搜索：新词置顶、去重、最多保留 MAX_HISTORY 条。
   * 只在「回车提交 / 点击历史项」时调用 —— 防抖查询是逐字触发的，
   * 若在那里也记录，会把 h / ha / hap 这类半成品全写进历史。
   */
  private saveSearchHistory(word: string): void {
    const value = word.trim();
    if (value.length === 0) {
      return;
    }
    const next: string[] = [value];
    for (let i = 0; i < this.searchHistory.length; i++) {
      const item = this.searchHistory[i];
      if (item !== value && next.length < this.MAX_HISTORY) {
        next.push(item);
      }
    }
    this.searchHistory = next;
    PreferencesUtil.putArray<string>(this.HISTORY_KEY, next);
  }

  private clearSearchHistory(): void {
    AlertDialog.show({
      title: '清空搜索记录',
      message: '确认清空全部搜索记录吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '清空',
        fontColor: ColorConstants.IOS_RED,
        action: () => {
          this.searchHistory = [];
          PreferencesUtil.remove(this.HISTORY_KEY);
        }
      }
    });
  }

  /** 点击历史项：填回关键词、置顶该记录并立即查询 */
  private onHistoryClick(word: string): void {
    this.keyword = word;
    this.saveSearchHistory(word);
    this.loadPosts();
  }

  /**
   * 输入变化：更新关键词后防抖触发查询。
   * 不逐字请求，是因为列表接口还带话题筛选与分页，连续请求既浪费也易出现结果乱序。
   */
  private onKeywordChange(value: string): void {
    this.keyword = value;
    if (this.searchTimer !== -1) {
      clearTimeout(this.searchTimer);
    }
    this.searchTimer = setTimeout(() => {
      this.searchTimer = -1;
      this.loadPosts();
    }, this.SEARCH_DEBOUNCE);
  }

  /** 键盘回车立即搜索（跳过防抖等待），同时记入搜索历史 */
  private onKeywordSubmit(): void {
    if (this.searchTimer !== -1) {
      clearTimeout(this.searchTimer);
      this.searchTimer = -1;
    }
    this.saveSearchHistory(this.keyword);
    this.loadPosts();
  }

  /** 是否处于「有关键词」的搜索中：空状态文案与提示语据此区分 */
  private isSearchActive(): boolean {
    return this.keyword.trim().length > 0;
  }

  /** 空状态标题：区分「搜索无结果」与「确实没有动态」 */
  private emptyTitle(): string {
    if (this.isSearchActive()) {
      return '没有找到相关动态';
    }
    return this.currentTopic === '全部' ? '还没有人发布动态' : '该话题下暂无动态';
  }

  /** 空状态副标题：发布入口已移到右下角，文案随之更新 */
  private emptyHint(): string {
    if (this.isSearchActive()) {
      return '换个关键词试试，或点「取消」返回';
    }
    return '点击右下角按钮发布第一条动态';
  }

  /** 发布入口：跳开发布页 */
  private onPublishClick(): void {
    router.pushUrl({ url: 'pages/square/PublishPostPage' }).catch((e: Object) => {
      Logger.error('跳转发布页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private async onLikeClick(post: PostItem): Promise<void> {
    try {
      const updated = await PostApi.toggleLike(Number(post.id));
      // 用接口返回值就地替换，避免整列表重新拉取导致的滚动位置丢失
      const next: PostItem[] = [];
      for (let i = 0; i < this.posts.length; i++) {
        next.push(this.posts[i].id === post.id ? updated : this.posts[i]);
      }
      this.posts = next;
    } catch (e) {
      const err = e as ApiError;
      Logger.error('点赞失败: ' + JSON.stringify(err));
      CommonUtil.showToast(err.message ? err.message : '操作失败，请稍后重试');
    }
  }

  private onCommentClick(post: PostItem): void {
    router.pushUrl({
      url: 'pages/square/PostCommentPage',
      params: { postId: post.id, nickname: post.nickname }
    }).catch((e: Object) => {
      Logger.error('跳转评论页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onShareClick(post: PostItem): void {
    CommonUtil.showToast('分享：' + post.nickname + '的动态');
  }

  /** 删除自己的动态（二次确认后调用后端） */
  private onDeleteClick(post: PostItem): void {
    AlertDialog.show({
      title: '删除动态',
      message: '删除后不可恢复，确认删除这条动态吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '删除',
        fontColor: ColorConstants.IOS_RED,
        action: () => this.doDelete(post)
      }
    });
  }

  private async doDelete(post: PostItem): Promise<void> {
    try {
      await PostApi.remove(Number(post.id));
      CommonUtil.showToast('已删除');
      await this.loadPosts();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('删除动态失败: ' + JSON.stringify(err));
      CommonUtil.showToast(err.message ? err.message : '删除失败，请稍后重试');
    }
  }

  /**
   * ForEach 的 key 必须包含「会变化的展示字段」。
   *
   * ArkUI 的 ForEach 只按 key 做 diff：key 不变即复用已有组件、不再执行 itemGenerator，
   * 因此 @State posts 换成新对象数组也不会重绘卡片。此前 key 仅用 post.id（点赞/评论
   * 不改变 id）→ 点赞后就地替换对象、评论后重新拉取列表，界面都停留在旧状态。
   */
  private postKey(post: PostItem): string {
    return post.id + '#' + post.likeCount.toString() + '#' + post.commentCount.toString()
      + '#' + (post.liked ? '1' : '0');
  }

  /** 图片网格列模板：1 张铺满、2 张两列、3 张及以上三列 */
  private columnsTemplateFor(count: number): string {
    if (count <= 1) {
      return '1fr';
    }
    if (count === 2) {
      return '1fr 1fr';
    }
    return '1fr 1fr 1fr';
  }

  // MARK: - 导航栏（标题行 + 可展开的搜索横条）
  @Builder
  NavBar() {
    Stack() {
      // ---- 底层：常规顶栏（标题 + 搜索横条）。搜索态下被覆盖条盖住但保留渲染，
      //      避免收起时底层重建造成闪烁 ----
      if (this.isTabPage) {
        // Tab 页形态：大标题 + 右侧搜索横条（与其他 Tab 页风格一致）。
        // ⚠️ 沉浸式全屏下窗口铺到屏幕物理顶边，页面必须自行让开 statusBarHeight，
        //    否则系统时间 / 信号 / 电量会直接压在大标题与搜索横条之上。
        Row({ space: 12 }) {
          Text('校园广场')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getTextPrimary())
            .maxLines(1)
            .layoutWeight(1);

          this.SearchPill();
        }
        .width('100%')
        .height(56 + this.statusBarHeight)
        .padding({ left: 16, right: 16, top: this.statusBarHeight });
      } else {
        // 路由页形态：返回键 + 标题 + 搜索横条
        Row({ space: 8 }) {
          BackButton();

          Text('校园广场')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .maxLines(1)
            .layoutWeight(1);

          this.SearchPill();
        }
        .width('100%')
        .height(56 + this.statusBarHeight)
        .padding({ left: 16, right: 16, top: this.statusBarHeight })
        .backgroundColor(this.getBgCard());
      }

      // ---- 上层：搜索态覆盖条，淡入 + 轻微下移后盖满整行 ----
      if (this.isSearching) {
        this.SearchOverlay();
      }
    }
    .width('100%')
    // 外层高度必须与「最高分支」一致：路由形态分支自身已是 56+statusBarHeight，
    // 若这里钉死 56 会把该分支截断 —— 顶栏被压扁、且与下方话题栏叠在一起。
    .height(56 + this.statusBarHeight);
  }

  /** 非搜索态的搜索入口横条（点击后由覆盖条展开盖住整行） */
  @Builder
  SearchPill() {
    Row() {
      Image(IconConstants.SEARCH)
        .width(15)
        .height(15)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary());

      Text('搜索动态')
        .fontSize(13)
        .fontColor(this.getTextTertiary())
        .margin({ left: 6 })
        .maxLines(1);
    }
    .width(this.SEARCH_PILL_WIDTH)
    .height(36)
    .padding({ left: 12, right: 12 })
    .backgroundColor(this.getBgSecondary())
    .borderRadius(18)
    .onClick(() => this.enterSearch());
  }

  /** 搜索态覆盖条：输入框 + 取消（transition 由 animateTo 驱动，保证展开/收起丝滑） */
  @Builder
  SearchOverlay() {
    Row({ space: 10 }) {
      Row() {
        Image(IconConstants.SEARCH)
          .width(15)
          .height(15)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary());

        TextInput({ placeholder: '搜索动态内容或话题', text: this.keyword })
          .placeholderColor(this.getTextTertiary())
          .fontSize(14)
          .fontColor(this.getTextPrimary())
          .backgroundColor(ColorConstants.TRANSPARENT)
          .padding({ left: 8 })
          .height(36)
          .layoutWeight(1)
          .maxLength(this.MAX_KEYWORD)
          .onChange((value: string) => this.onKeywordChange(value))
          .onSubmit(() => this.onKeywordSubmit());
      }
      .layoutWeight(1)
      .height(36)
      .padding({ left: 12, right: 12 })
      .backgroundColor(this.getBgSecondary())
      .borderRadius(18);

      Text('取消')
        .fontSize(14)
        .fontColor(ColorConstants.PRIMARY)
        .onClick(() => this.exitSearch());
    }
    .width('100%')
    // 与 NavBar 同高（含状态栏），保证搜索态下输入框与常规态标题行垂直位置一致
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    // 覆盖条必须不透明，否则会透出下层标题
    .backgroundColor(this.isTabPage ? this.getBgPage() : this.getBgCard())
    .transition(TransitionEffect.OPACITY.combine(TransitionEffect.translate({ y: -12 })));
  }

  // MARK: - 搜索历史面板
  @Builder
  SearchHistoryPanel() {
    Column() {
      Row() {
        Text('最近搜索')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);

        if (this.searchHistory.length > 0) {
          Text('清空')
            .fontSize(13)
            .fontColor(this.getTextTertiary())
            .onClick(() => this.clearSearchHistory());
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 8 });

      if (this.searchHistory.length === 0) {
        Column({ space: 10 }) {
          Image(IconConstants.SEARCH)
            .width(40)
            .height(40)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary());

          Text('暂无搜索记录')
            .fontSize(13)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .padding({ top: 60 })
        .justifyContent(FlexAlign.Center);
      } else {
        List() {
          ForEach(this.searchHistory, (word: string) => {
            ListItem() {
              Row() {
                Image(IconConstants.SEARCH)
                  .width(14)
                  .height(14)
                  .objectFit(ImageFit.Contain)
                  .fillColor(this.getTextTertiary());

                Text(word)
                  .fontSize(14)
                  .fontColor(this.getTextPrimary())
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ left: 10 })
                  .layoutWeight(1);
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 13, bottom: 13 })
              .onClick(() => this.onHistoryClick(word));
            }
          }, (word: string) => word)
        }
        .width('100%')
        .layoutWeight(1)
        .scrollBar(BarState.Off);
      }
    }
    .width('100%')
    .height('100%')
    // 面板整体淡入，与覆盖条同一动画节奏
    .transition(TransitionEffect.OPACITY.animation({
      duration: this.SEARCH_ANIM_DURATION,
      curve: Curve.Friction
    }));
  }

  // MARK: - 话题标签
  @Builder
  TopicTabs() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.topics, (topic: string) => {
          Text(topic)
            .fontSize(13)
            .fontWeight(this.currentTopic === topic ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.currentTopic === topic ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.currentTopic === topic ? ColorConstants.PRIMARY : this.getBgCard())
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .borderRadius(16)
            .onClick(() => this.onTopicChange(topic));
        }, (topic: string) => topic)
      }
      .padding({ left: 16, right: 16 });
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .align(Alignment.Start);
  }

  // MARK: - 动态卡片
  @Builder
  PostCard(post: PostItem) {
    Column() {
      // 用户信息行
      Row() {
        // 头像
        if (post.avatar.length > 0) {
          Image(post.avatar)
            .width(44)
            .height(44)
            .objectFit(ImageFit.Cover)
            .borderRadius(22)
            .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY);
        } else {
          Image(IconConstants.PERSON)
            .width(44)
            .height(44)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary())
            .padding(10)
            .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
            .borderRadius(22);
        }

        // 昵称 + 匿名标识 + 时间
        Column() {
          Row() {
            Text(post.nickname.length > 0 ? post.nickname : '校园用户')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary())
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              // 昵称限宽：否则长昵称会把「匿名」标签顶到行尾
              .constraintSize({ maxWidth: 140 });

            if (post.anonymous) {
              Text('匿名')
                .fontSize(10)
                .fontColor(this.getTextTertiary())
                .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                .backgroundColor(this.getBgSecondary())
                .borderRadius(8)
                .margin({ left: 6 });
            }
          }

          Text(post.createTime.length > 0 ? post.createTime.substring(5, 16) : '')
            .fontSize(11)
            .fontColor(this.getTextTertiary())
            .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 10 });

        // 话题标签
        if (post.topic.length > 0) {
          Text('# ' + post.topic)
            .fontSize(11)
            .fontColor(ColorConstants.PRIMARY)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor(this.getPrimarySoftBg())
            .borderRadius(10);
        }
      }
      .width('100%');

      // 内容
      Text(post.content)
        .fontSize(14)
        .fontColor(this.getTextPrimary())
        .lineHeight(22)
        .width('100%')
        .margin({ top: 12 });

      // 配图
      if (post.images.length > 0) {
        Grid() {
          ForEach(post.images, (uri: string, index: number) => {
            GridItem() {
              Image(uri)
                .width('100%')
                .aspectRatio(1)
                .objectFit(ImageFit.Cover)
                .borderRadius(8)
                .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY);
            }
          }, (uri: string, index: number) => uri + index.toString())
        }
        .columnsTemplate(this.columnsTemplateFor(post.images.length))
        .rowsGap(8)
        .columnsGap(8)
        .width('100%')
        .margin({ top: 10 });
      }

      // 底部互动栏
      Row() {
        // 点赞
        Row() {
          Image(post.liked ? IconConstants.HEART_FILL : IconConstants.HEART)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(post.liked ? ColorConstants.IOS_RED : this.getTextSecondary());
          Text(post.likeCount.toString())
            .fontSize(13)
            .fontColor(post.liked ? ColorConstants.IOS_RED : this.getTextSecondary())
            .margin({ left: 4 });
        }
        .padding({ left: 8, right: 12, top: 6, bottom: 6 })
        .onClick(() => this.onLikeClick(post));

        // 评论
        Row() {
          Image(IconConstants.CHAT)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextSecondary());
          Text(post.commentCount.toString())
            .fontSize(13)
            .fontColor(this.getTextSecondary())
            .margin({ left: 4 });
        }
        .padding({ left: 8, right: 12, top: 6, bottom: 6 })
        .onClick(() => this.onCommentClick(post));

        // 分享
        Row() {
          Image(IconConstants.SHARE)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextSecondary());
          Text('分享')
            .fontSize(13)
            .fontColor(this.getTextSecondary())
            .margin({ left: 4 });
        }
        .padding({ left: 8, right: 8, top: 6, bottom: 6 })
        .onClick(() => this.onShareClick(post));

        Blank();

        // 自己的动态可删除
        if (post.mine) {
          Row({ space: 4 }) {
            Image(IconConstants.DELETE)
              .width(14)
              .height(14)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextTertiary());
            Text('删除')
              .fontSize(12)
              .fontColor(this.getTextTertiary());
          }
          .padding({ left: 8, right: 4, top: 6, bottom: 6 })
          .onClick(() => this.onDeleteClick(post));
        }
      }
      .width('100%')
      .margin({ top: 12 });
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .margin({ bottom: 12 });
  }

  // MARK: - 加载状态
  @Builder
  LoadingState() {
    Column({ space: 8 }) {
      LoadingProgress()
        .width(32)
        .height(32)
        .color(ColorConstants.PRIMARY);

      Text('加载中...')
        .fontSize(13)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 60 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(this.isSearchActive() ? IconConstants.SEARCH : IconConstants.NEWS)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary());

      Text(this.emptyTitle())
        .fontSize(14)
        .fontColor(this.getTextTertiary());

      Text(this.emptyHint())
        .fontSize(12)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 右下角悬浮发布按钮
  @Builder
  PublishFab() {
    Row() {
      Image(IconConstants.EDIT)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
        .fillColor('#FFFFFF');
    }
    .width(this.FAB_SIZE)
    .height(this.FAB_SIZE)
    .borderRadius(this.FAB_SIZE / 2)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(ColorConstants.PRIMARY)
    .shadow({
      radius: 10,
      color: this.isDarkMode ? 'rgba(0, 0, 0, 0.45)' : 'rgba(10, 89, 247, 0.30)',
      offsetX: 0,
      offsetY: 4
    })
    .margin({ right: 20, bottom: this.fabBottom() })
    .onClick(() => this.onPublishClick());
  }

  /** 动态列表：常规浏览与搜索结果共用（底部留白避开悬浮发布按钮） */
  @Builder
  PostListArea() {
    if (this.isLoading && this.posts.length === 0) {
      this.LoadingState();
    } else {
      Scroll() {
        Column() {
          if (this.posts.length === 0) {
            this.EmptyState();
          } else {
            ForEach(this.posts, (post: PostItem) => {
              this.PostCard(post);
            }, (post: PostItem) => this.postKey(post))
          }
        }
        .width('100%')
        // 底部留白 = FAB 距底 + 直径 + 余量，同时让开悬浮按钮与底部 TabBar
        .padding({
          left: 16,
          right: 16,
          top: 12,
          bottom: this.listBottom()
        });
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top);
    }
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Column() {
        this.NavBar();

        if (this.isSearching) {
          // 搜索态：有关键词看结果，无关键词看「最近搜索」——帖子列表整体让位
          if (this.isSearchActive()) {
            this.PostListArea();
          } else {
            this.SearchHistoryPanel();
          }
        } else {
          // 常规浏览：话题快捷筛选 + 动态列表
          Column() {
            this.TopicTabs();
          }
          .width('100%')
          .padding({ top: 12, bottom: 12 });

          Divider()
            .color(this.getDividerColor())
            .strokeWidth(0.5);

          this.PostListArea();
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage());

      // 右下角悬浮发布按钮（搜索态隐藏，避免压在搜索面板上）
      if (!this.isSearching) {
        this.PublishFab();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
