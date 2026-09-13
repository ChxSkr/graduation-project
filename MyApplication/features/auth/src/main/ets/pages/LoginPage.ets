import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { ApiError } from '@campus/common';
import { Logger } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { AuthApi, LoginResponse } from '@campus/common';
import { UserInfo } from '@campus/common';

/**
 * 登录页面
 * 顶部蓝青渐变区域 + 白色卡片表单
 * 账号由管理员统一导入开通，不提供自助注册
 * 管理员导入/重置密码后，用户首次登录须先修改初始密码
 */
@Component
export struct LoginPage {
  @State loading: boolean = false;

  // 登录字段
  @State studentId: string = '';
  @State password: string = '';

  aboutToAppear(): void {
    // 占位，便于后续扩展
  }

  // MARK: - 表单校验
  private validateLogin(): boolean {
    if (this.studentId.trim().length === 0) {
      CommonUtil.showToast('请输入学号');
      return false;
    }
    if (this.password.length < 6) {
      CommonUtil.showToast('密码长度至少6位');
      return false;
    }
    return true;
  }

  // MARK: - 登录
  private async doLogin(): Promise<void> {
    if (!this.validateLogin()) {
      return;
    }
    this.loading = true;
    try {
      const resp: LoginResponse = await AuthApi.login(this.studentId.trim(), this.password);
      // 保存 token
      ApiConfig.saveToken(resp.token);
      // 缓存用户信息到 Preferences
      const userInfo: UserInfo = resp.userInfo;
      const userName = userInfo?.name ?? '';
      const sid = userInfo?.studentId ?? this.studentId.trim();
      PreferencesUtil.putString(PrefKeys.STUDENT_ID, sid);
      PreferencesUtil.putString(PrefKeys.USER_NAME, userName);
      AppStorage.setOrCreate('studentId', sid);
      AppStorage.setOrCreate('userName', userName);

      if (resp.mustChangePassword === true) {
        // 首次登录（管理员导入/重置密码后）：强制先修改初始密码
        CommonUtil.showToast('首次登录，请先修改初始密码');
        router.pushUrl({ url: 'pages/login/ChangeFirstPasswordPage' });
      } else {
        // 同步登录状态到 AppStorage，Index 自动切换到主界面
        AppStorage.setOrCreate('isLoggedIn', true);
        CommonUtil.showToast('登录成功');
      }
      Logger.info('Login success: ' + sid);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('Login failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '登录失败，请重试');
    } finally {
      this.loading = false;
    }
  }

  // MARK: - 顶部渐变区域
  @Builder
  HeaderArea() {
    Column({ space: 8 }) {
      // Logo 图标
      Text('🎓')
        .fontSize(56);

      Text('智慧校园')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF');

      Text('欢迎回来，请登录')
        .fontSize(13)
        .fontColor('rgba(255, 255, 255, 0.85)');
    }
    .width('100%')
    .padding({ top: 64, bottom: 40 })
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
  InputField(placeholder: string, inputType: InputType, isPassword: boolean, value: string, onChange: (val: string) => void) {
    Row() {
      TextInput({ placeholder: placeholder, text: value })
        .fontSize(15)
        .placeholderColor(ColorConstants.TEXT_TERTIARY)
        .fontColor(ColorConstants.TEXT_PRIMARY)
        .type(inputType)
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

  // MARK: - 登录表单
  @Builder
  LoginForm() {
    Column({ space: 14 }) {
      this.InputField('请输入学号', InputType.Normal, false, this.studentId, (val: string) => {
        this.studentId = val;
      });

      this.InputField('请输入密码（至少6位）', InputType.Password, true, this.password, (val: string) => {
        this.password = val;
      });

      // 登录按钮
      Button(this.loading ? '登录中...' : '登 录')
        .type(ButtonType.Capsule)
        .width('100%')
        .height(48)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .backgroundColor(ColorConstants.PRIMARY)
        .enabled(!this.loading)
        .margin({ top: 8 })
        .onClick(() => this.doLogin());

      // 底部提示：账号由管理员统一开通
      Text('账号由学校管理员统一开通，如无账号请联系管理员')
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
          // 顶部渐变区
          this.HeaderArea();

          // 表单卡片
          Column() {
            Text('账号登录')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(ColorConstants.TEXT_PRIMARY)
              .width('100%')
              .margin({ bottom: 20 });

            this.LoginForm();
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
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorConstants.BG_PAGE);
  }
}

