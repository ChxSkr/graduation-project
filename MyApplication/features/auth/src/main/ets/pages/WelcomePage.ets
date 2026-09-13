import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';

/**
 * 欢迎页功能亮点数据结构
 */
interface WelcomeFeature {
  icon: string;
  title: string;
  desc: string;
  gradientStart: string;
  gradientEnd: string;
}

/**
 * 欢迎页（首次安装/启动时展示）
 * 蓝青渐变全屏背景 + 应用介绍 + 功能亮点 + 立即体验按钮
 * 点击"立即体验"后写入 Preferences 标记，后续启动直接进入 Index
 */
@Component
export struct WelcomePage {
  @State currentIndex: number = 0;

  // 功能亮点数据
  private features: WelcomeFeature[] = [
    { icon: '🏠', title: '校园首页', desc: '一键访问校园卡、课表、资讯等核心服务', gradientStart: '#3FDDB0', gradientEnd: '#13B589' },
    { icon: '📅', title: '智慧课表', desc: '周课表随时查看，课程详情一目了然', gradientStart: '#5B9BFF', gradientEnd: '#0A59F7' },
    { icon: '💳', title: '校园卡', desc: '余额查询、在线充值、消费记录全掌握', gradientStart: '#FFC97A', gradientEnd: '#FF9D2E' },
    { icon: '📢', title: '校园资讯', desc: '官方通知、活动公告、失物招领实时达', gradientStart: '#A98CF0', gradientEnd: '#7B5AE0' }
  ];

  // MARK: - 进入应用
  private enterApp(): void {
    // 标记欢迎页已展示
    PreferencesUtil.putBoolean(PrefKeys.WELCOME_SHOWN, true);
    // 跳转至主页（替换当前路由，避免返回回到欢迎页）
    router.replaceUrl({ url: 'pages/Index' });
  }

  // MARK: - 切换到下一个亮点
  private nextPage(): void {
    if (this.currentIndex < this.features.length - 1) {
      this.currentIndex++;
    }
  }

  // MARK: - 跳过至末页
  private skipToEnd(): void {
    this.currentIndex = this.features.length - 1;
  }

  // MARK: - 应用 Logo 区域
  @Builder
  LogoArea() {
    Column() {
      // Logo 圆形渐变背景
      Stack() {
        Text('🎓')
          .fontSize(56)
      }
      .width(110)
      .height(110)
      .borderRadius(55)
      .backgroundColor('rgba(255, 255, 255, 0.18)')
      .backdropBlur(12)
      .shadow({ radius: 24, color: 'rgba(0, 0, 0, 0.18)', offsetX: 0, offsetY: 8 })

      // 应用名称
      Text('智慧校园')
        .fontSize(34)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Bold)
        .letterSpacing(4)
        .margin({ top: 20 })

      // Slogan
      Text('一站式校园智慧生活服务平台')
        .fontSize(14)
        .fontColor('rgba(255, 255, 255, 0.85)')
        .letterSpacing(1)
        .margin({ top: 8 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  // MARK: - 功能亮点卡片
  @Builder
  FeatureCard() {
    Column() {
      // 图标圆形容器
      Stack() {
        Text(this.features[this.currentIndex].icon)
          .fontSize(48)
      }
      .width(96)
      .height(96)
      .borderRadius(48)
      .linearGradient({
        direction: GradientDirection.Right,
        colors: [
          [this.features[this.currentIndex].gradientStart, 0],
          [this.features[this.currentIndex].gradientEnd, 1]
        ]
      })
      .shadow({ radius: 18, color: 'rgba(0, 0, 0, 0.22)', offsetX: 0, offsetY: 6 })

      // 标题
      Text(this.features[this.currentIndex].title)
        .fontSize(24)
        .fontColor('#FFFFFF')
        .fontWeight(FontWeight.Bold)
        .letterSpacing(2)
        .margin({ top: 22 })

      // 描述
      Text(this.features[this.currentIndex].desc)
        .fontSize(14)
        .fontColor('rgba(255, 255, 255, 0.88)')
        .textAlign(TextAlign.Center)
        .lineHeight(22)
        .padding({ left: 30, right: 30 })
        .margin({ top: 12 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  // MARK: - 分页指示器
  @Builder
  PageIndicator() {
    Row() {
      ForEach(this.features, (item: WelcomeFeature, index: number) => {
        Row()
          .width(index === this.currentIndex ? 24 : 6)
          .height(6)
          .borderRadius(3)
          .backgroundColor(index === this.currentIndex ? '#FFFFFF' : 'rgba(255, 255, 255, 0.45)')
          .margin({ left: index === 0 ? 0 : 6 })
      }, (item: WelcomeFeature, index: number) => index.toString())
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }

  // MARK: - 底部操作区
  @Builder
  BottomActions() {
    Column() {
      if (this.currentIndex < this.features.length - 1) {
        // 非最后一页：显示"下一页" + "跳过"
        Row() {
          // 跳过按钮
          Text('跳过')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.78)')
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .borderRadius(16)
            .backgroundColor('rgba(255, 255, 255, 0.16)')
            .onClick(() => this.skipToEnd())

          // 下一页按钮
          Row() {
            Text('下一页')
              .fontSize(15)
              .fontColor(ColorConstants.PRIMARY_DEEP)
              .fontWeight(FontWeight.Medium)
            Text(' ›')
              .fontSize(18)
              .fontColor(ColorConstants.PRIMARY_DEEP)
              .fontWeight(FontWeight.Bold)
          }
          .padding({ left: 28, right: 22, top: 12, bottom: 12 })
          .borderRadius(24)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 12, color: 'rgba(0, 51, 194, 0.28)', offsetX: 0, offsetY: 4 })
          .onClick(() => this.nextPage())
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ left: 28, right: 28 })
      } else {
        // 最后一页：显示"立即体验"按钮
        Row() {
          Text('立即体验')
            .fontSize(17)
            .fontColor(ColorConstants.PRIMARY_DEEP)
            .fontWeight(FontWeight.Bold)
            .letterSpacing(2)
        }
        .width('80%')
        .height(54)
        .borderRadius(27)
        .backgroundColor('#FFFFFF')
        .shadow({ radius: 16, color: 'rgba(0, 51, 194, 0.35)', offsetX: 0, offsetY: 6 })
        .justifyContent(FlexAlign.Center)
        .onClick(() => this.enterApp())
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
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

      // 内容区域
      Column() {
        // 顶部 Logo 区
        Column() {
          this.LogoArea()
        }
        .width('100%')
        .margin({ top: 80 })

        // 中部功能亮点
        Column() {
          this.FeatureCard()
        }
        .layoutWeight(1)
        .width('100%')
        .justifyContent(FlexAlign.Center)

        // 分页指示器
        Column() {
          this.PageIndicator()
        }
        .width('100%')
        .margin({ bottom: 24 })

        // 底部操作区
        Column() {
          this.BottomActions()
        }
        .width('100%')
        .margin({ bottom: 48 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
