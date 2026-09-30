import router from '@ohos.router';
import { ApiError } from '@campus/common';
import { AvatarUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { IconConstants } from '@campus/common';
import { Logger } from '@campus/common';
import { PostApi, PostCreateRequest } from '@campus/common';

/**
 * 发布动态页
 *
 * 内容 + 话题（选填，由用户自由填写，最多 12 字）+ 配图（选填，最多 3 张）。
 * 配图在提交时才逐张上传，避免用户中途放弃产生孤儿文件。
 */
@Component
export struct PublishPostPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('postRefreshTick') refreshTick: number = 0;
  @State content: string = '';
  @State topic: string = '';
  /** 是否匿名发布：开启后其他人看不到姓名与头像（管理员后台仍可追溯） */
  @State anonymous: boolean = false;
  /** 本地预览 uri（相册 uri），提交时才上传换取后端相对地址 */
  @State imageUris: string[] = [];
  @State isSubmitting: boolean = false;

  private readonly MAX_CONTENT: number = 500;
  private readonly MAX_IMAGES: number = 3;
  /** 话题最长字符数（由用户自由填写，不再提供固定选项） */
  private readonly MAX_TOPIC: number = 12;
  /** 配图缩略图/添加框边长（固定尺寸，避免 layoutWeight 独占整行被撑成大块） */
  private readonly THUMB_SIZE: number = 80;

  // MARK: - 颜色辅助方法
  private getTextPrimary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_PRIMARY : ColorConstants.TEXT_PRIMARY;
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

  // MARK: - 交互
  private onPickImage(): void {
    if (this.imageUris.length >= this.MAX_IMAGES) {
      CommonUtil.showToast('最多上传 ' + this.MAX_IMAGES + ' 张图片');
      return;
    }
    AvatarUtil.pickImage().then((uri: string) => {
      if (uri.length === 0) {
        // 用户取消属正常流程，不提示
        return;
      }
      const next: string[] = [];
      for (let i = 0; i < this.imageUris.length; i++) {
        next.push(this.imageUris[i]);
      }
      next.push(uri);
      this.imageUris = next;
    });
  }

  private removeImage(index: number): void {
    const next: string[] = [];
    for (let i = 0; i < this.imageUris.length; i++) {
      if (i !== index) {
        next.push(this.imageUris[i]);
      }
    }
    this.imageUris = next;
  }

  /**
   * 话题归一化：去掉首尾空白与用户可能输入的前导 `#` / `＃`。
   * 广场页的话题快捷筛选走的是等值匹配（topic = '校园生活'），
   * 若把 `#校园生活` 原样入库，该动态在对应话题下就筛不出来，故在此统一清洗。
   */
  private normalizeTopic(raw: string): string {
    let value = raw.trim();
    while (value.length > 0 && (value.startsWith('#') || value.startsWith('＃'))) {
      value = value.substring(1).trim();
    }
    return value;
  }

  private async onSubmit(): Promise<void> {
    if (this.isSubmitting) {
      return;
    }
    const content = this.content.trim();
    if (content.length === 0) {
      CommonUtil.showToast('请输入动态内容');
      return;
    }

    this.isSubmitting = true;
    try {
      // 1. 配图逐张上传，拿到后端相对地址
      const images: string[] = [];
      for (let i = 0; i < this.imageUris.length; i++) {
        const url = await PostApi.uploadImage(this.imageUris[i]);
        if (url && url.length > 0) {
          images.push(url);
        }
      }

      // 2. 提交动态（话题由用户自由填写，入库前去掉前导 #）
      const topicText = this.normalizeTopic(this.topic);
      const params: PostCreateRequest = {
        content: content,
        topic: topicText.length > 0 ? topicText : undefined,
        images: images.length > 0 ? images : undefined,
        anonymous: this.anonymous
      };
      await PostApi.publish(params);

      // 3. 通知广场页刷新（广场作为 Tab 子组件拿不到 onPageShow）
      AppStorage.setOrCreate('postRefreshTick', this.refreshTick + 1);

      CommonUtil.showToast('发布成功');
      Logger.info('动态发布成功');
      setTimeout(() => {
        router.back();
      }, 500);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('发布动态失败: ' + JSON.stringify(err));
      CommonUtil.showToast(err.message ? err.message : '发布失败，请稍后重试');
    } finally {
      this.isSubmitting = false;
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('发布动态')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Text(this.isSubmitting ? '发布中' : '发布')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.isSubmitting ? this.getTextTertiary() : ColorConstants.PRIMARY)
        .width(40)
        .textAlign(TextAlign.Center)
        .onClick(() => this.onSubmit());
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 内容输入
  @Builder
  ContentEditor() {
    Column() {
      TextArea({ placeholder: '分享你的校园生活…', text: this.content })
        .fontSize(15)
        .placeholderColor(this.getTextTertiary())
        .backgroundColor(ColorConstants.TRANSPARENT)
        .width('100%')
        .height(140)
        .maxLength(this.MAX_CONTENT)
        .onChange((val: string) => this.content = val);

      Text(this.content.length + '/' + this.MAX_CONTENT)
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .width('100%')
        .textAlign(TextAlign.End)
        .padding({ right: 12, bottom: 8 });
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .clip(true)
    .margin({ left: 16, right: 16, bottom: 12 });
  }

  // MARK: - 话题（用户自由填写，不再提供固定选项）
  @Builder
  TopicEditor() {
    Column() {
      Row() {
        Text('话题')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary());

        Text('（选填，无需输入 #）')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
      .width('100%')
      .padding({ left: 16, top: 14, bottom: 4 });

      Row() {
        TextInput({ placeholder: '如：校园生活、考研、食堂', text: this.topic })
          .placeholderColor(this.getTextTertiary())
          .fontSize(14)
          .fontColor(this.getTextPrimary())
          .backgroundColor(this.getBgSecondary())
          .padding({ left: 12, right: 12 })
          .height(40)
          .layoutWeight(1)
          .maxLength(this.MAX_TOPIC)
          .onChange((value: string) => this.topic = value);

        Text(this.topic.length.toString() + '/' + this.MAX_TOPIC.toString())
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .margin({ left: 10 });
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 14 });
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .clip(true)
    .margin({ left: 16, right: 16, bottom: 12 });
  }

  // MARK: - 匿名发布开关
  @Builder
  AnonymousSwitch() {
    Row() {
      Column() {
        Text('匿名发布')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary());

        Text('开启后其他人看不到你的姓名与头像')
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .margin({ top: 2 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Toggle({ type: ToggleType.Switch, isOn: this.anonymous })
        .selectedColor(ColorConstants.PRIMARY)
        .onChange((isOn: boolean) => {
          this.anonymous = isOn;
        });
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .margin({ left: 16, right: 16, bottom: 12 });
  }

  // MARK: - 配图
  @Builder
  ImagePicker() {
    Column() {
      Row() {
        Text('添加图片')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary());

        Text('（选填，最多 ' + this.MAX_IMAGES + ' 张）')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
      .width('100%')
      .padding({ left: 16, top: 14 });

      Row({ space: 8 }) {
        ForEach(this.imageUris, (uri: string, index: number) => {
          Stack({ alignContent: Alignment.TopEnd }) {
            Image(uri)
              .width('100%')
              .height('100%')
              .objectFit(ImageFit.Cover)
              .borderRadius(8);

            Image(IconConstants.CLOSE)
              .width(18)
              .height(18)
              .objectFit(ImageFit.Contain)
              .fillColor('#FFFFFF')
              .padding(3)
              .backgroundColor('rgba(0, 0, 0, 0.45)')
              .borderRadius(9)
              .margin({ top: 4, right: 4 })
              .onClick(() => this.removeImage(index));
          }
          .width(this.THUMB_SIZE)
          .height(this.THUMB_SIZE);
        }, (uri: string, index: number) => uri + index.toString())

        if (this.imageUris.length < this.MAX_IMAGES) {
          Column({ space: 4 }) {
            Image(IconConstants.CAMERA)
              .width(22)
              .height(22)
              .objectFit(ImageFit.Contain)
              .fillColor(this.getTextTertiary());

            Text('添加')
              .fontSize(11)
              .fontColor(this.getTextTertiary());
          }
          .width(this.THUMB_SIZE)
          .height(this.THUMB_SIZE)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(this.getBgSecondary())
          .borderRadius(8)
          .border({ width: 1, color: this.getTextTertiary(), style: BorderStyle.Dashed })
          .onClick(() => this.onPickImage());
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 10, bottom: 14 });
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .clip(true)
    .margin({ left: 16, right: 16, bottom: 12 });
  }

  // MARK: - 提示
  @Builder
  TipText() {
    Text('发布后校园内可见，请勿发布违法违规或他人隐私内容')
      .fontSize(12)
      .fontColor(this.getTextTertiary())
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 12 });
  }

  build() {
    Column() {
      this.NavBar();

      Scroll() {
        Column() {
          this.ContentEditor();
          this.TopicEditor();
          this.AnonymousSwitch();
          this.ImagePicker();
          this.TipText();

          Button(this.isSubmitting ? '发布中...' : '确认发布')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor(this.isSubmitting ? ColorConstants.TEXT_TERTIARY : ColorConstants.PRIMARY)
            .borderRadius(12)
            .margin({ left: 16, right: 16 })
            .enabled(!this.isSubmitting)
            .onClick(() => this.onSubmit());
        }
        .width('100%')
        .padding({ top: 12, bottom: 24 });
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
