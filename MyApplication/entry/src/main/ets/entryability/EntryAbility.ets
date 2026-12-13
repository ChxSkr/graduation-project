import { UIAbility, Want, AbilityConstant } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { PreferencesUtil } from '@campus/common';
import { MockDataInitializer } from '@campus/common';
import { Logger } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { WindowUtil } from '@campus/common';
import { CourseWidgetUpdater } from '../widget/CourseWidgetUpdater';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    Logger.info('EntryAbility onCreate');
    // 初始化 Preferences
    PreferencesUtil.init(this.context);
    // 初始化 Mock 数据（首次启动）
    MockDataInitializer.initIfNeeded();
  }

  onDestroy(): void {
    Logger.info('EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    Logger.info('onWindowStageCreate');
    // 沉浸式全屏：窗口铺满屏幕 + 系统栏透明，并把量到的安全区高度写入 AppStorage，
    // 供各页面 @StorageProp('statusBarHeight') / ('bottomAvoidHeight') 自行避让。
    // 必须在 loadContent 之前调用，避免首帧按非全屏布局排版后跳动。
    WindowUtil.setupImmersive(windowStage);
    // 首次启动（未展示过欢迎页）加载 WelcomePage，否则直接进入 Index
    const welcomeShown = PreferencesUtil.getBoolean(PrefKeys.WELCOME_SHOWN, false);
    const entryPage = welcomeShown ? 'pages/Index' : 'pages/welcome/WelcomePage';
    windowStage.loadContent(entryPage, (err, data) => {
      if (err.code) {
        Logger.error('Failed to load content, err: ' + JSON.stringify(err));
        return;
      }
      Logger.info('Succeeded in loading content: ' + entryPage);
    });
  }

  onWindowStageDestroy(): void {
    Logger.info('onWindowStageDestroy');
  }

  onForeground(): void {
    Logger.info('onForeground');
  }

  onBackground(): void {
    Logger.info('onBackground');
    // 用户从应用退回桌面时，把桌面上已添加的课表卡片各刷一次，
    // 避免刚在应用内看到的最新数据与卡片上停留的旧数据不一致。
    CourseWidgetUpdater.updateAllForms();
  }
}
