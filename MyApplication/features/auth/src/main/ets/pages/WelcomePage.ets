import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { WindowUtil } from '@campus/common';

/**
 * 欢迎页（首次安装/启动时展示）
 * 蓝青渐变全屏背景 + Logo + 应用名 + Slogan + 立即体验按钮
 * 点击"立即体验"后写入 Preferences 标记，后续启动直接进入 Index
 */
@Component
export struct WelcomePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;

  // MARK: - 沉浸式系统栏（本页为深色全屏渐变底，状态栏图标需用浅色/白）
  aboutToAppear(): void {
    WindowUtil.setStatusBarContentColor(true);
  }

  aboutToDisappear(): void {
    WindowUtil.setStatusBarContentColor(false);
  }

  // MARK: - 进入应用
  private enterApp(): void {
    PreferencesUtil.putBoolean(PrefKeys.WELCOME_SHOWN, true);
    router.replaceUrl({ url: 'pages/Index' });
  }

  build() {
    Stack() {
      // 全屏蓝青渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.RightBottom,
          colors: [
            [ColorConstants.PRIMARY_GRADIENT_START, 0],
            [ColorConstants.PRIMARY_GRADIENT_END, 1]
          ]
        })

      // 内容区域（垂直居中）
      Column() {
        // Logo
        Image(IconConstants.GRADUATION)
          .width(120)
          .height(120)
          .padding(28)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White)
          .borderRadius(60)
          .backgroundColor('rgba(255, 255, 255, 0.18)')
          .backdropBlur(12)

        // 应用名称
        Text('智慧校园')
          .fontSize(34)
          .fontColor('#FFFFFF')
          .fontWeight(FontWeight.Bold)
          .letterSpacing(4)
          .margin({ top: 24 })

        // Slogan
        Text('一站式校园智慧生活服务平台')
          .fontSize(14)
          .fontColor('rgba(255, 255, 255, 0.85)')
          .letterSpacing(1)
          .margin({ top: 8 })

        // 立即体验按钮
        Text('立即体验')
          .fontSize(17)
          .fontColor(ColorConstants.PRIMARY_DEEP)
          .fontWeight(FontWeight.Bold)
          .letterSpacing(2)
          .width('70%')
          .height(54)
          .borderRadius(27)
          .backgroundColor('#FFFFFF')
          .textAlign(TextAlign.Center)
          .shadow({ radius: 16, color: 'rgba(0, 51, 194, 0.35)', offsetX: 0, offsetY: 6 })
          .margin({ top: 64 })
          .onClick(() => this.enterApp())
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }
}
