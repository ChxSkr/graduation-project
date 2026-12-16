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
import { LeaveApi } from '@campus/common';
import { AvatarUtil } from '@campus/common';
import { WindowUtil } from '@campus/common';

/**
 * 教师端「我的」个人中心页
 *
 * 与学生端 ProfilePage 完全分离：
 * - 资料区展示「工号 / 学院 / 职称」（教师无 专业/年级）
 * - 入口为教学服务（我的授课 / 作业管理 / 请假审批）与消息、账号设置
 * 教师端统一使用紫色主题，与教师登录页 / 教师工作台呼应。
 */
@Component
export struct TeacherProfilePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userName') userName: string = '';
  @StorageLink('studentId') studentId: string = '';
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  // 头像相对地址，由 EditProfilePage 上传成功后写入全局状态
  @StorageLink('userAvatar') userAvatar: string = '';

  // 教师资料
  @State college: string = '';
  @State title: string = '';
  // 待审批请假数量（教学服务入口徽标）
  @State pendingLeaveCount: number = 0;

  // 教师端紫色主题
  private readonly themeStart: string = '#251453';
  private readonly themeEnd: string = '#4E2B9B';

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

  // 资料副标题：学院 · 职称（教师无专业/年级）
  private getProfileSubtitle(): string {
    const parts: string[] = [];
    if (this.college) {
      parts.push(this.college);
    }
    if (this.title) {
      parts.push(this.title);
    }
    return parts.join(' · ');
  }

  // 顶部为深色紫色渐变头，状态栏图标需用浅色（白）
  aboutToAppear() {
    WindowUtil.setStatusBarContentColor(true);
    this.loadUserInfo();
    this.loadPendingLeave();
  }

  aboutToDisappear() {
    WindowUtil.setStatusBarContentColor(false);
  }

  // 加载教师资料
  private async loadUserInfo(): Promise<void> {
    if (!ApiConfig.isLoggedIn()) {
      Logger.info('TeacherProfilePage: 未登录，跳过加载用户信息');
      return;
    }
    try {
      const userInfo: UserInfo = await UserApi.getInfo();
      this.college = userInfo.college || '';
      this.title = userInfo.title || '';
      if (userInfo.name) {
        AppStorage.setOrCreate('userName', userInfo.name);
        PreferencesUtil.putString(PrefKeys.USER_NAME, userInfo.name);
      }
      // 头像以服务端为准（AppStorage 双向绑定 + Preferences 持久化）
      AvatarUtil.apply(userInfo.avatar || '');
      const account: string = userInfo.account || userInfo.studentId || '';
      if (account) {
        AppStorage.setOrCreate('studentId', account);
        PreferencesUtil.putString(PrefKeys.STUDENT_ID, account);
      }
      Logger.info('TeacherProfilePage: 教师信息加载成功 ' + userInfo.name);
    } catch (e) {
      Logger.error('TeacherProfilePage: 加载用户信息失败 ' + JSON.stringify(e));
    }
  }

  // 加载待审批请假数量
  private async loadPendingLeave(): Promise<void> {
    try {
      const list = await LeaveApi.listTeacherLeaves('pending');
      this.pendingLeaveCount = list.length;
    } catch (e) {
      Logger.error('TeacherProfilePage: 加载待审批请假失败 ' + JSON.stringify(e));
      this.pendingLeaveCount = 0;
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
    this.title = '';
    this.pendingLeaveCount = 0;
    CommonUtil.showToast('已退出登录');
    Logger.info('TeacherProfilePage: 用户已退出登录');
  }

  // 跳转普通路由页
  private navigateTo(url: string): void {
    router.pushUrl({ url: url });
  }

  // 切换到教师端指定 Tab（由 Index 监听 teacherTargetTab 完成切换）
  private switchTeacherTab(index: number): void {
    AppStorage.setOrCreate('teacherTargetTab', index);
  }

  @Builder
  GroupHeader(title: string) {
    Text(title)
      .fontSize(13)
      .fontColor(this.getTextSecondary())
      .margin({ left: 16, bottom: 8, top: 24 })
  }

  @Builder
  MenuRow(icon: ResourceStr, title: string, isLast: boolean, showBadge: boolean, action: () => void) {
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

        if (showBadge && this.pendingLeaveCount > 0) {
          Text(String(this.pendingLeaveCount))
            .fontSize(11)
            .fontColor('#FFFFFF')
            .textAlign(TextAlign.Center)
            .constraintSize({ minWidth: 18 })
            .height(18)
            .padding({ left: 5, right: 5 })
            .backgroundColor(ColorConstants.ERROR)
            .borderRadius(9)
            .margin({ right: 6 })
        }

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
      // 顶部教师资料区（紫色渐变）
      Column() {
        Row() {
          // 头像：已设置显示图片，未设置回退姓名首字
          if (AvatarUtil.hasAvatar(this.userAvatar)) {
            Image(AvatarUtil.resolveUrl(this.userAvatar))
              .width(72)
              .height(72)
              .borderRadius(36)
              .objectFit(ImageFit.Cover)
              .border({ width: 2, color: 'rgba(255, 255, 255, 0.6)' })
          } else {
            Text(this.userName ? this.userName.charAt(0).toUpperCase() : 'T')
              .fontSize(36)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .width(72)
              .height(72)
              .borderRadius(36)
              .backgroundColor('rgba(255, 255, 255, 0.25)')
              .textAlign(TextAlign.Center)
          }

          Column() {
            Row({ space: 8 }) {
              Text(this.userName || '未登录')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')

              Text('教师')
                .fontSize(11)
                .fontColor('#FFFFFF')
                .padding({ left: 8, right: 8, top: 2, bottom: 2 })
                .backgroundColor('rgba(255, 255, 255, 0.22)')
                .borderRadius(9)
            }

            Text('工号：' + (this.studentId || '—'))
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
        colors: [[this.themeStart, 0], [this.themeEnd, 1]]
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
          // 教学服务
          this.GroupHeader('教学服务')
          Column() {
            this.MenuRow(IconConstants.CLASSES, '我的教学班级', false, false, () => {
              this.navigateTo('pages/class/TeacherClassPage');
            })
            this.MenuRow(IconConstants.CALENDAR, '我的授课', false, false, () => {
              this.switchTeacherTab(1);
            })
            this.MenuRow(IconConstants.DOCUMENT, '作业管理', false, false, () => {
              // 作业功能未开发，入口保留仅提示
              CommonUtil.showToast('功能未开发');
            })
            this.MenuRow(IconConstants.CHECK_CIRCLE, '请假审批', true, true, () => {
              this.switchTeacherTab(3);
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 消息与设置
          this.GroupHeader('消息与设置')
          Column() {
            this.MenuRow(IconConstants.BELL, '消息中心', false, false, () => {
              // 消息中心功能未开放，入口保留仅提示
              CommonUtil.showToast('功能未开放');
            })
            this.MenuRow(IconConstants.LINK, '账号绑定', false, false, () => {
              this.navigateTo('pages/profile/AccountBindPage');
            })
            this.MenuRow(IconConstants.SETTINGS, '设置', true, false, () => {
              this.navigateTo('pages/profile/SettingsPage');
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 退出登录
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
