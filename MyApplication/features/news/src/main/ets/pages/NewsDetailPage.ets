import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { NewsApi } from '@campus/common';
import { Logger } from '@campus/common';
import { NewsItem } from '@campus/common';
import { IconConstants } from '@campus/common';

/**
 * 资讯详情页
 * 展示文章详情，支持点赞、评论、收藏、分享
 */
@Component
export struct NewsDetailPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State detail: NewsItem | null = null;
  @State isLoading: boolean = true;
  @State newsId: string = '';
  // 互动状态
  @State isLiked: boolean = false;
  @State isFavorited: boolean = false;
  @State likeCount: number = 0;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params && params.id) {
      this.newsId = params.id;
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
      this.detail = await NewsApi.detail(Number(id));
      Logger.info('资讯详情加载完成: ' + id);
    } catch (e) {
      Logger.error('加载资讯详情失败: ' + JSON.stringify(e));
      CommonUtil.showToast('加载失败，请稍后重试');
    } finally {
      this.isLoading = false;
    }
  }

  // MARK: - 交互方法
  private onLikeClick(): void {
    this.isLiked = !this.isLiked;
    this.likeCount += this.isLiked ? 1 : -1;
    CommonUtil.showToast(this.isLiked ? '已点赞' : '取消点赞');
  }

  private onCommentClick(): void {
    CommonUtil.showToast('评论功能开发中');
  }

  private onFavoriteClick(): void {
    this.isFavorited = !this.isFavorited;
    CommonUtil.showToast(this.isFavorited ? '已收藏' : '取消收藏');
  }

  private onShareClick(): void {
    CommonUtil.showToast('分享功能开发中');
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('资讯详情')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Row() {
        Image(IconConstants.SHARE)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain);
      }
      .width(40)
      .height(40)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onShareClick());
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 文章头部信息
  @Builder
  ArticleHeader(item: NewsItem) {
    Column({ space: 10 }) {
      // 标题
      Text(item.title)
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .lineHeight(30);

      // 作者信息
      Row() {
        Row({ space: 4 }) {
          Image(IconConstants.EDIT)
            .width(13)
            .height(13)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextSecondary());

          Text(item.author)
            .fontSize(13)
            .fontColor(this.getTextSecondary());
        }
        .alignItems(VerticalAlign.Center);

        Text('·')
          .fontSize(13)
          .fontColor(this.getTextTertiary())
          .margin({ left: 6, right: 6 });

        Text(item.publishTime)
          .fontSize(13)
          .fontColor(this.getTextTertiary())
          .layoutWeight(1);

        Row({ space: 4 }) {
          Image(IconConstants.VIEW)
            .width(13)
            .height(13)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary());

          Text(item.views.toString())
            .fontSize(13)
            .fontColor(this.getTextTertiary());
        }
        .alignItems(VerticalAlign.Center);
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 文章正文
  @Builder
  ArticleContent(item: NewsItem) {
    Column() {
      Text(item.content)
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .lineHeight(26)
        .width('100%');
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .margin({ top: 8 });
  }

  // MARK: - 加载中状态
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
    .padding({ top: 120 });
  }

  // MARK: - 错误状态
  @Builder
  ErrorState() {
    Column({ space: 12 }) {
      Image(IconConstants.SAD)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);
      Text('加载失败')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 120 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 底部互动栏
  @Builder
  InteractionBar() {
    Row() {
      // 点赞
      Column({ space: 4 }) {
        Image(this.isLiked ? IconConstants.HEART_FILL : IconConstants.HEART)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(this.isLiked ? ColorConstants.IOS_RED : this.getTextSecondary());
        Text(this.likeCount > 0 ? this.likeCount.toString() : '点赞')
          .fontSize(11)
          .fontColor(this.isLiked ? ColorConstants.IOS_RED : this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onLikeClick());

      // 分隔线
      Column()
        .width(0.5)
        .height(24)
        .backgroundColor(this.getDividerColor());

      // 评论
      Column({ space: 4 }) {
        Image(IconConstants.CHAT)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextSecondary());
        Text('评论')
          .fontSize(11)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onCommentClick());

      // 分隔线
      Column()
        .width(0.5)
        .height(24)
        .backgroundColor(this.getDividerColor());

      // 收藏
      Column({ space: 4 }) {
        Image(this.isFavorited ? IconConstants.STAR_FILL : IconConstants.STAR)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(this.isFavorited ? ColorConstants.IOS_ORANGE : this.getTextSecondary());
        Text('收藏')
          .fontSize(11)
          .fontColor(this.isFavorited ? ColorConstants.IOS_ORANGE : this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onFavoriteClick());

      // 分隔线
      Column()
        .width(0.5)
        .height(24)
        .backgroundColor(this.getDividerColor());

      // 分享
      Column({ space: 4 }) {
        Image(IconConstants.SHARE)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextSecondary());
        Text('分享')
          .fontSize(11)
          .fontColor(this.getTextSecondary());
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .onClick(() => this.onShareClick());
    }
    .width('100%')
    .height(64)
    .backgroundColor(this.getBgCard());
  }

  build() {
    Column() {
      this.NavBar();

      // 内容区域
      if (this.isLoading) {
        this.LoadingState();
      } else if (this.detail) {
        Scroll() {
          Column() {
            this.ArticleHeader(this.detail as NewsItem);
            this.ArticleContent(this.detail as NewsItem);
          }
          .width('100%');
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);

        // 底部互动栏
        Divider()
          .color(this.getDividerColor())
          .strokeWidth(0.5);
        this.InteractionBar();
      } else {
        this.ErrorState();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
