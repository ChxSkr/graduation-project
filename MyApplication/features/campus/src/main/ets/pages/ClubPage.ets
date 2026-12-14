import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { Logger } from '@campus/common';
import { DebounceUtil } from '@campus/common';
import { ClubApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { ClubVO } from '@campus/common';

/**
 * 社团列表页
 * 支持关键词搜索与分类筛选，数据来自后端 /api/clubs（仅已成立社团）。
 * 点击卡片进入社团详情，右下角可发起「创建社团」申请。
 *
 * 布局约定：
 * - 分类标签用固定分类（与创建社团页的分类选项一致）；横向 Scroll 必须限定高度，
 *   否则其交叉轴会抢占剩余空间，把列表整体挤到页面中部。
 * - 列表用 List 渲染（天然顶对齐，不会出现内容垂直居中）。
 * - 仅「首次加载」显示整页 loading；搜索、切分类时保留当前列表，避免闪烁与滚动位置丢失。
 */
@Component
export struct ClubPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State clubs: ClubVO[] = [];
  @State currentCategory: string = '全部';
  @State keyword: string = '';
  @State loading: boolean = true;
  @State errorMsg: string = '';

  /** 是否已完成首次加载：仅首次显示整页 loading，后续搜索保留列表 */
  private hasLoaded: boolean = false;

  /** 固定分类，与创建社团页的分类选项保持一致 */
  private readonly categories: string[] = ['全部', '学术科技', '文化艺术', '体育健身', '公益服务', '创新创业'];

  aboutToAppear(): void {
    this.loadClubs();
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

  // MARK: - 数据加载
  private async loadClubs(): Promise<void> {
    // 仅首次加载占位；后续搜索/切分类保留列表，避免整块闪烁与滚动位置重置
    if (!this.hasLoaded) {
      this.loading = true;
    }
    this.errorMsg = '';
    try {
      const category = this.currentCategory === '全部' ? undefined : this.currentCategory;
      this.clubs = await ClubApi.list(this.keyword, category);
    } catch (e) {
      const err = e as ApiError;
      this.errorMsg = err.message || '加载失败，请稍后重试';
      this.clubs = [];
      Logger.error('ClubPage: 加载社团列表失败 ' + JSON.stringify(e));
    } finally {
      this.loading = false;
      this.hasLoaded = true;
    }
  }

  // MARK: - 交互方法
  private onKeywordChange(val: string): void {
    this.keyword = val;
    DebounceUtil.debounce('clubSearch', () => {
      this.loadClubs();
    }, 300);
  }

  private onCategoryChange(cat: string): void {
    if (this.currentCategory === cat) {
      return;
    }
    this.currentCategory = cat;
    this.loadClubs();
  }

  private onClubClick(club: ClubVO): void {
    router.pushUrl({
      url: 'pages/club/ClubDetailPage',
      params: { clubId: String(club.id) }
    }).catch((e: Object) => {
      Logger.error('跳转社团详情失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onCreateClick(): void {
    router.pushUrl({ url: 'pages/club/ClubCreatePage' }).catch((e: Object) => {
      Logger.error('跳转创建社团页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('社团列表')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      // 占位，保证标题居中；搜索入口统一放在下方搜索框内
      Blank().width(40);
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 搜索框
  @Builder
  SearchBox() {
    Row() {
      Image(IconConstants.SEARCH)
        .width(14)
        .height(14)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
        .margin({ right: 8 });

      TextInput({ placeholder: '搜索社团名称', text: this.keyword })
        .fontSize(14)
        .placeholderColor(this.getTextTertiary())
        .backgroundColor(ColorConstants.TRANSPARENT)
        .layoutWeight(1)
        .onChange((val: string) => this.onKeywordChange(val))
        .onSubmit(() => this.loadClubs());
    }
    .width('100%')
    .height(40)
    .padding({ left: 12, right: 12 })
    .backgroundColor(this.getBgSecondary())
    .borderRadius(20);
  }

  // MARK: - 分类标签
  @Builder
  CategoryTabs() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.categories, (cat: string) => {
          Text(cat)
            .fontSize(13)
            .fontWeight(this.currentCategory === cat ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.currentCategory === cat ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.currentCategory === cat ? ColorConstants.PRIMARY : this.getBgCard())
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .borderRadius(16)
            .onClick(() => this.onCategoryChange(cat));
        }, (cat: string) => cat)
      }
      .height(32)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center);
    }
    // 必须限定高度：否则横向 Scroll 的交叉轴会抢占剩余空间，把列表挤到页面中部
    .height(32)
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .align(Alignment.Start);
  }

  // MARK: - 社团卡片
  @Builder
  ClubCard(club: ClubVO) {
    Row() {
      Column() {
        Image(IconConstants.CLUB)
          .width(30)
          .height(30)
          .objectFit(ImageFit.Contain)
          .fillColor(ColorConstants.PRIMARY);
      }
      .width(56)
      .height(56)
      .backgroundColor(this.getBgSecondary())
      .borderRadius(12)
      .justifyContent(FlexAlign.Center);

      Column() {
        Row() {
          Text(club.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1);

          if (club.category !== undefined && club.category !== '') {
            Text(club.category)
              .fontSize(11)
              .fontColor(ColorConstants.PRIMARY)
              .padding({ left: 8, right: 8, top: 3, bottom: 3 })
              .backgroundColor('rgba(10, 89, 247, 0.12)')
              .borderRadius(10)
              .margin({ left: 8 });
          }
        }
        .width('100%');

        Text(club.description !== undefined && club.description !== '' ? club.description : '暂无简介')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 6 });

        Row({ space: 12 }) {
          Row({ space: 4 }) {
            Image(IconConstants.CLUB)
              .width(12)
              .height(12)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextTertiary());

            Text((club.memberCount ?? 0) + ' 人')
              .fontSize(12)
              .fontColor(this.getTextTertiary())
              .maxLines(1);
          }
          .alignItems(VerticalAlign.Center);

          // 指导教师姓名长度不可控，占满剩余宽度并按需省略，避免撑破卡片
          Row({ space: 4 }) {
            Image(IconConstants.TEACHER)
              .width(12)
              .height(12)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextTertiary());

            Text(club.teacherName !== undefined && club.teacherName !== '' ? club.teacherName : '待定')
              .fontSize(12)
              .fontColor(this.getTextTertiary())
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1);
          }
          .alignItems(VerticalAlign.Center)
          .layoutWeight(1);
        }
        .width('100%')
        .margin({ top: 6 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 });
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .onClick(() => this.onClubClick(club));
  }

  // MARK: - 加载态（占满剩余空间并居中）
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
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 空态（与加载态同一套定位，切换时不跳）
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.EMPTY)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text(this.errorMsg !== '' ? this.errorMsg : '暂无社团')
        .fontSize(14)
        .fontColor(this.getTextTertiary());

      if (this.errorMsg !== '') {
        Text('点击重试')
          .fontSize(13)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .onClick(() => this.loadClubs());
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 底部创建按钮
  @Builder
  CreateButton() {
    Row() {
      Text('＋ 创建社团')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF');
    }
    .padding({ left: 32, right: 32, top: 12, bottom: 12 })
    .backgroundColor(ColorConstants.PRIMARY)
    .borderRadius(24)
    .shadow({
      radius: 12,
      color: 'rgba(10, 89, 247, 0.35)',
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => this.onCreateClick());
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        this.NavBar();

        Column({ space: 12 }) {
          this.SearchBox();
          this.CategoryTabs();
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 });

        Divider()
          .color(this.getDividerColor())
          .strokeWidth(0.5);

        if (this.loading) {
          this.LoadingState();
        } else if (this.clubs.length === 0) {
          this.EmptyState();
        } else {
          List({ space: 12 }) {
            ForEach(this.clubs, (club: ClubVO) => {
              ListItem() {
                this.ClubCard(club);
              }
            }, (club: ClubVO) => String(club.id))
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 96 })
          .scrollBar(BarState.Off)
          .layoutWeight(1);
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage());

      Row() {
        this.CreateButton();
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ bottom: 24 });
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
