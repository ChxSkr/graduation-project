import { formBindingData, formProvider } from '@kit.FormKit';
import { ApiConfig, Course, CourseApi, DateUtil, Logger, PreferencesUtil } from '@campus/common';

/**
 * 「今日课表」卡片的取数与主动推送逻辑（供卡片扩展与应用主进程共用）
 *
 * 为什么单独抽一个文件：卡片数据有**多条推送路径**，几条必须推同一份数据，否则会出现
 * 互相覆盖、桌面数据忽新忽旧：
 *   - 路径 A：EntryFormAbility（卡片扩展）—— 卡片被添加、系统定时刷新（updateDuration）、
 *     以及卡内按钮触发的 message 消息（onFormEvent）时推送；
 *   - 路径 B：EntryAbility（应用主进程）—— 应用退到后台时按已登记的 formId 主动推送。
 *
 * 两处状态存在 Preferences 里：
 *   - formId 列表：卡片实例 id 只在 onAddForm 时拿得到，系统不会在别处再给，故登记一份供路径 B 遍历；
 *   - 每张卡片的日期偏移：日视图卡片可切换到昨天 / 明天，卡片自身不能存状态，
 *     所以按 formId 分开存偏移量（键 = 前缀 + formId）。
 */

/** 单条课程在卡片上的展示数据（与卡片 UI 的字段一一对应） */
export interface WidgetCourse {
  name: string;
  room: string;
  section: string;
  color: string;
  /** ongoing = 进行中 ｜ past = 已结束 ｜ todo = 未开始 */
  state: string;
}

/** 已添加的卡片实例 id 列表的存储键 */
const FORM_ID_KEY: string = 'widget_course_form_ids';

/** 单张卡片日期偏移量的存储键前缀（实际键 = 前缀 + formId） */
const DAY_OFFSET_PREFIX: string = 'widget_course_day_offset_';

/** 日期偏移的可翻范围（天）：限制在前后一周内，避免翻到无意义的远期 */
const MAX_DAY_OFFSET: number = 7;

/** 卡片一次最多展示的课程条数（再多的走 moreText 提示） */
const MAX_WIDGET_COURSES: number = 3;

/** 一节课的兜底时长（分钟）：用于末节课没有下一节时间可算结束时刻的情况 */
const FALLBACK_SECTION_MINUTES: number = 45;

export class CourseWidgetUpdater {
  // MARK: - 卡片实例登记

  /** 登记一张卡片实例（onAddForm / onUpdateForm 时调用） */
  static registerFormId(formId: string): void {
    if (formId.length === 0) {
      return;
    }
    const ids: string[] = CourseWidgetUpdater.getFormIds();
    if (ids.indexOf(formId) >= 0) {
      return;
    }
    ids.push(formId);
    PreferencesUtil.putArray(FORM_ID_KEY, ids);
    Logger.info('CourseWidget registered, total=' + ids.length);
  }

  /** 注销一张已移除的卡片实例（onRemoveForm 时调用） */
  static unregisterFormId(formId: string): void {
    const ids: string[] = CourseWidgetUpdater.getFormIds().filter((id: string) => id !== formId);
    PreferencesUtil.putArray(FORM_ID_KEY, ids);
    Logger.info('CourseWidget unregistered, total=' + ids.length);
  }

  /** 读取当前已登记的卡片实例 id */
  static getFormIds(): string[] {
    return PreferencesUtil.getArray<string>(FORM_ID_KEY, []);
  }

  // MARK: - 日期偏移（日视图卡片的「上一日 / 下一日」）

  /** 解析卡片发来的 message（postCardAction 的 params 是 JSON 串），取出 method */
  static parseMethod(message: string): string {
    try {
      const params: Record<string, string> = JSON.parse(message) as Record<string, string>;
      const method: string | undefined = params['method'];
      return method === undefined ? '' : method;
    } catch (e) {
      Logger.error('CourseWidget parseMethod failed: ' + message);
      return '';
    }
  }

  /** 读取某张卡片的日期偏移（0 = 今天） */
  static getDayOffset(formId: string): number {
    return PreferencesUtil.getNumber(DAY_OFFSET_PREFIX + formId, 0);
  }

  /** 按增量平移日期偏移并落盘，返回平移后的值（越界时夹在 ±MAX_DAY_OFFSET） */
  static shiftDay(formId: string, delta: number): number {
    const raw: number = CourseWidgetUpdater.getDayOffset(formId) + delta;
    const next: number = Math.min(Math.max(raw, -MAX_DAY_OFFSET), MAX_DAY_OFFSET);
    PreferencesUtil.putNumber(DAY_OFFSET_PREFIX + formId, next);
    Logger.info('CourseWidget dayOffset=' + next + ' formId=' + formId);
    return next;
  }

  /** 清理某张卡片的日期偏移（卡片被移除时调用） */
  static clearDayOffset(formId: string): void {
    PreferencesUtil.remove(DAY_OFFSET_PREFIX + formId);
  }

  // MARK: - 推送

  /** 取数并推送到指定卡片；失败只降级文案，不抛出，避免打断调用方（如应用退到后台） */
  static async updateForm(formId: string): Promise<void> {
    if (formId.length === 0) {
      Logger.error('CourseWidget updateForm skipped: empty formId');
      return;
    }
    // 偏移量按卡片实例存，故在这里自己读：调用方（含退出刷新、message 事件）不必关心
    const payload: Record<string, Object> =
      await CourseWidgetUpdater.loadPayload(CourseWidgetUpdater.getDayOffset(formId));
    try {
      await formProvider.updateForm(formId, formBindingData.createFormBindingData(payload));
      Logger.info('CourseWidget updateForm ok: ' + formId);
    } catch (e) {
      Logger.error('CourseWidget updateForm failed: ' + JSON.stringify(e));
    }
  }

  /** 刷新本应用已登记的全部卡片（应用退到后台时调用） */
  static async updateAllForms(): Promise<void> {
    const ids: string[] = CourseWidgetUpdater.getFormIds();
    if (ids.length === 0) {
      Logger.info('CourseWidget updateAllForms: no widget on desktop, skip');
      return;
    }
    Logger.info('CourseWidget updateAllForms count=' + ids.length);
    await Promise.all(ids.map((id: string) => CourseWidgetUpdater.updateForm(id)));
  }

  // MARK: - 数据组装

  /** 取一次数据并组装成卡片载荷；未登录 / 请求失败 / 无课分别落到对应文案 */
  static async loadPayload(dayOffset: number): Promise<Record<string, Object>> {
    const noCourseText: string = dayOffset === 0 ? '今天没有课' : '这一天没有课';
    if (!ApiConfig.isLoggedIn()) {
      return CourseWidgetUpdater.buildPayload([], '请先登录后查看', dayOffset);
    }
    try {
      const target: Date = CourseWidgetUpdater.targetDate(dayOffset);
      const day: number = CourseWidgetUpdater.dayOfWeek(target);
      // 按目标日期取周次：翻到下周一时周次也要跟着变，不能一直用今天的周次
      const week: number = DateUtil.getCurrentWeek(target);
      const list: Course[] = await CourseApi.listByDay(day, week);
      Logger.info('CourseWidget fetched courses: ' + list.length + ' day=' + day + ' week=' + week);
      return CourseWidgetUpdater.buildPayload(list, noCourseText, dayOffset);
    } catch (e) {
      Logger.error('CourseWidget loadPayload failed: ' + JSON.stringify(e));
      return CourseWidgetUpdater.buildPayload([], '课表加载失败', dayOffset);
    }
  }

  /** 组装卡片数据：按节次排序、裁剪条数，并按目标日期算出每节课的状态 */
  static buildPayload(list: Course[], emptyText: string, dayOffset: number = 0): Record<string, Object> {
    const target: Date = CourseWidgetUpdater.targetDate(dayOffset);
    const day: number = CourseWidgetUpdater.dayOfWeek(target);
    const week: number = DateUtil.getCurrentWeek(target);
    const dayTag: string = CourseWidgetUpdater.dayTag(dayOffset);
    const sorted: Course[] = list.slice().sort((a: Course, b: Course) => a.startSection - b.startSection);
    const shown: Course[] = sorted.slice(0, MAX_WIDGET_COURSES);

    const items: WidgetCourse[] = shown.map((c: Course) => {
      const item: WidgetCourse = {
        name: c.name,
        room: c.classroom,
        section: '第' + c.startSection + '-' + c.endSection + '节',
        color: c.color,
        state: CourseWidgetUpdater.resolveState(c, dayOffset)
      };
      return item;
    });

    const remain: number = sorted.length - shown.length;
    const payload: Record<string, Object> = {
      'title': dayOffset === 0 ? '今日课表' : dayTag + '课表',
      'subtitle': DateUtil.dayOfWeekChinese(day) + ' · 第' + week + '周',
      'dayLabel': dayTag + ' · ' + DateUtil.dayOfWeekChinese(day),
      'hasCourse': items.length > 0,
      'emptyText': emptyText,
      'coursesJson': JSON.stringify(items),
      'moreText': remain > 0 ? '还有 ' + remain + ' 节，点开查看全部' : ''
    };
    return payload;
  }

  /**
   * 判断一节课相对「现在」的状态。
   * 只有查看今天时才有「进行中 / 已结束」之分：已过去的日子整日都算已结束，未来的日子整日都算未开始。
   */
  private static resolveState(course: Course, dayOffset: number): string {
    if (dayOffset < 0) {
      return 'past';
    }
    if (dayOffset > 0) {
      return 'todo';
    }
    const startText: string = DateUtil.getSectionTime(course.startSection);
    const endText: string = DateUtil.getSectionTime(course.endSection + 1);
    const start: number = CourseWidgetUpdater.toMinutes(startText, 0);
    const end: number = endText.length > 0
      ? CourseWidgetUpdater.toMinutes(endText, start + FALLBACK_SECTION_MINUTES)
      : start + FALLBACK_SECTION_MINUTES;
    const now: number = CourseWidgetUpdater.nowMinutes();
    if (now > end) {
      return 'past';
    }
    return now >= start ? 'ongoing' : 'todo';
  }

  /** 目标日期：今天 + dayOffset 天 */
  private static targetDate(dayOffset: number): Date {
    const d: Date = new Date();
    d.setDate(d.getDate() + dayOffset);
    return d;
  }

  /** 星期几（1-7，1 = 周一） */
  private static dayOfWeek(date: Date): number {
    const d: number = date.getDay();
    return d === 0 ? 7 : d;
  }

  /** 偏移量转中文标签 */
  private static dayTag(dayOffset: number): string {
    if (dayOffset === 0) {
      return '今天';
    }
    if (dayOffset === 1) {
      return '明天';
    }
    if (dayOffset === -1) {
      return '昨天';
    }
    return dayOffset > 0 ? dayOffset + '天后' : (-dayOffset) + '天前';
  }

  /** 当前时刻的分钟数（0-1439） */
  private static nowMinutes(): number {
    const now: Date = new Date();
    return now.getHours() * 60 + now.getMinutes();
  }

  /** "HH:mm" → 分钟数；解析失败或越界（如末节的结束时刻）时返回兜底值 */
  private static toMinutes(text: string, fallback: number): number {
    if (text.length < 5) {
      return fallback;
    }
    const hh: number = Number.parseInt(text.substring(0, 2), 10);
    const mm: number = Number.parseInt(text.substring(3, 5), 10);
    if (Number.isNaN(hh) || Number.isNaN(mm)) {
      return fallback;
    }
    return hh * 60 + mm;
  }
}
