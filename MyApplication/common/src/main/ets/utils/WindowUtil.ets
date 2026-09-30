import { display, window } from '@kit.ArkUI';
import { Logger } from './Logger';

/**
 * 沉浸式窗口工具
 *
 * 作用：把应用窗口切成「全屏 + 系统栏（状态栏 / 导航条）透明」形态，并把量到的安全区高度
 * 写进 AppStorage，供各页面自行避让：
 *   - `WindowUtil.KEY_STATUS_BAR_HEIGHT`   ('statusBarHeight')   顶部状态栏高度（vp）
 *   - `WindowUtil.KEY_BOTTOM_AVOID_HEIGHT` ('bottomAvoidHeight') 底部手势条高度（vp）
 *
 * ⚠️ `setWindowLayoutFullScreen(true)` 的语义是「页面不避让状态栏、导航栏」——
 * 开启后窗口内容直接铺到物理屏幕边缘，**所有页面的顶部内容都会被状态栏压住**，
 * 因此必须配套在页面根部加 `.padding({ top: this.statusBarHeight })`。
 * 各入口的避让位置：entry 侧 34 个路由壳 + Index.ets 两个内容区；特例页见各自文件注释。
 *
 * ⚠️ 量取时机：`getWindowAvoidArea` 必须**在窗口创建之后**同步调用（本工具在
 * onWindowStageCreate 中执行），且结果单位为 px，需除以 densityPixels 换算成 vp。
 */
export class WindowUtil {
  /** AppStorage 键：顶部状态栏高度（vp） */
  static readonly KEY_STATUS_BAR_HEIGHT: string = 'statusBarHeight';
  /** AppStorage 键：底部导航条（手势条）高度（vp） */
  static readonly KEY_BOTTOM_AVOID_HEIGHT: string = 'bottomAvoidHeight';

  /** 兜底值：量取失败时至少留出状态栏高度，避免内容被压住 */
  private static readonly FALLBACK_STATUS_BAR_VP: number = 38;

  /** 主窗口句柄（由 EntryAbility 注入），用于运行时切换系统栏图标明暗 */
  private static mainWindow: window.Window | null = null;
  /** 屏幕像素密度，px → vp 换算用 */
  private static densityPixels: number = 0;
  /** 系统栏图标当前是否为浅色（true = 白色图标，用于深色背景页） */
  private static lightContent: boolean = false;
  /** 是否已完成初始化 */
  private static inited: boolean = false;

  /**
   * 进入沉浸式：全屏布局 + 系统栏透明 + 量取安全区
   * 必须在 `EntryAbility.onWindowStageCreate` 中调用（早于 loadContent）
   */
  static setupImmersive(windowStage: window.WindowStage): void {
    try {
      const win: window.Window = windowStage.getMainWindowSync();
      WindowUtil.mainWindow = win;
      WindowUtil.densityPixels = display.getDefaultDisplaySync().densityPixels;

      // 先同步量一次，避免首帧渲染时安全区还是 0 导致内容跳动
      WindowUtil.measureAndPublish(win);

      // 系统栏透明
      const props: window.SystemBarProperties = {
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: WindowUtil.lightContent ? '#FFFFFF' : '#000000',
        navigationBarContentColor: WindowUtil.lightContent ? '#FFFFFF' : '#000000'
      };
      win.setWindowSystemBarProperties(props).catch((e: Object) => {
        Logger.error('WindowUtil setWindowSystemBarProperties failed: ' + JSON.stringify(e));
      });

      // 全屏布局（窗口内容不避让系统栏）。Promise 重载未废弃，callback 重载自 API 12 起已废弃
      win.setWindowLayoutFullScreen(true).then(() => {
        Logger.info('WindowUtil 已开启全屏布局，statusBar=' +
          String(AppStorage.get<number>(WindowUtil.KEY_STATUS_BAR_HEIGHT) ?? 0) + 'vp');
        // 布局切换后安全区才是最终值，复量一次收口
        WindowUtil.measureAndPublish(win);
      }).catch((e: Object) => {
        Logger.error('WindowUtil setWindowLayoutFullScreen failed: ' + JSON.stringify(e));
      });

      // 旋转 / 折叠 / 手势条显隐时同步刷新
      win.on('avoidAreaChange', (data: window.AvoidAreaOptions) => {
        WindowUtil.publish(data.type, data.area);
      });

      WindowUtil.inited = true;
    } catch (e) {
      Logger.error('WindowUtil setupImmersive failed: ' + JSON.stringify(e));
    }
  }

  /**
   * 切换系统栏（状态栏 + 导航条）图标的明暗
   * @param light true = 浅色（白色）图标，用于深色背景页（欢迎页 / 登录页）；false = 深色图标
   */
  static setStatusBarContentColor(light: boolean): void {
    if (WindowUtil.lightContent === light && WindowUtil.inited) {
      return;
    }
    WindowUtil.lightContent = light;
    const win: window.Window | null = WindowUtil.mainWindow;
    if (win === null) {
      return;
    }
    const color: string = light ? '#FFFFFF' : '#000000';
    const props: window.SystemBarProperties = {
      statusBarContentColor: color,
      navigationBarContentColor: color
    };
    win.setWindowSystemBarProperties(props).catch((e: Object) => {
      Logger.error('WindowUtil setStatusBarContentColor failed: ' + JSON.stringify(e));
    });
  }

  /** 安全区高度（vp），量取失败返回 0；供无法使用 @StorageProp 的场景调用 */
  static getStatusBarHeight(): number {
    return AppStorage.get<number>(WindowUtil.KEY_STATUS_BAR_HEIGHT) ?? 0;
  }

  /** 底部手势条高度（vp），量取失败返回 0 */
  static getBottomAvoidHeight(): number {
    return AppStorage.get<number>(WindowUtil.KEY_BOTTOM_AVOID_HEIGHT) ?? 0;
  }

  // MARK: - 内部实现

  /** 同步量取系统栏与手势条两处安全区并发布 */
  private static measureAndPublish(win: window.Window): void {
    WindowUtil.publish(window.AvoidAreaType.TYPE_SYSTEM,
      win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM));
    WindowUtil.publish(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR,
      win.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR));
  }

  /** 把某一类安全区按类型换算成 vp 并写入 AppStorage */
  private static publish(type: window.AvoidAreaType, area: window.AvoidArea): void {
    const density: number = WindowUtil.densityPixels > 0 ? WindowUtil.densityPixels : 1;
    if (type === window.AvoidAreaType.TYPE_SYSTEM) {
      const topVp: number = area.topRect.height / density;
      AppStorage.setOrCreate(WindowUtil.KEY_STATUS_BAR_HEIGHT,
        topVp > 0 ? topVp : WindowUtil.FALLBACK_STATUS_BAR_VP);
      // 非手势导航设备（三键导航）底部安全区由 TYPE_SYSTEM 给出，这里只做兜底赋值
      if (WindowUtil.getBottomAvoidHeight() <= 0) {
        AppStorage.setOrCreate(WindowUtil.KEY_BOTTOM_AVOID_HEIGHT, area.bottomRect.height / density);
      }
    } else if (type === window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
      AppStorage.setOrCreate(WindowUtil.KEY_BOTTOM_AVOID_HEIGHT, area.bottomRect.height / density);
    }
  }
}
