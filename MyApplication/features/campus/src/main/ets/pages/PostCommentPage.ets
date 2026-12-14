import router from '@ohos.router';
import { ApiError } from '@campus/common';
import { BackButton } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { IconConstants } from '@campus/common';
import { Logger } from '@campus/common';
import { PostApi, PostCommentCreateRequest, PostCommentItem } from '@campus/common';

/**
 * 动态评论页
 *
 * 路由参数：postId（动态ID）、nickname（动态作者昵称，用于标题）
 * 评论提交成功后自增 postRefreshTick，广场页评论数随之刷新。
 */
@Component
export struct PostCommentPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('postRefreshTick') refreshTick: number = 0;
  @State comments: PostCommentItem[] = [];
  @State input: string = '';
  @State isLoading: boolean = false;
  @State isSubmitting: boolean = false;

  private postId: number = 0;
  private authorName: string = '';
  private readonly MAX_COMMENT: number = 200;

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params) {
      const rawId = params.postId;
      this.postId = rawId ? Number(rawId) : 0;
      this.authorName = params.nickname ? params.nickname : '';
      if (this.postId <= 0) {
        CommonUtil.showToast('动态不存在');
        router.back();
        return;
      }
    }
    this.loadComments();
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

  // MARK: - 数据
  private async loadComments(): Promise<void> {
    this.isLoading = true;
    try {
      this.comments = await PostApi.listComments(this.postId);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('加载评论失败: ' + JSON.stringify(err));
      CommonUtil.showToast(err.message ? err.message : '评论加载失败');
    } finally {
      this.isLoading = false;
    }
  }

  private async onSubmitComment(): Promise<void> {
    if (this.isSubmitting) {
      return;
    }
    const content = this.input.trim();
    if (content.length === 0) {
      CommonUtil.showToast('请输入评论内容');
      return;
    }

    this.isSubmitting = true;
    try {
      const params: PostCommentCreateRequest = { content: content };
      const created = await PostApi.addComment(this.postId, params);

      const next: PostCommentItem[] = [];
      for (let i = 0; i < this.comments.length; i++) {
        next.push(this.comments[i]);
      }
      next.push(created);
      this.comments = next;
      this.input = '';

      // 通知广场页刷新评论数
      AppStorage.setOrCreate('postRefreshTick', this.refreshTick + 1);
      CommonUtil.showToast('评论成功');
    } catch (e) {
      const err = e as ApiError;
      Logger.error('发表评论失败: ' + JSON.stringify(err));
      CommonUtil.showToast(err.message ? err.message : '评论失败，请稍后重试');
    } finally {
      this.isSubmitting = false;
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text(this.authorName.length > 0 ? this.authorName + ' 的动态' : '评论')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      // 占位，保证标题居中
      Text('')
        .width(40)
        .height(40);
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 评论项
  @Builder
  CommentItem(item: PostCommentItem) {
    Row() {
      if (item.avatar.length > 0) {
        Image(item.avatar)
          .width(36)
          .height(36)
          .objectFit(ImageFit.Cover)
          .borderRadius(18)
          .backgroundColor(this.getBgSecondary());
      } else {
        Image(IconConstants.PERSON)
          .width(36)
          .height(36)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary())
          .padding(8)
          .backgroundColor(this.getBgSecondary())
          .borderRadius(18);
      }

      Column() {
        Row() {
          Text(item.nickname.length > 0 ? item.nickname : '校园用户')
            .fontSize(13)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1);

          if (item.mine) {
            Text('我')
              .fontSize(10)
              .fontColor(ColorConstants.PRIMARY)
              .padding({ left: 6, right: 6, top: 1, bottom: 1 })
              .backgroundColor('rgba(10, 89, 247, 0.12)')
              .borderRadius(8);
          }
        }
        .width('100%');

        Text(item.content)
          .fontSize(14)
          .fontColor(this.getTextPrimary())
          .lineHeight(20)
          .width('100%')
          .margin({ top: 4 });

        Text(item.createTime.length > 0 ? item.createTime.substring(5, 16) : '')
          .fontSize(11)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .margin({ top: 4 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 10 });
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ top: 14, bottom: 14 });
  }

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.CHAT)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary());

      Text('还没有评论，来抢沙发吧')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 底部输入栏
  @Builder
  InputBar() {
    Row() {
      TextInput({ placeholder: '说点什么…', text: this.input })
        .fontSize(14)
        .placeholderColor(this.getTextTertiary())
        .backgroundColor(this.getBgSecondary())
        .borderRadius(20)
        .height(40)
        .layoutWeight(1)
        .maxLength(this.MAX_COMMENT)
        .onChange((val: string) => this.input = val)
        .onSubmit(() => this.onSubmitComment());

      Text(this.isSubmitting ? '发送中' : '发送')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.isSubmitting ? this.getTextTertiary() : ColorConstants.PRIMARY)
        .padding({ left: 12, right: 4 })
        .onClick(() => this.onSubmitComment());
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 })
    .backgroundColor(this.getBgCard());
  }

  build() {
    Column() {
      this.NavBar();

      Divider()
        .color(this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER)
        .strokeWidth(0.5);

      if (this.isLoading && this.comments.length === 0) {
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
      } else {
        Scroll() {
          Column() {
            if (this.comments.length === 0) {
              this.EmptyState();
            } else {
              ForEach(this.comments, (item: PostCommentItem) => {
                this.CommentItem(item);
              }, (item: PostCommentItem) => item.id)
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16 });
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);
      }

      this.InputBar();
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
