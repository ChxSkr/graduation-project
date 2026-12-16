import router from '@ohos.router';
import { display } from '@kit.ArkUI';
import {
  ApiConfig,
  HealthRecordVO,
  HealthSummaryVO,
  PrefKeys,
  PreferencesUtil,
  WatchSleepScoreVO
} from '@campus/common';
import { WearableConstants } from '../constants/WearableConstants';
import {
  WearableHealthViewModel,
  WearableSleepScoreResult,
  WearableSummaryResult
} from '../viewmodel/WearableHealthViewModel';

/**
 * 手表健康首页（三屏横滑 + 圆形视觉语言）
 *
 * 三屏结构保持不变：今日 / 趋势 / 设置。
 * - 今日：步数环居中，睡眠与静息心率是两个圆形徽章（卫星式分布在环外）；
 * - 趋势：近 7 天数据画成环形弧段，中心显示日均 / 最高；
 * - 设置：账号信息 + 两个圆形图标按钮（刷新 / 退出）。
 *
 * 所有卡片、按钮按尺寸取 50% 圆角；文字保持水平，字号随表盘宽度缩放；
 * 元素位置以页面中心为原点偏移，控制在圆形安全区内。
 */
@Entry
@Component
struct WearableIndex {
  @State loading: boolean = true;
  @State refreshing: boolean = false;
  @State summary: HealthSummaryVO | null = null;
  /** 手表端专用睡眠评分；加载失败或未返回时保持 null，由今日徽章回退到摘要评分 */
  @State watchSleep: WatchSleepScoreVO | null = null;
  @State errorCode: number = 0;
  @State errorMessage: string = '';
  @State screenWidth: number = 360;
  @State screenHeight: number = 360;
  @State updatedAt: string = '';
  @State userName: string = '';
  @State studentId: string = '';
  @State currentIndex: number = 0;

  private viewModel: WearableHealthViewModel = new WearableHealthViewModel();

  aboutToAppear(): void {
    this.initScreenMetrics();
    this.userName = PreferencesUtil.getString(PrefKeys.USER_NAME, '');
    this.studentId = PreferencesUtil.getString(PrefKeys.STUDENT_ID, '');
    if (!ApiConfig.isLoggedIn()) {
      this.gotoLogin();
      return;
    }
    this.loadAll();
  }

  // MARK: - 尺寸（按表盘短边等比缩放）
  private initScreenMetrics(): void {
    try {
      const info = display.getDefaultDisplaySync();
      const widthVp: number = info.width / info.densityPixels;
      const heightVp: number = info.height / info.densityPixels;
      this.screenWidth = widthVp > 0 ? widthVp : 360;
      this.screenHeight = heightVp > 0 ? heightVp : this.screenWidth;
    } catch (e) {
      this.screenWidth = 360;
      this.screenHeight = 360;
    }
  }

  private pageSize(): number {
    return Math.min(this.screenWidth, this.screenHeight);
  }

  /** 圆形安全区内容宽度 */
  private contentWidth(): number {
    return Math.min(300, Math.round(this.pageSize() * 0.62));
  }

  private ringSize(): number {
    return Math.round(this.pageSize() * 0.45);
  }

  private ringStroke(): number {
    return Math.max(6, Math.round(this.pageSize() * 0.034));
  }

  private stepFontSize(): number {
    return Math.min(30, Math.max(22, Math.round(this.pageSize() * 0.13)));
  }

  private badgeSize(): number {
    return Math.max(36, Math.round(this.pageSize() * 0.19));
  }

  private badgeValueFontSize(): number {
    return Math.min(12, Math.max(9, Math.round(this.pageSize() * 0.048)));
  }

  private roundButtonSize(): number {
    return Math.max(26, Math.round(this.pageSize() * 0.13));
  }

  private actionButtonSize(): number {
    return Math.max(40, Math.round(this.pageSize() * 0.20));
  }

  /** 顶角「今日 / 趋势 」文字与刷新按钮的偏移量 */
  private cornerOffset(): number {
    return Math.round(this.pageSize() * 0.27);
  }

  private badgeOffsetX(): number {
    return Math.round(this.pageSize() * 0.24);
  }

  private badgeOffsetY(): number {
    return Math.round(this.pageSize() * 0.24);
  }

  private statusOffsetY(): number {
    return Math.round(this.pageSize() * 0.37);
  }

  private statusWidth(): number {
    return Math.min(this.contentWidth(), Math.round(this.pageSize() * 0.60));
  }

  private trendSize(): number {
    return Math.min(176, Math.round(this.pageSize() * 0.72));
  }

  private trendRadius(): number {
    return this.trendSize() * 0.42;
  }

  private trendStroke(): number {
    return Math.max(7, Math.round(this.pageSize() * 0.035));
  }

  private trendOffsetY(): number {
    return Math.round(this.pageSize() * 0.02);
  }

  private trendLabelRadius(): number {
    return this.trendRadius() * 0.62;
  }

  private trendAvgFontSize(): number {
    return Math.min(18, Math.max(13, Math.round(this.pageSize() * 0.07)));
  }

  // MARK: - 数据加载
  /** 摘要与专用睡眠评分并行加载：评分失败不阻塞主数据，也不改变主数据的错误态 */
  private async loadAll(): Promise<void> {
    if (this.summary === null) {
      this.loading = true;
    }
    this.refreshing = true;
    await Promise.all([this.loadSummary(), this.loadWatchSleepScore()]);
    this.refreshing = false;
    this.loading = false;
  }

  private async loadSummary(): Promise<void> {
    const result: WearableSummaryResult = await this.viewModel.loadSummary(WearableConstants.TREND_DAYS);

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

  /** 手表端专用评分（GET /health/sleep-score/watch）；失败或无分数时静默回退到摘要评分 */
  private async loadWatchSleepScore(): Promise<void> {
    const result: WearableSleepScoreResult = await this.viewModel.loadWatchSleepScore();
    if (result.code === 0 && result.sleepScore !== null) {
      this.watchSleep = result.sleepScore;
      return;
    }
    // 不写入错误提示、不写入 0 分：置空后徽章依次回退到 summary.sleepScore、睡眠时长
    this.watchSleep = null;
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

  /** 手表专用评分：字段缺失 / 非数字 / 越界时返回 null，避免展示 0 分等假数据 */
  private watchScoreValue(): number | null {
    const data = this.watchSleep;
    if (data === null) {
      return null;
    }
    const score = data.score;
    if (score === undefined || score === null || isNaN(score)) {
      return null;
    }
    return Math.min(100, Math.max(0, Math.round(score)));
  }

  /** 摘要评分：手表接口无分数时使用 */
  private summaryScoreValue(): number | null {
    const summary = this.summary;
    if (summary === null) {
      return null;
    }
    const score = summary.sleepScore;
    if (score === undefined || score === null || isNaN(score)) {
      return null;
    }
    return Math.min(100, Math.max(0, Math.round(score)));
  }

  /** 是否有可用评分：手表专用评分优先，其次摘要评分 */
  private hasSleepScore(): boolean {
    return this.watchScoreValue() !== null || this.summaryScoreValue() !== null;
  }

  /** 展示用评分：手表专用评分 → 摘要评分；都缺失时返回 -1，调用方需先判断 hasSleepScore() */
  private sleepScoreValue(): number {
    const watchScore = this.watchScoreValue();
    if (watchScore !== null) {
      return watchScore;
    }
    const summaryScore = this.summaryScoreValue();
    return summaryScore !== null ? summaryScore : -1;
  }

  /** 评分等级：与展示分数同源——手表有分数时只用手表等级，否则用摘要等级 */
  private sleepScoreLevel(): string {
    if (this.watchScoreValue() !== null) {
      const watchLevel = this.watchSleep !== null ? this.watchSleep.level : null;
      if (watchLevel === undefined || watchLevel === null) {
        return '';
      }
      return watchLevel;
    }
    const summary = this.summary;
    if (summary === null) {
      return '';
    }
    const level = summary.sleepScoreLevel;
    if (level === undefined || level === null) {
      return '';
    }
    return level;
  }

  /** 睡眠徽章文案：有评分显示「82 分」，否则显示睡眠时长 */
  private sleepBadgeText(): string {
    if (this.hasSleepScore()) {
      return `${this.sleepScoreValue()} 分`;
    }
    return this.sleepText();
  }

  /** 三位数评分时缩小字号，确保「100 分」不超出圆形徽章 */
  private sleepBadgeFontSize(): number {
    const base = this.badgeValueFontSize();
    if (this.hasSleepScore() && this.sleepScoreValue() >= 100) {
      return Math.max(8, base - 2);
    }
    return base;
  }

  /** 睡眠徽章描边色：有评分按等级取色，否则沿用睡眠主色 */
  private sleepBadgeColor(): string {
    if (!this.hasSleepScore()) {
      return WearableConstants.SLEEP;
    }
    const level = this.sleepScoreLevel();
    if (level === 'EXCELLENT') {
      return WearableConstants.SCORE_EXCELLENT;
    }
    if (level === 'GOOD') {
      return WearableConstants.SCORE_GOOD;
    }
    if (level === 'FAIR') {
      return WearableConstants.SCORE_FAIR;
    }
    if (level === 'POOR') {
      return WearableConstants.SCORE_POOR;
    }
    return WearableConstants.SLEEP;
  }

  // MARK: - 设置页「睡眠评分构成」
  /** 分项得分文案：缺失 / 非数字显示「--」，0 分是有效值照常显示 */
  private formatSubScore(value: number | null): string {
    if (value === null || isNaN(value)) {
      return '--';
    }
    return `${Math.round(Math.min(100, Math.max(0, value)))}`;
  }

  private durationScoreText(): string {
    const data = this.watchSleep;
    return data === null ? '--' : this.formatSubScore(data.durationScore ?? null);
  }

  private regularityScoreText(): string {
    const data = this.watchSleep;
    return data === null ? '--' : this.formatSubScore(data.regularityScore ?? null);
  }

  private heartRateScoreText(): string {
    const data = this.watchSleep;
    return data === null ? '--' : this.formatSubScore(data.heartRateScore ?? null);
  }

  /** 数据完整度提示：LIMITED 说明依据不足，FULL 显示数据完整，无评分不伪造结论 */
  private completenessText(): string {
    const data = this.watchSleep;
    if (data === null || this.watchScoreValue() === null) {
      return '暂无评分数据';
    }
    const completeness = data.dataCompleteness;
    if (completeness === 'LIMITED') {
      return data.validDays > 0 ? `依据不足 · 有效 ${data.validDays} 天` : '依据不足';
    }
    if (completeness === 'FULL') {
      return '数据完整';
    }
    return '';
  }

  /** 完整度提示色：LIMITED 用琥珀色提醒依据不足，其余用弱提示色 */
  private completenessColor(): string {
    const data = this.watchSleep;
    if (data !== null && data.dataCompleteness === 'LIMITED') {
      return WearableConstants.SCORE_FAIR;
    }
    return WearableConstants.TEXT_TERTIARY;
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
    if (this.refreshing && this.errorMessage.length === 0) {
      return '刷新中';
    }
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

  // MARK: - 环形趋势的弧段计算
  /** 第 index 天弧段的起始角度（7 个 49° 槽位，从顶部略偏左开始） */
  private trendSlotStart(index: number): number {
    return -81.5 + index * 49;
  }

  private arcCommands(index: number, steps: number): string {
    const size: number = this.trendSize();
    const center: number = size / 2;
    const radius: number = this.trendRadius();
    const start: number = this.trendSlotStart(index);
    const ratio: number = Math.min(1, steps / this.maxTrendSteps());
    const end: number = start + 8 + 32 * ratio;
    const a0: number = start * Math.PI / 180;
    const a1: number = end * Math.PI / 180;
    const x0: number = center + radius * Math.cos(a0);
    const y0: number = center + radius * Math.sin(a0);
    const x1: number = center + radius * Math.cos(a1);
    const y1: number = center + radius * Math.sin(a1);
    return `M ${x0.toFixed(2)} ${y0.toFixed(2)} ` +
      `A ${radius.toFixed(2)} ${radius.toFixed(2)} 0 0 1 ${x1.toFixed(2)} ${y1.toFixed(2)}`;
  }

  private arcOpacity(steps: number): number {
    return 0.45 + 0.55 * Math.min(1, steps / this.maxTrendSteps());
  }

  private trendLabelX(index: number): number {
    const angle: number = (this.trendSlotStart(index) + 20) * Math.PI / 180;
    return Math.round(this.trendLabelRadius() * Math.cos(angle));
  }

  private trendLabelY(index: number): number {
    const angle: number = (this.trendSlotStart(index) + 20) * Math.PI / 180;
    return Math.round(this.trendLabelRadius() * Math.sin(angle));
  }

  // MARK: - 通用圆形控件
  @Builder
  RoundIconButton(icon: Resource, dx: number, dy: number, onTap: () => void) {
    Button({ type: ButtonType.Circle }) {
      Stack() {
        if (this.refreshing) {
          LoadingProgress()
            .width(this.roundButtonSize() * 0.5)
            .height(this.roundButtonSize() * 0.5)
            .color(WearableConstants.STEPS);
        } else {
          Image(icon)
            .width(this.roundButtonSize() * 0.5)
            .height(this.roundButtonSize() * 0.5)
            .objectFit(ImageFit.Contain);
        }
      }
      .width(this.roundButtonSize())
      .height(this.roundButtonSize());
    }
    .width(this.roundButtonSize())
    .height(this.roundButtonSize())
    .padding(0)
    .backgroundColor(WearableConstants.CARD)
    .border({ width: 1, color: WearableConstants.BORDER })
    .borderRadius(this.roundButtonSize() / 2)
    .enabled(!this.refreshing)
    .offset({ x: dx, y: dy })
    .onClick(() => onTap());
  }

  @Builder
  ActionButton(icon: Resource, label: string, refreshAction: boolean, onTap: () => void) {
    Column({ space: 3 }) {
      Button({ type: ButtonType.Circle }) {
        Stack() {
          if (refreshAction && this.refreshing) {
            LoadingProgress()
              .width(this.actionButtonSize() * 0.4)
              .height(this.actionButtonSize() * 0.4)
              .color(WearableConstants.STEPS);
          } else {
            Image(icon)
              .width(this.actionButtonSize() * 0.36)
              .height(this.actionButtonSize() * 0.36)
              .objectFit(ImageFit.Contain);
          }
        }
        .width(this.actionButtonSize())
        .height(this.actionButtonSize());
      }
      .width(this.actionButtonSize())
      .height(this.actionButtonSize())
      .padding(0)
      .backgroundColor(WearableConstants.CARD)
      .border({ width: 1, color: WearableConstants.BORDER })
      .borderRadius(this.actionButtonSize() / 2)
      .enabled(!(refreshAction && this.refreshing))
      .onClick(() => onTap());

      Text(label)
        .fontSize(7)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .maxLines(1);
    }
    .alignItems(HorizontalAlign.Center);
  }

  @Builder
  CircularBadge(label: string, value: string, color: string, dx: number, fontSize: number) {
    Column({ space: 0 }) {
      Text(value)
        .width('100%')
        .fontSize(fontSize)
        .fontWeight(FontWeight.Medium)
        .fontColor(color)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
      Text(label)
        .fontSize(6.5)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .maxLines(1);
    }
    .width(this.badgeSize())
    .height(this.badgeSize())
    .borderRadius(this.badgeSize() / 2)
    .backgroundColor(WearableConstants.CARD)
    .border({ width: 1.5, color: color })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .offset({ x: dx, y: this.badgeOffsetY() });
  }

  // MARK: - 今日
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
        .style({ strokeWidth: this.ringStroke(), enableSmoothEffect: true });

      Column({ space: 0 }) {
        Text(this.stepText())
          .fontSize(this.stepFontSize())
          .fontWeight(FontWeight.Bold)
          .fontColor(WearableConstants.TEXT_PRIMARY);
        Text('步')
          .fontSize(8)
          .fontColor(WearableConstants.TEXT_SECONDARY);
        Text(`目标 ${WearableConstants.STEP_TARGET}`)
          .fontSize(6.5)
          .fontColor(WearableConstants.TEXT_TERTIARY);
      }
      .alignItems(HorizontalAlign.Center);
    }
    .width(this.ringSize())
    .height(this.ringSize());
  }

  @Builder
  TodayPage() {
    Stack() {
      this.StepRing();

      Text('今日')
        .fontSize(8)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .offset({ x: -this.cornerOffset(), y: -this.cornerOffset() });

      this.RoundIconButton($r('app.media.ic_wear_refresh'),
        this.cornerOffset(), -this.cornerOffset(), () => {
          if (!this.refreshing) {
            this.loadAll();
          }
        });

      this.CircularBadge('睡眠', this.sleepBadgeText(), this.sleepBadgeColor(),
        -this.badgeOffsetX(), this.sleepBadgeFontSize());
      this.CircularBadge('静息心率', this.heartText(), WearableConstants.HEART,
        this.badgeOffsetX(), this.badgeValueFontSize());

      Text(this.statusText())
        .width(this.statusWidth())
        .fontSize(7)
        .fontColor(this.errorMessage.length > 0
          ? WearableConstants.ERROR : WearableConstants.TEXT_TERTIARY)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .offset({ y: this.statusOffsetY() });
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - 趋势
  @Builder
  TrendPage() {
    Stack() {
      Text('趋势')
        .fontSize(8)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .offset({ x: -this.cornerOffset(), y: -this.cornerOffset() });

      this.RoundIconButton($r('app.media.ic_wear_refresh'),
        this.cornerOffset(), -this.cornerOffset(), () => {
          if (!this.refreshing) {
            this.loadAll();
          }
        });

      if (this.trendRecords().length === 0) {
        Text('暂无趋势数据')
          .fontSize(9)
          .fontColor(WearableConstants.TEXT_TERTIARY);
      } else {
        Stack() {
          ForEach(this.trendRecords(), (record: HealthRecordVO, index: number) => {
            Path()
              .commands(this.arcCommands(index, record.steps))
              .width(this.trendSize())
              .height(this.trendSize())
              .fill(Color.Transparent)
              .stroke(record.recordDate === this.todayString()
                ? WearableConstants.STEPS : WearableConstants.STEPS_DIM)
              .strokeWidth(this.trendStroke())
              .strokeLineCap(LineCapStyle.Round)
              .opacity(record.recordDate === this.todayString()
                ? 1 : this.arcOpacity(record.steps));
          }, (record: HealthRecordVO) => record.recordDate);

          ForEach(this.trendRecords(), (record: HealthRecordVO, index: number) => {
            Text(this.dayLabel(record.recordDate))
              .width(14)
              .fontSize(6.5)
              .fontColor(record.recordDate === this.todayString()
                ? WearableConstants.STEPS : WearableConstants.TEXT_TERTIARY)
              .textAlign(TextAlign.Center)
              .offset({ x: this.trendLabelX(index), y: this.trendLabelY(index) });
          }, (record: HealthRecordVO) => record.recordDate + '-label');

          Column({ space: 0 }) {
            Text(this.avgStepsText())
              .fontSize(this.trendAvgFontSize())
              .fontWeight(FontWeight.Bold)
              .fontColor(WearableConstants.TEXT_PRIMARY);
            Text('日均步数')
              .fontSize(6.5)
              .fontColor(WearableConstants.TEXT_SECONDARY);
            Text(`最高 ${this.maxTrendSteps()}`)
              .fontSize(6)
              .fontColor(WearableConstants.TEXT_TERTIARY);
          }
          .alignItems(HorizontalAlign.Center);
        }
        .width(this.trendSize())
        .height(this.trendSize())
        .offset({ y: this.trendOffsetY() });
      }
    }
    .width('100%')
    .height('100%');
  }

  // MARK: - 设置页评分构成组件
  @Builder
  ScoreItem(label: string, value: string) {
    Column({ space: 1 }) {
      Text(value)
        .fontSize(9)
        .fontWeight(FontWeight.Medium)
        .fontColor(WearableConstants.TEXT_PRIMARY);
      Text(label)
        .fontSize(6)
        .fontColor(WearableConstants.TEXT_TERTIARY)
        .maxLines(1);
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center);
  }

  @Builder
  SleepScoreBreakdown() {
    Column({ space: 3 }) {
      Text('睡眠评分构成')
        .fontSize(7)
        .fontColor(WearableConstants.TEXT_SECONDARY);

      Row() {
        this.ScoreItem('时长', this.durationScoreText());
        this.ScoreItem('规律性', this.regularityScoreText());
        this.ScoreItem('静息心率', this.heartRateScoreText());
      }
      .width('100%');

      Text(this.completenessText())
        .width('100%')
        .fontSize(6)
        .fontColor(this.completenessColor())
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
    .width('100%')
    .padding({ top: 4, bottom: 4, left: 6, right: 6 })
    .backgroundColor(WearableConstants.CARD)
    .border({ width: 1, color: WearableConstants.BORDER })
    .borderRadius(10);
  }

  // MARK: - 设置
  @Builder
  SettingsPage() {
    Column() {
      Column({ space: 4 }) {
        Text('设置')
          .fontSize(9)
          .fontColor(WearableConstants.TEXT_SECONDARY);

        Text(this.accountLabel())
          .width('100%')
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(WearableConstants.TEXT_PRIMARY)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        Text(this.serverLabel())
          .width('100%')
          .fontSize(6.5)
          .fontColor(WearableConstants.TEXT_TERTIARY)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });

        this.SleepScoreBreakdown();

        Row({ space: 24 }) {
          this.ActionButton($r('app.media.ic_wear_refresh'), '刷新', true, () => {
            if (!this.refreshing) {
              this.loadAll();
            }
          });
          this.ActionButton($r('app.media.ic_wear_logout'), '退出', false, () => this.logout());
        }
        .alignItems(VerticalAlign.Top);

        Text(`更新 ${this.updatedAt.length > 0 ? this.updatedAt : '--'} · v1.0.0`)
          .fontSize(6)
          .fontColor(WearableConstants.TEXT_TERTIARY);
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
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(WearableConstants.TEXT_PRIMARY);

      Text(this.errorMessage.length > 0 ? this.errorMessage : '请稍后重试')
        .fontSize(8)
        .fontColor(WearableConstants.TEXT_SECONDARY)
        .textAlign(TextAlign.Center)
        .maxLines(3);

      this.ActionButton($r('app.media.ic_wear_refresh'), '重试', true, () => {
        if (!this.refreshing) {
          this.loadAll();
        }
      });

      Text('登录 / 服务器')
        .fontSize(8)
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
