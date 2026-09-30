import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CardApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { CardInfo, ConsumptionRecord } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 充值页面
 * 余额展示 + 预设金额 / 自定义金额 + 充值渠道 + 确认充值 + 最近充值记录
 */
@Component
export struct RechargePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State cardInfo: CardInfo | null = null;
  @State selectedAmount: number = 100;
  @State customAmount: string = '';
  @State selectedChannel: number = 0; // 0:微信 1:支付宝 2:银行卡
  @State submitting: boolean = false;
  @State recentRecords: ConsumptionRecord[] = [];

  private presetAmounts: number[] = [50, 100, 200, 500];
  private channels: ChannelItem[] = [
    { name: '微信', icon: IconConstants.WECHAT },
    { name: '支付宝', icon: IconConstants.ALIPAY },
    { name: '银行卡', icon: IconConstants.CARD }
  ];

  aboutToAppear(): void {
    this.loadCardInfo();
    this.loadRecentRecords();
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
  private async loadCardInfo(): Promise<void> {
    try {
      this.cardInfo = await CardApi.getInfo();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('RechargePage loadCardInfo failed: ' + (err?.message ?? JSON.stringify(e)));
    }
  }

  private async loadRecentRecords(): Promise<void> {
    try {
      const all = await CardApi.listRecords('recharge');
      // 取最近 3 条
      this.recentRecords = all.slice(0, 3);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('RechargePage loadRecentRecords failed: ' + (err?.message ?? JSON.stringify(e)));
    }
  }

  // MARK: - 交互方法
  private onPresetAmount(amount: number): void {
    this.selectedAmount = amount;
    this.customAmount = '';
  }

  private onCustomAmountChange(val: string): void {
    this.customAmount = val;
    const num = parseInt(val, 10);
    if (!isNaN(num) && num > 0) {
      this.selectedAmount = num;
    }
  }

  private onChannelSelect(index: number): void {
    this.selectedChannel = index;
  }

  // MARK: - 确认充值
  private getChannelName(): string {
    return this.channels[this.selectedChannel].name;
  }

  private async doRecharge(): Promise<void> {
    if (this.selectedAmount <= 0) {
      CommonUtil.showToast('请输入有效充值金额');
      return;
    }
    if (this.submitting) {
      return;
    }
    this.submitting = true;
    try {
      this.cardInfo = await CardApi.recharge(this.selectedAmount, this.getChannelName(), '校园卡充值');
      CommonUtil.showToast('充值成功 ¥' + this.selectedAmount);
      Logger.info('Recharge success: ' + this.selectedAmount);
      // 返回上一页
      router.back();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('Recharge failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '充值失败，请重试');
    } finally {
      this.submitting = false;
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('充值')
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
    .backgroundColor(this.getBgPage());
  }

  // MARK: - 余额展示
  @Builder
  BalanceSection() {
    Row() {
      Column({ space: 4 }) {
        Text('当前余额')
          .fontSize(13)
          .fontColor('rgba(255, 255, 255, 0.9)');
        Row({ space: 4 }) {
          Text('¥')
            .fontSize(16)
            .fontColor('#FFFFFF');
          Text(this.cardInfo ? CommonUtil.formatMoney(this.cardInfo.balance) : '--.--')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF');
        }
        .alignItems(VerticalAlign.Bottom);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Image(IconConstants.CARD)
        .width(40)
        .height(40)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White);
    }
    .width('100%')
    .padding(20)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [
        [ColorConstants.PRIMARY_GRADIENT_START, 0],
        [ColorConstants.PRIMARY_GRADIENT_END, 1]
      ]
    })
    .borderRadius(16)
    .shadow({
      radius: 16,
      color: 'rgba(10, 89, 247, 0.25)',
      offsetX: 0,
      offsetY: 6
    });
  }

  // MARK: - 金额选择
  @Builder
  AmountSection() {
    Column({ space: 0 }) {
      Text('充值金额')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 12 });

      // 预设金额 2x2 网格
      Grid() {
        ForEach(this.presetAmounts, (amount: number) => {
          GridItem() {
            Column() {
              Text('¥' + amount)
                .fontSize(20)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.selectedAmount === amount && this.customAmount.length === 0
                  ? '#FFFFFF'
                  : this.getTextPrimary());
            }
            .width('100%')
            .height(56)
            .justifyContent(FlexAlign.Center)
            .backgroundColor(this.selectedAmount === amount && this.customAmount.length === 0
              ? ColorConstants.PRIMARY
              : (this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY))
            .borderRadius(12);
          }
          .onClick(() => this.onPresetAmount(amount));
        }, (amount: number) => amount.toString())
      }
      .columnsTemplate('1fr 1fr')
      .columnsGap(12)
      .rowsGap(12)
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 12 });

      // 自定义金额
      Column({ space: 6 }) {
        Text('自定义金额')
          .fontSize(13)
          .fontColor(this.getTextSecondary());
        Row() {
          Text('¥')
            .fontSize(16)
            .fontColor(this.getTextSecondary())
            .margin({ right: 6 });
          TextInput({ placeholder: '请输入金额', text: this.customAmount })
            .fontSize(15)
            .placeholderColor(this.getTextTertiary())
            .fontColor(this.getTextPrimary())
            .type(InputType.Number)
            .backgroundColor(ColorConstants.TRANSPARENT)
            .layoutWeight(1)
            .onChange((val: string) => this.onCustomAmountChange(val));
        }
        .width('100%')
        .height(48)
        .padding({ left: 14, right: 14 })
        .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
        .borderRadius(12);
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 16 });
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .shadow({
      radius: 12,
      color: 'rgba(20, 40, 90, 0.08)',
      offsetX: 0,
      offsetY: 4
    });
  }

  // MARK: - 充值渠道
  @Builder
  ChannelSection() {
    Column({ space: 0 }) {
      Text('充值渠道')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 10 });

      ForEach(this.channels, (channel: ChannelItem, index: number) => {
        Row() {
          Image(channel.icon)
            .width(22)
            .height(22)
            .objectFit(ImageFit.Contain)
            .margin({ right: 12 });
          Text(channel.name)
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .layoutWeight(1);
          // 单选指示器
          Row() {
            if (this.selectedChannel === index) {
              Row()
                .width(16)
                .height(16)
                .borderRadius(8)
                .backgroundColor(ColorConstants.PRIMARY);
            }
          }
          .width(20)
          .height(20)
          .borderRadius(10)
          .border({ width: 1.5, color: this.selectedChannel === index ? ColorConstants.PRIMARY : this.getDividerColor() })
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center);
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .onClick(() => this.onChannelSelect(index));

        if (index < this.channels.length - 1) {
          Divider()
            .color(this.getDividerColor())
            .strokeWidth(0.5)
            .margin({ left: 50 });
        }
      }, (channel: ChannelItem) => channel.name)
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .shadow({
      radius: 12,
      color: 'rgba(20, 40, 90, 0.08)',
      offsetX: 0,
      offsetY: 4
    });
  }

  // MARK: - 确认按钮
  @Builder
  ConfirmButton() {
    Button(this.submitting ? '充值中...' : '确认充值 ¥' + this.selectedAmount)
      .type(ButtonType.Capsule)
      .width('100%')
      .height(50)
      .fontSize(16)
      .fontWeight(FontWeight.Medium)
      .fontColor('#FFFFFF')
      .backgroundColor(ColorConstants.PRIMARY)
      .enabled(!this.submitting && this.selectedAmount > 0)
      .margin({ top: 4 })
      .onClick(() => this.doRecharge());
  }

  // MARK: - 最近充值记录
  @Builder
  RecentRecordsSection() {
    Column({ space: 0 }) {
      Text('最近充值记录')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 10 });

      if (this.recentRecords.length === 0) {
        Text('暂无充值记录')
          .fontSize(13)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 20, bottom: 20 });
      } else {
        ForEach(this.recentRecords, (record: ConsumptionRecord, index: number) => {
          Row() {
            Column({ space: 2 }) {
              Text(record.location || '充值')
                .fontSize(14)
                .fontColor(this.getTextPrimary())
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis });
              Text(record.time)
                .fontSize(11)
                .fontColor(this.getTextTertiary());
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1);

            Text('+' + CommonUtil.formatMoney(record.amount))
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(ColorConstants.IOS_GREEN);
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 10, bottom: 10 });

          if (index < this.recentRecords.length - 1) {
            Divider()
              .color(this.getDividerColor())
              .strokeWidth(0.5)
              .margin({ left: 16, right: 16 });
          }
        }, (record: ConsumptionRecord) => record.id)
      }
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .shadow({
      radius: 12,
      color: 'rgba(20, 40, 90, 0.08)',
      offsetX: 0,
      offsetY: 4
    });
  }

  build() {
    Column() {
      this.NavBar();

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5);

      Scroll() {
        Column({ space: 14 }) {
          this.BalanceSection();
          this.AmountSection();
          this.ChannelSection();
          this.ConfirmButton();
          this.RecentRecordsSection();
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 24 });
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

/**
 * 充值渠道项（内部类型）
 */
interface ChannelItem {
  name: string;
  icon: ResourceStr;
}
