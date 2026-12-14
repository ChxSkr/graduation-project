import router from '@ohos.router';
import { display } from '@kit.ArkUI';
import { ApiConfig } from '@campus/common';
import { WearableConstants } from '../constants/WearableConstants';
import { WearableAuthViewModel, WearableLoginResult } from '../viewmodel/WearableAuthViewModel';

/**
 * 手表端轻量登录
 *
 * 手表没有手机端完整的键盘输入体验，这里只保留「账号 + 密码」两个输入，
 * 服务器地址折叠在次要入口中（真机联调时需要）。
 * 登录成功后 token 写入手表本地 Preferences，重启应用仍然有效（后端 JWT 有效期 7 天）。
 */
@Entry
@Component
struct WearableLogin {
  @State account: string = '';
  @State password: string = '';
  @State serverUrl: string = '';
  @State showServer: boolean = false;
  @State loading: boolean = false;
  @State errorMessage: string = '';
  @State screenWidth: number = 360;
  @State hasToken: boolean = false;

  private viewModel: WearableAuthViewModel = new WearableAuthViewModel();

  aboutToAppear(): void {
    this.initScreenWidth();
    this.serverUrl = ApiConfig.getBaseUrl();
    this.hasToken = ApiConfig.isLoggedIn();
  }

  private initScreenWidth(): void {
    try {
      const info = display.getDefaultDisplaySync();
      const widthVp: number = info.width / info.densityPixels;
      this.screenWidth = widthVp > 0 ? widthVp : 360;
    } catch (e) {
      this.screenWidth = 360;
    }
  }

  private contentWidth(): number {
    return Math.min(300, Math.round(this.screenWidth * 0.7));
  }

  private horizontalPadding(): number {
    return Math.max(8, Math.round((this.screenWidth - this.contentWidth()) / 2));
  }

  private backToHealth(): void {
    router.replaceUrl({ url: 'pages/WearableIndex' });
  }

  private async doLogin(): Promise<void> {
    if (this.loading) {
      return;
    }
    this.errorMessage = '';

    const account: string = this.account.trim();
    if (account.length === 0) {
      this.errorMessage = '请输入学号 / 工号';
      return;
    }
    if (this.password.length < 6) {
      this.errorMessage = '密码至少 6 位';
      return;
    }

    // 服务器地址只在用户展开并修改时生效，避免误改默认配置
    if (this.showServer) {
      const target: string = this.serverUrl.trim();
      if (!ApiConfig.setBaseUrl(target)) {
        this.errorMessage = '服务器地址需以 http:// 或 https:// 开头';
        return;
      }
    }

    this.loading = true;
    const result: WearableLoginResult = await this.viewModel.login(account, this.password);
    this.loading = false;

    if (result.success) {
      this.password = '';
      router.replaceUrl({ url: 'pages/WearableIndex' });
      return;
    }
    this.errorMessage = result.message;
  }

  @Builder
  InputField(placeholder: string, value: string, isPassword: boolean, onChange: (v: string) => void) {
    TextInput({ text: value, placeholder: placeholder })
      .type(isPassword ? InputType.Password : InputType.Normal)
      .height(34)
      .fontSize(11)
      .fontColor(WearableConstants.TEXT_PRIMARY)
      .placeholderColor(WearableConstants.TEXT_TERTIARY)
      .backgroundColor(WearableConstants.CARD)
      .borderRadius(17)
      .padding({ left: 12, right: 12 })
      .showPasswordIcon(false)
      .onChange((v: string) => onChange(v));
  }

  build() {
    Scroll() {
      Column({ space: 7 }) {
        Row() {
          Text('校园健康')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(WearableConstants.TEXT_PRIMARY);
          Blank();
          if (this.hasToken) {
            Text('返回')
              .fontSize(9)
              .fontColor(WearableConstants.STEPS)
              .padding({ left: 6, right: 6, top: 4, bottom: 4 })
              .onClick(() => this.backToHealth());
          }
        }
        .width('100%');

        Text('登录后同步步数、睡眠与心率')
          .fontSize(8)
          .fontColor(WearableConstants.TEXT_SECONDARY)
          .width('100%');

        this.InputField('学号 / 工号', this.account, false, (v: string) => {
          this.account = v;
        });

        this.InputField('密码', this.password, true, (v: string) => {
          this.password = v;
        });

        Button(this.loading ? '登录中' : '登录')
          .type(ButtonType.Capsule)
          .width('100%')
          .height(32)
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor('#000000')
          .backgroundColor(WearableConstants.STEPS)
          .enabled(!this.loading)
          .onClick(() => this.doLogin());

        if (this.errorMessage.length > 0) {
          Text(this.errorMessage)
            .fontSize(8)
            .fontColor(WearableConstants.ERROR)
            .maxLines(2)
            .textAlign(TextAlign.Center)
            .width('100%');
        }

        Text(this.showServer ? '收起服务器设置' : '服务器设置')
          .fontSize(8)
          .fontColor(WearableConstants.TEXT_TERTIARY)
          .padding({ top: 2, bottom: 2 })
          .onClick(() => {
            this.showServer = !this.showServer;
            this.serverUrl = ApiConfig.getBaseUrl();
          });

        if (this.showServer) {
          this.InputField('http://IP:8080/api', this.serverUrl, false, (v: string) => {
            this.serverUrl = v;
          });
          Text('真机联调时改为电脑/服务器的局域网 IP')
            .fontSize(7)
            .fontColor(WearableConstants.TEXT_TERTIARY)
            .maxLines(2)
            .textAlign(TextAlign.Center)
            .width('100%');
        }
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 })
      .alignItems(HorizontalAlign.Center);
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .width('100%')
    .height('100%')
    .padding({
      left: this.horizontalPadding(),
      right: this.horizontalPadding(),
      top: 10,
      bottom: 8
    })
    .align(Alignment.Top)
    .backgroundColor(WearableConstants.BG);
  }
}
