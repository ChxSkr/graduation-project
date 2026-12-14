import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { BackButton } from '@campus/common';
import { ClassApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { ClassMember } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 班级详情（学生 / 教师共用）
 * 顶部为班级信息，下方为该班学生名单。
 * 可见范围由后端按登录身份裁定：学生限本班（联系方式脱敏）、教师限所授班级。
 */
@Component
export struct ClassDetailPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State classId: number = 0;
  @State className: string = '';
  @State students: ClassMember[] = [];
  @State loading: boolean = true;
  @State errorMsg: string = '';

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

  private getSubColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_TERTIARY : ColorConstants.BG_TERTIARY;
  }

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    if (params) {
      this.classId = params.id ? Number(params.id) : 0;
      this.className = params.name ? params.name : '';
    }
    this.loadStudents();
  }

  // MARK: - 数据加载
  private async loadStudents(): Promise<void> {
    if (this.classId <= 0) {
      this.errorMsg = '班级参数缺失';
      this.loading = false;
      return;
    }
    this.loading = true;
    this.errorMsg = '';
    try {
      this.students = await ClassApi.classStudents(this.classId);
      Logger.info('ClassDetailPage: 学生名单加载成功 ' + this.students.length + ' 人');
    } catch (e) {
      const err = e as ApiError;
      this.errorMsg = err.message || '加载失败，请稍后重试';
      this.students = [];
      Logger.error('ClassDetailPage: 加载学生名单失败 ' + JSON.stringify(e));
    } finally {
      this.loading = false;
    }
  }

  // MARK: - 组件
  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text(this.className.length > 0 ? this.className : '班级详情')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Column()
        .width(60)
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 8, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard())
  }

  @Builder
  SummaryCard() {
    Column({ space: 10 }) {
      Row() {
        Text(this.className.length > 0 ? this.className : '班级')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.students.length + ' 人')
          .fontSize(13)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor(this.getSubColor())
          .borderRadius(10)
      }
      .width('100%')

      Row({ space: 8 }) {
        Image(IconConstants.LIST)
          .width(15)
          .height(15)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary())
        Text('班级学生名单')
          .fontSize(13)
          .fontColor(this.getTextSecondary())
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
  }

  @Builder
  StudentRow(member: ClassMember, isLast: boolean) {
    Column() {
      Row({ space: 12 }) {
        Text(member.name ? member.name.charAt(0) : '?')
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorConstants.PRIMARY)
          .width(40)
          .height(40)
          .borderRadius(20)
          .backgroundColor(this.getSubColor())
          .textAlign(TextAlign.Center)

        Column({ space: 3 }) {
          Row({ space: 6 }) {
            Text(member.name || '未命名')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.getTextPrimary())
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            if (member.isSelf) {
              Text('我')
                .fontSize(11)
                .fontColor('#FFFFFF')
                .padding({ left: 6, right: 6, top: 1, bottom: 1 })
                .backgroundColor(ColorConstants.PRIMARY)
                .borderRadius(8)
            }
          }
          Text('学号 ' + (member.studentId || '—'))
            .fontSize(12)
            .fontColor(this.getTextTertiary())
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        if (member.phone) {
          Text(member.phone)
            .fontSize(12)
            .fontColor(this.getTextSecondary())
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 68 })
      }
    }
    .width('100%')
  }

  build() {
    Column() {
      this.NavBar();
      Scroll() {
        Column() {
          if (this.loading) {
            Text('加载中...')
              .fontSize(14)
              .fontColor(this.getTextTertiary())
              .margin({ top: 60 })
          } else if (this.errorMsg.length > 0) {
            Column({ space: 10 }) {
              Image(IconConstants.WARNING)
                .width(42)
                .height(42)
                .objectFit(ImageFit.Contain)
                .fillColor(this.getTextTertiary())
              Text(this.errorMsg)
                .fontSize(14)
                .fontColor(this.getTextSecondary())
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .padding({ top: 48, bottom: 48 })
            .backgroundColor(this.getBgCard())
            .borderRadius(16)
            .alignItems(HorizontalAlign.Center)
          } else {
            this.SummaryCard();

            Column() {
              if (this.students.length === 0) {
                Text('该班级暂无学生')
                  .fontSize(13)
                  .fontColor(this.getTextTertiary())
                  .padding({ top: 16, bottom: 16 })
              } else {
                ForEach(this.students, (member: ClassMember, index: number) => {
                  this.StudentRow(member, index === this.students.length - 1)
                }, (member: ClassMember) => String(member.id))
              }
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(16)
            .clip(true)
            .margin({ top: 12 })
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 32 })
        .alignItems(HorizontalAlign.Center)
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
