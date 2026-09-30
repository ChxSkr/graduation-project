import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { LostFoundApi } from '@campus/common';
import { LostFoundViewModel } from '../viewmodel/LostFoundViewModel';
import { Logger } from '@campus/common';
import { LostFoundItem } from '@campus/common';

/** 类型选项接口 */
interface TypeOption {
  id: string;
  name: string;
}

/**
 * 我的发布页
 * 展示当前用户发布的失物招领条目，支持按类型筛选与删除
 */
@Component
export struct MyPublishPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State viewModel: LostFoundViewModel = new LostFoundViewModel();
  @State deletingId: string = '';

  // 类型筛选选项
  private typeOptions: TypeOption[] = [
    { id: 'all', name: '全部' },
    { id: 'lost', name: '寻物' },
    { id: 'found', name: '招领' }
  ];

  aboutToAppear(): void {
    this.viewModel.loadMyItems();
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
  private onTypeChange(typeId: string): void {
    if (this.viewModel.myType !== typeId) {
      this.viewModel.setMyType(typeId);
    }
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

  private async onDeleteClick(item: LostFoundItem): Promise<void> {
    if (this.deletingId === item.id) {
      return;
    }
    this.deletingId = item.id;
    try {
      const idNum = Number(item.id);
      if (Number.isNaN(idNum)) {
        CommonUtil.showToast('参数错误');
        return;
      }
      await LostFoundApi.remove(idNum);
      // 从内存列表移除
      const index = this.viewModel.myItemList.findIndex(i => i.id === item.id);
      if (index > -1) {
        this.viewModel.myItemList.splice(index, 1);
      }
      CommonUtil.showToast('删除成功');
      Logger.info('删除成功: ' + item.id);
    } catch (e) {
      Logger.error('删除失败: ' + JSON.stringify(e));
      CommonUtil.showToast('删除失败，请稍后重试');
    } finally {
      this.deletingId = '';
    }
  }

  // MARK: - 标签辅助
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

  private getStatusText(item: LostFoundItem): string {
    return item.status === 'completed' ? '已完成' : '进行中';
  }

  private getStatusColor(item: LostFoundItem): string {
    return item.status === 'completed' ? ColorConstants.IOS_GREEN : ColorConstants.IOS_ORANGE;
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('我的发布')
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

  // MARK: - 三段式类型筛选
  @Builder
  TypeFilter() {
    Row() {
      ForEach(this.typeOptions, (opt: TypeOption) => {
        Column() {
          Text(opt.name)
            .fontSize(14)
            .fontWeight(this.viewModel.myType === opt.id ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.viewModel.myType === opt.id ? ColorConstants.PRIMARY : this.getTextSecondary());
        }
        .layoutWeight(1)
        .height(36)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.viewModel.myType === opt.id ? this.getBgCard() : ColorConstants.TRANSPARENT)
        .borderRadius(18)
        .onClick(() => this.onTypeChange(opt.id));
      }, (opt: TypeOption) => opt.id);
    }
    .width('100%')
    .height(40)
    .padding({ left: 2, right: 2 })
    .backgroundColor(ColorConstants.BG_SECONDARY)
    .borderRadius(20)
    .clip(true);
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

        // 状态标签
        Text(this.getStatusText(item))
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getStatusColor(item))
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .borderRadius(10);
      }
      .width('100%');

      // 底部：发布时间 + 删除按钮
      Row() {
        Text('发布于 ' + item.publishTime)
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .layoutWeight(1);

        Text(this.deletingId === item.id ? '删除中...' : '删除')
          .fontSize(13)
          .fontColor(this.deletingId === item.id ? this.getTextTertiary() : ColorConstants.IOS_RED)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .onClick(() => this.onDeleteClick(item));
      }
      .width('100%')
      .margin({ top: 10 });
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
      Image(IconConstants.EXAM)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text('暂无发布记录')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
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
    .padding({ top: 60 });
  }

  build() {
    Column() {
      this.NavBar();

      // 筛选区
      Column() {
        this.TypeFilter();
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 });

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5);

      // 列表区
      if (this.viewModel.isMyLoading) {
        this.LoadingState();
      } else if (this.viewModel.myItemList.length === 0) {
        this.EmptyState();
      } else {
        List({ space: 12 }) {
          ForEach(this.viewModel.myItemList, (item: LostFoundItem) => {
            ListItem() {
              this.ItemCard(item);
            }
            .swipeAction({
              end: {
                builder: () => {
                  this.DeleteAction(item);
                }
              }
            });
          }, (item: LostFoundItem) => item.id);
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .scrollBar(BarState.Off);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }

  // MARK: - 滑动删除按钮
  @Builder
  DeleteAction(item: LostFoundItem) {
    Row() {
      Text(this.deletingId === item.id ? '删除中' : '删除')
        .fontSize(15)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Medium);
    }
    .width(80)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor(ColorConstants.IOS_RED)
    .borderRadius(12)
    .onClick(() => this.onDeleteClick(item));
  }
}
