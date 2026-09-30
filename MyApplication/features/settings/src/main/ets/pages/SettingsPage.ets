import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { UserApi } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { Logger } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';

@Component
export struct SettingsPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userName') userName: string = '';
  @StorageLink('studentId') studentId: string = '';
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  // 通知开关
  @State notificationEnabled: boolean = true;
  // 修改密码弹窗
  @State showPasswordDialog: boolean = false;
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';
  @State passwordError: string = '';
  @State isChangingPassword: boolean = false;
  // 当前手机号
  @State currentPhone: string = '';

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

  aboutToAppear() {
    // 加载通知设置
    this.notificationEnabled = PreferencesUtil.getBoolean(PrefKeys.NOTIFICATION_ENABLED, true);
    // 加载用户手机号
    this.loadUserPhone();
  }

  // 加载用户手机号
  private async loadUserPhone(): Promise<void> {
    if (!ApiConfig.isLoggedIn()) return;
    try {
      const userInfo = await UserApi.getInfo();
      this.currentPhone = userInfo.phone || '';
    } catch (e) {
      Logger.error('SettingsPage: 加载用户信息失败 ' + JSON.stringify(e));
    }
  }

  // 切换深色模式
  private toggleDarkMode(value: boolean): void {
    this.isDarkMode = value;
    AppStorage.setOrCreate('darkMode', value);
    PreferencesUtil.putBoolean(PrefKeys.DARK_MODE, value);
  }

  // 切换通知
  private toggleNotification(value: boolean): void {
    this.notificationEnabled = value;
    PreferencesUtil.putBoolean(PrefKeys.NOTIFICATION_ENABLED, value);
    CommonUtil.showToast(value ? '通知已开启' : '通知已关闭');
  }

  // 显示修改密码弹窗
  private showChangePassword(): void {
    this.oldPassword = '';
    this.newPassword = '';
    this.confirmPassword = '';
    this.passwordError = '';
    this.showPasswordDialog = true;
  }

  // 关闭修改密码弹窗
  private closePasswordDialog(): void {
    this.showPasswordDialog = false;
  }

  // 确认修改密码
  private async confirmChangePassword(): Promise<void> {
    // 表单验证
    if (!this.oldPassword) {
      this.passwordError = '请输入原密码';
      return;
    }
    if (!this.newPassword) {
      this.passwordError = '请输入新密码';
      return;
    }
    if (this.newPassword.length < 6) {
      this.passwordError = '新密码至少6位';
      return;
    }
    if (this.newPassword !== this.confirmPassword) {
      this.passwordError = '两次输入的密码不一致';
      return;
    }
    this.isChangingPassword = true;
    try {
      await UserApi.changePassword(this.oldPassword, this.newPassword);
      Logger.info('SettingsPage: 密码修改成功');
      CommonUtil.showToast('密码修改成功');
      this.closePasswordDialog();
    } catch (e) {
      Logger.error('SettingsPage: 密码修改失败 ' + JSON.stringify(e));
      this.passwordError = '密码修改失败，请检查原密码是否正确';
    } finally {
      this.isChangingPassword = false;
    }
  }

  // 清除缓存
  private clearCache(): void {
    CommonUtil.showToast('清理中...');
    setTimeout(() => {
      CommonUtil.showToast('已清理');
    }, 1200);
  }

  // 退出登录
  private logout(): void {
    ApiConfig.clearToken();
    PreferencesUtil.remove(PrefKeys.STUDENT_ID);
    PreferencesUtil.remove(PrefKeys.USER_NAME);
    AppStorage.setOrCreate('isLoggedIn', false);
    AppStorage.setOrCreate('userName', '');
    AppStorage.setOrCreate('studentId', '');
    CommonUtil.showToast('已退出登录');
    Logger.info('SettingsPage: 用户已退出登录');
    setTimeout(() => {
      router.back();
    }, 500);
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

  @Builder
  ToggleRow(icon: ResourceStr, title: string, isOn: boolean, isLast: boolean, onChange: (value: boolean) => void) {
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

        Toggle({ type: ToggleType.Switch, isOn: isOn })
          .selectedColor(ColorConstants.PRIMARY)
          .onChange((value: boolean) => {
            onChange(value);
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 56 })
      }
    }
  }

  @Builder
  ValueRow(icon: ResourceStr, title: string, value: string, isLast: boolean, action: () => void) {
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

        Text(value)
          .fontSize(14)
          .fontColor(this.getTextTertiary())
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Image(IconConstants.CHEVRON_RIGHT)
          .width(14)
          .height(14)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary())
          .margin({ left: 6 })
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

  @Builder
  PasswordDialog() {
    // 半透明背景
    Column() {
      // 弹窗内容
      Column() {
        Text('修改密码')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .margin({ bottom: 20 })

        // 原密码输入
        TextInput({ placeholder: '请输入原密码', text: this.oldPassword })
          .type(InputType.Password)
          .fontSize(15)
          .height(44)
          .borderRadius(8)
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .margin({ bottom: 12 })
          .onChange((value: string) => {
            this.oldPassword = value;
            this.passwordError = '';
          })

        // 新密码输入
        TextInput({ placeholder: '请输入新密码（至少6位）', text: this.newPassword })
          .type(InputType.Password)
          .fontSize(15)
          .height(44)
          .borderRadius(8)
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .margin({ bottom: 12 })
          .onChange((value: string) => {
            this.newPassword = value;
            this.passwordError = '';
          })

        // 确认密码输入
        TextInput({ placeholder: '请确认新密码', text: this.confirmPassword })
          .type(InputType.Password)
          .fontSize(15)
          .height(44)
          .borderRadius(8)
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .margin({ bottom: 12 })
          .onChange((value: string) => {
            this.confirmPassword = value;
            this.passwordError = '';
          })

        // 错误提示
        if (this.passwordError) {
          Text(this.passwordError)
            .fontSize(13)
            .fontColor(ColorConstants.IOS_RED)
            .margin({ bottom: 12 })
            .width('100%')
        }

        // 按钮区域
        Row() {
          Text('取消')
            .fontSize(16)
            .fontColor(this.getTextSecondary())
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .padding({ top: 12, bottom: 12 })
            .onClick(() => {
              this.closePasswordDialog();
            })

          Divider()
            .vertical(true)
            .height(20)
            .color(this.getDividerColor())

          Text(this.isChangingPassword ? '提交中...' : '确认')
            .fontSize(16)
            .fontColor(ColorConstants.PRIMARY)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .padding({ top: 12, bottom: 12 })
            .onClick(() => {
              this.confirmChangePassword();
            })
        }
        .width('100%')
        .borderRadius(8)
        .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
      }
      .width('80%')
      .padding(20)
      .backgroundColor(this.getBgCard())
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0, 0, 0, 0.4)')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.closePasswordDialog();
    })
  }

  build() {
    Stack() {
      Column() {
        // 导航栏
        Row() {
          BackButton()

          Text('设置')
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
        .backgroundColor(this.getBgPage())

        // 可滚动内容
        Scroll() {
          Column() {
            // 通用设置组
            this.GroupHeader('通用设置')
            Column() {
              this.ToggleRow(IconConstants.MOON, '深色模式', this.isDarkMode, false, (value: boolean) => {
                this.toggleDarkMode(value);
              })
              this.ToggleRow(IconConstants.BELL, '通知开关', this.notificationEnabled, true, (value: boolean) => {
                this.toggleNotification(value);
              })
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .clip(true)
            .margin({ left: 16, right: 16 })

            // 账号安全组
            this.GroupHeader('账号安全')
            Column() {
              this.MenuRow(IconConstants.LOCK, '修改密码', false, () => {
                this.showChangePassword();
              })
              this.ValueRow(IconConstants.MOBILE, '手机绑定', this.currentPhone ? CommonUtil.maskPhone(this.currentPhone) : '未绑定', true, () => {
                router.pushUrl({ url: 'pages/profile/AccountBindPage' });
              })
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .clip(true)
            .margin({ left: 16, right: 16 })

            // 数据管理组
            this.GroupHeader('数据管理')
            Column() {
              this.MenuRow(IconConstants.DELETE, '清除缓存', true, () => {
                this.clearCache();
              })
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .clip(true)
            .margin({ left: 16, right: 16 })

            // 帮助反馈组
            this.GroupHeader('帮助与反馈')
            Column() {
              this.MenuRow(IconConstants.BOOK, '使用帮助', false, () => {
                CommonUtil.showToast('查看使用帮助');
              })
              this.MenuRow(IconConstants.IDEA, '意见反馈', false, () => {
                CommonUtil.showToast('意见反馈功能开发中');
              })
              this.MenuRow(IconConstants.INFO, '关于我们', true, () => {
                CommonUtil.showToast('智慧校园 v1.0.0');
              })
            }
            .width('100%')
            .backgroundColor(this.getBgCard())
            .borderRadius(12)
            .clip(true)
            .margin({ left: 16, right: 16 })

            // 退出登录按钮
            if (this.isLoggedIn) {
              Text('退出登录')
                .fontSize(16)
                .fontColor(ColorConstants.IOS_RED)
                .textAlign(TextAlign.Center)
                .width('100%')
                .padding({ top: 15, bottom: 15 })
                .backgroundColor(this.getBgCard())
                .borderRadius(12)
                .margin({ left: 16, right: 16, top: 24, bottom: 40 })
                .onClick(() => {
                  this.logout();
                })
            }
          }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .align(Alignment.Top)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.getBgPage())

      // 修改密码弹窗
      if (this.showPasswordDialog) {
        this.PasswordDialog()
      }
    }
    .width('100%')
    .height('100%')
  }
}
