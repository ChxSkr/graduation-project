import { BackButton } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { DateUtil } from '@campus/common';
import { IconConstants } from '@campus/common';
import { HealthIssueVO } from '@campus/common';
import { HealthRecordUpsertRequest } from '@campus/common';
import { HealthRecordVO } from '@campus/common';
import { HealthSummaryVO } from '@campus/common';
import { HealthViewModel } from '../viewmodel/HealthViewModel';

/** 补录日期选项 */
interface DayOption {
  date: string;
  label: string;
}

/** 统计周期选项 */
interface DaysOption {
  days: number;
  label: string;
}

/**
 * 健康生活页面
 * 今日概览 + 周期均值 + 趋势 + 规则分析结论 + AI 生活建议 + 每日记录 + 数据接入
 *
 * 数据全部来自后端 /health 接口（summary / advice / record / mock），
 * 页面只做展示与交互，不做本地假数据兜底；失败时区分「加载失败」与「暂无数据」。
 *
 * 视觉：浅蓝渐变底 + 大圆角白卡 + 胶囊图标 + 分段睡眠评分圆环 + 轻量条形趋势。
 *
 * 视觉：浅蓝渐变底色 + 大圆角白卡 + 柔和胶囊图标 + 分段圆环评分 + 轻量条形趋势。
 * 数据与交互保持原实现：今日概览、近 7 天趋势、规则分析结论、AI 生活建议、
 * 手动录入 / 模拟穿戴数据，以及加载中、无数据、失败 Toast 等分支均未改动。
 */
@Component
export struct HealthPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  private viewModel: HealthViewModel = new HealthViewModel();
  private scroller: Scroller = new Scroller();
  /** 摘要请求序号：快速切换周期时丢弃迟到的旧响应 */
  private loadSeq: number = 0;
  private readonly DAYS_OPTIONS: DaysOption[] = [
    { days: 7, label: '近 7 天' },
    { days: 14, label: '近 14 天' },
    { days: 30, label: '近 30 天' }
  ];
  /** 手动录入可选日期（今天 ~ 前 6 天），更早日期从「每日记录」点选 */
  private recentDates: DayOption[] = [];

  // MARK: - 视觉尺寸
  private readonly CARD_RADIUS: number = 22;
  private readonly RING_SIZE: number = 124;
  private readonly RING_STROKE: number = 11;
  private readonly BAR_HEIGHT: number = 72;
  private readonly BAR_WIDTH: number = 18;
  private readonly BAR_SLOT: number = 34;

  @State loadingSummary: boolean = true;
  @State refreshing: boolean = false;
  @State summaryError: string = '';
  @State summary: HealthSummaryVO | null = null;
  @State selectedDays: number = 7;

  @State adviceLoading: boolean = false;
  @State adviceText: string = '';
  @State adviceDays: number = 0;

  @State generating: boolean = false;
  @State showRecordForm: boolean = false;
  @State saving: boolean = false;
  @State formDate: string = '';
  @State stepsInput: string = '';
  @State sleepInput: string = '';
  @State heartInput: string = '';
  @State sportInput: string = '';
  @State caloriesInput: string = '';

  // MARK: - 视觉尺寸
  private readonly CARD_RADIUS: number = 22;
  private readonly RING_SIZE: number = 124;
  private readonly RING_STROKE: number = 11;
  private readonly BAR_HEIGHT: number = 72;
  private readonly BAR_WIDTH: number = 14;

  aboutToAppear(): void {
    this.formDate = this.todayString();
    this.recentDates = this.buildRecentDates();
    this.refresh();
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

  private getBgCard(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_CARD : ColorConstants.BG_CARD;
  }

  /** 页面渐变底：上浅下深，模拟参考图里冷白 → 浅蓝的过渡 */
  private getPageTop(): string {
    return this.isDarkMode ? '#0B1330' : '#F8FBFF';
  }

  private getPageBottom(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_PAGE : '#E9EFF8';
  }

  /** 胶囊图标 / 徽标底色：浅色模式取强调色的 12% 透明，深色模式用低亮白 */
  private getChipBg(accent: string): string {
    if (this.isDarkMode) {
      return ColorConstants.DARK_BG_TERTIARY;
    }
    return this.tint(accent, '1F');
  }

  /** 输入框与列表行的浅底 */
  private getFieldBg(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : '#F3F6FC';
  }

  /** 条形图底轨 / 空态图标底色 */
  private getTrackBg(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_TERTIARY : '#EDF1F8';
  }

  private getCardShadow(): string {
    return this.isDarkMode ? 'rgba(0, 0, 0, 0.36)' : 'rgba(23, 43, 99, 0.06)';
  }

  }

  private getPageBottom(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_PAGE : '#E9EFF8';
  }

  /** 胶囊图标 / 徽标底色：浅色模式取强调色的 12% 透明，深色模式用低亮白 */
  private getChipBg(accent: string): string {
    if (this.isDarkMode) {
      return ColorConstants.DARK_BG_TERTIARY;
    }
    return this.tint(accent, '1F');
  }

  /** 输入框底色 */
  private getFieldBg(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : '#F3F6FC';
  }

  /** 条形图底轨 / 空态图标底色 */
  private getTrackBg(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_TERTIARY : '#EDF1F8';
  }

  private getCardShadow(): string {
    return this.isDarkMode ? 'rgba(0, 0, 0, 0.36)' : 'rgba(23, 43, 99, 0.06)';
  }

  /** 把 #RRGGBB 转成带透明度的 #AARRGGBB */
  private tint(color: string, alpha: string): string {
    return '#' + alpha + color.substring(1);
  }

  private getLevelColor(level: string): string {
    if (level === 'good') {
      return ColorConstants.SUCCESS;
    }
    if (level === 'warn') {
      return '#F5554A';
    }
    return ColorConstants.WARNING;
  }

  private getLevelLabel(level: string): string {
    if (level === 'good') {
      return '良好';
    }
    if (level === 'warn') {
      return '预警';
    }
    return '提示';
  }

  // MARK: - 日期辅助方法
  private todayString(): string {
    return DateUtil.formatDate(new Date());
  }

  /** 标题副文案：今天 · 12月16日 */
  private todayLabel(): string {
    const now = new Date();
    return `${now.getMonth() + 1}月${now.getDate()}日`;
  }

  private dateOffsetString(offset: number): string {
    const date = new Date();
    date.setDate(date.getDate() - offset);
    return DateUtil.formatDate(date);
  }

  private buildRecentDates(): DayOption[] {
    const options: DayOption[] = [];
    for (let i = 0; i < 7; i++) {
      const date = this.dateOffsetString(i);
      let label = date.substring(5);
      if (i === 0) {
        label = '今天';
      } else if (i === 1) {
        label = '昨天';
      }
      options.push({ date: date, label: label });
    }
    return options;
  }

  private shortDate(date: string): string {
    return date.length >= 10 ? date.substring(5) : date;
  }

  private recordDayLabel(date: string): string {
    if (date === this.todayString()) {
      return '今天 ' + this.shortDate(date);
    }
    if (date === this.dateOffsetString(1)) {
      return '昨天 ' + this.shortDate(date);
    }
    return this.shortDate(date);
  }

  // MARK: - 数据加载
  private refresh(): void {
    this.loadSummary(true);
  }

  private async loadSummary(showLoading: boolean): Promise<void> {
    this.loadSeq++;
    const seq = this.loadSeq;
    if (showLoading) {
      this.loadingSummary = true;
    }
    this.summaryError = '';
    const result = await this.viewModel.loadSummary(this.selectedDays);
    if (seq !== this.loadSeq) {
      // 期间又发起了新的周期/刷新请求，丢弃本次结果
      return;
    }
    this.loadingSummary = false;
    if (result !== null) {
      this.summary = result;
      return;
    }
    const message = this.viewModel.getLastError();
    this.summaryError = message.length > 0 ? message : '加载失败，请稍后重试';
    if (this.summary !== null) {
      // 已有数据时保留旧内容，仅提示刷新失败
      CommonUtil.showToast(this.summaryError);
    }
  }

  private async onRefresh(): Promise<void> {
    this.refreshing = true;
    await this.loadSummary(false);
    this.refreshing = false;
  }

  private async switchDays(days: number): Promise<void> {
    if (this.selectedDays === days) {
      return;
    }
    this.selectedDays = days;
    // 周期变化后原建议的统计口径已失效，清空等待重新生成
    this.adviceText = '';
    this.adviceDays = 0;
    await this.loadSummary(true);
  }

  private async loadAdvice(): Promise<void> {
    if (this.adviceLoading) {
      return;
    }
    const days = this.selectedDays;
    this.adviceLoading = true;
    const result = await this.viewModel.loadAdvice(days);
    this.adviceLoading = false;
    if (result !== null) {
      this.adviceText = result.advice;
      this.adviceDays = days;
      CommonUtil.showToast('建议已生成');
    } else {
      const message = this.viewModel.getLastError();
      CommonUtil.showToast(message.length > 0 ? message : 'AI 建议生成失败，请稍后重试');
    }
  }

  private async generateMock(): Promise<void> {
    if (this.generating) {
      return;
    }
    this.generating = true;
    const success = await this.viewModel.generateMock(this.selectedDays);
    this.generating = false;
    if (success) {
      CommonUtil.showToast(`已生成近 ${this.selectedDays} 天模拟穿戴数据`);
      this.adviceText = '';
      this.adviceDays = 0;
      await this.loadSummary(false);
    } else {
      CommonUtil.showToast(this.viewModel.getLastError());
    }
  }

  private async saveRecord(): Promise<void> {
    if (this.saving) {
      return;
    }
    const request = this.buildRecordRequest();
    if (request === null) {
      return;
    }
    this.saving = true;
    const success = await this.viewModel.saveRecord(request);
    this.saving = false;
    if (success) {
      CommonUtil.showToast(`已保存 ${this.formDate} 的健康数据`);
      this.clearForm();
      this.showRecordForm = false;
      await this.loadSummary(false);
    } else {
      CommonUtil.showToast(this.viewModel.getLastError());
    }
  }

  // MARK: - 表单处理
  private fillForm(date: string): void {
    this.formDate = date;
    const record = this.findRecord(date);
    if (record === null) {
      this.clearForm();
      return;
    }
    this.stepsInput = `${record.steps}`;
    this.sleepInput = this.formatHoursInput(record.sleepMinutes);
    this.heartInput = this.hasValue(record.restHeartRate) ? `${record.restHeartRate}` : '';
    this.sportInput = this.hasValue(record.sportMinutes) ? `${record.sportMinutes}` : '';
    this.caloriesInput = this.hasValue(record.calories) ? `${record.calories}` : '';
  }

  private editRecord(record: HealthRecordVO): void {
    this.fillForm(record.recordDate);
    this.showRecordForm = true;
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 120);
  }

  private openTodayForm(): void {
    this.fillForm(this.todayString());
    this.showRecordForm = true;
    setTimeout(() => {
      this.scroller.scrollEdge(Edge.Bottom);
    }, 120);
  }

  private formatHoursInput(minutes: number): string {
    const hours = minutes / 60;
    if (hours % 1 === 0) {
      return `${hours}`;
    }
    // 保留两位小数，避免二次保存时分钟数被四舍五入后发生偏移
    return `${Math.round(hours * 100) / 100}`;
  }

  /** 标题副文案：今天 · 12月16日 */
  private todayLabel(): string {
    const now = new Date();
    return `${now.getMonth() + 1}月${now.getDate()}日`;
  }

  private parseOptionalInt(raw: string): number | null {
    const text = raw.trim();
    if (text.length === 0) {
      return null;
    }
    const value = parseInt(text);
    return isNaN(value) ? null : value;
  }

  private buildRecordRequest(): HealthRecordUpsertRequest | null {
    const steps = this.parseOptionalInt(this.stepsInput);
    if (steps === null || steps < 0 || steps > 100000) {
      CommonUtil.showToast('请输入有效的步数（0~100000）');
      return null;
    }
    const sleepText = this.sleepInput.trim();
    const sleepHours = sleepText.length === 0 ? NaN : parseFloat(sleepText);
    if (isNaN(sleepHours) || sleepHours < 0 || sleepHours > 24) {
      CommonUtil.showToast('请输入有效的睡眠时长（0~24 小时，可填小数）');
      return null;
    }
    const heart = this.parseOptionalInt(this.heartInput);
    if (heart !== null && (heart < 30 || heart > 220)) {
      CommonUtil.showToast('静息心率需在 30~220 之间');
      return null;
    }
    const sport = this.parseOptionalInt(this.sportInput);
    if (sport !== null && (sport < 0 || sport > 1440)) {
      CommonUtil.showToast('运动时长需在 0~1440 分钟之间');
      return null;
    }
    const calories = this.parseOptionalInt(this.caloriesInput);
    if (calories !== null && (calories < 0 || calories > 20000)) {
      CommonUtil.showToast('消耗热量需在 0~20000 千卡之间');
      return null;
    }

    const request: HealthRecordUpsertRequest = {
      recordDate: this.formDate,
      steps: steps,
      sleepMinutes: Math.round(sleepHours * 60),
      dataSource: 'manual'
    };
    if (heart !== null) {
      request.restHeartRate = heart;
    }
    if (sport !== null) {
      request.sportMinutes = sport;
    }
    if (calories !== null) {
      request.calories = calories;
    }
    return request;
  }

  private clearForm(): void {
    this.stepsInput = '';
    this.sleepInput = '';
    this.heartInput = '';
    this.sportInput = '';
    this.caloriesInput = '';
  }

  // MARK: - 数据辅助方法
  private records(): HealthRecordVO[] {
    return this.summary === null ? [] : this.summary.records;
  }

  private issues(): HealthIssueVO[] {
    return this.summary === null ? [] : this.summary.issues;
  }

  private hasData(): boolean {
    return this.summary !== null && this.summary.recordDays > 0;
  }

  private findRecord(date: string): HealthRecordVO | null {
    const list = this.records();
    for (let i = 0; i < list.length; i++) {
      if (list[i].recordDate === date) {
        return list[i];
      }
    }
    return null;
  }

  /** 今天是否有记录（后端按日期倒序返回，不能直接把第一条当成今天） */
  private getTodayRecord(): HealthRecordVO | null {
    return this.findRecord(this.todayString());
  }

  private getLatestRecord(): HealthRecordVO | null {
    const list = this.records();
    return list.length > 0 ? list[0] : null;
  }

  /** 趋势条目（旧→新排列） */
  private trendRecords(): HealthRecordVO[] {
    return this.records().slice().reverse();
  }

  private maxSteps(): number {
    let max = 1;
    this.trendRecords().forEach((record: HealthRecordVO) => {
      if (record.steps > max) {
        max = record.steps;
      }
    });
    return max;
  }

  private maxSleepHours(): number {
    let max = 1;
    this.trendRecords().forEach((record: HealthRecordVO) => {
      const hours = record.sleepMinutes / 60;
      if (hours > max) {
        max = hours;
      }
    });
    return max;
  }

  private formatSleep(minutes: number): string {
    const hours = Math.floor(minutes / 60);
    const rest = minutes % 60;
    return rest === 0 ? `${hours}h` : `${hours}h${rest}m`;
  }

  /** 千分位格式化，用于步数等较大数值 */
  private formatNumber(value: number): string {
    const text = `${value}`;
    let result = '';
    let count = 0;
    for (let i = text.length - 1; i >= 0; i--) {
      result = text.charAt(i) + result;
      count++;
      if (count % 3 === 0 && i > 0) {
        result = ',' + result;
      }
    }
    return result;
  }

  private hasValue(value: number | null | undefined): boolean {
    return value !== undefined && value !== null;
  }

  private optionalValue(value: number | null | undefined, unit: string): string {
    return this.hasValue(value) ? `${value}${unit}` : '--';
  }

  private sourceLabel(source: string): string {
    if (source === 'wearable') {
      return '模拟穿戴';
    }
    if (source === 'health_kit') {
      return '华为健康';
    }
    return '手动录入';
  }

  private recordSummary(record: HealthRecordVO): string {
    const parts: string[] = [
      `步数 ${this.formatNumber(record.steps)}`,
      `睡眠 ${this.formatSleep(record.sleepMinutes)}`
    ];
    if (this.hasValue(record.restHeartRate)) {
      parts.push(`心率 ${record.restHeartRate} 次/分`);
    }
    if (this.hasValue(record.sportMinutes)) {
      parts.push(`运动 ${record.sportMinutes} 分钟`);
    }
    if (this.hasValue(record.calories)) {
      parts.push(`${record.calories} 千卡`);
    }
    return parts.join(' · ');
  /** 数据来源文案（字段值不变，仅做展示映射） */
  private dataSourceLabel(): string {
    const record = this.getTodayRecord();
    if (record === null) {
      return '';
    }
    if (record.dataSource === 'manual') {
      return '手动录入';
    }
    if (record.dataSource === 'wearable') {
      return '穿戴设备';
    }
    if (record.dataSource === 'health_kit') {
      return '华为健康';
    }
    return record.dataSource;
  }

  private todayStepsText(): string {
    const record = this.getTodayRecord();
    return record === null ? '--' : this.formatNumber(record.steps);
  }

  private todaySleepText(): string {
    const record = this.getTodayRecord();
    return record === null ? '--' : this.formatSleep(record.sleepMinutes);
  }

  private todayHeartText(): string {
    const record = this.getTodayRecord();
    if (record === null || record.restHeartRate === undefined) {
      return '--';
    }
    return `${record.restHeartRate}次/分`;
  }

  private todaySportText(): string {
    const record = this.getTodayRecord();
    if (record === null || record.sportMinutes === undefined) {
      return '--';
    }
    return `${record.sportMinutes}分钟`;
  }

  // MARK: - 睡眠评分
  private hasSleepScore(): boolean {
    const summary = this.summary;
    if (summary === null) {
      return false;
    }
    const score = summary.sleepScore;
    if (score === undefined || score === null) {
      return false;
    }
    return !isNaN(score);
  }

  private sleepScoreValue(): number {
    const summary = this.summary;
    if (summary === null) {
      return 0;
    }
    const score = summary.sleepScore;
    if (score === undefined || score === null || isNaN(score)) {
      return 0;
    }
    return Math.min(100, Math.max(0, Math.round(score)));
  }

  private sleepScoreLevel(): string {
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

  private sleepLevelText(): string {
    const level = this.sleepScoreLevel();
    if (level === 'EXCELLENT') {
      return '优秀';
    }
    if (level === 'GOOD') {
      return '良好';
    }
    if (level === 'FAIR') {
      return '一般';
    }
    if (level === 'POOR') {
      return '较差';
    }
    return '';
  }

  /** 评分徽标文案：无评分显示占位，有评分但等级缺失时不显示等级 */
  private sleepScoreBadgeText(): string {
    if (!this.hasSleepScore()) {
      return this.loadingSummary ? '加载中' : '暂无评分';
    }
    return this.sleepLevelText();
  }

  /** 圆环中心文案：区分「加载中」与「暂无评分」，避免把未加载完显示成没有数据 */
  private sleepRingLabel(): string {
    if (this.hasSleepScore()) {
      return '睡眠评分';
    }
    return this.loadingSummary ? '正在加载' : '暂无评分';
  }

  private sleepLevelColor(): string {
    const level = this.sleepScoreLevel();
    if (level === 'EXCELLENT') {
      return ColorConstants.SUCCESS;
    }
    if (level === 'GOOD') {
      return ColorConstants.TEAL;
    }
    if (level === 'FAIR') {
      return ColorConstants.WARNING;
    }
    if (level === 'POOR') {
      return ColorConstants.ERROR;
    }
    return ColorConstants.PRIMARY;
  }

  private sleepLevelDesc(): string {
    const level = this.sleepScoreLevel();
    if (level === 'EXCELLENT') {
      return '睡眠充足且规律，继续保持当前作息。';
    }
    if (level === 'GOOD') {
      return '整体睡眠不错，注意保持规律作息。';
    }
    if (level === 'FAIR') {
      return '睡眠质量一般，建议适当提前入睡。';
    }
    if (level === 'POOR') {
      return '睡眠质量偏低，建议调整作息并减少熬夜。';
    }
    return '仅供日常参考，保持规律作息更有助于睡眠。';
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row({ space: 4 }) {
      BackButton({ color: this.getTextPrimary() });

      Column({ space: 3 }) {
        Text('健康生活')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .maxLines(1);

        Text('今天 · ' + this.todayLabel())
          .fontSize(11)
          .fontColor(this.getTextTertiary())
          .maxLines(1);
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);
    }
    .width('100%')
    .height(58 + this.statusBarHeight)
    .padding({ left: 6, right: 18, top: this.statusBarHeight })
    .alignItems(VerticalAlign.Center);
  }

  // MARK: - 通用小部件
  /** 卡片标题前的胶囊图标 */
  @Builder
  SectionIcon(icon: ResourceStr, accent: string) {
    Row() {
      Image(icon)
        .width(16)
        .height(16)
        .objectFit(ImageFit.Contain)
        .fillColor(accent);
    }
    .width(30)
    .height(30)
    .borderRadius(15)
    .backgroundColor(this.getChipBg(accent))
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center);
  }

  /** 卡片标题行：胶囊图标 + 标题 + 右侧胶囊文案（文案为空时不占位） */
  @Builder
  CardHeader(icon: ResourceStr, title: string, accent: string, badge: string, badgeColor: string) {
    Row({ space: 10 }) {
      this.SectionIcon(icon, accent);

      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .maxLines(1);

      if (badge.length > 0) {
        Text(badge)
          .fontSize(10)
          .fontColor(badgeColor)
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .backgroundColor(this.getChipBg(badgeColor))
          .borderRadius(9)
          .maxLines(1);
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center);
  }

  /** 空态：圆形图标 + 一行说明 */
  @Builder
  EmptyBlock(message: string) {
    Column({ space: 8 }) {
      Row() {
        Image(IconConstants.EMPTY)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary());
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor(this.getTrackBg())
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center);

      Text(message)
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .textAlign(TextAlign.Center)
        .lineHeight(18);
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 10, bottom: 10 });
  }

  // MARK: - 统计周期切换
  @Builder
  PeriodSwitcher() {
    Row() {
      ForEach(this.DAYS_OPTIONS, (item: DaysOption) => {
        Row() {
          Text(item.label)
            .fontSize(12)
            .fontWeight(this.selectedDays === item.days ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.selectedDays === item.days ? '#FFFFFF' : this.getTextSecondary())
            .maxLines(1);
        }
        .layoutWeight(1)
        .height(34)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.selectedDays === item.days ? ColorConstants.PRIMARY : ColorConstants.TRANSPARENT)
        .borderRadius(15)
        .onClick(() => this.switchDays(item.days));
      }, (item: DaysOption) => `${item.days}`)
    }
    .width('100%')
    .padding(3)
    .backgroundColor(this.getBgCard())
    .borderRadius(18)
    .shadow({ radius: 12, color: this.getCardShadow(), offsetX: 0, offsetY: 4 });

      if (badge.length > 0) {
        Text(badge)
          .fontSize(10)
          .fontColor(badgeColor)
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .backgroundColor(this.getChipBg(badgeColor))
          .borderRadius(9)
          .maxLines(1);
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center);
  }

  /** 空态：圆形图标 + 一行说明 */
  @Builder
  EmptyBlock(message: string) {
    Column({ space: 8 }) {
      Row() {
        Image(IconConstants.EMPTY)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary());
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor(this.getTrackBg())
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center);

      Text(message)
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .textAlign(TextAlign.Center)
        .lineHeight(18);
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 10, bottom: 10 });
  }

  // MARK: - 今日概览
  @Builder
  TodayCard() {
    Column({ space: 14 }) {
      this.CardHeader(IconConstants.ACTIVITY, '今日状态', ColorConstants.SUCCESS,
        this.shortDate(this.todayString()), this.getTextTertiary());
    Column({ space: 16 }) {
      this.CardHeader(IconConstants.ACTIVITY, '今日状态', ColorConstants.SUCCESS,
        this.dataSourceLabel(), this.getTextTertiary());

      Row({ space: 12 }) {
        this.SleepScoreRing();

        if (this.getTodayRecord() !== null) {
          Column({ space: 12 }) {
            Row({ space: 12 }) {
              this.MetricItem(IconConstants.RUN,
                this.formatNumber((this.getTodayRecord() as HealthRecordVO).steps), '步数', ColorConstants.PRIMARY);
              this.MetricItem(IconConstants.MOON,
                this.formatSleep((this.getTodayRecord() as HealthRecordVO).sleepMinutes), '睡眠', ColorConstants.VIOLET);
        if (this.getTodayRecord() === null) {
          Column() {
            this.EmptyBlock(this.loadingSummary ? '加载中...' : '今日暂无数据\n可在下方录入或生成模拟数据');
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
        } else {
          Column({ space: 14 }) {
            Row({ space: 12 }) {
              this.MetricItem(IconConstants.RUN, this.todayStepsText(), '步数', ColorConstants.PRIMARY);
              this.MetricItem(IconConstants.MOON, this.todaySleepText(), '睡眠', ColorConstants.VIOLET);
            }
            .width('100%');

            Row({ space: 12 }) {
              this.MetricItem(IconConstants.HEART,
                this.optionalValue((this.getTodayRecord() as HealthRecordVO).restHeartRate, '次/分'),
                '静息心率', ColorConstants.ROSE);
              this.MetricItem(IconConstants.SPORT,
                this.optionalValue((this.getTodayRecord() as HealthRecordVO).sportMinutes, '分钟'),
                '运动', ColorConstants.SKY);
              this.MetricItem(IconConstants.HEART, this.todayHeartText(), '静息心率', ColorConstants.ROSE);
              this.MetricItem(IconConstants.SPORT, this.todaySportText(), '运动', ColorConstants.SKY);
            }
            .width('100%');
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
        } else {
          Column({ space: 6 }) {
            Text('今天还没有记录')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextSecondary())
              .width('100%');

            Text(this.getLatestRecord() !== null
              ? `最近一次：${this.recordDayLabel((this.getLatestRecord() as HealthRecordVO).recordDate)} · `
                + `${this.formatNumber((this.getLatestRecord() as HealthRecordVO).steps)} 步 · `
                + `${this.formatSleep((this.getLatestRecord() as HealthRecordVO).sleepMinutes)}`
              : '录入今天的步数与睡眠后，这里会展示当日概览')
              .fontSize(11)
              .fontColor(this.getTextTertiary())
              .lineHeight(17)
              .width('100%');

            Row() {
              Text('录入今日数据')
                .fontSize(11)
                .fontColor(ColorConstants.PRIMARY)
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .backgroundColor(this.getChipBg(ColorConstants.PRIMARY))
                .borderRadius(12)
                .onClick(() => this.openTodayForm());
            }
            .width('100%')
            .justifyContent(FlexAlign.Start);
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);

      if (this.getTodayRecord() !== null) {
        Text('数据来源：' + this.sourceLabel((this.getTodayRecord() as HealthRecordVO).dataSource))
          .fontSize(10)
          .fontColor(this.getTextTertiary())
          .width('100%');
      }

      // 睡眠评分：等级徽标 + 说明（无评分时圆环内已提示，此处只留占位说明）
      Row({ space: 8 }) {
        if (this.hasSleepScore() && this.sleepScoreBadgeText().length > 0) {
          Text(this.sleepScoreBadgeText())
            .fontSize(10)
            .fontColor(this.sleepLevelColor())
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .backgroundColor(this.getChipBg(this.sleepLevelColor()))
            .borderRadius(9)
            .maxLines(1);
        }

        Text(this.hasSleepScore() ? this.sleepLevelDesc()
          : (this.loadingSummary ? '正在获取睡眠评分' : '记录睡眠数据后可生成睡眠评分'))
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .layoutWeight(1)
          .lineHeight(18);
      }

      // 睡眠评分：等级徽标 + 说明（无评分时圆环内已提示「暂无评分」，此处只留占位说明）
      Row({ space: 8 }) {
        if (this.hasSleepScore() && this.sleepScoreBadgeText().length > 0) {
          Text(this.sleepScoreBadgeText())
            .fontSize(10)
            .fontColor(this.hasSleepScore() ? this.sleepLevelColor() : this.getTextTertiary())
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .backgroundColor(this.hasSleepScore()
              ? this.getChipBg(this.sleepLevelColor()) : this.getTrackBg())
            .borderRadius(9)
            .maxLines(1);
        }

        Text(this.hasSleepScore() ? this.sleepLevelDesc()
          : (this.loadingSummary ? '正在获取今日睡眠评分' : '记录睡眠数据后可生成睡眠评分'))
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .layoutWeight(1)
          .lineHeight(18);
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .padding(18)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  /**
   * 分段睡眠评分圆环
   * 四段均按 score/100 的比例在各自 90° 区间内填充（total=400 时弧长 = 0.9×score 度），
   * 因此环越长代表分数越高，段间留白固定，不引入额外指标。
   */
  @Builder
  SleepRingArc(score: number, color: string, angle: number) {
    Progress({ value: score, total: 400, type: ProgressType.Ring })
      .width(this.RING_SIZE)
      .height(this.RING_SIZE)
      .color(color)
      .backgroundColor(ColorConstants.TRANSPARENT)
      .style({ strokeWidth: this.RING_STROKE, enableSmoothEffect: true })
      .rotate({ angle: angle });
  }

  @Builder
  SleepScoreRing() {
    Stack() {
      Progress({ value: 0, total: 100, type: ProgressType.Ring })
        .width(this.RING_SIZE)
        .height(this.RING_SIZE)
        .color(ColorConstants.TRANSPARENT)
        .backgroundColor(this.getTrackBg())
        .style({ strokeWidth: this.RING_STROKE });

      if (this.hasSleepScore()) {
        this.SleepRingArc(this.sleepScoreValue(), ColorConstants.SKY, 0);
        this.SleepRingArc(this.sleepScoreValue(), ColorConstants.VIOLET, 90);
        this.SleepRingArc(this.sleepScoreValue(), ColorConstants.ROSE, 180);
        this.SleepRingArc(this.sleepScoreValue(), ColorConstants.TEAL, 270);
      }

      Column({ space: 1 }) {
        Text(this.hasSleepScore() ? `${this.sleepScoreValue()}` : '--')
          .fontSize(36)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.hasSleepScore() ? this.getTextPrimary() : this.getTextTertiary());

        Text(this.sleepRingLabel())
          .fontSize(10)
          .fontColor(this.getTextTertiary());
      }
      .alignItems(HorizontalAlign.Center);
    }
    .width(this.RING_SIZE)
    .height(this.RING_SIZE);
  }

  @Builder
  MetricItem(icon: ResourceStr, value: string, label: string, accent: string) {
    Column({ space: 4 }) {
      Row() {
        Image(icon)
          .width(13)
          .height(13)
          .objectFit(ImageFit.Contain)
          .fillColor(accent);
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .backgroundColor(this.getChipBg(accent))
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center);

      Text(label)
        .fontSize(10)
        .fontColor(this.getTextTertiary())
        .maxLines(1);

      Text(value)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start);
  }

  // MARK: - 周期均值
  @Builder
  OverviewCard() {
    Column({ space: 14 }) {
      this.CardHeader(IconConstants.CHART, '周期概览', ColorConstants.SKY,
        `已记录 ${this.summary === null ? 0 : this.summary.recordDays}/${this.selectedDays} 天`,
        ColorConstants.PRIMARY);

      Row({ space: 10 }) {
        this.AvgItem('日均步数',
          this.summary === null ? '--' : this.formatNumber(this.summary.avgSteps));
        this.AvgItem('日均睡眠',
          this.summary === null ? '--' : this.formatSleep(this.summary.avgSleepMinutes));
        this.AvgItem('日均心率',
          this.summary === null ? '--' : this.optionalValue(this.summary.avgRestHeartRate, ''));
        this.AvgItem('日均运动',
          this.summary === null ? '--' : this.optionalValue(this.summary.avgSportMinutes, ''));
      }
      .width('100%')
      .alignItems(VerticalAlign.Top);
    }
    .width('100%')
    .padding(18)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  MetricItem(icon: ResourceStr, value: string, label: string, accent: string) {
    Column({ space: 4 }) {
      Row() {
        Image(icon)
          .width(13)
          .height(13)
          .objectFit(ImageFit.Contain)
          .fillColor(accent);
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .backgroundColor(this.getChipBg(accent))
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center);

      Text(label)
        .fontSize(10)
        .fontColor(this.getTextTertiary())
        .maxLines(1);

      Text(value)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .maxLines(1);
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start);
  }

  @Builder
  AvgItem(label: string, value: string) {
    Column({ space: 5 }) {
      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      Text(label)
        .fontSize(10)
        .fontColor(this.getTextTertiary())
        .maxLines(1);
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 10, bottom: 10 })
    .backgroundColor(this.getFieldBg())
    .borderRadius(14);
  }

  // MARK: - 近 N 天趋势
  @Builder
  TrendCard() {
    Column({ space: 14 }) {
      this.CardHeader(IconConstants.ACTIVITY, `近 ${this.selectedDays} 天趋势`, ColorConstants.SKY,
        `${this.records().length} 天有记录`, ColorConstants.PRIMARY);

      if (this.trendRecords().length === 0) {
        this.EmptyBlock('暂无数据');
  TrendCard() {
    Column({ space: 14 }) {
      this.CardHeader(IconConstants.CHART, '近 7 天趋势', ColorConstants.SKY, '7 天', ColorConstants.PRIMARY);

      if (this.trendRecords().length === 0) {
        this.EmptyBlock(this.loadingSummary ? '加载中...' : '暂无数据');
      } else {
        Text('步数')
          .fontSize(11)
          .fontColor(this.getTextSecondary())
          .width('100%');

        Scroll() {
          Row({ space: 6 }) {
            ForEach(this.trendRecords(), (record: HealthRecordVO) => {
              this.TrendBar(record.steps / this.maxSteps(), `${record.recordDate.substring(5)}`,
                this.formatNumber(record.steps), ColorConstants.SKY, ColorConstants.PRIMARY);
            }, (record: HealthRecordVO) => 's' + record.recordDate)
          }
          .alignItems(VerticalAlign.Bottom)
          .padding({ left: 2, right: 2 });
        Row({ space: 4 }) {
          ForEach(this.trendRecords(), (record: HealthRecordVO) => {
            this.TrendBar(record.steps / this.maxSteps(), `${record.recordDate.substring(5)}`,
              this.formatNumber(record.steps), ColorConstants.SKY, ColorConstants.PRIMARY);
          }, (record: HealthRecordVO) => 's' + record.recordDate);
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom);

        Text('睡眠（小时）')
          .fontSize(11)
          .fontColor(this.getTextSecondary())
          .width('100%');

        Scroll() {
          Row({ space: 6 }) {
            ForEach(this.trendRecords(), (record: HealthRecordVO) => {
              this.TrendBar(record.sleepMinutes / 60 / this.maxSleepHours(),
                `${record.recordDate.substring(5)}`, this.formatSleep(record.sleepMinutes),
                '#B79BFF', ColorConstants.VIOLET);
            }, (record: HealthRecordVO) => 'l' + record.recordDate)
          }
          .alignItems(VerticalAlign.Bottom)
          .padding({ left: 2, right: 2 });
        Row({ space: 4 }) {
          ForEach(this.trendRecords(), (record: HealthRecordVO) => {
            this.TrendBar(record.sleepMinutes / 60 / this.maxSleepHours(),
              `${record.recordDate.substring(5)}`, this.formatSleep(record.sleepMinutes),
              '#B79BFF', ColorConstants.VIOLET);
          }, (record: HealthRecordVO) => 'l' + record.recordDate);
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom);
      }
    }
    .width('100%')
    .padding(18)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  @Builder
  TrendBar(ratio: number, label: string, valueText: string, colorStart: string, colorEnd: string) {
    Column({ space: 6 }) {
      Text(valueText)
        .fontSize(9)
        .fontColor(this.getTextTertiary())
        .maxLines(1);

      Stack({ alignContent: Alignment.Bottom }) {
        Column()
          .width(this.BAR_WIDTH)
          .height(this.BAR_HEIGHT)
          .borderRadius(this.BAR_WIDTH / 2)
          .backgroundColor(this.getTrackBg());

        Column()
          .width(this.BAR_WIDTH)
          .height(Math.max(6, Math.round(Math.min(1, ratio) * this.BAR_HEIGHT)))
          .borderRadius(this.BAR_WIDTH / 2)
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [
              [colorStart, 0],
              [colorEnd, 1]
            ]
          });
      }
      .width(this.BAR_WIDTH)
      .height(this.BAR_HEIGHT);

      Text(label)
        .fontSize(9)
        .fontColor(this.getTextTertiary())
        .maxLines(1);
    }
    .width(this.BAR_SLOT)
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 规则分析结论
  @Builder
  AnalysisCard() {
    Column({ space: 13 }) {
      this.CardHeader(IconConstants.INFO, '健康分析', ColorConstants.WARNING, '规则引擎', this.getTextTertiary());

      if (this.issues().length === 0) {
        this.EmptyBlock('暂无分析结论');
      } else {
        ForEach(this.issues(), (issue: HealthIssueVO) => {
      this.CardHeader(IconConstants.INFO, '健康分析', ColorConstants.WARNING, '', this.getTextTertiary());

      if (this.summary === null) {
        this.EmptyBlock(this.loadingSummary ? '分析中...' : '暂无分析数据');
      } else {
        ForEach(this.summary.issues, (issue: HealthIssueVO) => {
          Row({ space: 10 }) {
            Row() {
              Column()
                .width(7)
                .height(7)
                .borderRadius(4)
                .backgroundColor(this.getLevelColor(issue.level));
            }
            .width(20)
            .height(20)
            .borderRadius(10)
            .backgroundColor(this.getChipBg(this.getLevelColor(issue.level)))
            .justifyContent(FlexAlign.Center)
            .alignItems(VerticalAlign.Center)
            .margin({ top: 1 });

            Column({ space: 3 }) {
              Row({ space: 6 }) {
                Text(issue.name)
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.getTextPrimary());

                Text(this.getLevelLabel(issue.level))
                  .fontSize(9)
                  .fontColor(this.getLevelColor(issue.level))
                  .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                  .backgroundColor(this.getChipBg(this.getLevelColor(issue.level)))
                  .borderRadius(8);
              }
              .alignItems(VerticalAlign.Center);

              Text(issue.message)
                .fontSize(13)
                .fontColor(this.getTextSecondary())
                .lineHeight(19);
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start);
            Text(issue.message)
              .fontSize(13)
              .fontColor(this.getTextSecondary())
              .layoutWeight(1)
              .lineHeight(20);
          }
          .width('100%')
          .alignItems(VerticalAlign.Top);
        }, (issue: HealthIssueVO) => issue.name + issue.level)
      }
    }
    .width('100%')
    .padding(18)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  // MARK: - AI 生活建议
  @Builder
  AdviceCard() {
    Column({ space: 14 }) {
      this.CardHeader(IconConstants.IDEA, 'AI 生活建议', ColorConstants.VIOLET,
        `基于近 ${this.adviceDays > 0 ? this.adviceDays : this.selectedDays} 天数据`, this.getTextTertiary());
      this.CardHeader(IconConstants.IDEA, 'AI 生活建议', ColorConstants.VIOLET, '近 7 天', this.getTextTertiary());

      if (this.adviceLoading) {
        Row({ space: 8 }) {
          LoadingProgress()
            .width(18)
            .height(18)
            .color(ColorConstants.PRIMARY);

          Text('AI 正在结合你的生活数据生成建议...')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .layoutWeight(1);
        }
        .width('100%')
        .padding({ top: 6, bottom: 6 })
        .alignItems(VerticalAlign.Center);
      } else if (this.adviceText.length > 0) {
        Text(this.adviceText)
          .fontSize(13)
          .fontColor(this.getTextSecondary())
          .width('100%')
          .lineHeight(22);
      } else {
        Text('还没有生成建议。点击下方按钮，AI 将结合你的步数、睡眠、心率与运动数据进行个性化分析。')
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .lineHeight(20);
      }

      Button(this.adviceText.length > 0 ? '重新生成建议' : '生成 AI 建议')
        .type(ButtonType.Capsule)
        .width('100%')
        .height(44)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor(ColorConstants.PRIMARY)
        .shadow({ radius: 12, color: 'rgba(10, 89, 247, 0.24)', offsetX: 0, offsetY: 4 })
        .enabled(!this.adviceLoading)
        .onClick(() => this.loadAdvice());

      Text('AI 建议仅供健康生活参考，不作为医疗诊断依据')
        .fontSize(10)
        .fontColor(this.getTextTertiary())
        .width('100%');
    }
    .width('100%')
    .padding(18)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  // MARK: - 每日记录
  @Builder
  HistoryCard() {
    Column({ space: 12 }) {
      this.CardHeader(IconConstants.CLOCK, '每日记录', ColorConstants.TEAL,
        '点击某天可补录/修改', this.getTextTertiary());

      ForEach(this.records(), (record: HealthRecordVO) => {
        Row({ space: 10 }) {
          Column({ space: 5 }) {
            Row({ space: 6 }) {
              Text(this.recordDayLabel(record.recordDate))
                .fontSize(13)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.getTextPrimary())
                .maxLines(1);

              Text(this.sourceLabel(record.dataSource))
                .fontSize(9)
                .fontColor(ColorConstants.PRIMARY)
                .padding({ left: 7, right: 7, top: 2, bottom: 2 })
                .backgroundColor(this.getChipBg(ColorConstants.PRIMARY))
                .borderRadius(8)
                .maxLines(1);
            }
            .width('100%')
            .alignItems(VerticalAlign.Center);

            Text(this.recordSummary(record))
              .fontSize(11)
              .fontColor(this.getTextTertiary())
              .width('100%')
              .maxLines(2)
              .lineHeight(16)
              .textOverflow({ overflow: TextOverflow.Ellipsis });
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);

          Image(IconConstants.CHEVRON_RIGHT)
            .width(12)
            .height(12)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary());
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .backgroundColor(this.getFieldBg())
        .borderRadius(14)
        .alignItems(VerticalAlign.Center)
        .onClick(() => this.editRecord(record));
      }, (record: HealthRecordVO) => record.recordDate)
    }
    .width('100%')
    .padding(18)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  // MARK: - 数据接入
  @Builder
  ActionsCard() {
    Column({ space: 14 }) {
      this.CardHeader(IconConstants.EDIT, '数据接入', ColorConstants.TEAL, '', this.getTextTertiary());

      Row({ space: 10 }) {
        Button(this.showRecordForm ? '收起录入' : '手动录入数据')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(44)
          .fontSize(13)
          .fontColor(ColorConstants.PRIMARY)
          .backgroundColor(this.getChipBg(ColorConstants.PRIMARY))
          .onClick(() => {
            if (this.showRecordForm) {
              this.showRecordForm = false;
              return;
            }
            this.fillForm(this.todayString());
            this.showRecordForm = true;
          });

        Button(this.generating ? '生成中...' : '生成模拟穿戴数据')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(44)
          .fontSize(13)
          .fontColor('#FFFFFF')
          .backgroundColor(ColorConstants.SUCCESS)
          .enabled(!this.generating)
          .onClick(() => this.generateMock());
      }
      .width('100%');

      Text(`生成模拟穿戴数据会覆盖近 ${this.selectedDays} 天已有记录，仅用于演示`)
        .fontSize(10)
        .fontColor(this.getTextTertiary())
        .width('100%');

      if (this.showRecordForm) {
        Column({ space: 12 }) {
          Row() {
            Text(this.findRecord(this.formDate) !== null ? '编辑健康数据' : '录入健康数据')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary());

            Blank();

            Text(this.formDate)
              .fontSize(11)
              .fontColor(ColorConstants.PRIMARY)
              .padding({ left: 9, right: 9, top: 3, bottom: 3 })
              .backgroundColor(this.getChipBg(ColorConstants.PRIMARY))
              .borderRadius(9);
          }
          .width('100%')
          .alignItems(VerticalAlign.Center);

          Text('选择日期（近 7 天；更早日期可在「每日记录」中点选）')
            .fontSize(10)
          Text('录入今日数据（同一天重复保存将覆盖）')
            .fontSize(11)
            .fontColor(this.getTextTertiary())
            .width('100%');

          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.recentDates, (option: DayOption) => {
                Text(option.label)
                  .fontSize(11)
                  .fontColor(this.formDate === option.date ? '#FFFFFF' : this.getTextSecondary())
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor(this.formDate === option.date ? ColorConstants.PRIMARY : this.getFieldBg())
                  .borderRadius(13)
                  .onClick(() => this.fillForm(option.date));
              }, (option: DayOption) => option.date)
            }
            .padding({ left: 1, right: 1 });
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(32)
          .align(Alignment.Start);

          Row({ space: 10 }) {
            this.FormField('步数 *', this.stepsInput, InputType.Number, (v: string) => {
              this.stepsInput = v;
            });
            this.FormField('睡眠(小时) *', this.sleepInput, InputType.NUMBER_DECIMAL, (v: string) => {
              this.sleepInput = v;
            });
          }
          .width('100%');

          Row({ space: 10 }) {
            this.FormField('静息心率', this.heartInput, InputType.Number, (v: string) => {
              this.heartInput = v;
            });
            this.FormField('运动(分钟)', this.sportInput, InputType.Number, (v: string) => {
              this.sportInput = v;
            });
          }
          .width('100%');

          Row({ space: 10 }) {
            this.FormField('消耗(千卡)', this.caloriesInput, InputType.Number, (v: string) => {
              this.caloriesInput = v;
            });
            Blank().layoutWeight(1);
          }
          .width('100%');

          Text('同一天重复保存将覆盖原有记录，保存后数据来源记为「手动录入」')
            .fontSize(10)
            .fontColor(this.getTextTertiary())
            .width('100%');

          Button(this.saving ? '保存中...' : `保存 ${this.formDate} 数据`)
            .type(ButtonType.Capsule)
            .width('100%')
            .height(44)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor(ColorConstants.PRIMARY)
            .enabled(!this.saving)
            .onClick(() => this.saveRecord());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ top: 2 });
      }
    }
    .width('100%')
    .padding(18)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  @Builder
  FormField(label: string, value: string, inputType: InputType, onChange: (v: string) => void) {
  FormField(label: string, value: string, onChange: (v: string) => void) {
    Column({ space: 5 }) {
      Text(label)
        .fontSize(11)
        .fontColor(this.getTextTertiary());

      TextInput({ text: value, placeholder: '请输入' })
        .type(inputType)
        .type(InputType.Number)
        .height(42)
        .fontSize(14)
        .padding({ left: 12, right: 12 })
        .backgroundColor(this.getFieldBg())
        .fontColor(this.getTextPrimary())
        .placeholderColor(this.getTextTertiary())
        .borderRadius(12)
        .onChange((v: string) => onChange(v));
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start);
  }

  // MARK: - 空态 / 错误态
  @Builder
  EmptyGuideCard() {
    Column({ space: 10 }) {
      Row() {
        Image(IconConstants.ACTIVITY)
          .width(20)
          .height(20)
          .objectFit(ImageFit.Contain)
          .fillColor(ColorConstants.SUCCESS);
      }
      .width(52)
      .height(52)
      .borderRadius(26)
      .backgroundColor(this.getChipBg(ColorConstants.SUCCESS))
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center);

      Text('还没有健康数据')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());

      Text('录入今天的步数与睡眠，或使用下方「生成模拟穿戴数据」先体验完整分析。')
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .textAlign(TextAlign.Center)
        .lineHeight(18);

      Button('录入今日数据')
        .type(ButtonType.Capsule)
        .height(40)
        .fontSize(13)
        .fontColor('#FFFFFF')
        .backgroundColor(ColorConstants.PRIMARY)
        .margin({ top: 4 })
        .onClick(() => this.openTodayForm());
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  @Builder
  LoadingCard() {
    Column({ space: 10 }) {
      LoadingProgress()
        .width(32)
        .height(32)
        .color(ColorConstants.PRIMARY);

      Text('加载中...')
        .fontSize(12)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .height(220)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS);
  }

  @Builder
  ErrorCard() {
    Column({ space: 10 }) {
      Row() {
        Image(IconConstants.WARNING)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor(ColorConstants.WARNING);
      }
      .width(52)
      .height(52)
      .borderRadius(26)
      .backgroundColor(this.getChipBg(ColorConstants.WARNING))
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Center);

      Text('健康数据加载失败')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());

      Text(this.summaryError.length > 0 ? this.summaryError : '请检查网络后重试')
        .fontSize(12)
        .fontColor(this.getTextTertiary())
        .textAlign(TextAlign.Center)
        .lineHeight(18);

      Button('重新加载')
        .type(ButtonType.Capsule)
        .height(40)
        .fontSize(13)
        .fontColor('#FFFFFF')
        .backgroundColor(ColorConstants.PRIMARY)
        .margin({ top: 4 })
        .onClick(() => this.refresh());
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.getBgCard())
    .borderRadius(this.CARD_RADIUS)
    .shadow({ radius: 18, color: this.getCardShadow(), offsetX: 0, offsetY: 6 });
  }

  @Builder
  RefreshErrorBanner() {
    Row({ space: 8 }) {
      Image(IconConstants.WARNING)
        .width(15)
        .height(15)
        .objectFit(ImageFit.Contain)
        .fillColor(ColorConstants.WARNING);

      Text('刷新失败：' + this.summaryError)
        .fontSize(11)
        .fontColor(this.getTextSecondary())
        .layoutWeight(1)
        .maxLines(2)
        .lineHeight(16);

      Text('重试')
        .fontSize(11)
        .fontColor(ColorConstants.PRIMARY)
        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
        .backgroundColor(this.getChipBg(ColorConstants.PRIMARY))
        .borderRadius(9)
        .onClick(() => this.refresh());
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_CARD : '#FFF7EC')
    .borderRadius(14)
    .alignItems(VerticalAlign.Center);
  }

  build() {
    Column() {
      this.NavBar();

      Refresh({ refreshing: $$this.refreshing }) {
        Scroll(this.scroller) {
          Column({ space: 14 }) {
            if (this.loadingSummary && this.summary === null) {
              this.LoadingCard();
            } else if (this.summary === null) {
              this.ErrorCard();
            } else {
              if (this.summaryError.length > 0) {
                this.RefreshErrorBanner();
              }
              this.PeriodSwitcher();
              if (this.hasData()) {
                this.TodayCard();
                this.OverviewCard();
                this.TrendCard();
                this.AnalysisCard();
                this.AdviceCard();
                this.HistoryCard();
              } else {
                this.EmptyGuideCard();
              }
              this.ActionsCard();
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4, bottom: 28 });
      Scroll() {
        Column({ space: 14 }) {
          this.TodayCard();
          this.TrendCard();
          this.AnalysisCard();
          this.AdviceCard();
          this.ActionsCard();
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .width('100%')
        .height('100%')
        .align(Alignment.Top);
        .padding({ left: 16, right: 16, top: 4, bottom: 28 });
      }
      .onRefreshing(() => this.onRefresh())
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [this.getPageTop(), 0],
        [this.getPageBottom(), 1]
      ]
    });
  }
}
