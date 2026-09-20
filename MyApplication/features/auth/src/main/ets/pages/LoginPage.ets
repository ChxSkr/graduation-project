import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { ApiError } from '@campus/common';
import { Logger } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { AuthApi, LoginResponse } from '@campus/common';
import { UserInfo } from '@campus/common';

/**
 * 登录页面（创意版）
 * 全屏深蓝渐变 + 浮动玻璃拟态卡片 + 校园剪影装饰
 * 账号由管理员统一导入开通，不提供自助注册
 */
@Component
export struct LoginPage {
  @State loading: boolean = false;
  @State account: string = '';
  @State password: string = '';
  @State secureText: boolean = true;

  // MARK: - 表单校验
  private validateLogin(): boolean {
    if (this.account.trim().length === 0) {
      CommonUtil.showToast('请输入学号/工号/账号');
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
      const resp: LoginResponse = await AuthApi.login(this.account.trim(), this.password);
      ApiConfig.saveToken(resp.token);
      const userInfo: UserInfo = resp.userInfo;
      const userName = userInfo?.name ?? '';
      const sid = userInfo?.account ?? userInfo?.studentId ?? this.account.trim();
      PreferencesUtil.putString(PrefKeys.STUDENT_ID, sid);
      PreferencesUtil.putString(PrefKeys.USER_NAME, userName);
      AppStorage.setOrCreate('studentId', sid);
      AppStorage.setOrCreate('userName', userName);

      if (resp.mustChangePassword === true) {
        CommonUtil.showToast('首次登录，请先修改初始密码');
        router.pushUrl({ url: 'pages/login/ChangeFirstPasswordPage' });
      } else {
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

  // MARK: - 背景装饰圆（右上角光晕）
  @Builder
  DecorCircle() {
    // 右上角大圆光晕
    Circle()
      .width(280)
      .height(280)
      .fill('rgba(255, 255, 255, 0.08)')
      .position({ x: '65%', y: '-8%' })
    // 左下角中圆
    Circle()
      .width(180)
      .height(180)
      .fill('rgba(0, 194, 203, 0.12)')
      .position({ x: '-12%', y: '78%' })
    // 右中下小圆
    Circle()
      .width(120)
      .height(120)
      .fill('rgba(91, 155, 255, 0.10)')
      .position({ x: '78%', y: '62%' })
  }

  // MARK: - 顶部品牌区
  @Builder
  BrandArea() {
    Column({ space: 6 }) {
      // Logo 圆形玻璃容器
      Stack() {
        Image(IconConstants.GRADUATION)
          .width(40)
          .height(40)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White)
      }
      .width(80)
      .height(80)
      .borderRadius(40)
      .backgroundColor('rgba(255, 255, 255, 0.18)')
      .backdropBlur(12)

      Text('智慧校园')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .letterSpacing(2)
        .margin({ top: 12 })

      Text('Smart Campus Life')
        .fontSize(11)
        .fontColor('rgba(255, 255, 255, 0.7)')
        .letterSpacing(3)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .margin({ top: 56, bottom: 24 })
  }

  // MARK: - 输入框（带左侧图标 + 动态密码可见切换）
  @Builder
  InputField(icon: ResourceStr, placeholder: string, inputType: InputType, value: string, onChange: (val: string) => void) {
    Row({ space: 12 }) {
      // 左侧图标
      Image(icon)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White)

      TextInput({ placeholder: placeholder, text: value })
        .fontSize(15)
        .placeholderColor('rgba(255, 255, 255, 0.45)')
        .fontColor('#FFFFFF')
        .type(inputType)
        .backgroundColor(ColorConstants.TRANSPARENT)
        .layoutWeight(1)
        .onChange((val: string) => onChange(val))
    }
    .width('100%')
    .height(52)
    .padding({ left: 18, right: 18 })
    .borderRadius(26)
    .backgroundColor('rgba(255, 255, 255, 0.10)')
    .backdropBlur(8)
  }

  // MARK: - 密码输入框（支持显示/隐藏切换）
  @Builder
  PasswordField() {
    Row({ space: 12 }) {
      Image(IconConstants.LOCK)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White)

      TextInput({ placeholder: '请输入密码（至少6位）', text: this.password })
        .fontSize(15)
        .placeholderColor('rgba(255, 255, 255, 0.45)')
        .fontColor('#FFFFFF')
        .type(this.secureText ? InputType.Password : InputType.Normal)
        .backgroundColor(ColorConstants.TRANSPARENT)
        .layoutWeight(1)
        .onChange((val: string) => { this.password = val; })

      // 显示/隐藏切换
      Image(this.secureText ? IconConstants.VIEW : IconConstants.VIEW_OFF)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .fillColor(Color.White)
        .onClick(() => { this.secureText = !this.secureText; })
    }
    .width('100%')
    .height(52)
    .padding({ left: 18, right: 18 })
    .borderRadius(26)
    .backgroundColor('rgba(255, 255, 255, 0.10)')
    .backdropBlur(8)
  }

  // MARK: - 登录按钮（渐变填充 + 阴影）
  @Builder
  LoginButton() {
    Row() {
      if (this.loading) {
        LoadingProgress()
          .width(20)
          .height(20)
          .color('#FFFFFF')
          .margin({ right: 8 })
        Text('登录中...')
          .fontSize(16)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Medium)
      } else {
        Text('登 录')
          .fontSize(16)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Bold)
          .letterSpacing(4)
      }
    }
    .width('100%')
    .height(52)
    .borderRadius(26)
    .justifyContent(FlexAlign.Center)
    .linearGradient({
      direction: GradientDirection.Right,
      colors: [
        [ColorConstants.PRIMARY, 0],
        [ColorConstants.TEAL, 1]
      ]
    })
    .shadow({
      radius: 16,
      color: 'rgba(0, 194, 203, 0.40)',
      offsetX: 0,
      offsetY: 6
    })
    .opacity(this.loading ? 0.7 : 1.0)
    .onClick(() => {
      if (!this.loading) { this.doLogin(); }
    })
  }

  // MARK: - 底部校园剪影（简单建筑轮廓装饰）
  @Builder
  CampusSilhouette() {
    Row({ space: 4 }) {
      // 用矩形构造简化的校园建筑天际线
      Column()
        .width(24).height(40)
        .backgroundColor('rgba(255, 255, 255, 0.10)')
        .borderRadius({ topLeft: 4, topRight: 4 })
      Column()
        .width(28).height(56)
        .backgroundColor('rgba(255, 255, 255, 0.12)')
        .borderRadius({ topLeft: 4, topRight: 4 })
      // 中间高塔
      Column()
        .width(20).height(72)
        .backgroundColor('rgba(255, 255, 255, 0.14)')
        .borderRadius({ topLeft: 6, topRight: 6 })
      Column()
        .width(32).height(48)
        .backgroundColor('rgba(255, 255, 255, 0.10)')
        .borderRadius({ topLeft: 4, topRight: 4 })
      Column()
        .width(26).height(60)
        .backgroundColor('rgba(255, 255, 255, 0.12)')
        .borderRadius({ topLeft: 4, topRight: 4 })
      Column()
        .width(22).height(44)
        .backgroundColor('rgba(255, 255, 255, 0.10)')
        .borderRadius({ topLeft: 4, topRight: 4 })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Bottom)
    .height(72)
  }

  build() {
    Stack() {
      // 全屏深蓝渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [
            [ColorConstants.PRIMARY_DEEP, 0],
            [ColorConstants.PRIMARY, 0.5],
            [ColorConstants.TEAL, 1]
          ]
        })

      // 装饰光晕圆
      this.DecorCircle()

      // 主内容区
      Column() {
        // 顶部品牌区
        this.BrandArea()

        // 玻璃拟态表单卡片
        Column({ space: 16 }) {
          // 卡片标题
          Text('账号登录')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .letterSpacing(1)
            .width('100%')
            .margin({ bottom: 4 })

          // 账号输入框（学号/工号/账号）
          this.InputField(IconConstants.PERSON, '请输入学号/工号/账号', InputType.Normal, this.account, (val: string) => {
            this.account = val;
          })

          // 密码输入框
          this.PasswordField()

          // 登录按钮
          this.LoginButton()

          // 底部提示
          Text('账号由学校管理员统一开通，如无账号请联系管理员')
            .fontSize(11)
            .fontColor('rgba(255, 255, 255, 0.55)')
            .textAlign(TextAlign.Center)
            .width('100%')
            .margin({ top: 4 })
        }
        .width('86%')
        .padding(24)
        .borderRadius(24)
        .backgroundColor('rgba(255, 255, 255, 0.08)')
        .backdropBlur(20)
        .border({ width: 1, color: 'rgba(255, 255, 255, 0.15)' })
        .shadow({
          radius: 30,
          color: 'rgba(0, 0, 0, 0.25)',
          offsetX: 0,
          offsetY: 10
        })

        // 底部校园剪影
        Column() {
          this.CampusSilhouette()
        }
        .width('100%')
        .margin({ top: 'auto', bottom: 16 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
