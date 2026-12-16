import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { Logger } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { UserApi } from '@campus/common';
import { UserInfo } from '@campus/common';
import { AvatarUtil } from '@campus/common';
import { WindowUtil } from '@campus/common';

@Entry
@Component
export struct ProfilePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userName') userName: string = '';
  @StorageLink('studentId') studentId: string = '';
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  // 头像相对地址，由 EditProfilePage 上传成功后写入全局状态
  @StorageLink('userAvatar') userAvatar: string = '';
  // 用户详细信息
  @State college: string = '';
  @State major: string = '';
  @State grade: string = '';
  @State isLoading: boolean = false;

  // 个人信息副标题：学院 · 专业 · 年级
  private getProfileSubtitle(): string {
    const parts: string[] = [];
    if (this.college) {
      parts.push(this.college);
    }
    if (this.major) {
      parts.push(this.major);
    }
    if (this.grade) {
      parts.push(this.grade);
    }
    return parts.join(' · ');
  }

  // 颜色辅助方法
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

  // 顶部为深色渐变头，状态栏图标需用浅色（白）
  aboutToAppear() {
    WindowUtil.setStatusBarContentColor(true);
    this.loadUserInfo();
  }

  aboutToDisappear() {
    WindowUtil.setStatusBarContentColor(false);
  }

  onPageShow() {
    // 页面显示时重新加载用户信息
    this.loadUserInfo();
  }

  // 加载用户信息
  private async loadUserInfo(): Promise<void> {
    if (!ApiConfig.isLoggedIn()) {
      Logger.info('ProfilePage: 未登录，跳过加载用户信息');
      return;
    }
    this.isLoading = true;
    try {
      const userInfo: UserInfo = await UserApi.getInfo();
      this.college = userInfo.college || '';
      this.major = userInfo.major || '';
      this.grade = userInfo.grade || '';
      // 同步用户名到 AppStorage
      if (userInfo.name) {
        AppStorage.setOrCreate('userName', userInfo.name);
        PreferencesUtil.putString(PrefKeys.USER_NAME, userInfo.name);
      }
      // 头像以服务端为准（AppStorage 双向绑定 + Preferences 持久化）
      AvatarUtil.apply(userInfo.avatar || '');
      // 学生取学号、教师取工号（account）；均缺失时保留原值
      const account: string = userInfo.studentId || userInfo.account || '';
      if (account) {
        AppStorage.setOrCreate('studentId', account);
        PreferencesUtil.putString(PrefKeys.STUDENT_ID, account);
      }
      Logger.info('ProfilePage: 用户信息加载成功 ' + userInfo.name);
    } catch (e) {
      Logger.error('ProfilePage: 加载用户信息失败 ' + JSON.stringify(e));
    } finally {
      this.isLoading = false;
    }
  }

  // 退出登录
  private logout(): void {
    ApiConfig.clearToken();
    PreferencesUtil.remove(PrefKeys.STUDENT_ID);
    PreferencesUtil.remove(PrefKeys.USER_NAME);
    PreferencesUtil.remove(PrefKeys.USER_TYPE);
    PreferencesUtil.remove(PrefKeys.IS_COUNSELOR);
    AppStorage.setOrCreate('isLoggedIn', false);
    AppStorage.setOrCreate('userName', '');
    AppStorage.setOrCreate('studentId', '');
    AppStorage.setOrCreate('userType', '');
    AppStorage.setOrCreate('isCounselor', 0);
    AvatarUtil.clear();
    this.college = '';
    this.major = '';
    this.grade = '';
    CommonUtil.showToast('已退出登录');
    Logger.info('ProfilePage: 用户已退出登录');
  }

  // 跳转页面
  private navigateTo(url: string): void {
    router.pushUrl({ url: url });
  }

  @Builder
  GroupHeader(title: string) {
    Text(title)
      .fontSize(13)
      .fontColor(this.getTextSecondary())
      .margin({ left: 16, bottom: 8, top: 24 })
  }

  @Builder
  MenuRow(icon: ResourceStr, title: string, isLast: boolean, action: () => void) {
    Column() {
      Row() {
        Image(icon)
          .width(28)
          .height(28)
          .padding(4)
          .objectFit(ImageFit.Contain)

        Text(title)
          .fontSize(16)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1)
          .margin({ left: 12 })

        Image(IconConstants.CHEVRON_RIGHT)
          .width(14)
          .height(14)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .onClick(() => action())

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 56 })
      }
    }
  }

  build() {
    Column() {
      // 顶部用户信息区（蓝青渐变背景）
      Column() {
        Row() {
          // 头像：已设置显示图片，未设置回退姓名首字母圆形
          if (AvatarUtil.hasAvatar(this.userAvatar)) {
            Image(AvatarUtil.resolveUrl(this.userAvatar))
              .width(72)
              .height(72)
              .borderRadius(36)
              .objectFit(ImageFit.Cover)
              .border({ width: 2, color: 'rgba(255, 255, 255, 0.6)' })
          } else {
            Text(this.userName ? this.userName.charAt(0).toUpperCase() : 'U')
              .fontSize(36)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .width(72)
              .height(72)
              .borderRadius(36)
              .backgroundColor('rgba(255, 255, 255, 0.25)')
              .textAlign(TextAlign.Center)
          }

          // 姓名、学号、学院专业
          Column() {
            Text(this.userName || '未登录')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')

            Text('学号：' + (this.studentId || '—'))
              .fontSize(14)
              .fontColor('rgba(255, 255, 255, 0.85)')
              .margin({ top: 6 })

            if (this.getProfileSubtitle().length > 0) {
              Text(this.getProfileSubtitle())
                .fontSize(13)
                .fontColor('rgba(255, 255, 255, 0.7)')
                .margin({ top: 2 })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
          .margin({ left: 16 })

          // 编辑资料箭头
          Image(IconConstants.CHEVRON_RIGHT)
            .width(20)
            .height(20)
            .objectFit(ImageFit.Contain)
            .fillColor('rgba(255, 255, 255, 0.8)')
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 24, bottom: 24 })
      }
      .width('100%')
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [[ColorConstants.PRIMARY_GRADIENT_START, 0], [ColorConstants.PRIMARY_GRADIENT_END, 1]]
      })
      .onClick(() => {
        if (this.isLoggedIn) {
          this.navigateTo('pages/profile/EditProfilePage');
        } else {
          CommonUtil.showToast('请先登录');
        }
      })
      .padding({ top: this.statusBarHeight })

      // 可滚动内容区
      Scroll() {
        Column() {
          // 第一组：我的发布、消息中心、校园广场
          this.GroupHeader('我的内容')
          Column() {
            this.MenuRow(IconConstants.CLIPBOARD, '我的发布', false, () => {
              this.navigateTo('pages/lostfound/MyPublishPage');
            })
            this.MenuRow(IconConstants.BELL, '消息中心', false, () => {
              // 消息中心功能未开放，入口保留仅提示
              CommonUtil.showToast('功能未开放');
            })
            this.MenuRow(IconConstants.PLAZA, '校园广场', true, () => {
              // 校园广场功能未开发，入口保留仅提示
              CommonUtil.showToast('功能未开发');
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 第二组：我的班级、社团列表、我的社团、校历查询、考试安排
          this.GroupHeader('校园服务')
          Column() {
            this.MenuRow(IconConstants.CLASSES, '我的班级', false, () => {
              this.navigateTo('pages/class/MyClassPage');
            })
            this.MenuRow(IconConstants.CLUB, '社团列表', false, () => {
              this.navigateTo('pages/club/ClubPage');
            })
            this.MenuRow(IconConstants.CHECK_CIRCLE, '我的社团', false, () => {
              this.navigateTo('pages/club/MyClubPage');
            })
            this.MenuRow(IconConstants.DOCUMENT, '请假申请', false, () => {
              this.navigateTo('pages/schedule/LeaveApplyPage');
            })
            this.MenuRow(IconConstants.CALENDAR, '校历查询', false, () => {
              this.navigateTo('pages/calendar/CalendarPage');
            })
            this.MenuRow(IconConstants.EXAM, '考试安排', true, () => {
              this.navigateTo('pages/exam/ExamPage');
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 第三组：账号绑定、设置
          this.GroupHeader('账号与设置')
          Column() {
            this.MenuRow(IconConstants.LINK, '账号绑定', false, () => {
              this.navigateTo('pages/profile/AccountBindPage');
            })
            this.MenuRow(IconConstants.SETTINGS, '设置', true, () => {
              this.navigateTo('pages/profile/SettingsPage');
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 第四组：退出登录
          if (this.isLoggedIn) {
            Column() {
              Text('退出登录')
                .fontSize(16)
                .fontColor(ColorConstants.IOS_RED)
                .textAlign(TextAlign.Center)
                .width('100%')
                .padding({ top: 15, bottom: 15 })
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .clip(true)
            .margin({ left: 16, right: 16, top: 24, bottom: 0 })
            .onClick(() => {
              this.logout();
            })
          }
        }
        .padding({ bottom: 108 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
