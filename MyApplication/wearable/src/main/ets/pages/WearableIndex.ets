import router from '@ohos.router';
import { display } from '@kit.ArkUI';
import {
  ApiConfig,
  HealthRecordVO,
  HealthSummaryVO,
  PrefKeys,
  PreferencesUtil
} from '@campus/common';
import { WearableConstants } from '../constants/WearableConstants';
import { WearableHealthViewModel, WearableSummaryResult } from '../viewmodel/WearableHealthViewModel';

/**
 * 手表健康首页（横滑三屏）
 *
 * 手表原生交互：Swiper 横向切换「今日 / 趋势 / 设置」，每屏内容一次放下，不做纵向滚动。
 * - 今日：步数环为主视觉，睡眠 / 静息心率为次级卡片；
 * - 趋势：近 7 天步数柱状图；
 * - 设置：账号、服务器、版本与刷新 / 退出入口。
 *
 * 所有内容宽度按表盘宽度折算，并控制单屏内容高度，避免被圆形屏幕四角裁切；
 * 数据仍来自 /health/summary，鉴权与 token 逻辑完全沿用原有实现。
 */
@Entry
@Component
struct WearableIndex {
  @State loading: boolean = true;
  @State refreshing: boolean = false;
  @State summary: HealthSummaryVO | null = null;
  @State errorCode: number = 0;
  @State errorMessage: string = '';
  @State screenWidth: number = 360;
  @State updatedAt: string = '';
  @State userName: string = '';
  @State studentId: string = '';
  @State currentIndex: number = 0;

  private viewModel: WearableHealthViewModel = new WearableHealthViewModel();

  aboutToAppear(): void {
    this.initScreenWidth();
    this.userName = PreferencesUtil.getString(PrefKeys.USER_NAME, '');
    this.studentId = PreferencesUtil.getString(PrefKeys.STUDENT_ID, '');
    if (!ApiConfig.isLoggedIn()) {
      this.gotoLogin();
      return;
    }
    this.loadSummary();
  }

  // MARK: - 尺寸（按表盘宽度等比缩放，兼顾 194~233vp 的圆形手表）
  private initScreenWidth(): void {
    try {
      const info = display.getDefaultDisplaySync();
      const widthVp: number = info.width / info.densityPixels;
      this.screenWidth = widthVp > 0 ? widthVp : 360;
    } catch (e) {
      this.screenWidth = 360;
    }
  }

  /** 圆形安全区：内容宽度取表盘宽度约 64% */
  private contentWidth(): number {
    return Math.min(320, Math.round(this.screenWidth * 0.64));
  }

  private ringSize(): number {
    return Math.min(this.contentWidth() - 30, Math.round(this.screenWidth * 0.48));
  }

  private ringStroke(): number {
    return Math.max(6, Math.round(this.screenWidth * 0.034));
  }

  private stepFontSize(): number {
    return Math.min(32, Math.max(24, Math.round(this.screenWidth * 0.135)));
  }

  private cardHeight(): number {
    return Math.max(28, Math.round(this.screenWidth * 0.15));
  }

  private cardValueFontSize(): number {
    return Math.min(15, Math.max(12, Math.round(this.screenWidth * 0.06)));
  }

  private chartHeight(): number {
    return Math.max(56, Math.round(this.screenWidth * 0.28)) + 14;
  }

  private barMaxHeight(): number {
    return Math.max(42, Math.round(this.screenWidth * 0.28));
  }

  // MARK: - 数据加载（逻辑与上一版一致）
  private async loadSummary(): Promise<void> {
    if (this.summary === null) {
      this.loading = true;
    }
    this.refreshing = true;
    const result: WearableSummaryResult = await this.viewModel.loadSummary(WearableConstants.TREND_DAYS);
    this.refreshing = false;
    this.loading = false;

    if (result.code === 0 && result.summary !== null) {
      this.summary = result.summary;
      this.errorCode = 0;
      this.errorMessage = '';
      const now = new Date();
      this.updatedAt = `${this.two(now.getHours())}:${this.two(now.getMinutes())}`;
      return;
    }

    this.errorCode = result.code;
    this.errorMessage = result.message;
    if (result.code === 401) {
      // HttpClient 已在 401 时清除 token，这里只保留错误提示，由用户点击重新登录
      this.summary = null;
    }
  }

  private two(value: number): string {
    return value < 10 ? '0' + value : '' + value;
  }

  // MARK: - 数据辅助
  private todayString(): string {
    const now = new Date();
    return `${now.getFullYear()}-${this.two(now.getMonth() + 1)}-${this.two(now.getDate())}`;
  }

  private todayRecord(): HealthRecordVO | null {
    const summary = this.summary;
    if (summary === null) {
      return null;
    }
    const today: string = this.todayString();
    for (let i = 0; i < summary.records.length; i++) {
      if (summary.records[i].recordDate === today) {
        return summary.records[i];
      }
    }
    return null;
  }

  private stepText(): string {
    const record = this.todayRecord();
    return record === null ? '--' : `${record.steps}`;
  }

  private stepValue(): number {
    const record = this.todayRecord();
    return record === null ? 0 : record.steps;
  }

  private sleepText(): string {
    const record = this.todayRecord();
    if (record === null) {
      return '--';
    }
    const hours: number = Math.floor(record.sleepMinutes / 60);
    const minutes: number = record.sleepMinutes % 60;
    return minutes === 0 ? `${hours}h` : `${hours}h${minutes}m`;
  }

  private heartText(): string {
    const record = this.todayRecord();
    if (record === null || record.restHeartRate === undefined) {
      return '--';
    }
    return `${record.restHeartRate}`;
  }

  private avgStepsText(): string {
    const summary = this.summary;
    return summary === null ? '--' : `${Math.round(summary.avgSteps)}`;
  }

  /** 趋势数据按「旧 → 新」排列，最多 7 条 */
  private trendRecords(): HealthRecordVO[] {
    const summary = this.summary;
    if (summary === null) {
      return [];
    }
    const list: HealthRecordVO[] = summary.records.slice();
    list.reverse();
    if (list.length > WearableConstants.TREND_DAYS) {
      return list.slice(list.length - WearableConstants.TREND_DAYS);
    }
    return list;
  }

  private maxTrendSteps(): number {
    let max: number = 1;
    this.trendRecords().forEach((record: HealthRecordVO) => {
      if (record.steps > max) {
        max = record.steps;
      }
    });
    return max;
  }

  private barHeight(steps: number): number {
    const ratio: number = steps / this.maxTrendSteps();
    return Math.max(4, Math.round(ratio * this.barMaxHeight()));
  }

  private dayLabel(recordDate: string): string {
    if (recordDate === this.todayString()) {
      return '今';
    }
    const parts: string[] = recordDate.split('-');
    if (parts.length !== 3) {
      return '';
    }
    const date = new Date(parseInt(parts[0]), parseInt(parts[1]) - 1, parseInt(parts[2]));
    const labels: string[] = ['日', '一', '二', '三', '四', '五', '六'];
    return labels[date.getDay()];
  }

  private statusText(): string {
    if (this.errorMessage.length > 0) {
      return this.errorMessage;
    }
    if (this.todayRecord() === null) {
      return '今日暂无数据';
    }
    return this.updatedAt.length > 0 ? `更新于 ${this.updatedAt}` : '';
  }

  private accountLabel(): string {
    if (this.userName.length > 0) {
      return this.userName;
    }
    return this.studentId.length > 0 ? this.studentId : '--';
  }

  private serverLabel(): string {
    let url: string = ApiConfig.getBaseUrl();
    if (url.startsWith('http://')) {
      url = url.substring(7);
    } else if (url.startsWith('https://')) {
      url = url.substring(8);
    }
    return url.length > 24 ? url.substring(0, 23) + '…' : url;
  }

  private gotoLogin(): void {
    router.replaceUrl({ url: 'pages/WearableLogin' });
  }

  private logout(): void {
    ApiConfig.clearToken();
    router.replaceUrl({ url: 'pages/WearableLogin' });
  }

  // MARK: - 今日：步数环 + 次级卡片
  @Builder
  MiniCard(label: string, value: string, color: string) {
    Column({ space: 0 }) {
      Text(label)
        .fontSize(8)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .maxLines(1);
      Text(value)
        .fontSize(this.cardValueFontSize())
        .fontWeight(FontWeight.Medium)
        .fontColor(color)
        .maxLines(1);
    }
    .layoutWeight(1)
    .height(this.cardHeight())
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(WearableConstants.CARD)
    .borderRadius(10);
  }

  @Builder
  TodayPage() {
    Column() {
      Column({ space: 4 }) {
        Row({ space: 6 }) {
          this.MiniCard('睡眠', this.sleepText(), WearableConstants.SLEEP);
          this.MiniCard('静息心率', this.heartText(), WearableConstants.HEART);
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);

        Stack() {
          Progress({
            value: this.stepValue(),
            total: WearableConstants.STEP_TARGET,
            type: ProgressType.Ring
          })
            .width(this.ringSize())
            .height(this.ringSize())
            .color(WearableConstants.STEPS)
            .backgroundColor(WearableConstants.TRACK)
            .style({ strokeWidth: this.ringStroke(), enableSmoothEffect: true });

          Column({ space: 1 }) {
            Text(this.stepText())
              .fontSize(this.stepFontSize())
              .fontWeight(FontWeight.Bold)
              .fontColor(WearableConstants.TEXT_PRIMARY);
            Text('步')
              .fontSize(9)
              .fontColor(WearableConstants.TEXT_SECONDARY);
            Text(`目标 ${WearableConstants.STEP_TARGET}`)
              .fontSize(7)
              .fontColor(WearableConstants.TEXT_TERTIARY);
          }
          .alignItems(HorizontalAlign.Center);
        }
        .width(this.ringSize())
        .height(this.ringSize());

        Row() {
          Text(this.statusText())
            .fontSize(8)
            .fontColor(this.errorMessage.length > 0
              ? WearableConstants.ERROR : WearableConstants.TEXT_TERTIARY)
            .maxLines(1)
            .layoutWeight(1);

          Text(this.refreshing ? '刷新中' : '刷新')
            .fontSize(9)
            .fontColor(WearableConstants.STEPS)
            .padding({ left: 8, top: 4, bottom: 4 })
            .onClick(() => {
              if (!this.refreshing) {
                this.loadSummary();
              }
            });
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);
      }
      .width(this.contentWidth())
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 趋势：近 7 天步数柱状图
  @Builder
  TrendPage() {
    Column() {
      Column({ space: 3 }) {
        Row() {
          Text('近 7 天步数')
            .fontSize(11)
            .fontColor(WearableConstants.TEXT_SECONDARY);
          Blank();
          Text(this.refreshing ? '刷新中' : '刷新')
            .fontSize(9)
            .fontColor(WearableConstants.STEPS)
            .padding({ left: 8, top: 4, bottom: 4 })
            .onClick(() => {
              if (!this.refreshing) {
                this.loadSummary();
              }
            });
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);

        if (this.trendRecords().length === 0) {
          Column() {
            Text('暂无趋势数据')
              .fontSize(10)
              .fontColor(WearableConstants.TEXT_TERTIARY);
          }
          .width('100%')
          .height(this.chartHeight())
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center);
        } else {
          Row({ space: 3 }) {
            ForEach(this.trendRecords(), (record: HealthRecordVO) => {
              Column({ space: 3 }) {
                Column()
                  .width(9)
                  .height(this.barHeight(record.steps))
                  .borderRadius(4)
                  .backgroundColor(record.recordDate === this.todayString()
                    ? WearableConstants.STEPS : '#2E7D52');

                Text(this.dayLabel(record.recordDate))
                  .fontSize(8)
                  .fontColor(WearableConstants.TEXT_TERTIARY);
              }
              .layoutWeight(1)
              .height('100%')
              .alignItems(HorizontalAlign.Center)
              .justifyContent(FlexAlign.End);
            }, (record: HealthRecordVO) => record.recordDate);
          }
          .width('100%')
          .height(this.chartHeight())
          .alignItems(VerticalAlign.Bottom);
        }

        if (this.trendRecords().length > 0) {
          Row() {
            Text(`日均 ${this.avgStepsText()} 步`)
              .fontSize(9)
              .fontColor(WearableConstants.TEXT_PRIMARY);
            Blank();
            Text(`最高 ${this.maxTrendSteps()} 步`)
              .fontSize(8)
              .fontColor(WearableConstants.TEXT_TERTIARY);
          }
          .width('100%')
          .alignItems(VerticalAlign.Center);
        }
      }
      .width(this.contentWidth())
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 设置
  @Builder
  InfoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(8)
        .fontColor(WearableConstants.TEXT_TERTIARY);
      Text(value)
        .fontSize(9)
        .fontColor(WearableConstants.TEXT_PRIMARY)
        .maxLines(1)
        .layoutWeight(1)
        .textAlign(TextAlign.End);
    }
    .width('100%')
    .height(16)
    .alignItems(VerticalAlign.Center);
  }

  @Builder
  SettingsPage() {
    Column() {
      Column({ space: 4 }) {
        Text('设置')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(WearableConstants.TEXT_PRIMARY)
          .width('100%')
          .textAlign(TextAlign.Start);

        Column({ space: 0 }) {
          this.InfoRow('账号', this.accountLabel());
          this.InfoRow('服务器', this.serverLabel());
          this.InfoRow('数据更新', this.updatedAt.length > 0 ? this.updatedAt : '--');
        }
        .width('100%')
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .backgroundColor(WearableConstants.CARD)
        .borderRadius(10);

        Row({ space: 6 }) {
          Button(this.refreshing ? '刷新中' : '刷新')
            .type(ButtonType.Capsule)
            .layoutWeight(1)
            .height(28)
            .fontSize(10)
            .fontColor('#000000')
            .backgroundColor(WearableConstants.STEPS)
            .enabled(!this.refreshing)
            .onClick(() => {
              if (!this.refreshing) {
                this.loadSummary();
              }
            });

          Button('退出登录')
            .type(ButtonType.Capsule)
            .layoutWeight(1)
            .height(28)
            .fontSize(10)
            .fontColor(WearableConstants.TEXT_PRIMARY)
            .backgroundColor('#2A2A2A')
            .onClick(() => this.logout());
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);

        Text('校园健康 1.0.0')
          .fontSize(7)
          .fontColor(WearableConstants.TEXT_TERTIARY)
          .width('100%')
          .textAlign(TextAlign.Center);
      }
      .width(this.contentWidth())
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 错误态（保留重试与重新登录入口）
  @Builder
  ErrorView() {
    Column({ space: 8 }) {
      Text(this.errorCode === 401 ? '登录已过期' : '加载失败')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(WearableConstants.TEXT_PRIMARY);

      Text(this.errorMessage.length > 0 ? this.errorMessage : '请稍后重试')
        .fontSize(9)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .maxLines(3)
        .textAlign(TextAlign.Center);

      Button(this.refreshing ? '重试中' : '重试')
        .type(ButtonType.Capsule)
        .width(96)
        .height(30)
        .fontSize(11)
        .fontColor('#000000')
        .backgroundColor(WearableConstants.STEPS)
        .enabled(!this.refreshing)
        .onClick(() => {
          if (!this.refreshing) {
            this.loadSummary();
          }
        });

      Text('登录 / 服务器')
        .fontSize(9)
        .fontColor(WearableConstants.TEXT_TERTIARY)
        .padding(6)
        .onClick(() => this.gotoLogin());
    }
    .width(this.contentWidth())
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center);
  }

  build() {
    Column() {
      if (this.loading && this.summary === null) {
        Column() {
          LoadingProgress()
            .width(28)
            .height(28)
            .color(WearableConstants.STEPS);
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else if (this.summary === null) {
        this.ErrorView();
      } else {
        Stack({ alignContent: Alignment.Bottom }) {
          Swiper() {
            this.TodayPage();
            this.TrendPage();
            this.SettingsPage();
          }
          .width('100%')
          .height('100%')
          .index(this.currentIndex)
          .loop(false)
          .duration(260)
          .curve(Curve.EaseOut)
          .indicator(false)
          .onChange((index: number) => {
            this.currentIndex = index;
          })
          .backgroundColor(WearableConstants.BG);

          Row({ space: 4 }) {
            Circle()
              .width(4)
              .height(4)
              .fill(this.currentIndex === 0 ? WearableConstants.STEPS : '#3A3A3A');
            Circle()
              .width(4)
              .height(4)
              .fill(this.currentIndex === 1 ? WearableConstants.STEPS : '#3A3A3A');
            Circle()
              .width(4)
              .height(4)
              .fill(this.currentIndex === 2 ? WearableConstants.STEPS : '#3A3A3A');
          }
          .margin({ bottom: 6 })
          .hitTestBehavior(HitTestMode.None);
        }
        .width('100%')
        .height('100%');
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(WearableConstants.BG);
  }
}
