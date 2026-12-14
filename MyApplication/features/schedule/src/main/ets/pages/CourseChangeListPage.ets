import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { BackButton } from '@campus/common';
import { CourseChangeApi } from '@campus/common';
import { CourseChangeVO } from '@campus/common';
import { Logger } from '@campus/common';

/** 状态筛选项 */
interface ChangeFilterItem {
  key: string;
  label: string;
}

/**
 * 我的调课申请（教师端）
 * 展示本人提交的调课申请及审批状态，支持按状态筛选
 */
@Component
export struct CourseChangeListPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State changes: CourseChangeVO[] = [];
  @State status: string = '';
  @State loading: boolean = true;

  private readonly filters: ChangeFilterItem[] = [
    { key: '', label: '全部' },
    { key: 'pending', label: '待审批' },
    { key: 'approved', label: '已通过' },
    { key: 'rejected', label: '已驳回' }
  ];
  private weekDays: string[] = ['一', '二', '三', '四', '五', '六', '日'];

  aboutToAppear(): void {
    this.loadChanges();
  }

  // MARK: - 颜色辅助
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

  private statusName(s: string): string {
    if (s === 'approved') return '已通过';
    if (s === 'rejected') return '已驳回';
    return '待审批';
  }

  private statusColor(s: string): string {
    if (s === 'approved') return '#16A34A';
    if (s === 'rejected') return '#DC2626';
    return '#D97706';
  }

  private dayText(day?: number): string {
    if (!day || day < 1 || day > 7) return '';
    return '周' + this.weekDays[day - 1];
  }

  private timeText(day?: number, start?: number, end?: number): string {
    if (!start || !end) return '';
    return this.dayText(day) + ' 第' + start + '-' + end + '节';
  }

  private async loadChanges(): Promise<void> {
    this.loading = true;
    try {
      this.changes = await CourseChangeApi.my();
    } catch (e) {
      Logger.error('CourseChangeListPage loadChanges failed: ' + JSON.stringify(e));
      this.changes = [];
    } finally {
      this.loading = false;
    }
  }

  private selectFilter(key: string): void {
    if (this.status === key) return;
    this.status = key;
  }

  // 按当前筛选条件过滤（本地过滤，避免重复请求）
  private filteredChanges(): CourseChangeVO[] {
    if (this.status === '') {
      return this.changes;
    }
    return this.changes.filter(c => c.status === this.status);
  }

  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('我的调课申请')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Column()
        .width(60)
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 8, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard())
  }

  @Builder
  FilterTabs() {
    Row({ space: 8 }) {
      ForEach(this.filters, (f: ChangeFilterItem) => {
        Text(f.label)
          .fontSize(13)
          .fontColor(this.status === f.key ? '#FFFFFF' : this.getTextSecondary())
          .fontWeight(this.status === f.key ? FontWeight.Medium : FontWeight.Normal)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .backgroundColor(this.status === f.key ? ColorConstants.PRIMARY : this.getBgCard())
          .borderRadius(16)
          .onClick(() => this.selectFilter(f.key));
      }, (f: ChangeFilterItem) => f.key)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 14, bottom: 4 })
  }

  @Builder
  ChangeList() {
    Column({ space: 0 }) {
      if (this.filteredChanges().length === 0) {
        Column({ space: 8 }) {
          Image(IconConstants.CALENDAR)
            .width(36)
            .height(36)
            .objectFit(ImageFit.Contain)
            .margin({ top: 16, bottom: 4 });
          Text(this.loading ? '加载中...' : '暂无调课申请')
            .fontSize(14)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 20, bottom: 40 });
      } else {
        ForEach(this.filteredChanges(), (item: CourseChangeVO, index: number) => {
          Column({ space: 8 }) {
            Row() {
              Text(item.courseName || '未知课程')
                .fontSize(15)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.getTextPrimary())
                .layoutWeight(1);
              Text(this.statusName(item.status))
                .fontSize(12)
                .fontColor(this.statusColor(item.status))
                .fontWeight(FontWeight.Medium);
            }
            .width('100%');

            Text('原：' + this.timeText(item.oldDayOfWeek, item.oldStartSection, item.oldEndSection)
              + ' · ' + (item.oldClassroom || '未设置'))
              .fontSize(12)
              .fontColor(this.getTextTertiary())
              .width('100%');

            Text('新：' + this.timeText(item.newDayOfWeek, item.newStartSection, item.newEndSection)
              + ' · ' + (item.newClassroom || '未设置'))
              .fontSize(12)
              .fontColor(ColorConstants.PRIMARY)
              .width('100%');

            Text('理由：' + (item.reason || '无')
              + (item.reviewRemark ? '（审批备注：' + item.reviewRemark + '）' : ''))
              .fontSize(12)
              .fontColor(this.getTextSecondary())
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%');
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor(this.getBgCard())
          .borderRadius(14)
          .margin({ top: 10 });
        }, (item: CourseChangeVO, index: number) => item.id + index)
      }
    }
    .width('100%')
  }

  build() {
    Column() {
      this.NavBar();
      Scroll() {
        Column() {
          this.FilterTabs();
          this.ChangeList();
        }
        .width('100%')
        .padding({ top: 4, bottom: 32 })
        .alignItems(HorizontalAlign.Center);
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
