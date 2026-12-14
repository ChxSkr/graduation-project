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
import { WindowUtil } from '@campus/common';

/**
 * 登录页面（双身份切换版）
 * 顶部「学生 / 教师」滑片切换器 + 登录卡片 3D 翻转 + 全屏主题色交叉渐变
 * - 学生主题：蓝青渐变 / 学号登录 / 探索校园标语
 * - 教师主题：紫金渐变 / 工号登录 / 传道授业标语
 * 账号由管理员统一导入开通，不提供自助注册
 */
@Component
export struct LoginPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;

  // MARK: - 沉浸式系统栏（本页为深色全屏渐变底，状态栏图标需用浅色/白）
  aboutToAppear(): void {
    WindowUtil.setStatusBarContentColor(true);
  }

  aboutToDisappear(): void {
    WindowUtil.setStatusBarContentColor(false);
  }

  // MARK: - 身份状态
  @State isTeacher: boolean = false;
  @State glideOffset: number = 0;
  @State bgOpTeacher: number = 0;
  @State faceAngleStudent: number = 0;
  @State faceAngleTeacher: number = -90;
  @State faceOpStudent: number = 1;
  @State faceOpTeacher: number = 0;

  @State loading: boolean = false;
  @State account: string = '';
  @State password: string = '';

  // MARK: - 切换器几何参数
  private readonly toggleWidth: number = 232;
  private readonly toggleThumbW: number = 112;
  private readonly toggleThumbOffset: number = 112;

  // MARK: - 双主题色板
  private readonly studentBgGradient: Array<[string, number]> = [
    [ColorConstants.PRIMARY_DEEP, 0],
    [ColorConstants.PRIMARY, 0.5],
    [ColorConstants.TEAL, 1]
  ];
  private readonly teacherBgGradient: Array<[string, number]> = [
    ['#251453', 0],
    ['#4E2B9B', 0.55],
    ['#8B6CE6', 1]
  ];
  private readonly studentBtnGradient: Array<[string, number]> = [
    [ColorConstants.PRIMARY, 0],
    [ColorConstants.TEAL, 1]
  ];
  private readonly teacherBtnGradient: Array<[string, number]> = [
    ['#8B6CE6', 0],
    ['#B48CFF', 1]
  ];

  // MARK: - 身份切换（带动画：滑片 + 卡片翻转 + 背景交叉渐变）
  private switchRole(toTeacher: boolean): void {
    if (this.isTeacher === toTeacher) {
      return;
    }
    animateTo({ duration: 480, curve: Curve.EaseInOut }, () => {
      this.isTeacher = toTeacher;
      this.glideOffset = toTeacher ? this.toggleThumbOffset : 0;
      this.faceAngleStudent = toTeacher ? 90 : 0;
      this.faceAngleTeacher = toTeacher ? 0 : -90;
      this.faceOpStudent = toTeacher ? 0 : 1;
      this.faceOpTeacher = toTeacher ? 1 : 0;
      this.bgOpTeacher = toTeacher ? 1 : 0;
    });
  }

  // MARK: - 表单校验
  private validateLogin(): boolean {
    if (this.account.trim().length === 0) {
      CommonUtil.showToast(this.isTeacher ? '请输入工号' : '请输入学号');
      return false;
    }
    if (this.password.length < 6) {
      CommonUtil.showToast('密码长度至少6位');
      return false;
    }
    return true;
  }

  // MARK: - 登录（携带身份类型，避免跨表盲查）
  private async doLogin(): Promise<void> {
    if (!this.validateLogin()) {
      return;
    }
    this.loading = true;
    try {
      const userType: string = this.isTeacher ? 'TEACHER' : 'STUDENT';
      const resp: LoginResponse = await AuthApi.login(this.account.trim(), this.password, userType);
      ApiConfig.saveToken(resp.token);
      const userInfo: UserInfo = resp.userInfo;
      const userName = userInfo?.name ?? '';
      const sid = userInfo?.account ?? userInfo?.studentId ?? this.account.trim();
      // 以服务端返回的身份为准，兜底用所选身份；供教师端 UI 分流
      const effectiveUserType: string = userInfo?.userType ?? userType;
      PreferencesUtil.putString(PrefKeys.STUDENT_ID, sid);
      PreferencesUtil.putString(PrefKeys.USER_NAME, userName);
      PreferencesUtil.putString(PrefKeys.USER_TYPE, effectiveUserType);
      const isCounselor: number = userInfo?.isCounselor ?? 0;
      PreferencesUtil.putNumber(PrefKeys.IS_COUNSELOR, isCounselor);
      AppStorage.setOrCreate('studentId', sid);
      AppStorage.setOrCreate('userName', userName);
      AppStorage.setOrCreate('userType', effectiveUserType);
      AppStorage.setOrCreate('isCounselor', isCounselor);

      if (resp.mustChangePassword === true) {
        CommonUtil.showToast('首次登录，请先修改初始密码');
        router.pushUrl({ url: 'pages/login/ChangeFirstPasswordPage' });
      } else {
        AppStorage.setOrCreate('isLoggedIn', true);
        CommonUtil.showToast('登录成功');
      }
      Logger.info('Login success: ' + sid + ' userType=' + userType);
    } catch (e) {
      const err = e as ApiError;
      Logger.error('Login failed: ' + (err?.message ?? JSON.stringify(e)));
      CommonUtil.showToast(err?.message ?? '登录失败，请重试');
    } finally {
      this.loading = false;
    }
  }

  // MARK: - 背景装饰圆（随主题切换色系）
  @Builder
  DecorCircle() {
    Circle()
      .width(280)
      .height(280)
      .fill(this.isTeacher ? 'rgba(255, 180, 84, 0.10)' : 'rgba(255, 255, 255, 0.08)')
      .position({ x: '65%', y: '-8%' })
    Circle()
      .width(180)
      .height(180)
      .fill(this.isTeacher ? 'rgba(139, 108, 230, 0.22)' : 'rgba(0, 194, 203, 0.12)')
      .position({ x: '-12%', y: '78%' })
    Circle()
      .width(120)
      .height(120)
      .fill(this.isTeacher ? 'rgba(255, 180, 84, 0.14)' : 'rgba(91, 155, 255, 0.10)')
      .position({ x: '78%', y: '62%' })
  }

  // MARK: - 顶部品牌区（Logo 随身份翻转 + 标语淡入淡出）
  @Builder
  BrandArea() {
    Column({ space: 6 }) {
      Stack() {
        Image(IconConstants.GRADUATION)
          .width(40)
          .height(40)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White)
          .opacity(this.faceOpStudent)
          .rotate({ x: 0, y: 1, z: 0, angle: this.faceAngleStudent })
        Image(IconConstants.TEACHER)
          .width(40)
          .height(40)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White)
          .opacity(this.faceOpTeacher)
          .rotate({ x: 0, y: 1, z: 0, angle: this.faceAngleTeacher })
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

      Stack() {
        Text('探索校园 · 智启未来')
          .fontSize(11)
          .fontColor('rgba(255, 255, 255, 0.7)')
          .letterSpacing(3)
          .opacity(this.faceOpStudent)
        Text('传道授业 · 润物无声')
          .fontSize(11)
          .fontColor('rgba(255, 255, 255, 0.7)')
          .letterSpacing(3)
          .opacity(this.faceOpTeacher)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .margin({ top: 56, bottom: 20 })
  }

  // MARK: - 身份切换器（滑片滑动 + 主题渐变）
  @Builder
  RoleToggle() {
    Stack({ alignContent: Alignment.Start }) {
      Row()
        .width(this.toggleThumbW)
        .height(36)
        .borderRadius(18)
        .margin({ left: 4, top: 4 })
        .linearGradient({
          direction: GradientDirection.Right,
          colors: this.isTeacher ? this.teacherBtnGradient : this.studentBtnGradient
        })
        .shadow({
          radius: 10,
          color: this.isTeacher ? 'rgba(139, 108, 230, 0.45)' : 'rgba(0, 194, 203, 0.40)',
          offsetX: 0,
          offsetY: 3
        })
        .translate({ x: this.glideOffset, y: 0 })

      Row() {
        Row({ space: 6 }) {
          Image(IconConstants.GRADUATION)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(this.isTeacher ? 'rgba(255, 255, 255, 0.72)' : '#FFFFFF')
          Text('学生')
            .fontSize(14)
            .fontColor(this.isTeacher ? 'rgba(255, 255, 255, 0.72)' : '#FFFFFF')
            .fontWeight(this.isTeacher ? FontWeight.Normal : FontWeight.Bold)
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .onClick(() => this.switchRole(false))

        Row({ space: 6 }) {
          Image(IconConstants.TEACHER)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(this.isTeacher ? '#FFFFFF' : 'rgba(255, 255, 255, 0.72)')
          Text('教师')
            .fontSize(14)
            .fontColor(this.isTeacher ? '#FFFFFF' : 'rgba(255, 255, 255, 0.72)')
            .fontWeight(this.isTeacher ? FontWeight.Bold : FontWeight.Normal)
        }
        .layoutWeight(1)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .onClick(() => this.switchRole(true))
      }
      .width('100%')
      .height(44)
    }
    .width(this.toggleWidth)
    .height(44)
    .borderRadius(22)
    .backgroundColor('rgba(255, 255, 255, 0.12)')
  }

  // MARK: - 输入框（带左侧图标）
  @Builder
  InputField(icon: ResourceStr, placeholder: string, inputType: InputType, value: string,
    onChange: (val: string) => void, iconColor: ResourceColor) {
    Row({ space: 12 }) {
      Image(icon)
        .width(18)
        .height(18)
        .objectFit(ImageFit.Contain)
        .fillColor(iconColor)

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
        .type(InputType.Password)
        .backgroundColor(ColorConstants.TRANSPARENT)
        .layoutWeight(1)
        .onChange((val: string) => { this.password = val; })
    }
    .width('100%')
    .height(52)
    .padding({ left: 18, right: 18 })
    .borderRadius(26)
    .backgroundColor('rgba(255, 255, 255, 0.10)')
    .backdropBlur(8)
  }

  // MARK: - 登录按钮（渐变 + 阴影随主题切换）
  @Builder
  LoginButton(isTeacher: boolean) {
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
      colors: isTeacher ? this.teacherBtnGradient : this.studentBtnGradient
    })
    .shadow({
      radius: 16,
      color: isTeacher ? 'rgba(139, 108, 230, 0.45)' : 'rgba(0, 194, 203, 0.40)',
      offsetX: 0,
      offsetY: 6
    })
    .opacity(this.loading ? 0.7 : 1.0)
    .onClick(() => {
      if (!this.loading) { this.doLogin(); }
    })
  }

  // MARK: - 登录表单面（学生/教师共用，按参数换主题文案）
  @Builder
  LoginFace(isTeacher: boolean) {
    Column({ space: 16 }) {
      Row({ space: 10 }) {
        Image(isTeacher ? IconConstants.TEACHER : IconConstants.GRADUATION)
          .width(22)
          .height(22)
          .objectFit(ImageFit.Contain)
          .fillColor(isTeacher ? '#C9A6FF' : '#7FE3E8')
        Text(isTeacher ? '教师登录' : '学生登录')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .letterSpacing(1)
      }
      .width('100%')

      this.InputField(
        isTeacher ? IconConstants.WORK : IconConstants.PERSON,
        isTeacher ? '请输入工号' : '请输入学号',
        InputType.Normal,
        this.account,
        (val: string) => { this.account = val; },
        isTeacher ? '#C9A6FF' : '#7FE3E8'
      )

      this.PasswordField()

      this.LoginButton(isTeacher)
    }
    .width('100%')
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
  }

  // MARK: - 底部校园剪影（简单建筑轮廓装饰）
  @Builder
  CampusSilhouette() {
    Row({ space: 4 }) {
      Column()
        .width(24).height(40)
        .backgroundColor('rgba(255, 255, 255, 0.10)')
        .borderRadius({ topLeft: 4, topRight: 4 })
      Column()
        .width(28).height(56)
        .backgroundColor('rgba(255, 255, 255, 0.12)')
        .borderRadius({ topLeft: 4, topRight: 4 })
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
      // 背景层1：学生主题渐变（常驻）
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: this.studentBgGradient
        })

      // 背景层2：教师主题渐变（随切换交叉淡入）
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: this.teacherBgGradient
        })
        .opacity(this.bgOpTeacher)

      // 装饰光晕圆
      this.DecorCircle()

      // 主内容区
      Column() {
        this.BrandArea()

        // 身份切换器
        this.RoleToggle()

        // 3D 翻转登录卡片（学生面 / 教师面）
        Stack() {
          Stack() {
            this.LoginFace(false)
          }
          .width('100%')
          .opacity(this.faceOpStudent)
          .rotate({ x: 0, y: 1, z: 0, angle: this.faceAngleStudent })
          .enabled(!this.isTeacher)
          Stack() {
            this.LoginFace(true)
          }
          .width('100%')
          .opacity(this.faceOpTeacher)
          .rotate({ x: 0, y: 1, z: 0, angle: this.faceAngleTeacher })
          .enabled(this.isTeacher)
        }
        .width('86%')
        .margin({ top: 20 })

        // 底部提示 + 校园剪影
        Column() {
          Text('账号由学校管理员统一开通，如无账号请联系管理员')
            .fontSize(11)
            .fontColor('rgba(255, 255, 255, 0.55)')
            .textAlign(TextAlign.Center)
            .width('100%')
            .margin({ top: 16 })
          this.CampusSilhouette()
        }
        .width('100%')
        .margin({ top: 'auto', bottom: 16 })
      }
      .width('100%')
      .height('100%')
      .padding({ top: this.statusBarHeight })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
