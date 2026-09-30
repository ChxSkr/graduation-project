import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { BackButton } from '@campus/common';

// 考试记录
interface ExamRecord {
  id: string;
  courseName: string;
  date: string;   // 日期，如 '07-23'
  time: string;   // 时间段，如 '14:00-16:00'
  location: string;
  seatNo: string;
  status: string; // 'today' | 'upcoming' | 'ended'
}

/**
 * 考试安排页
 * 展示考试列表，按状态显示不同颜色（今天/即将开始/已结束）
 */
@Component
export struct ExamPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  // Mock 考试数据
  private examData: ExamRecord[] = [
    { id: 'e1', courseName: '数据结构', date: '07-23', time: '14:00-16:00', location: '教1-201', seatNo: 'A015', status: 'today' },
    { id: 'e2', courseName: '计算机网络', date: '07-25', time: '10:00-12:00', location: '教2-305', seatNo: 'B022', status: 'upcoming' },
    { id: 'e3', courseName: '操作系统', date: '07-28', time: '14:00-16:00', location: '教3-102', seatNo: 'C008', status: 'upcoming' },
    { id: 'e4', courseName: '数据库原理', date: '07-20', time: '10:00-12:00', location: '教1-401', seatNo: 'A102', status: 'ended' },
    { id: 'e5', courseName: '软件工程', date: '07-30', time: '14:00-16:00', location: '教2-203', seatNo: 'D045', status: 'upcoming' },
    { id: 'e6', courseName: '高等数学', date: '07-18', time: '14:00-16:00', location: '教1-101', seatNo: 'A201', status: 'ended' }
  ];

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

  // 获取考试状态文本
  private getStatusText(status: string): string {
    if (status === 'today') return '今天';
    if (status === 'upcoming') return '即将开始';
    return '已结束';
  }

  // 获取考试状态颜色
  private getStatusColor(status: string): string {
    if (status === 'today') return ColorConstants.IOS_RED;
    if (status === 'upcoming') return ColorConstants.IOS_GREEN;
    return this.getTextTertiary();
  }

  // 获取考试状态背景色
  private getStatusBgColor(status: string): string {
    if (status === 'today') return 'rgba(255, 59, 48, 0.12)';
    if (status === 'upcoming') return 'rgba(52, 199, 89, 0.12)';
    return 'rgba(154, 164, 189, 0.12)';
  }

  // 获取日期的日
  private getDayOfMonth(date: string): string {
    return date.split('-')[1];
  }

  // 获取日期的月
  private getMonth(date: string): string {
    return date.split('-')[0];
  }

  // MARK: - 构建器

  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('考试安排')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
      Blank().width(40)
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard())
  }

  @Builder
  ExamCard(exam: ExamRecord) {
    Row() {
      // 左侧日期与状态
      Column() {
        Text(this.getDayOfMonth(exam.date))
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getStatusColor(exam.status))
        Text(this.getMonth(exam.date) + '月')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
          .margin({ top: 2 })

        // 状态标签
        Text(this.getStatusText(exam.status))
          .fontSize(11)
          .fontColor(this.getStatusColor(exam.status))
          .backgroundColor(this.getStatusBgColor(exam.status))
          .borderRadius(10)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .margin({ top: 8 })
      }
      .width(80)
      .justifyContent(FlexAlign.Center)

      // 分隔线
      Column()
        .width(1)
        .height(70)
        .backgroundColor(this.getDividerColor())
        .margin({ left: 4, right: 12 })

      // 右侧考试信息
      Column() {
        Text(exam.courseName)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .width('100%')

        Row() {
          Text('时间')
            .fontSize(13)
            .fontColor(this.getTextTertiary())
            .width(36)
          Text(exam.time)
            .fontSize(13)
            .fontColor(this.getTextSecondary())
        }
        .margin({ top: 6 })

        Row() {
          Text('地点')
            .fontSize(13)
            .fontColor(this.getTextTertiary())
            .width(36)
          Text(exam.location)
            .fontSize(13)
            .fontColor(this.getTextSecondary())
        }
        .margin({ top: 4 })

        Row() {
          Text('座号')
            .fontSize(13)
            .fontColor(this.getTextTertiary())
            .width(36)
          Text(exam.seatNo)
            .fontSize(13)
            .fontColor(this.getTextSecondary())
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 10 })
    .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })
  }

  @Builder
  ExamList() {
    Column() {
      ForEach(this.examData, (exam: ExamRecord) => {
        this.ExamCard(exam)
      }, (exam: ExamRecord) => exam.id)
    }
    .width('100%')
    .padding({ top: 6, bottom: 24 })
  }

  build() {
    Column() {
      this.NavBar()

      Scroll() {
        this.ExamList()
      }
      .layoutWeight(1)
      .backgroundColor(this.getBgPage())
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
