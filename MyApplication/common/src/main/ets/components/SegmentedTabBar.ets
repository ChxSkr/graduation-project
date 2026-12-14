import { ColorConstants } from '../constants/ColorConstants';

export interface SegTabItem {
  title: string;
  icon: ResourceStr;
}

/**
 * 分段控件风格底部导航栏
 * 参考 iOS Segmented Control：胶囊灰底 + 白色滑块指示器
 * 支持点击标签切换，也支持左右滑动滑块切换内容
 */
@Component
export struct SegmentedTabBar {
  @Prop tabs: SegTabItem[] = [];
  @Link @Watch('onCurrentChanged') currentIndex: number;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State pressedIndex: number = -1;
  @State sliderPosition: number = 0;
  @State sliderScale: number = 1; // 滑块缩放状态
  onTabChange?: (index: number) => void;

  private readonly PILL_HEIGHT: number = 46;
  private readonly ITEM_ICON_SIZE: number = 20;
  private readonly ITEM_TEXT_SIZE: number = 10;
  // 容器实际宽度（用于拖动位移换算）
  private containerWidth: number = 0;
  // 拖动起始时滑块所在位置
  private dragStartPos: number = 0;

  aboutToAppear(): void {
    this.sliderPosition = this.currentIndex;
  }

  // MARK: - Liquid Glass 颜色辅助方法
  // 选中滑块：玻璃气泡上缘高光
  private getSliderTop(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_SLIDER_TOP : ColorConstants.GLASS_SLIDER_TOP;
  }

  // 选中滑块：玻璃气泡下缘
  private getSliderBottom(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_SLIDER_BOTTOM : ColorConstants.GLASS_SLIDER_BOTTOM;
  }

  // 滑块玻璃内描边
  private getSliderBorderColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_SLIDER_BORDER : ColorConstants.GLASS_SLIDER_BORDER;
  }

  // 胶囊内轨道底色
  private getTrackBg(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_TRACK_BG : ColorConstants.GLASS_TRACK_BG;
  }

  // 折射层着色（backgroundEffect 的 color）
  private getBarTint(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_LIQUID_TINT : ColorConstants.GLASS_LIQUID_TINT;
  }

  // 顶部高光（模拟光线在玻璃上缘的折射高亮）
  private getSheenTop(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_SHEEN_TOP : ColorConstants.GLASS_SHEEN_TOP;
  }

  // 底部渐隐
  private getSheenBottom(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_SHEEN_BOTTOM : ColorConstants.GLASS_SHEEN_BOTTOM;
  }

  // 玻璃边缘高光描边
  private getBarBorderColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_TAB_BAR_BORDER : ColorConstants.GLASS_TAB_BAR_BORDER;
  }

  // 图标与文字保持灰度：选中近黑/白，未选中中灰
  private getItemColor(isActive: boolean): string {
    if (isActive) {
      return this.isDarkMode ? ColorConstants.DARK_GLASS_ITEM_ACTIVE : ColorConstants.GLASS_ITEM_ACTIVE;
    }
    return this.isDarkMode ? ColorConstants.DARK_GLASS_ITEM_NORMAL : ColorConstants.GLASS_ITEM_NORMAL;
  }

  private getSliderShadowColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_SLIDER_SHADOW : ColorConstants.GLASS_SLIDER_SHADOW;
  }

  private getBarShadowColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_GLASS_BAR_SHADOW : ColorConstants.GLASS_BAR_SHADOW;
  }

  // currentIndex 变化时，滑块带动画滑动到新位置（带缩放弹性效果）
  private onCurrentChanged(): void {
    // 先缩小
    animateTo({ duration: 120, curve: Curve.EaseOut }, () => {
      this.sliderScale = 0.85;
    });
    // 然后滑动并放大
    setTimeout(() => {
      animateTo({ duration: 280, curve: Curve.EaseOut }, () => {
        this.sliderPosition = this.currentIndex;
        this.sliderScale = 1;
      });
    }, 120);
  }

  build() {
    Row() {
      Stack({ alignContent: Alignment.Start }) {
        // 选中滑块指示器（玻璃气泡：上缘高光渐变 + 内描边，宽度 = 1/段数，通过 translate 滑动 + scale 缩放）
        Row()
          .width(`${100 / this.tabs.length}%`)
          .height('100%')
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [
              [this.getSliderTop(), 0],
              [this.getSliderBottom(), 1]
            ]
          })
          .borderRadius(this.PILL_HEIGHT / 2 - 3)
          .border({
            width: 0.5,
            color: this.getSliderBorderColor()
          })
          .shadow({
            radius: 8,
            color: this.getSliderShadowColor(),
            offsetX: 0,
            offsetY: 2
          })
          .translate({ x: `${this.sliderPosition * 100}%` })
          .scale({ x: this.sliderScale, y: this.sliderScale })

        // 分段项（图标 + 文字，叠加在滑块之上）
        Row() {
          ForEach(this.tabs, (tab: SegTabItem, index: number) => {
            this.SegItemBuilder(tab, index)
          }, (tab: SegTabItem, index: number) => tab.title + index)
        }
        .width('100%')
        .height('100%')
      }
      .width('100%')
      .height(this.PILL_HEIGHT)
      .backgroundColor(this.getTrackBg())
      .borderRadius(this.PILL_HEIGHT / 2)
      .onAreaChange((_oldValue: Area, newValue: Area) => {
        this.containerWidth = newValue.width as number;
      })
      // 左右滑动滑块切换内容
      .gesture(
        PanGesture({ direction: PanDirection.Horizontal, distance: 5 })
          .onActionStart(() => {
            this.dragStartPos = this.sliderPosition;
          })
          .onActionUpdate((event: GestureEvent) => {
            if (this.containerWidth <= 0) return;
            const stepWidth = this.containerWidth / this.tabs.length;
            const stepsDelta = event.offsetX / stepWidth;
            let newPos = this.dragStartPos + stepsDelta;
            newPos = Math.max(0, Math.min(this.tabs.length - 1, newPos));
            this.sliderPosition = newPos;
          })
          .onActionEnd(() => {
            // 吸附到最近的分段
            const targetIndex = Math.round(this.sliderPosition);
            if (this.currentIndex !== targetIndex) {
              this.currentIndex = targetIndex;
              this.onTabChange?.(targetIndex);
            } else {
              // index 未变（拖动后回到原段）也要吸附归位
              animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
                this.sliderPosition = targetIndex;
              });
            }
          })
      )
    }
    .width('100%')
    // Liquid Glass：脱离屏幕边缘悬浮 + 高饱和折射模糊 + 顶部高光 + 玻璃边缘描边 + 柔和投影
    .padding({ left: 6, right: 6, top: 6, bottom: 6 })
    // ⚠️ margin.bottom 直接决定「玻璃胶囊底边 → 手势条上缘」的悬浮间隙（调用方 Index.ets 的外层
    // Column 只做 bottomAvoidHeight 避让，不再额外留白）。由 12 收到 4（整条栏下移 8vp）。
    // 改动此值必须同步使用底部 TabBar 的页面（如 SchedulePage）的 TAB_BAR_OCCUPY（当前 46+6+6+4 = 62）。
    .margin({ left: 14, right: 14, top: 6, bottom: 4 })
    .backgroundEffect({
      radius: 36,
      saturation: 1.9,
      brightness: 1.05,
      color: this.getBarTint(),
      adaptiveColor: AdaptiveColor.AVERAGE
    })
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [
        [this.getSheenTop(), 0],
        [this.getSheenBottom(), 1]
      ]
    })
    .borderRadius((this.PILL_HEIGHT + 12) / 2)
    .border({
      width: 1,
      color: this.getBarBorderColor()
    })
    .shadow({
      radius: 28,
      color: this.getBarShadowColor(),
      offsetX: 0,
      offsetY: 10
    })
  }

  /**
   * 单个分段项构建器
   */
  @Builder
  SegItemBuilder(tab: SegTabItem, index: number) {
    Column({ space: 2 }) {
      // 图标
      Image(tab.icon)
        .width(this.ITEM_ICON_SIZE)
        .height(this.ITEM_ICON_SIZE)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getItemColor(this.currentIndex === index))
        .animation({ duration: 250, curve: Curve.EaseOut })

      // 文字标签
      Text(tab.title)
        .fontSize(this.ITEM_TEXT_SIZE)
        .fontColor(this.getItemColor(this.currentIndex === index))
        .fontWeight(this.currentIndex === index ? FontWeight.Medium : FontWeight.Regular)
        .animation({ duration: 250, curve: Curve.EaseOut })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        this.pressedIndex = index;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.pressedIndex = -1;
      }
    })
    .onClick(() => {
      if (this.currentIndex !== index) {
        this.currentIndex = index;
        this.onTabChange?.(index);
      }
    })
  }
}
