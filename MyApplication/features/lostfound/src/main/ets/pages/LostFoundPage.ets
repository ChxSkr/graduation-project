import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { LostFoundViewModel, Category } from '../viewmodel/LostFoundViewModel';
import { Logger } from '@campus/common';
import { LostFoundItem, ItemType } from '@campus/common';

/**
 * 失物招领列表页
 * 支持寻物/招领切换、分类筛选、关键词搜索
 */
@Component
export struct LostFoundPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State viewModel: LostFoundViewModel = new LostFoundViewModel();
  @State searchInput: string = '';

  aboutToAppear(): void {
    this.viewModel.loadItems();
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

  // MARK: - 交互方法
  private onTypeChange(type: ItemType): void {
    if (this.viewModel.currentType !== type) {
      this.viewModel.setType(type);
    }
  }

  private onCategoryChange(cat: Category): void {
    if (this.viewModel.currentCategory !== cat.id) {
      this.viewModel.setCategory(cat.id);
    }
  }

  private onSearchInput(val: string): void {
    this.searchInput = val;
  }

  private onSearchConfirm(): void {
    this.viewModel.setSearchKeyword(this.searchInput);
  }

  private onItemClick(item: LostFoundItem): void {
    router.pushUrl({
      url: 'pages/lostfound/LostFoundDetailPage',
      params: { id: item.id }
    }).catch((e: Object) => {
      Logger.error('跳转详情页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private onPublishClick(): void {
    router.pushUrl({ url: 'pages/lostfound/PublishPage' }).catch((e: Object) => {
      Logger.error('跳转发布页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // MARK: - 类型标签颜色
  private getTypeLabelColor(item: LostFoundItem): string {
    if (item.status === 'completed') {
      return ColorConstants.TEXT_TERTIARY;
    }
    return item.type === 'lost' ? ColorConstants.IOS_RED : ColorConstants.IOS_GREEN;
  }

  private getTypeLabelText(item: LostFoundItem): string {
    if (item.status === 'completed') {
      return '已完成';
    }
    return item.type === 'lost' ? '寻物' : '招领';
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('失物招领')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Image(IconConstants.SEARCH)
        .width(40)
        .height(40)
        .padding(10)
        .objectFit(ImageFit.Contain)
        .onClick(() => {
          this.onSearchConfirm();
        });
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 分段控件
  @Builder
  SegmentedControl() {
    Row() {
      // 寻物启事
      Column() {
        Text('寻物启事')
          .fontSize(14)
          .fontWeight(this.viewModel.currentType === 'lost' ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.viewModel.currentType === 'lost' ? ColorConstants.PRIMARY : this.getTextSecondary())
      }
      .layoutWeight(1)
      .height(36)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.viewModel.currentType === 'lost' ? ColorConstants.BG_CARD : ColorConstants.TRANSPARENT)
      .borderRadius(18)
      .onClick(() => this.onTypeChange('lost'));

      // 招领启事
      Column() {
        Text('招领启事')
          .fontSize(14)
          .fontWeight(this.viewModel.currentType === 'found' ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.viewModel.currentType === 'found' ? ColorConstants.PRIMARY : this.getTextSecondary())
      }
      .layoutWeight(1)
      .height(36)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.viewModel.currentType === 'found' ? ColorConstants.BG_CARD : ColorConstants.TRANSPARENT)
      .borderRadius(18)
      .onClick(() => this.onTypeChange('found'));
    }
    .width('100%')
    .height(40)
    .padding({ left: 2, right: 2 })
    .backgroundColor(ColorConstants.BG_SECONDARY)
    .borderRadius(20)
    .clip(true);
  }

  // MARK: - 分类标签
  @Builder
  CategoryTabs() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.viewModel.categories, (cat: Category) => {
          Text(cat.name)
            .fontSize(13)
            .fontWeight(this.viewModel.currentCategory === cat.id ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.viewModel.currentCategory === cat.id ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.viewModel.currentCategory === cat.id ? ColorConstants.PRIMARY : this.getBgCard())
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .borderRadius(16)
            .onClick(() => this.onCategoryChange(cat));
        }, (cat: Category) => cat.id)
      }
      .padding({ left: 16, right: 16 });
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .align(Alignment.Start);
  }

  // MARK: - 搜索框
  @Builder
  SearchBox() {
    Row() {
      Image(IconConstants.SEARCH)
        .width(14)
        .height(14)
        .objectFit(ImageFit.Contain)
        .margin({ right: 8 });

      TextInput({ placeholder: '搜索标题、描述、地点', text: this.searchInput })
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

  // MARK: - 列表项卡片
  @Builder
  ItemCard(item: LostFoundItem) {
    Column() {
      // 顶部：类型标签 + 状态 + 标题
      Row() {
        Text(this.getTypeLabelText(item))
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor(this.getTypeLabelColor(item))
          .borderRadius(10)
          .margin({ right: 8 });

        Text(item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1);
      }
      .width('100%');

      // 描述
      Text(item.description)
        .fontSize(13)
        .fontColor(this.getTextSecondary())
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .margin({ top: 8 });

      // 底部：地点 + 时间
      Row() {
        Row({ space: 4 }) {
          Image(IconConstants.LOCATION)
            .width(12)
            .height(12)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary());

          Text(item.location)
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1);
        }
        .layoutWeight(1)
        .alignItems(VerticalAlign.Center);

        Text(item.publishTime)
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
      .width('100%')
      .margin({ top: 8 });
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .onClick(() => this.onItemClick(item));
  }

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.EMPTY)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text('暂无相关记录')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 底部发布按钮
  @Builder
  PublishButton() {
    Row() {
      Text('＋ 发布')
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
    .onClick(() => this.onPublishClick());
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        this.NavBar();

        // 顶部筛选区域
        Column({ space: 12 }) {
          this.SegmentedControl();
          this.CategoryTabs();
          this.SearchBox();
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 });

        // 分隔线
        Divider()
          .color(this.getDividerColor())
          .strokeWidth(0.5);

        // 列表区域
        if (this.viewModel.isLoading) {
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
        } else {
          Scroll() {
            Column({ space: 12 }) {
              if (this.viewModel.getFilteredItems().length === 0) {
                this.EmptyState();
              } else {
                ForEach(this.viewModel.getFilteredItems(), (item: LostFoundItem) => {
                  this.ItemCard(item);
                }, (item: LostFoundItem) => item.id);
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 12, bottom: 96 });
          }
          .scrollable(ScrollDirection.Vertical)
          .scrollBar(BarState.Off)
          .layoutWeight(1)
          .align(Alignment.Top);
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage());

      // 底部胶囊发布按钮
      Row() {
        this.PublishButton();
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
