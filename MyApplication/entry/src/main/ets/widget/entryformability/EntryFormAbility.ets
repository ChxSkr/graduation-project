import { FormExtensionAbility, formBindingData, formInfo } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { Logger, PreferencesUtil } from '@campus/common';
import { CourseWidgetUpdater } from '../CourseWidgetUpdater';

/**
 * 课表卡片的宿主扩展（本应用共两张卡片共用这一个扩展）
 *
 * 职责边界：
 * - 卡片 UI（CourseWidget / CourseWidgetDay）跑在独立渲染进程，不能用网络 / 本地存储等接口，
 *   所以「拉数据」只能在这里做，再通过 formBindingData 推给卡片渲染；
 * - 这里拿到的是 FormExtensionContext（不是 UIAbilityContext），本地存储需自行初始化；
 * - 取数与组装统一走 CourseWidgetUpdater，与应用侧「退出刷新」共用同一份逻辑；
 * - 卡内按钮一律走 postCardAction 的 message 通道（不拉起应用），落到本类的 onFormEvent。
 */
export default class EntryFormAbility extends FormExtensionAbility {
  onAddForm(want: Want): formBindingData.FormBindingData {
    // 卡片与主进程相互独立，token 存在 Preferences 里，这里必须自己初始化一次
    PreferencesUtil.init(this.context);
    const formId: string = EntryFormAbility.readFormId(want);
    // 登记 formId，供应用退到后台时按 id 主动刷新（系统不会再从别处给这个 id）
    CourseWidgetUpdater.registerFormId(formId);
    // 真实数据是异步拉的，先回一帧占位数据，拉到后再 updateForm 刷新
    CourseWidgetUpdater.updateForm(formId);
    return formBindingData.createFormBindingData(CourseWidgetUpdater.buildPayload([], '加载中…'));
  }

  onUpdateForm(formId: string): void {
    // 系统定时刷新回调：只刷新这一张实例。
    // 顺带再登记一次，用于兜底「卡片早于本次改动就已添加」导致登记表为空的情况。
    PreferencesUtil.init(this.context);
    CourseWidgetUpdater.registerFormId(formId);
    CourseWidgetUpdater.updateForm(formId);
  }

  /**
   * 卡内按钮的消息回调（postCardAction 走 message 通道时触发，全程不拉起应用）。
   * message 是 params 的 JSON 串，形如 {"method":"nextDay"}。
   */
  onFormEvent(formId: string, message: string): void {
    PreferencesUtil.init(this.context);
    const method: string = CourseWidgetUpdater.parseMethod(message);
    Logger.info('EntryFormAbility onFormEvent: method=' + method + ' formId=' + formId);

    if (method === 'prevDay') {
      CourseWidgetUpdater.shiftDay(formId, -1);
    } else if (method === 'nextDay') {
      CourseWidgetUpdater.shiftDay(formId, 1);
    }
    // refresh（含未知 method 的兜底）不改偏移，仅重取当前日期的数据；
    // shiftDay 之后也要重取，故统一在这里推一次
    CourseWidgetUpdater.updateForm(formId);
  }

  onRemoveForm(formId: string): void {
    Logger.info('EntryFormAbility onRemoveForm: ' + formId);
    CourseWidgetUpdater.unregisterFormId(formId);
    // 卡片已不在桌面，清掉它的日期偏移，避免 Preferences 里堆垃圾键
    CourseWidgetUpdater.clearDayOffset(formId);
  }

  /** onAddForm 不直接给 formId，需要从 want 参数里取 */
  private static readFormId(want: Want): string {
    const params: Record<string, Object> | undefined = want.parameters;
    if (!params) {
      return '';
    }
    const raw: Object | undefined = params[formInfo.FormParam.IDENTITY_KEY];
    return raw === undefined || raw === null ? '' : raw as string;
  }
}
