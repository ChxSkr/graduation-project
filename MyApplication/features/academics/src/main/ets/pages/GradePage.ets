import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { BackButton } from '@campus/common';

// 成绩记录
interface GradeRecord {
  id: string;
  courseName: string;
  courseType: string; // '必修' | '选修'
  credit: number;
  score: number;
  gpa: number;
}

// 学期成绩数据
interface GradeTerm {
  term: string;
  grades: GradeRecord[];
}

/**
 * 成绩查询页
 * 展示各学期成绩，包含统计概览和成绩列表
 */
@Component
export struct GradePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State selectedTermIndex: number = 0;

  // Mock 成绩数据
  private gradeData: GradeTerm[] = [
    {
      term: '2025-2026 春季',
      grades: [
        { id: 'g1', courseName: '数据结构', courseType: '必修', credit: 4, score: 92, gpa: 4.0 },
        { id: 'g2', courseName: '计算机网络', courseType: '必修', credit: 3, score: 88, gpa: 3.7 },
        { id: 'g3', courseName: '操作系统', courseType: '必修', credit: 4, score: 85, gpa: 3.3 },
        { id: 'g4', courseName: '数据库原理', courseType: '必修', credit: 3.5, score: 78, gpa: 2.7 },
        { id: 'g5', courseName: '软件工程', courseType: '必修', credit: 3, score: 95, gpa: 4.0 },
        { id: 'g6', courseName: '人工智能导论', courseType: '选修', credit: 2, score: 76, gpa: 2.3 },
        { id: 'g7', courseName: '大学英语', courseType: '必修', credit: 2, score: 82, gpa: 3.0 }
      ]
    },
    {
      term: '2024-2025 秋季',
      grades: [
        { id: 'g8', courseName: '高等数学', courseType: '必修', credit: 5, score: 90, gpa: 4.0 },
        { id: 'g9', courseName: '线性代数', courseType: '必修', credit: 3, score: 87, gpa: 3.7 },
        { id: 'g10', courseName: 'C语言程序设计', courseType: '必修', credit: 3, score: 91, gpa: 4.0 },
        { id: 'g11', courseName: '大学物理', courseType: '必修', credit: 4, score: 79, gpa: 2.7 },
        { id: 'g12', courseName: '思政课', courseType: '必修', credit: 3, score: 84, gpa: 3.3 },
        { id: 'g13', courseName: '体育', courseType: '必修', credit: 1, score: 88, gpa: 3.7 }
      ]
    }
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

  // 获取当前学期的成绩列表
  private getCurrentGrades(): GradeRecord[] {
    return this.gradeData[this.selectedTermIndex].grades;
  }

  // 计算平均绩点GPA
  private getGPA(): string {
    const grades = this.getCurrentGrades();
    let totalCredit = 0;
    let totalGpa = 0;
    for (const g of grades) {
      totalCredit += g.credit;
      totalGpa += g.credit * g.gpa;
    }
    if (totalCredit === 0) return '0.0';
    return (totalGpa / totalCredit).toFixed(2);
  }

  // 计算加权平均分
  private getWeightedAvg(): string {
    const grades = this.getCurrentGrades();
    let totalCredit = 0;
    let totalScore = 0;
    for (const g of grades) {
      totalCredit += g.credit;
      totalScore += g.credit * g.score;
    }
    if (totalCredit === 0) return '0.0';
    return (totalScore / totalCredit).toFixed(1);
  }

  // 获取课程数
  private getCourseCount(): number {
    return this.getCurrentGrades().length;
  }

  // 获取分数颜色
  private getScoreColor(score: number): string {
    if (score >= 90) return ColorConstants.IOS_GREEN;
    if (score >= 80) return ColorConstants.IOS_BLUE;
    if (score >= 70) return ColorConstants.IOS_ORANGE;
    return ColorConstants.IOS_RED;
  }

  // 获取课程类型标签颜色
  private getTypeColor(courseType: string): string {
    if (courseType === '必修') return ColorConstants.IOS_RED;
    return ColorConstants.IOS_BLUE;
  }

  // 获取类型标签背景色
  private getTypeBgColor(courseType: string): string {
    if (courseType === '必修') return 'rgba(255, 59, 48, 0.12)';
    return 'rgba(0, 122, 255, 0.12)';
  }

  // MARK: - 构建器

  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('成绩查询')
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
  TermSelector() {
    Scroll() {
      Row() {
        ForEach(this.gradeData, (item: GradeTerm, index: number) => {
          Text(item.term)
            .fontSize(14)
            .fontWeight(this.selectedTermIndex === index ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.selectedTermIndex === index ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.selectedTermIndex === index ? ColorConstants.PRIMARY : this.getBgCard())
            .borderRadius(16)
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .margin({ right: 8 })
            .onClick(() => { this.selectedTermIndex = index; })
        }, (item: GradeTerm, index: number) => item.term + index)
      }
      .padding({ left: 16, right: 16 })
      .height(40)
    }
    .width('100%')
    .height(48)
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .backgroundColor(this.getBgCard())
    .align(Alignment.Start)
  }

  @Builder
  StatsCard() {
    Row() {
      // GPA
      Column() {
        Text('平均绩点')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
        Text(this.getGPA())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorConstants.PRIMARY)
          .margin({ top: 4 })
        Text('GPA')
          .fontSize(11)
          .fontColor(this.getTextTertiary())
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      // 分隔线
      Column()
        .width(1)
        .height(48)
        .backgroundColor(this.getDividerColor())

      // 加权平均分
      Column() {
        Text('加权平均分')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
        Text(this.getWeightedAvg())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorConstants.TEAL)
          .margin({ top: 4 })
        Text('分')
          .fontSize(11)
          .fontColor(this.getTextTertiary())
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      // 分隔线
      Column()
        .width(1)
        .height(48)
        .backgroundColor(this.getDividerColor())

      // 课程数
      Column() {
        Text('课程数')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
        Text(this.getCourseCount().toString())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorConstants.IOS_ORANGE)
          .margin({ top: 4 })
        Text('门')
          .fontSize(11)
          .fontColor(this.getTextTertiary())
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height(110)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 12 })
    .shadow({ radius: 8, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 2 })
  }

  @Builder
  GradeItem(grade: GradeRecord) {
    Row() {
      // 课程信息
      Column() {
        Row() {
          Text(grade.courseName)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .layoutWeight(1)

          // 类型标签
          Text(grade.courseType)
            .fontSize(11)
            .fontColor(this.getTypeColor(grade.courseType))
            .backgroundColor(this.getTypeBgColor(grade.courseType))
            .borderRadius(4)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        }
        .width('100%')

        Row() {
          Text(`${grade.credit} 学分`)
            .fontSize(12)
            .fontColor(this.getTextTertiary())
          Text(' | ')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
          Text(`绩点 ${grade.gpa.toFixed(1)}`)
            .fontSize(12)
            .fontColor(this.getTextSecondary())
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 分数
      Column() {
        Text(grade.score.toString())
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getScoreColor(grade.score))
        Text('分')
          .fontSize(11)
          .fontColor(this.getTextTertiary())
      }
      .width(60)
      .justifyContent(FlexAlign.End)
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .margin({ left: 16, right: 16, top: 8 })
    .shadow({ radius: 6, color: ColorConstants.SHADOW_CARD, offsetX: 0, offsetY: 1 })
  }

  @Builder
  GradeList() {
    Column() {
      ForEach(this.getCurrentGrades(), (grade: GradeRecord) => {
        this.GradeItem(grade)
      }, (grade: GradeRecord) => grade.id)
    }
    .width('100%')
    .padding({ top: 4, bottom: 16 })
  }

  @Builder
  FooterTip() {
    Text('数据仅供参考，以学校教务系统为准')
      .fontSize(12)
      .fontColor(this.getTextTertiary())
      .width('100%')
      .textAlign(TextAlign.Center)
      .padding({ top: 16, bottom: 24 })
  }

  build() {
    Column() {
      this.NavBar()
      this.TermSelector()

      Scroll() {
        Column() {
          this.StatsCard()
          this.GradeList()
          this.FooterTip()
        }
        .width('100%')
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
