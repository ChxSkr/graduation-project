import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { NewsApi, PageParams } from '@campus/common';
import { Logger } from '@campus/common';
import { NewsItem, NewsCategory } from '@campus/common';
import { ApiPageResult } from '@campus/common';
import { IconConstants } from '@campus/common';
import { ActivityList } from '../components/ActivityList';

/**
 * 校园资讯页面（Tab 页）
 * 校园资讯与校园活动合并展示：顶部「资讯 / 活动」分段切换
 * 资讯分段：资讯列表，支持分类筛选、关键词搜索、下拉刷新与上拉加载更多
 * 活动分段：校园活动列表，按分类筛选
 */
@Component
export struct NewsPage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @State newsList: NewsItem[] = [];
  @State categories: NewsCategory[] = [];
  @State currentCategory: string = 'all';
  @State isLoading: boolean = false;
  @State searchKeyword: string = '';
  @State searchInput: string = '';
  // 当前展示分段：news 资讯 / activity 活动
  @State currentSegment: string = 'news';
  // 分页相关状态
  @State isRefreshing: boolean = false;
  @State isLoadingMore: boolean = false;
  @State hasMore: boolean = true;
  private currentPage: number = 1;
  private readonly pageSize: number = 10;

  aboutToAppear(): void {
    this.loadCategories();
    this.loadNews();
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
  private async loadCategories(): Promise<void> {
    try {
      const list = await NewsApi.categories();
      // 在分类列表头部插入"全部"选项
      this.categories = [{ id: 'all', name: '全部' }, ...list];
      Logger.info('资讯分类加载完成，共 ' + this.categories.length + ' 个');
    } catch (e) {
      Logger.error('加载资讯分类失败: ' + JSON.stringify(e));
      // 失败时至少保留"全部"
      this.categories = [{ id: 'all', name: '全部' }];
    }
  }

  private async loadNews(): Promise<void> {
    this.isLoading = true;
    this.currentPage = 1;
    this.hasMore = true;
    try {
      const params: PageParams = {
        current: this.currentPage,
        size: this.pageSize,
        categoryCode: this.currentCategory !== 'all' ? this.currentCategory : undefined,
        keyword: this.searchKeyword.trim() || undefined
      };
      const page: ApiPageResult<NewsItem> = await NewsApi.page(params);
      this.newsList = page.records || [];
      this.hasMore = page.current < page.pages;
      Logger.info('资讯列表加载完成，共 ' + this.newsList.length + ' 条');
    } catch (e) {
      Logger.error('加载资讯列表失败: ' + JSON.stringify(e));
      this.newsList = [];
    } finally {
      this.isLoading = false;
    }
  }

  private async refreshNews(): Promise<void> {
    this.isRefreshing = true;
    await this.loadNews();
    this.isRefreshing = false;
  }

  private async loadMore(): Promise<void> {
    if (this.isLoadingMore || !this.hasMore || this.isLoading) {
      return;
    }
    this.isLoadingMore = true;
    try {
      const next = this.currentPage + 1;
      const params: PageParams = {
        current: next,
        size: this.pageSize,
        categoryCode: this.currentCategory !== 'all' ? this.currentCategory : undefined,
        keyword: this.searchKeyword.trim() || undefined
      };
      const page: ApiPageResult<NewsItem> = await NewsApi.page(params);
      const records = page.records || [];
      this.newsList = this.newsList.concat(records);
      this.currentPage = next;
      this.hasMore = page.current < page.pages;
    } catch (e) {
      Logger.error('加载更多资讯失败: ' + JSON.stringify(e));
    } finally {
      this.isLoadingMore = false;
    }
  }

  // MARK: - 交互方法
  private onSegmentChange(segment: string): void {
    if (this.currentSegment !== segment) {
      this.currentSegment = segment;
    }
  }

  private onCategoryChange(catId: string): void {
    if (this.currentCategory !== catId) {
      this.currentCategory = catId;
      this.loadNews();
    }
  }

  private onSearchInput(val: string): void {
    this.searchInput = val;
  }

  private onSearchConfirm(): void {
    this.searchKeyword = this.searchInput;
    this.loadNews();
  }

  private onNewsClick(item: NewsItem): void {
    router.pushUrl({
      url: 'pages/news/NewsDetailPage',
      params: { id: item.id }
    }).catch((e: Object) => {
      Logger.error('跳转资讯详情页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // 获取分类名称
  private getCategoryName(catId: string): string {
    const cat = this.categories.find(c => c.id === catId);
    return cat ? cat.name : catId;
  }

  // MARK: - 顶部标题与分段切换
  @Builder
  HeaderSection() {
    Row() {
      Text('校园资讯')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1);

      // 「资讯 / 活动」分段切换器
      Row() {
        Text('资讯')
          .fontSize(13)
          .fontWeight(this.currentSegment === 'news' ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.currentSegment === 'news' ? ColorConstants.PRIMARY : this.getTextSecondary())
          .textAlign(TextAlign.Center)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.currentSegment === 'news' ? this.getBgCard() : ColorConstants.TRANSPARENT)
          .borderRadius(14)
          .onClick(() => this.onSegmentChange('news'));

        Text('活动')
          .fontSize(13)
          .fontWeight(this.currentSegment === 'activity' ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.currentSegment === 'activity' ? ColorConstants.PRIMARY : this.getTextSecondary())
          .textAlign(TextAlign.Center)
          .height(28)
          .layoutWeight(1)
          .backgroundColor(this.currentSegment === 'activity' ? this.getBgCard() : ColorConstants.TRANSPARENT)
          .borderRadius(14)
          .onClick(() => this.onSegmentChange('activity'));
      }
      .width(132)
      .height(32)
      .padding(2)
      .borderRadius(16)
      .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY);
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 });
  }

  // MARK: - 搜索框（仅资讯分段）
  @Builder
  SearchBar() {
    Column() {
      Row() {
        Image(IconConstants.SEARCH)
          .width(14)
          .height(14)
          .objectFit(ImageFit.Contain)
          .margin({ right: 8 });

        TextInput({ placeholder: '搜索资讯标题、内容', text: this.searchInput })
          .fontSize(14)
          .placeholderColor(this.getTextTertiary())
          .backgroundColor(ColorConstants.TRANSPARENT)
          .layoutWeight(1)
          .onChange((val: string) => this.onSearchInput(val))
          .onSubmit(() => this.onSearchConfirm());
      }
      .width('100%')
      .height(40)
      .padding({ left: 12, right: 12 })
      .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
      .borderRadius(20);
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
    .margin({ top: 12 });
  }

  // MARK: - 分类标签横向滚动
  @Builder
  CategoryTabs() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.categories, (cat: NewsCategory) => {
          Text(cat.name)
            .fontSize(13)
            .fontWeight(this.currentCategory === cat.id ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.currentCategory === cat.id ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.currentCategory === cat.id ? ColorConstants.PRIMARY : this.getBgCard())
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .borderRadius(16)
            .onClick(() => this.onCategoryChange(cat.id));
        }, (cat: NewsCategory) => cat.id)
      }
      .padding({ left: 16, right: 16 });
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .padding({ top: 4, bottom: 8 })
    .align(Alignment.Start);
  }

  // MARK: - 资讯列表项卡片
  @Builder
  NewsCard(item: NewsItem) {
    Column({ space: 8 }) {
      // 标题
      Text(item.title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .lineHeight(22);

      // 摘要
      Text(item.summary)
        .fontSize(13)
        .fontColor(this.getTextSecondary())
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .lineHeight(19);

      // 底部：分类标签 + 发布时间 + 阅读量
      Row() {
        // 分类标签
        Text(this.getCategoryName(item.category))
          .fontSize(11)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 8, right: 8, top: 2, bottom: 2 })
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .borderRadius(8)
          .margin({ right: 8 });

        // 发布时间
        Text(item.publishTime.substring(0, 10))
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .layoutWeight(1);

        // 阅读量
        Row({ space: 4 }) {
          Image(IconConstants.VIEW)
            .width(12)
            .height(12)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary());

          Text(item.views.toString())
            .fontSize(12)
            .fontColor(this.getTextTertiary());
        }
        .alignItems(VerticalAlign.Center);
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .onClick(() => this.onNewsClick(item));
  }

  // MARK: - 加载中状态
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
    .padding({ top: 60 });
  }

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.EMPTY)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);
      Text('暂无资讯')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 加载更多底部
  @Builder
  LoadMoreFooter() {
    Row() {
      if (this.isLoadingMore) {
        LoadingProgress()
          .width(20)
          .height(20)
          .color(this.getTextTertiary())
          .margin({ right: 8 });
        Text('加载中...')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      } else if (!this.hasMore) {
        Text('— 已加载全部 —')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      } else {
        Text('上拉加载更多')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
    }
    .width('100%')
    .height(48)
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Column() {
      // 顶部标题与搜索
      this.HeaderSection();

      if (this.currentSegment === 'news') {
        // 搜索框（仅资讯分段）
        this.SearchBar();

        // 分类标签
        this.CategoryTabs();

        // 分隔线
        Divider()
          .color(this.getDividerColor())
          .strokeWidth(0.5);

        // 列表区域（下拉刷新 + 上拉加载更多）
        if (this.isLoading && this.newsList.length === 0) {
          this.LoadingState();
        } else {
          Refresh({ refreshing: $$this.isRefreshing }) {
            List({ space: 12 }) {
              if (this.newsList.length === 0) {
                ListItem() {
                  this.EmptyState();
                }
              } else {
                ForEach(this.newsList, (item: NewsItem) => {
                  ListItem() {
                    this.NewsCard(item);
                  }
                }, (item: NewsItem) => item.id)
              }
              // 底部加载状态
              ListItem() {
                this.LoadMoreFooter();
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 108 })
            .scrollBar(BarState.Off)
            .onReachEnd(() => this.loadMore());
          }
          .onRefreshing(() => this.refreshNews())
          .layoutWeight(1);
        }
      } else {
        // 校园活动列表（与资讯合并展示）
        ActivityList()
          .layoutWeight(1);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
    .padding({ top: this.statusBarHeight });
  }
}
