import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { BackButton } from '@campus/common';
import { ClassApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { ClassInfo } from '@campus/common';
import { ClassMember } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 我的班级（学生端）
 * 展示本人所在班级的基本信息与同班同学名单。
 * 同班同学的手机号、邮箱由后端脱敏后返回。
 */
@Component
export struct MyClassPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State classInfo: ClassInfo | null = null;
  @State members: ClassMember[] = [];
  @State loading: boolean = true;
  /** 尚未分班（后端返回 2003） */
  @State notAssigned: boolean = false;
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
    this.loadData();
  }

  // MARK: - 数据加载
  private async loadData(): Promise<void> {
    this.loading = true;
    this.errorMsg = '';
    try {
      this.classInfo = await ClassApi.myClass();
      this.members = await ClassApi.myClassmates();
      this.notAssigned = false;
      Logger.info('MyClassPage: 班级信息加载成功 ' + this.classInfo.className);
    } catch (e) {
      const err = e as ApiError;
      // 2003 = 尚未分配班级，属于正常业务状态，单独给出引导文案
      if (err.code === 2003) {
        this.notAssigned = true;
      } else {
        this.errorMsg = err.message || '加载失败，请稍后重试';
      }
      this.classInfo = null;
      this.members = [];
      Logger.error('MyClassPage: 加载班级信息失败 ' + JSON.stringify(e));
    } finally {
      this.loading = false;
    }
  }

  private goClassDetail(): void {
    if (!this.classInfo) {
      return;
    }
    router.pushUrl({
      url: 'pages/class/ClassDetailPage',
      params: { id: String(this.classInfo.id), name: this.classInfo.className }
    });
  }

  private subtitle(): string {
    if (!this.classInfo) {
      return '';
    }
    const parts: string[] = [];
    if (this.classInfo.grade) {
      parts.push(this.classInfo.grade);
    }
    if (this.classInfo.major) {
      parts.push(this.classInfo.major);
    }
    return parts.join(' · ');
  }

  // MARK: - 组件
  @Builder
  NavBar() {
    Row() {
      BackButton()
      Text('我的班级')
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
  ClassHeader() {
    Column({ space: 10 }) {
      Row() {
        Column({ space: 4 }) {
          Text(this.classInfo ? this.classInfo.className : '')
            .fontSize(22)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text(this.subtitle())
            .fontSize(13)
            .fontColor('rgba(255, 255, 255, 0.85)')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Image(IconConstants.CHEVRON_RIGHT)
          .width(18)
          .height(18)
          .objectFit(ImageFit.Contain)
          .fillColor('rgba(255, 255, 255, 0.8)')
      }
      .width('100%')

      Row() {
        Text('班级人数 ' + (this.classInfo && this.classInfo.studentCount ? this.classInfo.studentCount : this.members.length) + ' 人')
          .fontSize(13)
          .fontColor('rgba(255, 255, 255, 0.9)')
          .layoutWeight(1)
        Text('辅导员 ' + (this.classInfo && this.classInfo.counselor ? this.classInfo.counselor : '未设置'))
          .fontSize(13)
          .fontColor('rgba(255, 255, 255, 0.9)')
      }
      .width('100%')
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 20, bottom: 20 })
    .borderRadius(16)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [[ColorConstants.PRIMARY_GRADIENT_START, 0], [ColorConstants.PRIMARY_GRADIENT_END, 1]]
    })
    .onClick(() => this.goClassDetail())
  }

  @Builder
  SectionTitle(title: string) {
    Text(title)
      .fontSize(13)
      .fontColor(this.getTextSecondary())
      .width('100%')
      .margin({ top: 22, bottom: 8 })
  }

  @Builder
  MemberRow(member: ClassMember, isLast: boolean) {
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
          Text(member.studentId || '')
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

  @Builder
  EmptyState(icon: ResourceStr, title: string, desc: string) {
    Column({ space: 10 }) {
      Image(icon)
        .width(42)
        .height(42)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
      Text(desc)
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
          } else if (this.notAssigned) {
            this.EmptyState(IconConstants.CLASSES, '尚未分配班级',
              '当前账号还未加入任何班级，请联系辅导员或管理员完成分班')
          } else if (this.errorMsg.length > 0) {
            this.EmptyState(IconConstants.WARNING, '加载失败', this.errorMsg)
          } else if (this.classInfo) {
            this.ClassHeader();

            this.SectionTitle('同班同学（' + this.members.length + ' 人）');
            Column() {
              if (this.members.length === 0) {
                Text('本班暂无其他同学')
                  .fontSize(13)
                  .fontColor(this.getTextTertiary())
                  .padding({ top: 16, bottom: 16 })
              } else {
                ForEach(this.members, (member: ClassMember, index: number) => {
                  this.MemberRow(member, index === this.members.length - 1)
                }, (member: ClassMember) => String(member.id))
              }
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(16)
            .clip(true)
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
