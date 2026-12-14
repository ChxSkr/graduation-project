import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { LostFoundApi } from '@campus/common';
import { Logger } from '@campus/common';
import { LostFoundItem } from '@campus/common';

/**
 * 失物招领详情页
 * 展示条目详情，支持联系发布者与标记为已完成
 */
@Component
export struct LostFoundDetailPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State detail: LostFoundItem | null = null;
  @State isLoading: boolean = true;
  @State isCompleting: boolean = false;
  @State itemId: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params && params.id) {
      this.itemId = params.id;
      this.loadDetail(params.id);
    } else {
      this.isLoading = false;
      CommonUtil.showToast('参数错误');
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

  private getDividerColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER;
  }

  // MARK: - 数据加载
  private async loadDetail(id: string): Promise<void> {
    this.isLoading = true;
    try {
      const idNum = Number(id);
      if (Number.isNaN(idNum)) {
        CommonUtil.showToast('参数错误');
        return;
      }
      this.detail = await LostFoundApi.detail(idNum);
      Logger.info('详情加载成功: ' + id);
    } catch (e) {
      Logger.error('详情加载失败: ' + JSON.stringify(e));
      CommonUtil.showToast('加载失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  // MARK: - 操作
  private onContactClick(): void {
    if (!this.detail) {
      return;
    }
    const role = this.detail.type === 'lost' ? '失主' : '拾获者';
    CommonUtil.showToast('联系' + role + '：' + this.detail.contact);
  }

  private async onCompleteClick(): Promise<void> {
    if (!this.detail || this.isCompleting) {
      return;
    }
    this.isCompleting = true;
    try {
      const idNum = Number(this.detail.id);
      if (Number.isNaN(idNum)) {
        CommonUtil.showToast('参数错误');
        return;
      }
      const updated = await LostFoundApi.complete(idNum);
      this.detail = updated;
      CommonUtil.showToast('已标记为已完成');
      Logger.info('标记完成成功: ' + this.detail.id);
    } catch (e) {
      Logger.error('标记完成失败: ' + JSON.stringify(e));
      CommonUtil.showToast('操作失败，请稍后重试');
    } finally {
      this.isCompleting = false;
    }
  }

  // MARK: - 标签辅助
  private getTypeLabelText(): string {
    if (!this.detail) {
      return '';
    }
    return this.detail.type === 'lost' ? '寻物' : '招领';
  }

  private getTypeLabelColor(): string {
    if (!this.detail) {
      return ColorConstants.TEXT_TERTIARY;
    }
    return this.detail.type === 'lost' ? ColorConstants.IOS_RED : ColorConstants.IOS_GREEN;
  }

  private getStatusText(): string {
    if (!this.detail) {
      return '';
    }
    return this.detail.status === 'completed' ? '已完成' : '进行中';
  }

  private getStatusColor(): string {
    if (!this.detail) {
      return ColorConstants.TEXT_TERTIARY;
    }
    return this.detail.status === 'completed' ? ColorConstants.IOS_GREEN : ColorConstants.IOS_ORANGE;
  }

  private getContactButtonText(): string {
    if (!this.detail) {
      return '联系';
    }
    return this.detail.type === 'lost' ? '联系失主' : '联系拾获者';
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('详情')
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

  // MARK: - 信息行
  @Builder
  InfoRow(icon: ResourceStr, label: string, value: string) {
    Row() {
      Image(icon)
        .width(24)
        .height(24)
        .padding(4.5)
        .objectFit(ImageFit.Contain);

      Text(label)
        .fontSize(14)
        .fontColor(this.getTextSecondary())
        .width(72);

      Text(value)
        .fontSize(14)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1);
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 });
  }

  // MARK: - 图片区域
  @Builder
  ImageSection() {
    if (this.detail && this.detail.images && this.detail.images.length > 0) {
      Column() {
        Text('图片信息')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextSecondary())
          .width('100%')
          .padding({ left: 16, bottom: 8 });

        Grid() {
          ForEach(this.detail.images, (uri: string, index: number) => {
            GridItem() {
              Image(uri)
                .width('100%')
                .aspectRatio(1)
                .objectFit(ImageFit.Cover)
                .borderRadius(8);
            }
          }, (uri: string, index: number) => uri + index.toString())
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsGap(8)
        .columnsGap(8)
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 12 });
      }
      .width('100%')
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .clip(true)
      .margin({ bottom: 12 });
    }
  }

  // MARK: - 加载状态
  @Builder
  LoadingState() {
    Column({ space: 8 }) {
      LoadingProgress()
        .width(36)
        .height(36)
        .color(ColorConstants.PRIMARY);
      Text('加载中...')
        .fontSize(13)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80 });
  }

  // MARK: - 底部操作栏
  @Builder
  BottomActionBar() {
    Row({ space: 12 }) {
      // 联系按钮
      Button(this.getContactButtonText())
        .layoutWeight(1)
        .height(46)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(ColorConstants.PRIMARY)
        .backgroundColor(this.getBgCard())
        .borderRadius(12)
        .onClick(() => this.onContactClick());

      // 标记为已完成按钮
      Button(this.isCompleting ? '处理中...' : '标记为已完成')
        .layoutWeight(1)
        .height(46)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor(this.detail && this.detail.status === 'completed'
          ? ColorConstants.TEXT_TERTIARY
          : ColorConstants.PRIMARY)
        .borderRadius(12)
        .enabled(this.detail ? this.detail.status !== 'completed' : false)
        .onClick(() => this.onCompleteClick());
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(this.getBgCard())
    .border({ width: { top: 0.5 }, color: { top: this.getDividerColor() } });
  }

  build() {
    Column() {
      this.NavBar();

      if (this.isLoading) {
        this.LoadingState();
      } else if (this.detail) {
        Scroll() {
          Column() {
            // 标题与标签卡片
            Column() {
              // 标签行
              Row({ space: 8 }) {
                Text(this.getTypeLabelText())
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#FFFFFF')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor(this.getTypeLabelColor())
                  .borderRadius(10);

                Text(this.getStatusText())
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#FFFFFF')
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor(this.getStatusColor())
                  .borderRadius(10);
              }
              .width('100%');

              // 标题
              Text(this.detail.title)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.getTextPrimary())
                .width('100%')
                .margin({ top: 12 });

              // 描述
              Text(this.detail.description)
                .fontSize(14)
                .fontColor(this.getTextSecondary())
                .width('100%')
                .lineHeight(22)
                .margin({ top: 12 });
            }
            .width('100%')
            .padding(16)
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .margin({ bottom: 12 });

            // 图片区域
            this.ImageSection();

            // 详细信息卡片
            Column() {
              this.InfoRow(IconConstants.LOCATION, '地点', this.detail.location);
              Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });
              this.InfoRow(IconConstants.CLOCK, '时间', this.detail.time);
              Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });
              this.InfoRow(IconConstants.PHONE, '联系方式', this.detail.contact);
              Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });
              this.InfoRow(IconConstants.TAG, '分类', this.detail.category);
              Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });
              this.InfoRow(IconConstants.CALENDAR, '发布时间', this.detail.publishTime);
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .clip(true)
            .margin({ bottom: 12 });
          }
          .padding({ left: 16, right: 16, top: 12, bottom: 16 });
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);

        // 底部操作栏
        this.BottomActionBar();
      } else {
        Column({ space: 8 }) {
          Image(IconConstants.QUESTION)
            .width(48)
            .height(48)
            .objectFit(ImageFit.Contain);
          Text('未找到该记录')
            .fontSize(14)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .padding({ top: 80 });
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
