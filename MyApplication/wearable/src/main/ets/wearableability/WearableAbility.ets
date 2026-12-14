import { UIAbility, Want, AbilityConstant } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { Logger, PreferencesUtil } from '@campus/common';
import { WearableConstants } from '../constants/WearableConstants';

/**
 * 穿戴设备入口 Ability
 *
 * 与手机端 EntryAbility 相互独立：只初始化手表本地的 Preferences 与默认服务器地址，
 * 直接加载健康首页；未登录时由页面自行跳转轻量登录页。
 */
export default class WearableAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    Logger.info('WearableAbility onCreate');
    PreferencesUtil.init(this.context);
    WearableConstants.ensureBaseUrl();
  }

  onDestroy(): void {
    Logger.info('WearableAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    Logger.info('WearableAbility onWindowStageCreate');
    windowStage.loadContent('pages/WearableIndex', (err) => {
      if (err.code) {
        Logger.error('Wearable loadContent failed: ' + JSON.stringify(err));
        return;
      }
      Logger.info('Wearable loadContent success');
    });
  }

  onWindowStageDestroy(): void {
    Logger.info('WearableAbility onWindowStageDestroy');
  }

  onForeground(): void {
    Logger.info('WearableAbility onForeground');
  }

  onBackground(): void {
    Logger.info('WearableAbility onBackground');
  }
}
