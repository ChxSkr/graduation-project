import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { Logger } from '@campus/common';
import { ClubApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { ClubDetailVO } from '@campus/common';

/**
 * 社团详情页
 * 展示社团简介、社长、指导教师与成员数；底部按钮按当前用户的成员状态联动：
 * 未加入-可申请加入 / 待社长审核-置灰 / 已加入-可退出社团。
 */
@Component
export struct ClubDetailPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State clubId: number = 0;
  @State detail: ClubDetailVO | null = null;
  @State loading: boolean = true;
  @State submitting: boolean = false;
  @State errorMsg: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params) {
      this.clubId = params.clubId ? Number(params.clubId) : 0;
    }
    this.loadDetail();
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

  // MARK: - 数据加载
  private async loadDetail(): Promise<void> {
    if (this.clubId <= 0) {
      this.errorMsg = '社团参数缺失';
      this.loading = false;
      return;
    }
    this.loading = true;
    this.errorMsg = '';
    try {
      this.detail = await ClubApi.detail(this.clubId);
    } catch (e) {
      const err = e as ApiError;
      this.errorMsg = err.message || '加载失败，请稍后重试';
      this.detail = null;
      Logger.error('ClubDetailPage: 加载社团详情失败 ' + JSON.stringify(e));
    } finally {
      this.loading = false;
    }
  }

  // MARK: - 加入 / 退出
  private onApplyJoin(): void {
    if (this.submitting) {
      return;
    }
    AlertDialog.show({
      title: '申请加入',
      message: '提交后需等待社长审核，确定申请加入该社团吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确认申请',
        action: () => this.doApplyJoin()
      }
    });
  }

  private async doApplyJoin(): Promise<void> {
    this.submitting = true;
    try {
      await ClubApi.applyJoin(this.clubId);
      CommonUtil.showToast('加入申请已提交，请等待社长审核');
      await this.loadDetail();
    } catch (e) {
      const err = e as ApiError;
      CommonUtil.showToast(err.message || '提交失败，请稍后重试');
      Logger.error('ClubDetailPage: 提交加入申请失败 ' + JSON.stringify(e));
    } finally {
      this.submitting = false;
    }
  }

  private onLeave(): void {
    if (this.submitting) {
      return;
    }
    AlertDialog.show({
      title: '退出社团',
      message: '退出后需重新提交加入申请，确定退出该社团吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确认退出',
        fontColor: ColorConstants.IOS_RED,
        action: () => this.doLeave()
      }
    });
  }

  private async doLeave(): Promise<void> {
    this.submitting = true;
    try {
      await ClubApi.leave(this.clubId);
      CommonUtil.showToast('已退出该社团');
      await this.loadDetail();
    } catch (e) {
      const err = e as ApiError;
      CommonUtil.showToast(err.message || '操作失败，请稍后重试');
      Logger.error('ClubDetailPage: 退出社团失败 ' + JSON.stringify(e));
    } finally {
      this.submitting = false;
    }
  }

  // MARK: - 底部按钮文案与可用性
  private buttonText(): string {
    const status = this.detail ? this.detail.joinedStatus : undefined;
    if (status === 'pending') {
      return '待社长审核';
    }
    if (status === 'approved') {
      return '已加入';
    }
    return '申请加入';
  }

  private buttonEnabled(): boolean {
    const status = this.detail ? this.detail.joinedStatus : undefined;
    return status !== 'pending' && status !== 'approved';
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('社团详情')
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
  InfoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor(this.getTextSecondary())
        .width(72);

      Text(value)
        .fontSize(13)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1);
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Center);
  }

  // MARK: - 状态占位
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

  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.EMPTY)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text(this.errorMsg !== '' ? this.errorMsg : '社团不存在')
        .fontSize(14)
        .fontColor(this.getTextTertiary());

      if (this.errorMsg !== '') {
        Text('点击重试')
          .fontSize(13)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .onClick(() => this.loadDetail());
      }
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 内容区
  @Builder
  Content(detail: ClubDetailVO) {
    Scroll() {
      Column({ space: 12 }) {
        // 头部：图标 + 名称 + 分类
        Row() {
          Column() {
            Image(IconConstants.CLUB)
              .width(36)
              .height(36)
              .objectFit(ImageFit.Contain)
              .fillColor(ColorConstants.PRIMARY);
          }
          .width(64)
          .height(64)
          .backgroundColor(this.getBgSecondary())
          .borderRadius(12)
          .justifyContent(FlexAlign.Center);

          Column() {
            Text(detail.name)
              .fontSize(18)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary())
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%');

            Text((detail.category !== undefined && detail.category !== '' ? detail.category : '未分类')
              + ' · ' + (detail.memberCount ?? 0) + ' 人')
              .fontSize(12)
              .fontColor(this.getTextSecondary())
              .margin({ top: 6 });
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 12 });
        }
        .width('100%')
        .padding(16)
        .backgroundColor(this.getBgCard())
        .borderRadius(12);

        // 基本信息
        Column() {
          this.InfoRow('社长', detail.presidentName !== undefined && detail.presidentName !== ''
            ? detail.presidentName : '待定');
          this.InfoRow('指导教师', detail.teacherName !== undefined && detail.teacherName !== ''
            ? detail.teacherName : '待定');
          this.InfoRow('成员数', String(detail.memberCount ?? 0));
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        .backgroundColor(this.getBgCard())
        .borderRadius(12);

        // 社团简介
        Column() {
          Text('社团简介')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .width('100%');

          Text(detail.description !== undefined && detail.description !== '' ? detail.description : '暂无简介')
            .fontSize(13)
            .fontColor(this.getTextSecondary())
            .lineHeight(20)
            .width('100%')
            .margin({ top: 8 });
        }
        .width('100%')
        .padding(16)
        .backgroundColor(this.getBgCard())
        .borderRadius(12)
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 24 });
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .layoutWeight(1)
    .align(Alignment.Top);
  }

  // MARK: - 底部操作区
  @Builder
  BottomBar() {
    Column() {
      Row() {
        Text(this.submitting ? '提交中...' : this.buttonText())
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF');
      }
      .width('100%')
      .height(46)
      .justifyContent(FlexAlign.Center)
      .backgroundColor(this.buttonEnabled() ? ColorConstants.PRIMARY : ColorConstants.TEXT_TERTIARY)
      .borderRadius(23)
      .onClick(() => {
        if (this.buttonEnabled()) {
          this.onApplyJoin();
        }
      });

      if (this.detail !== null && this.detail.joinedStatus === 'approved') {
        Text(this.submitting ? '' : '退出社团')
          .fontSize(13)
          .fontColor(ColorConstants.IOS_RED)
          .padding({ top: 12 })
          .onClick(() => this.onLeave());
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 24 })
    .backgroundColor(this.getBgCard());
  }

  build() {
    Column() {
      this.NavBar();

      if (this.loading) {
        this.LoadingState();
      } else if (this.detail === null) {
        this.EmptyState();
      } else {
        this.Content(this.detail);
        this.BottomBar();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
