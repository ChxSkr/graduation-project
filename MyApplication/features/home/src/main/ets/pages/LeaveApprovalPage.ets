import { Logger } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { IconConstants } from '@campus/common';
import { LeaveApi } from '@campus/common';
import { LeaveVO } from '@campus/common';

/** 状态筛选项 */
interface FilterItem {
  key: string;
  label: string;
}

/**
 * 请假处理（教师端 Tab4）
 * 辅导员：审批本班学生请假；课程教师：只读同步副本
 */
@Component
export struct LeaveApprovalPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageProp('isCounselor') isCounselor: number = 0;

  @State leaves: LeaveVO[] = [];
  @State status: string = 'pending';
  @State loading: boolean = true;

  private readonly filters: FilterItem[] = [
    { key: 'pending', label: '待审批' },
    { key: 'approved', label: '已通过' },
    { key: 'rejected', label: '已驳回' },
    { key: '', label: '全部' }
  ];

  aboutToAppear(): void {
    this.loadLeaves();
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

  private getDividerColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER;
  }

  private typeName(t: string): string {
    if (t === 'sick') return '病假';
    if (t === 'official') return '公务假';
    return '事假';
  }

  private statusName(s: string): string {
    if (s === 'approved') return '已通过';
    if (s === 'rejected') return '已驳回';
    return '待审批';
  }

  private canReview(): boolean {
    return this.isCounselor === 1;
  }

  private async loadLeaves(): Promise<void> {
    this.loading = true;
    try {
      const status = this.status === '' ? undefined : this.status;
      this.leaves = this.canReview()
        ? await LeaveApi.listCounselorLeaves(status)
        : await LeaveApi.listTeacherLeaves(status);
    } catch (e) {
      Logger.error('LeaveApprovalPage loadLeaves failed: ' + JSON.stringify(e));
      this.leaves = [];
    } finally {
      this.loading = false;
    }
  }

  private selectFilter(key: string): void {
    if (this.status === key) return;
    this.status = key;
    this.loadLeaves();
  }

  private async review(id: number, approved: boolean): Promise<void> {
    if (!this.canReview()) {
      CommonUtil.showToast('仅辅导员可审批请假');
      return;
    }
    try {
      await LeaveApi.reviewLeave(id, approved, '');
      CommonUtil.showToast(approved ? '已通过该请假申请' : '已驳回该请假申请');
      this.loadLeaves();
    } catch (e) {
      Logger.error('LeaveApprovalPage review failed: ' + JSON.stringify(e));
      CommonUtil.showToast('操作失败，请重试');
    }
  }

  @Builder
  FilterTabs() {
    Row({ space: 8 }) {
      ForEach(this.filters, (f: FilterItem, index: number) => {
        Text(f.label)
          .fontSize(13)
          .fontColor(this.status === f.key ? '#FFFFFF' : this.getTextSecondary())
          .fontWeight(this.status === f.key ? FontWeight.Medium : FontWeight.Normal)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .backgroundColor(this.status === f.key ? ColorConstants.PRIMARY : this.getBgCard())
          .borderRadius(16)
          .onClick(() => this.selectFilter(f.key));
      }, (f: FilterItem) => f.key)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 14, bottom: 4 });
  }

  @Builder
  LeaveList() {
    Column({ space: 0 }) {
      if (this.leaves.length === 0) {
        Column({ space: 8 }) {
          Image(IconConstants.CHECK_CIRCLE)
            .width(36)
            .height(36)
            .objectFit(ImageFit.Contain)
            .margin({ top: 16, bottom: 4 });
          Text(this.loading ? '加载中...' : '暂无相关请假申请')
            .fontSize(14)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 20, bottom: 40 });
      } else {
        ForEach(this.leaves, (item: LeaveVO, index: number) => {
          Column({ space: 8 }) {
            Row() {
              Column({ space: 4 }) {
                Text((item.userName || '学生') + ' · ' + (item.courseName || '未知课程'))
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.getTextPrimary());
                Text(this.typeName(item.type) + ' · ' + item.startDate + ' ~ ' + item.endDate + ' · ' + (item.duration ?? 0) + ' 天')
                  .fontSize(11)
                  .fontColor(this.getTextTertiary());
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1);

              Text(this.statusName(item.status))
                .fontSize(11)
                .fontColor(item.status === 'approved' ? '#16A34A' : (item.status === 'rejected' ? '#DC2626' : '#D97706'))
                .fontWeight(FontWeight.Medium);
            }
            .width('100%');

            Text((item.reason || '无') + (item.reviewRemark ? '（备注：' + item.reviewRemark + '）' : ''))
              .fontSize(12)
              .fontColor(this.getTextSecondary())
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%');

            if (this.canReview() && item.status === 'pending') {
              Row({ space: 12 }) {
                Text('驳回')
                  .fontSize(13)
                  .fontColor('#DC2626')
                  .layoutWeight(1)
                  .textAlign(TextAlign.Center)
                  .padding({ top: 9, bottom: 9 })
                  .borderRadius(10)
                  .border({ width: 1, color: '#DC2626' })
                  .onClick(() => this.review(Number(item.id), false));
                Text('通过')
                  .fontSize(13)
                  .fontColor('#FFFFFF')
                  .fontWeight(FontWeight.Medium)
                  .layoutWeight(1)
                  .textAlign(TextAlign.Center)
                  .padding({ top: 9, bottom: 9 })
                  .backgroundColor(ColorConstants.PRIMARY)
                  .borderRadius(10)
                  .onClick(() => this.review(Number(item.id), true));
              }
              .width('100%')
              .margin({ top: 4 });
            }
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor(this.getBgCard())
          .borderRadius(14)
          .margin({ top: 10 });
        }, (item: LeaveVO, index: number) =>
          item.id + '#' + item.status + '#' + (item.reviewRemark ?? '') + '#' + index)
      }
    }
    .width('100%')
  }

  build() {
    Column() {
      Column() {
        Text(this.canReview() ? '请假审批' : '请假同步')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        Text(this.canReview() ? '处理本班学生请假申请' : '课程教师只读副本')
          .fontSize(12)
          .fontColor('rgba(255, 255, 255, 0.85)')
          .margin({ top: 4 });
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 48, bottom: 20 })
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [
          ['#4E2B9B', 0],
          ['#8B6CE6', 1]
        ]
      });

      Scroll() {
        Column() {
          this.FilterTabs();
          this.LeaveList();
        }
        .width('100%')
        .padding({ top: 4, bottom: 108 })
        .alignItems(HorizontalAlign.Center);
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
    .padding({ top: this.statusBarHeight });
  }
}