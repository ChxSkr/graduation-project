import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CardApi, MonthlySummary } from '@campus/common';
import { PaymentApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { CardInfo } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 校园卡页面
 * 卡面、本月概览、支付方式（付款码）、快捷功能（余额预警/水电缴费），支持激活/挂失/解挂
 */
@Component
export struct CardPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State cardInfo: CardInfo | null = null;
  @State monthlyStats: MonthlySummary | null = null;
  @State loading: boolean = false;
  @State refreshing: boolean = false;
  @State toggling: boolean = false;
  @State activating: boolean = false;
  @State cardVisible: boolean = false;
  @State showFullCardNo: boolean = false;

  // 余额预警
  @State warnEnabled: boolean = false;
  @State warnThreshold: number = 50;
  @State warnCustomInput: string = '';
  @State showWarnSetting: boolean = false;

  // 付款码
  @State showPayCode: boolean = false;
  @State payCodeValue: string = '';

  // 水电缴费
  @State showBillPay: boolean = false;
  @State payTypeIndex: number = 0;
  @State payAmount: number = 100;
  @State payCustomAmount: string = '';
  @State paying: boolean = false;

  private readonly warnPresets: number[] = [10, 20, 50, 100];
  private readonly payAmounts: number[] = [50, 100, 200];
  private readonly payTypes: PayTypeItem[] = [
    { name: '水费', icon: IconConstants.WATER, type: 'water' },
    { name: '电费', icon: IconConstants.ELECTRIC, type: 'electricity' }
  ];

  aboutToAppear(): void {
    this.loadWarnConfig();
    this.loadCardInfo();
    this.loadStats();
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
    this.loading = true;
    try {
      this.cardInfo = await CardApi.getInfo();
      // 卡面入场动画（缩放 + 淡入）
      animateTo({ duration: 420, curve: Curve.EaseOut }, () => {
        this.cardVisible = true;
      });
      Logger.info('CardPage card info loaded');
    } catch (e) {
      const err = e as ApiError;
      Logger.error('CardPage loadCardInfo failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '加载卡信息失败');
    } finally {
      this.loading = false;
    }
  }

  // 本月消费概览（单独加载，失败不影响页面主体）
  private async loadStats(): Promise<void> {
    try {
      const list = await CardApi.monthlySummary();
      this.monthlyStats = list && list.length > 0 ? list[0] : null;
      Logger.info('CardPage monthly summary loaded');
    } catch (e) {
      Logger.error('CardPage loadStats failed: ' + JSON.stringify(e));
      this.monthlyStats = null;
    }
  }

  // 下拉刷新
  private async refresh(): Promise<void> {
    this.refreshing = true;
    try {
      this.cardInfo = null;
      await this.loadCardInfo();
      await this.loadStats();
    } finally {
      this.refreshing = false;
    }
  }

  // MARK: - 余额预警
  private loadWarnConfig(): void {
    this.warnEnabled = PreferencesUtil.getBoolean(PrefKeys.CARD_WARN_ENABLED, false);
    this.warnThreshold = PreferencesUtil.getNumber(PrefKeys.CARD_WARN_THRESHOLD, 50);
  }

  private isLowBalance(): boolean {
    if (!this.cardInfo || !this.warnEnabled) return false;
    return this.cardInfo.balance < this.warnThreshold;
  }

  private saveWarnConfig(): void {
    PreferencesUtil.putBoolean(PrefKeys.CARD_WARN_ENABLED, this.warnEnabled);
    PreferencesUtil.putNumber(PrefKeys.CARD_WARN_THRESHOLD, this.warnThreshold);
    CommonUtil.showToast('余额预警设置已保存');
    this.showWarnSetting = false;
  }

  // MARK: - 付款码
  private openPayCode(): void {
    if (!this.cardInfo) return;
    this.payCodeValue = 'CAMPUS-PAY|' + this.cardInfo.cardNo + '|' + Date.now();
    this.showPayCode = true;
  }

  // MARK: - 水电缴费
  private getPayTypeName(): string {
    return this.payTypes[this.payTypeIndex].name;
  }

  private getPayTypeCode(): string {
    return this.payTypes[this.payTypeIndex].type;
  }

  private getPeriod(): string {
    const now = new Date();
    const m = now.getMonth() + 1;
    return now.getFullYear() + '-' + (m < 10 ? '0' + m : String(m));
  }

  private async doBillPay(): Promise<void> {
    if (this.paying || this.payAmount <= 0) {
      return;
    }
    this.paying = true;
    try {
      const created = await PaymentApi.create(
        this.getPayTypeCode(),
        this.getPayTypeName(),
        this.payAmount,
        this.getPeriod()
      );
      await PaymentApi.complete(created.id);
      CommonUtil.showToast(this.getPayTypeName() + '缴费成功');
      Logger.info('Bill pay success: ' + created.id);
      this.showBillPay = false;
      this.payCustomAmount = '';
      await this.loadCardInfo();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('Bill pay failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '缴费失败');
    } finally {
      this.paying = false;
    }
  }

  // MARK: - 挂失 / 解挂
  private confirmToggleLost(): void {
    if (!this.cardInfo) {
      return;
    }
    const isLost = this.cardInfo.status === 'lost';
    AlertDialog.show({
      title: isLost ? '解除挂失' : '挂失校园卡',
      message: isLost
        ? '确定要解除挂失吗？解挂后卡片即可正常使用。'
        : '挂失后卡片将暂停充值、消费等操作，确定要挂失吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: isLost ? '解除挂失' : '确认挂失',
        fontColor: isLost ? ColorConstants.IOS_GREEN : ColorConstants.IOS_RED,
        action: () => this.onToggleLost()
      }
    });
  }

  private async onToggleLost(): Promise<void> {
    if (this.toggling || !this.cardInfo) {
      return;
    }
    this.toggling = true;
    try {
      this.cardInfo = await CardApi.toggleLost();
      const isLost = this.cardInfo.status === 'lost';
      CommonUtil.showToast(isLost ? '已挂失' : '已解挂');
      Logger.info('Toggle lost status: ' + this.cardInfo.status);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('CardPage toggleLost failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '操作失败');
    } finally {
      this.toggling = false;
    }
  }

  // MARK: - 激活
  private async onActivate(): Promise<void> {
    if (this.activating) {
      return;
    }
    this.activating = true;
    try {
      this.cardInfo = await CardApi.activate();
      CommonUtil.showToast('校园卡激活成功');
      Logger.info('Card activated: ' + this.cardInfo.status);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('CardPage activate failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '激活失败');
    } finally {
      this.activating = false;
    }
  }

  // MARK: - 跳转
  private goToRecharge(): void {
    router.pushUrl({ url: 'pages/card/RechargePage' }).catch((e: Object) => {
      Logger.error('跳转充值页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  private goToRecords(): void {
    router.pushUrl({ url: 'pages/card/RecordPage' }).catch((e: Object) => {
      Logger.error('跳转记录页失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // MARK: - 状态文案与颜色
  private getStatusText(): string {
    if (!this.cardInfo) return '未知';
    if (this.cardInfo.status === 'inactive') return '未激活';
    if (this.cardInfo.status === 'normal') return '正常';
    if (this.cardInfo.status === 'frozen') return '冻结';
    if (this.cardInfo.status === 'lost') return '已挂失';
    return '未知';
  }

  private getStatusColor(): string {
    if (!this.cardInfo) return 'rgba(255, 255, 255, 0.85)';
    if (this.cardInfo.status === 'inactive') return ColorConstants.IOS_ORANGE;
    if (this.cardInfo.status === 'normal') return ColorConstants.IOS_GREEN;
    if (this.cardInfo.status === 'lost') return ColorConstants.IOS_RED;
    return ColorConstants.IOS_ORANGE;
  }

  // MARK: - 卡号展示
  private getDisplayCardNo(): string {
    if (!this.cardInfo) return '**** **** **** ****';
    if (this.showFullCardNo) {
      return this.cardInfo.cardNo.replace(/(.{4})/g, '$1 ').trim();
    }
    return CommonUtil.maskCardNo(this.cardInfo.cardNo);
  }

  private toggleCardNo(): void {
    this.showFullCardNo = !this.showFullCardNo;
    CommonUtil.showToast(this.showFullCardNo ? '已显示完整卡号' : '已隐藏完整卡号');
  }

  // MARK: - 辅助文案
  private getMonthText(): string {
    if (!this.monthlyStats || !this.monthlyStats.month) return '本月';
    const parts = this.monthlyStats.month.split('-');
    return parts.length === 2 ? parts[0] + '年' + parts[1] + '月' : this.monthlyStats.month;
  }

  private getCreateDate(): string {
    if (!this.cardInfo || !this.cardInfo.createTime) return '--';
    return this.cardInfo.createTime.replace('T', ' ').substring(0, 10);
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('校园卡')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      // 挂失 / 解挂按钮（未激活时隐藏）
      if (this.cardInfo && this.cardInfo.status !== 'inactive') {
        Text(this.cardInfo.status === 'lost' ? '解挂' : '挂失')
          .fontSize(14)
          .fontColor(this.cardInfo.status === 'lost'
            ? ColorConstants.IOS_GREEN
            : ColorConstants.IOS_RED)
          .width(40)
          .height(44)
          .textAlign(TextAlign.Center)
          .onClick(() => this.confirmToggleLost());
      }
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgPage());
  }

  // MARK: - 卡面正面
  @Builder
  CardFront() {
    Stack() {
      // 装饰圆（营造银行卡质感）
      Column()
        .width(190)
        .height(190)
        .borderRadius(95)
        .backgroundColor('rgba(255, 255, 255, 0.09)')
        .position({ x: -70, y: -55 });
      Column()
        .width(120)
        .height(120)
        .borderRadius(60)
        .backgroundColor('rgba(255, 255, 255, 0.07)')
        .position({ x: -20, y: 135 });
      Column()
        .width(160)
        .height(160)
        .borderRadius(80)
        .backgroundColor('rgba(255, 255, 255, 0.06)')
        .position({ x: 235, y: -35 });

      Column({ space: 8 }) {
        // 品牌 + 状态徽章
        Row() {
          Row({ space: 6 }) {
            Image(IconConstants.GRADUATION)
              .width(14)
              .height(14)
              .objectFit(ImageFit.Contain)
              .fillColor(Color.White);
            Text('智慧校园卡')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('rgba(255, 255, 255, 0.95)');
          }
          Blank();
          Text(this.getStatusText())
            .fontSize(11)
            .fontColor('#FFFFFF')
            .padding({ left: 9, right: 9, top: 3, bottom: 3 })
            .backgroundColor(this.getStatusColor())
            .borderRadius(11);
        }
        .width('100%');

        // 余额
        Column({ space: 4 }) {
          Text('账户余额（元）')
            .fontSize(11)
            .fontColor('rgba(255, 255, 255, 0.7)');
          Row({ space: 6 }) {
            Text('¥')
              .fontSize(22)
              .fontColor('#FFFFFF');
            Text(this.cardInfo ? CommonUtil.formatMoney(this.cardInfo.balance) : '--.--')
              .fontSize(40)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF');
          }
          .alignItems(VerticalAlign.Bottom);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 10 });

        // 卡号（点击切换脱敏/完整显示）
        Text(this.getDisplayCardNo())
          .fontSize(16)
          .fontColor('rgba(255, 255, 255, 0.92)')
          .letterSpacing(1)
          .width('100%')
          .margin({ top: 14 });

        // 持卡人 + 开卡时间
        Row() {
          Column({ space: 3 }) {
            Text('持卡人')
              .fontSize(9)
              .fontColor('rgba(255, 255, 255, 0.55)');
            Text(this.cardInfo ? this.cardInfo.userName : '--')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#FFFFFF');
          }
          .alignItems(HorizontalAlign.Start);
          Blank();
          Column({ space: 3 }) {
            Text('开卡时间')
              .fontSize(9)
              .fontColor('rgba(255, 255, 255, 0.55)');
            Text(this.getCreateDate())
              .fontSize(12)
              .fontColor('rgba(255, 255, 255, 0.85)');
          }
          .alignItems(HorizontalAlign.End);
        }
        .width('100%')
        .margin({ top: 8 });
      }
      .width('100%')
      .padding(20);
    }
    .width('100%')
    .aspectRatio(1.62)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [
        [ColorConstants.PRIMARY_GRADIENT_START, 0],
        [ColorConstants.PRIMARY_GRADIENT_END, 1]
      ]
    })
    .borderRadius(18)
    .clip(true)
    .opacity(this.cardVisible ? 1 : 0)
    .scale({ x: this.cardVisible ? 1 : 0.94, y: this.cardVisible ? 1 : 0.94 })
    .shadow({
      radius: 20,
      color: 'rgba(10, 89, 247, 0.30)',
      offsetX: 0,
      offsetY: 8
    })
    .onClick(() => this.toggleCardNo());
  }

  // MARK: - 余额不足提醒横幅
  @Builder
  WarnBanner() {
    Row({ space: 10 }) {
      Image(IconConstants.WARNING)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .fillColor(ColorConstants.ORANGE_BRIGHT);
      Column({ space: 2 }) {
        Text('余额不足提醒')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorConstants.ORANGE_BRIGHT);
        Text('当前余额 ¥' + (this.cardInfo ? CommonUtil.formatMoney(this.cardInfo.balance) : '0.00')
          + '，已低于预警阈值 ¥' + CommonUtil.formatMoney(this.warnThreshold))
          .fontSize(11)
          .fontColor(this.getTextSecondary());
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);
      Text('设置')
        .fontSize(13)
        .fontColor(ColorConstants.IOS_BLUE)
        .onClick(() => { this.showWarnSetting = true; });
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 10, bottom: 10 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12);
  }

  // MARK: - 概览统计项
  @Builder
  StatItem(label: string, value: string, color: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(17)
        .fontWeight(FontWeight.Bold)
        .fontColor(color);
      Text(label)
        .fontSize(11)
        .fontColor(this.getTextSecondary());
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 本月概览
  @Builder
  StatsSection() {
    Column({ space: 0 }) {
      Row() {
        Text('本月概览')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Text(this.getMonthText())
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 4 });

      Row() {
        this.StatItem('本月充值',
          this.monthlyStats ? CommonUtil.formatMoney(this.monthlyStats.totalRecharge) : '0.00',
          ColorConstants.IOS_GREEN);
        Divider()
          .vertical(true)
          .height(30)
          .color(this.getDividerColor());
        this.StatItem('本月消费',
          this.monthlyStats ? CommonUtil.formatMoney(this.monthlyStats.totalConsume) : '0.00',
          ColorConstants.IOS_ORANGE);
        Divider()
          .vertical(true)
          .height(30)
          .color(this.getDividerColor());
        this.StatItem('账户余额',
          this.cardInfo ? CommonUtil.formatMoney(this.cardInfo.balance) : '0.00',
          ColorConstants.IOS_BLUE);
      }
      .width('100%')
      .padding({ top: 8, bottom: 16 });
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

  // MARK: - 支付方式项
  // 图标块统一「白底 + 淡描边」（与下方快捷功能保持一致），per-item 配色参数随之取消
  @Builder
  PaymentItem(icon: ResourceStr, name: string, desc: string, action: () => void) {
    Column({ space: 6 }) {
      Stack() {
        Image(icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain);
      }
      .width(50)
      .height(50)
      .borderRadius(16)
      .backgroundColor('#FFFFFF')
      .border({ width: 1, color: ColorConstants.DIVIDER });
      Text(name)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());
      Text(desc)
        .fontSize(10)
        .fontColor(this.getTextTertiary());
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => action());
  }

  // MARK: - 支付方式
  @Builder
  PaymentSection() {
    Column({ space: 0 }) {
      Text('支付方式')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 6 });

      Row() {
        this.PaymentItem(IconConstants.MOBILE, 'NFC刷卡', '贴近感应区支付',
          () => CommonUtil.showToast('NFC 刷卡功能开发中'));
        this.PaymentItem(IconConstants.QRCODE, '二维码付款', '出示给收银员',
          () => this.openPayCode());
      }
      .width('100%')
      .padding({ top: 10, bottom: 16 });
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

  // MARK: - 快捷功能项
  // 图标块统一「白底 + 淡描边」（与上方支付方式一致），故底色/描边不再作为形参
  @Builder
  QuickFunctionItem(icon: ResourceStr, name: string, action: () => void, iconColor: string) {
    Column({ space: 6 }) {
      Stack() {
        Image(icon)
          .width(22)
          .height(22)
          .objectFit(ImageFit.Contain)
          .fillColor(iconColor);
      }
      .width(46)
      .height(46)
      .borderRadius(15)
      .backgroundColor('#FFFFFF')
      .border({ width: 1, color: ColorConstants.DIVIDER });
      Text(name)
        .fontSize(12)
        .fontColor(this.getTextSecondary());
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => action());
  }

  // MARK: - 快捷功能
  @Builder
  QuickFunctionSection() {
    Column({ space: 0 }) {
      Text('快捷功能')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .width('100%')
        .padding({ left: 16, right: 16, top: 14, bottom: 10 });

      Row() {
        this.QuickFunctionItem(IconConstants.MONEY, '充值', () => this.goToRecharge(), this.getTextPrimary());
        this.QuickFunctionItem(IconConstants.CHART, '消费记录', () => this.goToRecords(), this.getTextPrimary());
        // 余额预警：图标保持亮橙，底色与其他项统一为白底 + 淡描边
        this.QuickFunctionItem(IconConstants.WARNING, '余额预警', () => { this.showWarnSetting = true; },
          ColorConstants.ORANGE_BRIGHT);
        this.QuickFunctionItem(IconConstants.IDEA, '水电缴费', () => { this.showBillPay = true; }, this.getTextPrimary());
      }
      .width('100%')
      .padding({ left: 8, right: 8, bottom: 10 });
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

  // MARK: - 未激活引导
  @Builder
  ActivationView() {
    Column({ space: 20 }) {
      // 未激活卡面
      Stack() {
        Column()
          .width(150)
          .height(150)
          .borderRadius(75)
          .backgroundColor('rgba(255, 255, 255, 0.08)')
          .position({ x: -50, y: -40 });
        Column({ space: 12 }) {
          Image(IconConstants.LOCK)
            .width(40)
            .height(40)
            .objectFit(ImageFit.Contain)
            .fillColor(Color.White);
          Text('校园卡待激活')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF');
          Text('激活后可进行充值、消费、挂失等操作')
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.85)');
          Text(this.cardInfo ? '卡号：' + CommonUtil.maskCardNo(this.cardInfo.cardNo) : '')
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.85)')
            .letterSpacing(1);
        }
        .width('100%')
        .padding(24)
        .alignItems(HorizontalAlign.Center);
      }
      .width('100%')
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [
          [ColorConstants.PRIMARY_GRADIENT_START, 0],
          [ColorConstants.PRIMARY_GRADIENT_END, 1]
        ]
      })
      .borderRadius(16)
      .clip(true)
      .shadow({
        radius: 20,
        color: 'rgba(10, 89, 247, 0.30)',
        offsetX: 0,
        offsetY: 8
      });

      // 激活说明卡片
      Column({ space: 10 }) {
        Text('激活说明')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .width('100%');
        Text('1. 校园卡为虚拟校园卡，首次登录未激活\n2. 激活后即可用于食堂消费、超市购物等场景\n3. 激活不收取任何费用')
          .fontSize(13)
          .lineHeight(20)
          .fontColor(this.getTextSecondary())
          .width('100%');
      }
      .width('100%')
      .padding(16)
      .backgroundColor(this.getBgCard())
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
      .shadow({
        radius: 12,
        color: 'rgba(20, 40, 90, 0.08)',
        offsetX: 0,
        offsetY: 4
      });

      // 激活按钮
      Button(this.activating ? '激活中...' : '立即激活')
        .width('100%')
        .height(50)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor(ColorConstants.PRIMARY)
        .borderRadius(25)
        .enabled(!this.activating)
        .onClick(() => this.onActivate());
    }
    .width('100%');
  }

  // MARK: - 付款码弹窗
  @Builder
  PayCodeModal() {
    Stack() {
      // 遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.55)')
        .onClick(() => { this.showPayCode = false; });

      // 内容卡片
      Column({ space: 14 }) {
        Text('付款码')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary());
        Row() {
          QRCode(this.payCodeValue)
            .width(190)
            .height(190)
            .color('#ff000000')
            .backgroundColor('#FFFFFF');
        }
        .width(212)
        .height(212)
        .justifyContent(FlexAlign.Center)
        .backgroundColor('#FFFFFF')
        .borderRadius(12);
        Text(this.cardInfo ? '卡号：' + CommonUtil.maskCardNo(this.cardInfo.cardNo) : '')
          .fontSize(13)
          .fontColor(this.getTextSecondary())
          .letterSpacing(1);
        Text('出示给收银员扫码，即可完成支付')
          .fontSize(11)
          .fontColor(this.getTextTertiary());
        Button('关闭')
          .width('100%')
          .height(44)
          .fontSize(15)
          .fontColor('#FFFFFF')
          .backgroundColor(ColorConstants.PRIMARY)
          .onClick(() => { this.showPayCode = false; });
      }
      .width('80%')
      .padding(22)
      .backgroundColor(this.getBgCard())
      .borderRadius(18)
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - 余额预警设置弹窗
  @Builder
  WarnSettingModal() {
    Stack() {
      // 遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.55)')
        .onClick(() => { this.showWarnSetting = false; });

      // 内容卡片
      Column({ space: 16 }) {
        Text('余额预警')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary());

        // 开关
        Row() {
          Column({ space: 2 }) {
            Text('开启余额预警')
              .fontSize(15)
              .fontColor(this.getTextPrimary());
            Text('余额低于阈值时，在校园卡页显示提醒')
              .fontSize(11)
              .fontColor(this.getTextTertiary());
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1);
          Toggle({ type: ToggleType.Switch, isOn: this.warnEnabled })
            .onChange((isOn: boolean) => { this.warnEnabled = isOn; });
        }
        .width('100%');

        Divider()
          .color(this.getDividerColor())
          .strokeWidth(0.5);

        // 阈值预设
        Text('预警阈值（元）')
          .fontSize(13)
          .fontColor(this.getTextSecondary())
          .width('100%');
        Row({ space: 10 }) {
          ForEach(this.warnPresets, (v: number) => {
            Text('¥' + v)
              .fontSize(13)
              .fontColor(this.warnThreshold === v && this.warnCustomInput.length === 0 ? '#FFFFFF' : this.getTextPrimary())
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .backgroundColor(this.warnThreshold === v && this.warnCustomInput.length === 0
                ? ColorConstants.PRIMARY
                : (this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY))
              .borderRadius(18)
              .onClick(() => {
                this.warnThreshold = v;
                this.warnCustomInput = '';
              });
          }, (v: number) => v.toString())
        }
        .width('100%');

        // 自定义阈值
        Row() {
          Text('¥')
            .fontSize(15)
            .fontColor(this.getTextSecondary())
            .margin({ right: 6 });
          TextInput({ placeholder: '自定义阈值', text: this.warnCustomInput })
            .fontSize(14)
            .placeholderColor(this.getTextTertiary())
            .fontColor(this.getTextPrimary())
            .type(InputType.Number)
            .backgroundColor(ColorConstants.TRANSPARENT)
            .layoutWeight(1)
            .onChange((val: string) => {
              this.warnCustomInput = val;
              const num = parseInt(val, 10);
              if (!isNaN(num) && num > 0) {
                this.warnThreshold = num;
              }
            });
        }
        .width('100%')
        .height(46)
        .padding({ left: 14, right: 14 })
        .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
        .borderRadius(12);

        // 按钮
        Row({ space: 12 }) {
          Button('取消')
            .layoutWeight(1)
            .height(44)
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
            .onClick(() => { this.showWarnSetting = false; });
          Button('保存')
            .layoutWeight(1)
            .height(44)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor(ColorConstants.PRIMARY)
            .onClick(() => this.saveWarnConfig());
        }
        .width('100%');
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.getBgCard())
      .borderRadius(18);
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - 水电缴费弹窗
  @Builder
  BillPayModal() {
    Stack() {
      // 遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.55)')
        .onClick(() => { this.showBillPay = false; });

      // 内容卡片
      Column({ space: 16 }) {
        Text('水电缴费')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary());

        // 缴费类型
        Row({ space: 12 }) {
          ForEach(this.payTypes, (item: PayTypeItem, index: number) => {
            Column({ space: 6 }) {
              Image(item.icon)
                .width(26)
                .height(26)
                .objectFit(ImageFit.Contain);
              Text(item.name)
                .fontSize(13)
                .fontColor(this.payTypeIndex === index ? ColorConstants.PRIMARY : this.getTextSecondary())
                .fontWeight(this.payTypeIndex === index ? FontWeight.Medium : FontWeight.Normal);
            }
            .width('45%')
            .height(88)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .backgroundColor(this.payTypeIndex === index
              ? ColorConstants.PRIMARY + '14'
              : (this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY))
            .borderRadius(12)
            .border({ width: 1.5, color: this.payTypeIndex === index ? ColorConstants.PRIMARY : this.getDividerColor() })
            .onClick(() => { this.payTypeIndex = index; });
          }, (item: PayTypeItem, index: number) => index.toString())
        }
        .width('100%');

        // 金额预设
        Text('缴费金额（元）')
          .fontSize(13)
          .fontColor(this.getTextSecondary())
          .width('100%');
        Row({ space: 10 }) {
          ForEach(this.payAmounts, (v: number) => {
            Text('¥' + v)
              .fontSize(14)
              .fontColor(this.payAmount === v && this.payCustomAmount.length === 0 ? '#FFFFFF' : this.getTextPrimary())
              .padding({ left: 18, right: 18, top: 8, bottom: 8 })
              .backgroundColor(this.payAmount === v && this.payCustomAmount.length === 0
                ? ColorConstants.PRIMARY
                : (this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY))
              .borderRadius(18)
              .onClick(() => {
                this.payAmount = v;
                this.payCustomAmount = '';
              });
          }, (v: number) => v.toString())
        }
        .width('100%');

        // 自定义金额
        Row() {
          Text('¥')
            .fontSize(15)
            .fontColor(this.getTextSecondary())
            .margin({ right: 6 });
          TextInput({ placeholder: '自定义金额', text: this.payCustomAmount })
            .fontSize(14)
            .placeholderColor(this.getTextTertiary())
            .fontColor(this.getTextPrimary())
            .type(InputType.Number)
            .backgroundColor(ColorConstants.TRANSPARENT)
            .layoutWeight(1)
            .onChange((val: string) => {
              this.payCustomAmount = val;
              const num = parseInt(val, 10);
              if (!isNaN(num) && num > 0) {
                this.payAmount = num;
              }
            });
        }
        .width('100%')
        .height(46)
        .padding({ left: 14, right: 14 })
        .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
        .borderRadius(12);

        // 缴费周期
        Row() {
          Text('缴费周期')
            .fontSize(13)
            .fontColor(this.getTextSecondary());
          Blank();
          Text(this.getPeriod())
            .fontSize(14)
            .fontColor(this.getTextPrimary());
        }
        .width('100%');

        // 按钮
        Row({ space: 12 }) {
          Button('取消')
            .layoutWeight(1)
            .height(44)
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
            .onClick(() => { this.showBillPay = false; });
          Button(this.paying ? '缴费中...' : '确认缴费 ¥' + this.payAmount)
            .layoutWeight(1)
            .height(44)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .backgroundColor(ColorConstants.PRIMARY)
            .enabled(!this.paying && this.payAmount > 0)
            .onClick(() => this.doBillPay());
        }
        .width('100%');
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.getBgCard())
      .borderRadius(18);
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - 已激活内容区
  @Builder
  NormalContent() {
    Scroll() {
      Column({ space: 14 }) {
        this.CardFront();
        if (this.isLowBalance()) {
          this.WarnBanner();
        }
        this.StatsSection();
        this.PaymentSection();
        this.QuickFunctionSection();
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 24 });
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .layoutWeight(1)
    .align(Alignment.Top);
  }

  // MARK: - 未激活内容区
  @Builder
  InactiveContent() {
    Scroll() {
      Column({ space: 14 }) {
        this.ActivationView();
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 24 });
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .layoutWeight(1)
    .align(Alignment.Top);
  }

  build() {
    Stack() {
      Column() {
        this.NavBar();

        Divider()
          .color(this.getDividerColor())
          .strokeWidth(0.5);

        Refresh({ refreshing: $$this.refreshing }) {
          if (this.loading && !this.cardInfo) {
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
            .height('100%')
            .justifyContent(FlexAlign.Center);
          } else if (this.cardInfo && this.cardInfo.status === 'inactive') {
            this.InactiveContent();
          } else {
            this.NormalContent();
          }
        }
        .onRefreshing(() => this.refresh())
        .layoutWeight(1);
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage());

      // 弹窗层
      if (this.showPayCode) {
        this.PayCodeModal();
      }
      if (this.showWarnSetting) {
        this.WarnSettingModal();
      }
      if (this.showBillPay) {
        this.BillPayModal();
      }
    }
    .width('100%')
    .height('100%');
  }
}

/**
 * 缴费类型（内部类型）
 */
interface PayTypeItem {
  name: string;
  icon: ResourceStr;
  type: string;
}
