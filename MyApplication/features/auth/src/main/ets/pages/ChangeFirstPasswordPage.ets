import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { ApiError } from '@campus/common';
import { Logger } from '@campus/common';
import { UserApi } from '@campus/common';
import { WindowUtil } from '@campus/common';

/**
 * 首次登录强制修改密码页
 * 管理员统一导入用户并下发初始密码，用户首次登录必须修改密码后才可进入应用
 * 本页不提供返回/跳过（强制改密）
 */
@Component
export struct ChangeFirstPasswordPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;

  // MARK: - 沉浸式系统栏（本页顶部为深色渐变底，状态栏图标需用浅色/白）
  aboutToAppear(): void {
    WindowUtil.setStatusBarContentColor(true);
  }

  aboutToDisappear(): void {
    WindowUtil.setStatusBarContentColor(false);
  }

  @State loading: boolean = false;

  // 表单字段
  @State oldPassword: string = '';
  @State newPassword: string = '';
  @State confirmPassword: string = '';

  // MARK: - 表单校验
  private validateForm(): boolean {
    if (this.oldPassword.length === 0) {
      CommonUtil.showToast('请输入初始密码');
      return false;
    }
    if (this.newPassword.length < 6) {
      CommonUtil.showToast('新密码长度至少6位');
      return false;
    }
    if (this.newPassword.length > 32) {
      CommonUtil.showToast('新密码长度不能超过32位');
      return false;
    }
    if (this.newPassword === this.oldPassword) {
      CommonUtil.showToast('新密码不能与初始密码相同');
      return false;
    }
    if (this.newPassword !== this.confirmPassword) {
      CommonUtil.showToast('两次输入的新密码不一致');
      return false;
    }
    return true;
  }

  // MARK: - 提交修改
  private async doChangePassword(): Promise<void> {
    if (!this.validateForm()) {
      return;
    }
    this.loading = true;
    try {
      await UserApi.changePassword(this.oldPassword, this.newPassword);
      CommonUtil.showToast('密码修改成功');
      Logger.info('First login password changed');
      // 改密成功后进入主界面（Index 依据 isLoggedIn 自动切换）
      AppStorage.setOrCreate('isLoggedIn', true);
      router.back();
    } catch (e) {
      const err = e as ApiError;
      Logger.error('Change first password failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '密码修改失败，请重试');
    } finally {
      this.loading = false;
    }
  }

  // MARK: - 顶部区域
  @Builder
  HeaderArea() {
    Column({ space: 8 }) {
      // 图标
      Image(IconConstants.LOCK)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White);

      Text('修改初始密码')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF');

      Text('为保障账号安全，首次登录请修改管理员下发的初始密码')
        .fontSize(12)
        .fontColor('rgba(255, 255, 255, 0.85)')
        .textAlign(TextAlign.Center);
    }
    .width('100%')
    .padding({ top: 56 + this.statusBarHeight, bottom: 36 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [ColorConstants.PRIMARY_GRADIENT_START, 0],
        [ColorConstants.PRIMARY_GRADIENT_END, 1]
      ]
    })
    .borderRadius({ bottomLeft: 28, bottomRight: 28 });
  }

  // MARK: - 输入框
  @Builder
  InputField(placeholder: string, value: string, onChange: (val: string) => void) {
    Row() {
      TextInput({ placeholder: placeholder, text: value })
        .fontSize(15)
        .placeholderColor(ColorConstants.TEXT_TERTIARY)
        .fontColor(ColorConstants.TEXT_PRIMARY)
        .type(InputType.Password)
        .backgroundColor(ColorConstants.TRANSPARENT)
        .layoutWeight(1)
        .onChange((val: string) => onChange(val));
    }
    .width('100%')
    .height(48)
    .padding({ left: 14, right: 14 })
    .backgroundColor(ColorConstants.BG_SECONDARY)
    .borderRadius(12);
  }

  // MARK: - 改密表单
  @Builder
  ChangeForm() {
    Column({ space: 14 }) {
      this.InputField('请输入初始密码', this.oldPassword, (val: string) => {
        this.oldPassword = val;
      });

      this.InputField('请输入新密码（至少6位）', this.newPassword, (val: string) => {
        this.newPassword = val;
      });

      this.InputField('请再次输入新密码', this.confirmPassword, (val: string) => {
        this.confirmPassword = val;
      });

      // 提交按钮
      Button(this.loading ? '提交中...' : '确认修改')
        .type(ButtonType.Capsule)
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor(ColorConstants.PRIMARY)
        .enabled(!this.loading)
        .margin({ top: 8 })
        .onClick(() => this.doChangePassword());

      // 提示
      Text('修改成功后将自动进入应用，之后可使用新密码登录')
        .fontSize(12)
        .fontColor(ColorConstants.TEXT_TERTIARY)
        .textAlign(TextAlign.Center)
        .width('100%')
        .margin({ top: 4 });
    }
    .width('100%');
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          // 顶部区域
          this.HeaderArea();

          // 表单卡片
          Column() {
            Text('设置新密码')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(ColorConstants.TEXT_PRIMARY)
              .width('100%')
              .margin({ bottom: 20 });

            this.ChangeForm();
          }
          .width('90%')
          .padding(20)
          .backgroundColor(ColorConstants.BG_CARD)
          .borderRadius(16)
          .shadow({
            radius: 20,
            color: 'rgba(20, 40, 90, 0.12)',
            offsetX: 0,
            offsetY: 6
          })
          .margin({ top: -20, bottom: 24 });

          // 加载指示器
          if (this.loading) {
            Row({ space: 8 }) {
              LoadingProgress()
                .width(20)
                .height(20)
                .color(ColorConstants.PRIMARY);
              Text('请稍候...')
                .fontSize(13)
                .fontColor(ColorConstants.TEXT_TERTIARY);
            }
            .margin({ bottom: 16 });
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center);
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorConstants.BG_PAGE);
  }
}
