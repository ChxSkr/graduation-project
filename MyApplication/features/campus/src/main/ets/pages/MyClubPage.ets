import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { Logger } from '@campus/common';
import { ClubApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { MyClubBundleVO } from '@campus/common';
import { ClubCreationVO } from '@campus/common';
import { ClubJoinVO } from '@campus/common';
import { PresidedClubVO } from '@campus/common';
import { JoinRequestVO } from '@campus/common';

/** 顶部页签项 */
interface ClubTabItem {
  key: string;
  label: string;
}

/**
 * 我的社团
 * 三块内容：我提交的创建申请 / 我提交的加入申请 / 我任社长的社团（含待审加入申请，可通过对或驳回）。
 */
@Component
export struct MyClubPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State bundle: MyClubBundleVO | null = null;
  @State activeTab: string = 'creation';
  @State loading: boolean = true;
  @State reviewing: number = 0;
  @State errorMsg: string = '';

  private readonly tabs: ClubTabItem[] = [
    { key: 'creation', label: '我的创建申请' },
    { key: 'joined', label: '我的加入申请' },
    { key: 'presided', label: '社长待办' }
  ];

  aboutToAppear(): void {
    this.loadBundle();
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

  private getBgSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY;
  }

  // MARK: - 数据加载
  private async loadBundle(): Promise<void> {
    this.loading = true;
    this.errorMsg = '';
    try {
      this.bundle = await ClubApi.myBundle();
    } catch (e) {
      const err = e as ApiError;
      this.errorMsg = err.message || '加载失败，请稍后重试';
      this.bundle = null;
      Logger.error('MyClubPage: 加载我的社团失败 ' + JSON.stringify(e));
    } finally {
      this.loading = false;
    }
  }

  private pendingCount(): number {
    if (this.bundle === null) {
      return 0;
    }
    let total = 0;
    this.bundle.presided.forEach((club: PresidedClubVO) => {
      total += club.pendingMembers.length;
    });
    return total;
  }

  // MARK: - 状态文案与配色
  private applyStatusText(status: string): string {
    if (status === 'approved') {
      return '已通过';
    }
    if (status === 'rejected') {
      return '已驳回';
    }
    return '待审核';
  }

  private memberStatusText(status: string): string {
    if (status === 'approved') {
      return '已加入';
    }
    if (status === 'rejected') {
      return '已驳回';
    }
    if (status === 'left') {
      return '已退出';
    }
    return '待社长审核';
  }

  private statusColor(status: string): string {
    if (status === 'approved') {
      return ColorConstants.IOS_GREEN;
    }
    if (status === 'rejected') {
      return ColorConstants.IOS_RED;
    }
    if (status === 'left') {
      return ColorConstants.TEXT_TERTIARY;
    }
    return ColorConstants.IOS_ORANGE;
  }

  // MARK: - 社长审批
  private onReview(clubId: number, request: JoinRequestVO, approved: boolean): void {
    const name = request.userName !== undefined && request.userName !== '' ? request.userName : '该同学';
    AlertDialog.show({
      title: approved ? '通过加入申请' : '驳回加入申请',
      message: approved ? '确定同意 ' + name + ' 加入社团吗？' : '确定驳回 ' + name + ' 的加入申请吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: approved ? '确认通过' : '确认驳回',
        fontColor: approved ? ColorConstants.IOS_GREEN : ColorConstants.IOS_RED,
        action: () => this.doReview(clubId, request.userId, approved)
      }
    });
  }

  private async doReview(clubId: number, userId: number, approved: boolean): Promise<void> {
    this.reviewing = userId;
    try {
      await ClubApi.reviewJoinRequest(clubId, userId, approved, '');
      CommonUtil.showToast(approved ? '已通过该加入申请' : '已驳回该加入申请');
      await this.loadBundle();
    } catch (e) {
      const err = e as ApiError;
      CommonUtil.showToast(err.message || '操作失败，请稍后重试');
      Logger.error('MyClubPage: 审批加入申请失败 ' + JSON.stringify(e));
    } finally {
      this.reviewing = 0;
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('我的社团')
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
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 页签
  @Builder
  SegTabs() {
    Row({ space: 8 }) {
      ForEach(this.tabs, (tab: ClubTabItem) => {
        Text(tab.key === 'presided' && this.pendingCount() > 0
          ? tab.label + '（' + this.pendingCount() + '）'
          : tab.label)
          .fontSize(13)
          .fontWeight(this.activeTab === tab.key ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(this.activeTab === tab.key ? '#FFFFFF' : this.getTextSecondary())
          .backgroundColor(this.activeTab === tab.key ? ColorConstants.PRIMARY : this.getBgCard())
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(16)
          .onClick(() => {
            this.activeTab = tab.key;
          });
      }, (tab: ClubTabItem) => tab.key)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 });
  }

  // MARK: - 状态徽标
  @Builder
  StatusTag(text: string, color: string) {
    Text(text)
      .fontSize(11)
      .fontColor('#FFFFFF')
      .padding({ left: 8, right: 8, top: 3, bottom: 3 })
      .backgroundColor(color)
      .borderRadius(10);
  }

  // MARK: - 空状态 / 加载态
  @Builder
  LoadingState() {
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
    .padding({ top: 60 });
  }

  @Builder
  EmptyState(text: string) {
    Column({ space: 12 }) {
      Image(IconConstants.EMPTY)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text(this.errorMsg !== '' ? this.errorMsg : text)
        .fontSize(14)
        .fontColor(this.getTextTertiary());

      if (this.errorMsg !== '') {
        Text('点击重试')
          .fontSize(13)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .onClick(() => this.loadBundle());
      }
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  // MARK: - 我的创建申请
  @Builder
  CreationCard(item: ClubCreationVO) {
    Column() {
      Row() {
        Text(item.clubName)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1);

        this.StatusTag(this.applyStatusText(item.status), this.statusColor(item.status));
      }
      .width('100%');

      Text('指导教师：' + (item.teacherName !== undefined && item.teacherName !== '' ? item.teacherName : '待定')
        + (item.category !== undefined && item.category !== '' ? ' · ' + item.category : ''))
        .fontSize(12)
        .fontColor(this.getTextSecondary())
        .width('100%')
        .margin({ top: 8 });

      if (item.reviewRemark !== undefined && item.reviewRemark !== '') {
        Text('审核备注：' + item.reviewRemark)
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .margin({ top: 6 });
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start);
  }

  // MARK: - 我的加入申请
  @Builder
  JoinCard(item: ClubJoinVO) {
    Column() {
      Row() {
        Text(item.clubName !== undefined && item.clubName !== '' ? item.clubName : '社团已解散')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1);

        this.StatusTag(this.memberStatusText(item.status), this.statusColor(item.status));
      }
      .width('100%');

      Text((item.clubCategory !== undefined && item.clubCategory !== '' ? item.clubCategory : '未分类')
        + (item.applyTime !== undefined ? ' · 申请于 ' + this.shortTime(item.applyTime) : ''))
        .fontSize(12)
        .fontColor(this.getTextSecondary())
        .width('100%')
        .margin({ top: 8 });
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start);
  }

  private shortTime(time: string): string {
    return time.length >= 10 ? time.substring(0, 10) : time;
  }

  // MARK: - 社长待办
  @Builder
  PendingRow(clubId: number, request: JoinRequestVO) {
    Row() {
      Column() {
        Text(request.userName !== undefined && request.userName !== '' ? request.userName : '未知学生')
          .fontSize(14)
          .fontColor(this.getTextPrimary())
          .width('100%');

        Text((request.studentId !== undefined && request.studentId !== '' ? request.studentId : '')
          + (request.college !== undefined && request.college !== '' ? ' · ' + request.college : ''))
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .margin({ top: 4 });

        if (request.applyTime !== undefined) {
          Text('申请于 ' + this.shortTime(request.applyTime))
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .width('100%')
            .margin({ top: 2 });
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1);

      Row({ space: 16 }) {
        Text(this.reviewing === request.userId ? '处理中' : '通过')
          .fontSize(13)
          .fontColor(ColorConstants.IOS_GREEN)
          .onClick(() => {
            if (this.reviewing === 0) {
              this.onReview(clubId, request, true);
            }
          });

        Text('驳回')
          .fontSize(13)
          .fontColor(ColorConstants.IOS_RED)
          .onClick(() => {
            if (this.reviewing === 0) {
              this.onReview(clubId, request, false);
            }
          });
      }
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .padding({ top: 10, bottom: 10 })
    .alignItems(VerticalAlign.Center);
  }

  @Builder
  PresidedCard(club: PresidedClubVO) {
    Column() {
      Row() {
        Text(club.clubName)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1);

        Text((club.memberCount ?? 0) + ' 人')
          .fontSize(12)
          .fontColor(this.getTextSecondary());
      }
      .width('100%');

      if (club.pendingMembers.length === 0) {
        Text('暂无待审加入申请')
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .width('100%')
          .margin({ top: 8 });
      } else {
        Column() {
          ForEach(club.pendingMembers, (request: JoinRequestVO) => {
            this.PendingRow(club.clubId, request);
          }, (request: JoinRequestVO) => String(request.userId))
        }
        .width('100%')
        .margin({ top: 8 });
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start);
  }

  // MARK: - 内容区
  @Builder
  TabContent() {
    if (this.activeTab === 'creation') {
      if (this.bundle === null || this.bundle.creations.length === 0) {
        this.EmptyState('暂无创建申请');
      } else {
        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.bundle.creations, (item: ClubCreationVO) => {
              this.CreationCard(item);
            }, (item: ClubCreationVO) => String(item.id))
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 24 });
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);
      }
    } else if (this.activeTab === 'joined') {
      if (this.bundle === null || this.bundle.joined.length === 0) {
        this.EmptyState('暂无加入申请');
      } else {
        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.bundle.joined, (item: ClubJoinVO) => {
              this.JoinCard(item);
            }, (item: ClubJoinVO) => String(item.id))
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 24 });
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);
      }
    } else {
      if (this.bundle === null || this.bundle.presided.length === 0) {
        this.EmptyState('你不是任何社团的社长');
      } else {
        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.bundle.presided, (club: PresidedClubVO) => {
              this.PresidedCard(club);
            }, (club: PresidedClubVO) => String(club.clubId))
          }
          .width('100%')
          .padding({ left: 16, right: 16, bottom: 24 });
        }
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .align(Alignment.Top);
      }
    }
  }

  build() {
    Column() {
      this.NavBar();
      this.SegTabs();

      Divider()
        .color(this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER)
        .strokeWidth(0.5);

      if (this.loading) {
        this.LoadingState();
      } else {
        this.TabContent();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
