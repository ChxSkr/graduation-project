import { BackButton } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { HealthIssueVO } from '@campus/common';
import { HealthRecordUpsertRequest } from '@campus/common';
import { HealthRecordVO } from '@campus/common';
import { HealthSummaryVO } from '@campus/common';
import { HealthViewModel } from '../viewmodel/HealthViewModel';

/**
 * 健康生活页面
 * 今日概览 + 近 7 天趋势 + 规则分析结论 + AI 生活建议 + 数据接入（手动录入 / 模拟穿戴数据）
 */
@Component
export struct HealthPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  private viewModel: HealthViewModel = new HealthViewModel();

  @State loadingSummary: boolean = true;
  @State summary: HealthSummaryVO | null = null;
  @State adviceLoading: boolean = false;
  @State adviceText: string = '';
  @State generating: boolean = false;
  @State showRecordForm: boolean = false;
  @State saving: boolean = false;
  @State stepsInput: string = '';
  @State sleepInput: string = '';
  @State heartInput: string = '';
  @State sportInput: string = '';
  @State caloriesInput: string = '';

  aboutToAppear(): void {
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

  private getBgPage(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_PAGE : ColorConstants.BG_PAGE;
  }

  private getBgCard(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_CARD : ColorConstants.BG_CARD;
  }

  private getBgInput(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY;
  }

  private getDividerColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER;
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

  // MARK: - 数据加载
  private refresh(): void {
    this.loadSummary();
  }

  private async loadSummary(): Promise<void> {
    this.loadingSummary = this.summary === null;
    const result = await this.viewModel.loadSummary(7);
    this.loadingSummary = false;
    if (result !== null) {
      this.summary = result;
    }
  }

  private async loadAdvice(): Promise<void> {
    if (this.adviceLoading) {
      return;
    }
    this.adviceLoading = true;
    const result = await this.viewModel.loadAdvice(7);
    this.adviceLoading = false;
    if (result !== null) {
      this.adviceText = result.advice;
      CommonUtil.showToast('建议已生成');
    } else {
      CommonUtil.showToast('AI 建议生成失败，请稍后重试');
    }
  }

  private async generateMock(): Promise<void> {
    if (this.generating) {
      return;
    }
    this.generating = true;
    const success = await this.viewModel.generateMock(7);
    this.generating = false;
    if (success) {
      CommonUtil.showToast('已生成近 7 天模拟穿戴数据');
      this.loadSummary();
    } else {
      CommonUtil.showToast('生成失败，请稍后重试');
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
      CommonUtil.showToast('保存成功');
      this.clearForm();
      this.showRecordForm = false;
      this.loadSummary();
    } else {
      CommonUtil.showToast('保存失败，请检查数据后重试');
    }
  }

  // MARK: - 表单处理
  private todayString(): string {
    const now = new Date();
    const month = now.getMonth() + 1;
    const day = now.getDate();
    const mm = month < 10 ? '0' + month : '' + month;
    const dd = day < 10 ? '0' + day : '' + day;
    return `${now.getFullYear()}-${mm}-${dd}`;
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
      CommonUtil.showToast('请输入有效的睡眠时长（0~24 小时）');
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
      recordDate: this.todayString(),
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
  private getTodayRecord(): HealthRecordVO | null {
    if (this.summary === null || this.summary.records.length === 0) {
      return null;
    }
    return this.summary.records[0];
  }

  /** 趋势条目（旧→新排列） */
  private trendRecords(): HealthRecordVO[] {
    if (this.summary === null) {
      return [];
    }
    return this.summary.records.slice().reverse();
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
    Row() {
      BackButton();

      Text('健康生活')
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

  // MARK: - 今日概览
  @Builder
  TodayCard() {
    Column({ space: 12 }) {
      Row() {
        Text('今日概览')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary());
        Blank();
        if (this.getTodayRecord() !== null) {
          Text('来源：' + (this.getTodayRecord() as HealthRecordVO).dataSource)
            .fontSize(11)
            .fontColor(this.getTextTertiary());
        }
      }
      .width('100%');

      if (this.getTodayRecord() === null) {
        Text(this.loadingSummary ? '加载中...' : '今日暂无数据，可在下方录入或生成模拟数据')
          .fontSize(13)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 14, bottom: 14 });
      } else {
        Row({ space: 8 }) {
          this.MetricItem(IconConstants.RUN, this.formatNumber((this.getTodayRecord() as HealthRecordVO).steps), '步数');
          this.MetricItem(IconConstants.MOON,
            this.formatSleep((this.getTodayRecord() as HealthRecordVO).sleepMinutes), '睡眠');
          this.MetricItem(IconConstants.ACTIVITY,
            (this.getTodayRecord() as HealthRecordVO).restHeartRate !== undefined
              ? `${(this.getTodayRecord() as HealthRecordVO).restHeartRate}次/分` : '--', '静息心率');
          this.MetricItem(IconConstants.SPORT,
            (this.getTodayRecord() as HealthRecordVO).sportMinutes !== undefined
              ? `${(this.getTodayRecord() as HealthRecordVO).sportMinutes}分钟` : '--', '运动');
        }
        .width('100%')
        .alignItems(VerticalAlign.Top);
      }

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5);

      this.SleepScoreBlock();
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 });
  }

  @Builder
  MetricItem(icon: ResourceStr, value: string, label: string) {
    Column({ space: 6 }) {
      Image(icon)
        .width(20)
        .height(20)
        .objectFit(ImageFit.Contain)
        .fillColor(ColorConstants.PRIMARY);
      Text(value)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .maxLines(1);
      Text(label)
        .fontSize(11)
        .fontColor(this.getTextTertiary());
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .padding({ top: 8, bottom: 8 });
  }

  private formatNumber(value: number): string {
    return `${value}`;
  }

  @Builder
  SleepScoreBlock() {
    Row({ space: 14 }) {
      Stack() {
        Progress({
          value: this.hasSleepScore() ? this.sleepScoreValue() : 0,
          total: 100,
          type: ProgressType.Ring
        })
          .width(64)
          .height(64)
          .color(this.sleepLevelColor())
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_TERTIARY : ColorConstants.BG_TERTIARY)
          .style({ strokeWidth: 6, enableSmoothEffect: true });

        Column({ space: 0 }) {
          Text(this.hasSleepScore() ? `${this.sleepScoreValue()}` : '--')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.hasSleepScore() ? this.sleepLevelColor() : this.getTextTertiary());
          if (this.hasSleepScore()) {
            Text('分')
              .fontSize(9)
              .fontColor(this.getTextTertiary());
          }
        }
        .alignItems(HorizontalAlign.Center);
      }
      .width(64)
      .height(64);

      Column({ space: 5 }) {
        Row({ space: 8 }) {
          Text('睡眠评分')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary());
          if (this.sleepScoreBadgeText().length > 0) {
            Text(this.sleepScoreBadgeText())
              .fontSize(11)
              .fontColor(this.hasSleepScore() ? this.sleepLevelColor() : this.getTextTertiary())
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_TERTIARY : ColorConstants.BG_TERTIARY)
              .borderRadius(9);
          }
        }
        .width('100%');

        Text(this.hasSleepScore() ? this.sleepLevelDesc()
          : (this.loadingSummary ? '正在获取今日睡眠评分' : '记录睡眠数据后可生成睡眠评分'))
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .lineHeight(17)
          .width('100%');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding(12)
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
    .borderRadius(12);
  }

  // MARK: - 近 7 天趋势
  @Builder
  TrendCard() {
    Column({ space: 12 }) {
      Text('近 7 天趋势')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());

      if (this.trendRecords().length === 0) {
        Text('暂无数据')
          .fontSize(13)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 10, bottom: 10 });
      } else {
        Text('步数')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
          .width('100%');
        Scroll() {
          Row({ space: 14 }) {
            ForEach(this.trendRecords(), (record: HealthRecordVO) => {
              this.TrendBar(record.steps / this.maxSteps(), `${record.recordDate.substring(5)}`,
                `${record.steps}`, ColorConstants.PRIMARY);
            }, (record: HealthRecordVO) => 's' + record.recordDate)
          }
          .alignItems(VerticalAlign.Bottom)
          .padding({ left: 4, right: 4 });
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .align(Alignment.Start);

        Text('睡眠（小时）')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
          .width('100%');
        Scroll() {
          Row({ space: 14 }) {
            ForEach(this.trendRecords(), (record: HealthRecordVO) => {
              this.TrendBar(record.sleepMinutes / 60 / this.maxSleepHours(),
                `${record.recordDate.substring(5)}`, this.formatSleep(record.sleepMinutes), '#00C2CB');
            }, (record: HealthRecordVO) => 'l' + record.recordDate)
          }
          .alignItems(VerticalAlign.Bottom)
          .padding({ left: 4, right: 4 });
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .align(Alignment.Start);
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 });
  }

  @Builder
  TrendBar(ratio: number, label: string, valueText: string, color: string) {
    Column({ space: 4 }) {
      Text(valueText)
        .fontSize(9)
        .fontColor(this.getTextTertiary());
      Column()
        .width(26)
        .height(Math.max(6, Math.round(ratio * 64)))
        .borderRadius(6)
        .backgroundColor(color);
      Text(label)
        .fontSize(9)
        .fontColor(this.getTextTertiary());
    }
    .alignItems(HorizontalAlign.Center);
  }

  // MARK: - 规则分析结论
  @Builder
  AnalysisCard() {
    Column({ space: 12 }) {
      Text('健康分析')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());

      if (this.summary === null) {
        Text(this.loadingSummary ? '分析中...' : '暂无分析数据')
          .fontSize(13)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 10, bottom: 10 });
      } else {
        ForEach(this.summary.issues, (issue: HealthIssueVO, index: number) => {
          Row({ space: 10 }) {
            Column()
              .width(8)
              .height(8)
              .borderRadius(4)
              .backgroundColor(this.getLevelColor(issue.level))
              .margin({ top: 6 });

            Text(issue.message)
              .fontSize(13)
              .fontColor(this.getTextSecondary())
              .layoutWeight(1)
              .lineHeight(19);
          }
          .width('100%')
          .alignItems(VerticalAlign.Top);

          if (index < this.summary!.issues.length - 1) {
            Divider()
              .color(this.getDividerColor())
              .strokeWidth(0.5);
          }
        }, (issue: HealthIssueVO) => issue.name + issue.level)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 });
  }

  // MARK: - AI 生活建议
  @Builder
  AdviceCard() {
    Column({ space: 12 }) {
      Row() {
        Image(IconConstants.IDEA)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor(ColorConstants.PRIMARY);
        Text('AI 生活建议')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .margin({ left: 6 });
        Blank();
        Text('基于近 7 天数据')
          .fontSize(11)
          .fontColor(this.getTextTertiary());
      }
      .width('100%');

      if (this.adviceLoading) {
        Row({ space: 8 }) {
          LoadingProgress()
            .width(18)
            .height(18)
            .color(ColorConstants.PRIMARY);
          Text('AI 正在结合你的生活数据生成建议...')
            .fontSize(13)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 });
      } else if (this.adviceText.length > 0) {
        Text(this.adviceText)
          .fontSize(13)
          .fontColor(this.getTextSecondary())
          .width('100%')
          .lineHeight(21);
      } else {
        Text('还没有生成建议。点击下方按钮，AI 将结合你的步数、睡眠、心率与运动数据进行个性化分析。')
          .fontSize(13)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .lineHeight(20);
      }

      Button(this.adviceText.length > 0 ? '重新生成建议' : '生成 AI 建议')
        .type(ButtonType.Capsule)
        .width('100%')
        .height(42)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor(ColorConstants.PRIMARY)
        .enabled(!this.adviceLoading)
        .onClick(() => this.loadAdvice());
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 });
  }

  // MARK: - 数据接入
  @Builder
  ActionsCard() {
    Column({ space: 12 }) {
      Text('数据接入')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary());

      Row({ space: 10 }) {
        Button(this.showRecordForm ? '收起录入' : '手动录入今日数据')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor(ColorConstants.PRIMARY)
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .onClick(() => {
            this.showRecordForm = !this.showRecordForm;
          });

        Button(this.generating ? '生成中...' : '生成模拟穿戴数据')
          .type(ButtonType.Capsule)
          .layoutWeight(1)
          .height(42)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor(ColorConstants.SUCCESS)
          .enabled(!this.generating)
          .onClick(() => this.generateMock());
      }
      .width('100%');

      if (this.showRecordForm) {
        Column({ space: 10 }) {
          Text('录入今日数据（同一天重复保存将覆盖）')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .width('100%');

          Row({ space: 10 }) {
            this.FormField('步数 *', this.stepsInput, (v: string) => {
              this.stepsInput = v;
            });
            this.FormField('睡眠(小时) *', this.sleepInput, (v: string) => {
              this.sleepInput = v;
            });
          }
          .width('100%');

          Row({ space: 10 }) {
            this.FormField('静息心率', this.heartInput, (v: string) => {
              this.heartInput = v;
            });
            this.FormField('运动(分钟)', this.sportInput, (v: string) => {
              this.sportInput = v;
            });
          }
          .width('100%');

          Row({ space: 10 }) {
            this.FormField('消耗(千卡)', this.caloriesInput, (v: string) => {
              this.caloriesInput = v;
            });
            Blank().layoutWeight(1);
          }
          .width('100%');

          Button(this.saving ? '保存中...' : '保存今日数据')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(42)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor(ColorConstants.PRIMARY)
            .enabled(!this.saving)
            .onClick(() => this.saveRecord());
        }
        .width('100%')
        .padding({ top: 6 });
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .shadow({ radius: 16, color: 'rgba(20, 40, 90, 0.08)', offsetX: 0, offsetY: 4 });
  }

  @Builder
  FormField(label: string, value: string, onChange: (v: string) => void) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(11)
        .fontColor(this.getTextTertiary());
      TextInput({ text: value, placeholder: '请输入' })
        .type(InputType.Number)
        .height(40)
        .fontSize(14)
        .backgroundColor(this.getBgInput())
        .fontColor(this.getTextPrimary())
        .placeholderColor(this.getTextTertiary())
        .borderRadius(8)
        .onChange((v: string) => onChange(v));
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start);
  }

  build() {
    Column() {
      this.NavBar();

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5);

      Scroll() {
        Column({ space: 14 }) {
          this.TodayCard();
          this.TrendCard();
          this.AnalysisCard();
          this.AdviceCard();
          this.ActionsCard();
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
