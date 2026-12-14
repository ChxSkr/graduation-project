import router from '@ohos.router';
import { display } from '@kit.ArkUI';
import { ApiConfig, HealthRecordVO, HealthSummaryVO } from '@campus/common';
import { WearableConstants } from '../constants/WearableConstants';
import { WearableHealthViewModel, WearableSummaryResult } from '../viewmodel/WearableHealthViewModel';

/**
 * 手表健康首页
 *
 * 设计约束：圆形表盘 + 深色底 + 大字号 + 少交互。
 * - 内容宽度按表盘宽度折算（约 70%），保证整列内容落在圆形安全区内；
 * - 主视图只有一个「刷新」入口，其余为只读指标；
 * - 数据来自后端 /health/summary（JWT 由 common 的 HttpClient 自动注入）。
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

  private viewModel: WearableHealthViewModel = new WearableHealthViewModel();

  aboutToAppear(): void {
    this.initScreenWidth();
    if (!ApiConfig.isLoggedIn()) {
      this.gotoLogin();
      return;
    }
    this.loadSummary();
  }

  // MARK: - 尺寸与导航
  private initScreenWidth(): void {
    try {
      const info = display.getDefaultDisplaySync();
      const widthVp: number = info.width / info.densityPixels;
      this.screenWidth = widthVp > 0 ? widthVp : 360;
    } catch (e) {
      this.screenWidth = 360;
    }
  }

  /** 圆形安全区：取表盘宽度约 70% 作为内容宽度，避免四角被圆弧裁切 */
  private contentWidth(): number {
    return Math.min(300, Math.round(this.screenWidth * 0.7));
  }

  private horizontalPadding(): number {
    return Math.max(8, Math.round((this.screenWidth - this.contentWidth()) / 2));
  }

  private ringSize(): number {
    return Math.min(this.contentWidth(), 170);
  }

  private gotoLogin(): void {
    router.replaceUrl({ url: 'pages/WearableLogin' });
  }

  // MARK: - 数据加载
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
    return Math.max(4, Math.round(ratio * 36));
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

  // MARK: - 顶部栏
  @Builder
  Header() {
    Row() {
      Text('今日健康')
        .fontSize(11)
        .fontColor(WearableConstants.TEXT_SECONDARY);

      Blank();

      Text(this.refreshing ? '刷新中' : '刷新')
        .fontSize(10)
        .fontColor(WearableConstants.STEPS)
        .padding({ left: 8, right: 8, top: 5, bottom: 5 })
        .onClick(() => {
          if (!this.refreshing) {
            this.loadSummary();
          }
        });
    }
    .width('100%')
    .height(24);
  }

  // MARK: - 步数进度环
  @Builder
  StepRing() {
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
        .style({ strokeWidth: 9, enableSmoothEffect: true });

      Column({ space: 1 }) {
        Text(this.stepText())
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor(WearableConstants.TEXT_PRIMARY);
        Text('步')
          .fontSize(9)
          .fontColor(WearableConstants.TEXT_SECONDARY);
        Text(`目标 ${WearableConstants.STEP_TARGET}`)
          .fontSize(8)
          .fontColor(WearableConstants.TEXT_TERTIARY);
      }
      .alignItems(HorizontalAlign.Center);
    }
    .width(this.ringSize())
    .height(this.ringSize());
  }

  // MARK: - 睡眠 / 静息心率
  @Builder
  MetricItem(label: string, value: string, color: string) {
    Column({ space: 2 }) {
      Text(value)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(color)
        .maxLines(1);
      Text(label)
        .fontSize(8)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .maxLines(1);
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center);
  }

  @Builder
  MetricsRow() {
    Row() {
      this.MetricItem('睡眠', this.sleepText(), WearableConstants.SLEEP);

      Divider()
        .vertical(true)
        .height(24)
        .strokeWidth(0.5)
        .color(WearableConstants.DIVIDER);

      this.MetricItem('静息心率(次/分)', this.heartText(), WearableConstants.HEART);
    }
    .width('100%')
    .alignItems(VerticalAlign.Center);
  }

  // MARK: - 近 7 天趋势
  @Builder
  TrendBlock() {
    Column({ space: 3 }) {
      Row() {
        Text('近 7 天步数')
          .fontSize(8)
          .fontColor(WearableConstants.TEXT_SECONDARY);
        Blank();
        Text(`日均 ${this.avgStepsText()} 步`)
          .fontSize(8)
          .fontColor(WearableConstants.TEXT_TERTIARY);
      }
      .width('100%');

      Row({ space: 3 }) {
        ForEach(this.trendRecords(), (record: HealthRecordVO) => {
          Column({ space: 2 }) {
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
      .height(50)
      .alignItems(VerticalAlign.Bottom);
    }
    .width('100%');
  }

  // MARK: - 空数据提示 / 刷新失败提示
  @Builder
  TipText(text: string, color: string) {
    Text(text)
      .fontSize(8)
      .fontColor(color)
      .maxLines(2)
      .textAlign(TextAlign.Center)
      .width('100%');
  }

  // MARK: - 全屏错误态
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
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 正常内容
  @Builder
  Content() {
    Scroll() {
      Column({ space: 8 }) {
        if (this.errorMessage.length > 0) {
          Row({ space: 4 }) {
            Text(this.errorMessage)
              .fontSize(8)
              .fontColor(WearableConstants.ERROR)
              .maxLines(1)
              .layoutWeight(1);
            Text('重试')
              .fontSize(8)
              .fontColor(WearableConstants.STEPS)
              .onClick(() => {
                if (!this.refreshing) {
                  this.loadSummary();
                }
              });
          }
          .width('100%');
        }

        this.StepRing();
        this.MetricsRow();

        if (this.todayRecord() === null) {
          this.TipText('今日暂无数据，可在手机端录入或生成模拟数据',
            WearableConstants.TEXT_TERTIARY);
        }

        this.TrendBlock();

        if (this.updatedAt.length > 0) {
          this.TipText(`更新于 ${this.updatedAt}`, WearableConstants.TEXT_TERTIARY);
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .padding({ top: 2, bottom: 6 });
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .layoutWeight(1)
    .width('100%')
    .align(Alignment.Top);
  }

  build() {
    Column() {
      this.Header();

      if (this.loading && this.summary === null) {
        Column() {
          LoadingProgress()
            .width(28)
            .height(28)
            .color(WearableConstants.STEPS);
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else if (this.summary === null) {
        this.ErrorView();
      } else {
        this.Content();
      }
    }
    .width('100%')
    .height('100%')
    .padding({
      left: this.horizontalPadding(),
      right: this.horizontalPadding(),
      top: 10,
      bottom: 8
    })
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(WearableConstants.BG);
  }
}
