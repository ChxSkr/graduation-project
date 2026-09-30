import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { CardApi, MonthlySummary } from '@campus/common';
import { ApiError } from '@campus/common';
import { ConsumptionRecord } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 消费记录页面
 * 分类筛选（全部/充值/消费）+ 月度统计概览 + 按月分组展示记录列表
 */
@Component
export struct RecordPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State allRecords: ConsumptionRecord[] = [];
  @State monthlySummaries: MonthlySummary[] = [];
  @State filterType: string = 'all'; // all | recharge | consume
  @State loading: boolean = false;

  aboutToAppear(): void {
    this.loadData();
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
  private async loadData(): Promise<void> {
    this.loading = true;
    try {
      const records = await CardApi.listRecords();
      const summaries = await CardApi.monthlySummary();
      this.allRecords = records;
      this.monthlySummaries = summaries;
      Logger.info('RecordPage loaded: ' + records.length + ' records, ' + summaries.length + ' summaries');
    } catch (e) {
      const err = e as ApiError;
      Logger.error('RecordPage loadData failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '加载记录失败');
    } finally {
      this.loading = false;
    }
  }

  // MARK: - 筛选与分组
  private getFilteredRecords(): ConsumptionRecord[] {
    if (this.filterType === 'all') {
      return this.allRecords;
    }
    return this.allRecords.filter((r: ConsumptionRecord) => r.type === this.filterType);
  }

  // 按月分组，返回 [{ month, records }] 按月份降序
  // ⚠️ 时间字段缺失的记录归入「未知月份」分组，绝不 continue 丢弃（曾因字段名不匹配静默丢光全部记录）
  private getGroupedRecords(): MonthGroup[] {
    const filtered = this.getFilteredRecords();
    const monthMap = new Map<string, ConsumptionRecord[]>();

    for (const record of filtered) {
      const month = (record.time && record.time.length >= 7)
        ? record.time.substring(0, 7) // YYYY-MM
        : UNKNOWN_MONTH;
      if (!monthMap.has(month)) {
        monthMap.set(month, []);
      }
      monthMap.get(month)!.push(record);
    }

    const groups: MonthGroup[] = [];
    monthMap.forEach((records: ConsumptionRecord[], month: string) => {
      groups.push({ month: month, records: records });
    });
    // 按月份降序排序；未知月份固定排在最后
    groups.sort((a: MonthGroup, b: MonthGroup) => {
      if (a.month === UNKNOWN_MONTH) {
        return 1;
      }
      if (b.month === UNKNOWN_MONTH) {
        return -1;
      }
      return b.month.localeCompare(a.month);
    });
    return groups;
  }

  // 当月统计概览（取最新一条 monthlySummary，或基于当前过滤数据计算）
  private getCurrentMonthSummary(): MonthlySummary | null {
    if (this.monthlySummaries.length === 0) {
      return null;
    }
    // 取最近一个月（按 month 降序）
    const sorted = this.monthlySummaries.slice().sort((a: MonthlySummary, b: MonthlySummary) =>
      b.month.localeCompare(a.month));
    return sorted[0];
  }

  // 概览标题的月份前缀：取最近有记录的月份，无数据时回退「本月」
  private getSummaryMonthPrefix(): string {
    const summary = this.getCurrentMonthSummary();
    return summary ? summary.month + ' ' : '本月';
  }

  // MARK: - 筛选切换
  private onFilterChange(type: string): void {
    if (this.filterType !== type) {
      this.filterType = type;
    }
  }

  // MARK: - 记录展示辅助
  private getRecordIcon(record: ConsumptionRecord): ResourceStr {
    return record.type === 'recharge' ? IconConstants.MONEY : IconConstants.CART;
  }

  private getRecordAmountText(record: ConsumptionRecord): string {
    const prefix = record.type === 'recharge' ? '+' : '-';
    return prefix + CommonUtil.formatMoney(Math.abs(record.amount));
  }

  private getRecordAmountColor(record: ConsumptionRecord): string {
    return record.type === 'recharge' ? ColorConstants.IOS_GREEN : ColorConstants.IOS_RED;
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('消费记录')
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

  // MARK: - 分类筛选
  @Builder
  FilterBar() {
    Row() {
      ForEach([
        { type: 'all', label: '全部' },
        { type: 'recharge', label: '充值' },
        { type: 'consume', label: '消费' }
      ], (item: FilterItem) => {
        Column() {
          Text(item.label)
            .fontSize(14)
            .fontWeight(this.filterType === item.type ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.filterType === item.type ? ColorConstants.PRIMARY : this.getTextSecondary());
        }
        .layoutWeight(1)
        .height(36)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.filterType === item.type ? this.getBgCard() : ColorConstants.TRANSPARENT)
        .borderRadius(18)
        .onClick(() => this.onFilterChange(item.type));
      }, (item: FilterItem) => item.type)
    }
    .width('100%')
    .height(40)
    .padding({ left: 2, right: 2 })
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
    .borderRadius(20)
    .clip(true);
  }

  // MARK: - 月度统计概览
  @Builder
  SummarySection() {
    Row() {
      Column({ space: 4 }) {
        Text(this.getSummaryMonthPrefix() + '充值')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
        Text('¥' + CommonUtil.formatMoney(this.getCurrentMonthSummary()?.totalRecharge ?? 0))
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorConstants.IOS_GREEN);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center);

      Divider()
        .vertical(true)
        .height(32)
        .color(this.getDividerColor());

      Column({ space: 4 }) {
        Text(this.getSummaryMonthPrefix() + '消费')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
        Text('¥' + CommonUtil.formatMoney(this.getCurrentMonthSummary()?.totalConsume ?? 0))
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorConstants.IOS_RED);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center);
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .shadow({
      radius: 12,
      color: 'rgba(20, 40, 90, 0.08)',
      offsetX: 0,
      offsetY: 4
    });
  }

  // MARK: - 单条记录
  @Builder
  RecordItemRow(record: ConsumptionRecord, isLast: boolean) {
    Row() {
      // 类型图标
      Stack() {
        Image(this.getRecordIcon(record))
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain);
      }
      .width(40)
      .height(40)
      .borderRadius(12)
      .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
      .margin({ right: 12 });

      // 中部信息
      Column({ space: 2 }) {
        Text(record.location || (record.type === 'recharge' ? '充值' : '消费'))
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

      // 金额
      Text(this.getRecordAmountText(record))
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getRecordAmountColor(record));
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 10, bottom: 10 });

    if (!isLast) {
      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5)
        .margin({ left: 68, right: 16 });
    }
  }

  // MARK: - 月份分组
  @Builder
  MonthGroupSection(group: MonthGroup) {
    Column({ space: 0 }) {
      // 月份标题
      Row() {
        Text(group.month)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1);
        Text(group.records.length + ' 笔')
          .fontSize(12)
          .fontColor(this.getTextTertiary());
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 10 });

      ForEach(group.records, (record: ConsumptionRecord, index: number) => {
        this.RecordItemRow(record, index === group.records.length - 1);
      }, (record: ConsumptionRecord) => record.id)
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

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.EMPTY)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);
      Text('暂无消费记录')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Column() {
      this.NavBar();

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5);

      if (this.loading) {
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
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center);
      } else {
        Scroll() {
          Column({ space: 14 }) {
            // 分类筛选
            this.FilterBar();

            // 月度统计概览
            this.SummarySection();

            // 按月分组的记录
            if (this.getGroupedRecords().length === 0) {
              this.EmptyState();
            } else {
              ForEach(this.getGroupedRecords(), (group: MonthGroup) => {
                this.MonthGroupSection(group);
              }, (group: MonthGroup) => group.month)
            }
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 14, bottom: 24 });
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}

/**
 * 时间字段缺失时的兜底分组名
 */
const UNKNOWN_MONTH: string = '未知月份';

/**
 * 筛选项（内部类型）
 */
interface FilterItem {
  type: string;
  label: string;
}

/**
 * 月度分组（内部类型）
 */
interface MonthGroup {
  month: string;
  records: ConsumptionRecord[];
}
