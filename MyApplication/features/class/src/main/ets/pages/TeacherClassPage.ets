import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { BackButton } from '@campus/common';
import { ClassApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { ClassInfo } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 我的教学班级（教师端）
 * 列出当前教师所授的全部班级，点击进入班级详情查看学生名单。
 * 班级来源：后端按 teacher_course 的授课班级关联解析（class_id 优先，班名文本兜底）。
 */
@Component
export struct TeacherClassPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State classes: ClassInfo[] = [];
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

  private getSubColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_TERTIARY : ColorConstants.BG_TERTIARY;
  }

  aboutToAppear(): void {
    this.loadClasses();
  }

  // MARK: - 数据加载
  private async loadClasses(): Promise<void> {
    this.loading = true;
    this.errorMsg = '';
    try {
      this.classes = await ClassApi.myTeachingClasses();
      Logger.info('TeacherClassPage: 所教班级加载成功 ' + this.classes.length + ' 个');
    } catch (e) {
      const err = e as ApiError;
      this.errorMsg = err.message || '加载失败，请稍后重试';
      this.classes = [];
      Logger.error('TeacherClassPage: 加载所教班级失败 ' + JSON.stringify(e));
    } finally {
      this.loading = false;
    }
  }

  private totalStudents(): number {
    let total = 0;
    for (const item of this.classes) {
      total += item.studentCount ?? 0;
    }
    return total;
  }

  private goDetail(item: ClassInfo): void {
    router.pushUrl({
      url: 'pages/class/ClassDetailPage',
      params: { id: String(item.id), name: item.className }
    });
  }

  private subtitleOf(item: ClassInfo): string {
    const parts: string[] = [];
    if (item.grade) {
      parts.push(item.grade);
    }
    if (item.major) {
      parts.push(item.major);
    }
    return parts.join(' · ');
  }

  // MARK: - 组件
  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('我的教学班级')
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
  SummaryBanner() {
    Row() {
      Column({ space: 4 }) {
        Text('所教班级')
          .fontSize(13)
          .fontColor('rgba(255, 255, 255, 0.85)')
        Text(this.classes.length + ' 个')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column({ space: 4 }) {
        Text('覆盖学生')
          .fontSize(13)
          .fontColor('rgba(255, 255, 255, 0.85)')
        Text(this.totalStudents() + ' 人')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 18, bottom: 18 })
    .borderRadius(16)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [[ColorConstants.PRIMARY_GRADIENT_START, 0], [ColorConstants.PRIMARY_GRADIENT_END, 1]]
    })
  }

  @Builder
  ClassCard(item: ClassInfo) {
    Row({ space: 12 }) {
      Text(item.className ? item.className.charAt(0) : '班')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(ColorConstants.PRIMARY)
        .width(44)
        .height(44)
        .borderRadius(22)
        .backgroundColor(this.getSubColor())
        .textAlign(TextAlign.Center)

      Column({ space: 5 }) {
        Text(item.className)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.subtitleOf(item) + (item.college ? ' · ' + item.college : ''))
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text('学生 ' + (item.studentCount ?? 0) + ' 人 · 任课课程 ' + (item.courseCount ?? 0) + ' 门')
          .fontSize(12)
          .fontColor(this.getTextSecondary())
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Image(IconConstants.CHEVRON_RIGHT)
        .width(16)
        .height(16)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(14)
    .margin({ top: 12 })
    .onClick(() => this.goDetail(item))
  }

  @Builder
  EmptyState() {
    Column({ space: 10 }) {
      Image(IconConstants.CLASSES)
        .width(42)
        .height(42)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
      Text(this.errorMsg.length > 0 ? '加载失败' : '暂无教学班级')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
      Text(this.errorMsg.length > 0 ? this.errorMsg : '管理员导入课表后，此处会显示你所授课的班级')
        .fontSize(13)
        .fontColor(this.getTextTertiary())
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .padding({ left: 32, right: 32, top: 48, bottom: 48 })
    .backgroundColor(this.getBgCard())
    .borderRadius(16)
    .alignItems(HorizontalAlign.Center)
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
          } else if (this.classes.length === 0) {
            this.EmptyState()
          } else {
            this.SummaryBanner();
            ForEach(this.classes, (item: ClassInfo) => {
              this.ClassCard(item)
            }, (item: ClassInfo) => String(item.id))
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
