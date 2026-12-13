/**
 * 课表卡片 · 日视图（仅 2*4）
 *
 * 与 CourseWidget 的三点差别：
 * 1. 只声明 2*4 一档（宽而矮），故课程最多显示 2 条；
 * 2. 卡内带三个按钮（上一日 / 刷新 / 下一日），全部走 postCardAction 的 **message** 通道
 *    —— 不拉起应用；点击后由 EntryFormAbility.onFormEvent 取数并回推；
 * 3. 显示哪天由卡片提供方记着（按 formId 存 Preferences），卡片自身只渲染，不做日期运算。
 *
 * 沿用 CourseWidget 的约束：卡片 UI 不能 import `@campus/common`（其 barrel 含网络 /
 * 本地存储等不可用于卡片的模块），配色就地声明。
 */

/**
 * 与 CourseWidgetUpdater.buildPayload 推送的字段一一对应
 *
 * 注：这里必须带 `export`。ArkTS 里不含 export 的文件属于全局命名空间，
 * 本应用有两张卡片 UI（本文件与 CourseWidget.ets），若都无 export 会导致
 * 顶层常量 / 接口在全局重名（arkts-no-decl-merging、Cannot redeclare block-scoped variable）。
 */
export interface WidgetCourse {
  name: string;
  room: string;
  section: string;
  color: string;
  /** ongoing = 进行中 ｜ past = 已结束 ｜ todo = 未开始 */
  state: string;
}

// 取色与 App 端 ColorConstants 保持一致（卡片内无法引用公共模块，就地声明）
const COLOR_CARD_BG: string = '#FFFFFF';
const COLOR_TEXT_PRIMARY: string = '#13203B';
const COLOR_TEXT_SECONDARY: string = '#5A6788';
const COLOR_TEXT_TERTIARY: string = '#9AA4BD';
const COLOR_PRIMARY: string = '#0A59F7';
const COLOR_BTN_BG: string = '#EEF3FE';

/** 2*4 高度有限，最多放两条 */
const MAX_VISIBLE_COURSES: number = 2;

let storage: LocalStorage = new LocalStorage();

@Entry(storage)
@Component
struct CourseWidgetDay {
  @LocalStorageProp('dayLabel') dayLabel: string = '今天';
  @LocalStorageProp('subtitle') subtitle: string = '';
  @LocalStorageProp('hasCourse') hasCourse: boolean = false;
  @LocalStorageProp('emptyText') emptyText: string = '这一天没有课';
  @LocalStorageProp('coursesJson') coursesJson: string = '[]';

  /** 解析宿主推来的课程数组；解析失败按空列表处理，避免卡片整体白屏 */
  private getCourses(): WidgetCourse[] {
    try {
      return JSON.parse(this.coursesJson) as WidgetCourse[];
    } catch (e) {
      return [];
    }
  }

  build() {
    Column({ space: 4 }) {
      // 标题行：左「今天 · 周三」+ 右「第7周」
      Row() {
        Text(this.dayLabel)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(COLOR_TEXT_PRIMARY)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        Text(this.subtitle)
          .fontSize(10)
          .fontColor(COLOR_TEXT_TERTIARY)
          .maxLines(1)
      }
      .width('100%')

      // 课程区：占满剩余高度
      if (this.hasCourse) {
        Column({ space: 4 }) {
          ForEach(
            this.getCourses().slice(0, MAX_VISIBLE_COURSES),
            (course: WidgetCourse, index: number) => {
              Row() {
                // 左侧色条：用课程自身颜色，缺失时回落主色
                Column()
                  .width(3)
                  .height(18)
                  .backgroundColor(course.color && course.color.length > 0 ? course.color : COLOR_PRIMARY)
                  .borderRadius(2)

                Text(course.name)
                  .fontSize(12)
                  .fontColor(COLOR_TEXT_PRIMARY)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .layoutWeight(1)
                  .margin({ left: 6 })

                Text(course.room + ' ' + course.section)
                  .fontSize(10)
                  .fontColor(COLOR_TEXT_SECONDARY)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .layoutWeight(1)
              }
              .width('100%')
              .opacity(course.state === 'past' ? 0.45 : 1)
            },
            (course: WidgetCourse, index: number) => course.name + '_' + index
          )
        }
        .width('100%')
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      } else {
        Row() {
          Text(this.emptyText)
            .fontSize(11)
            .fontColor(COLOR_TEXT_SECONDARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }

      // 按钮行：三个按钮都只发 message，不拉起应用
      Row({ space: 8 }) {
        Text('上一日')
          .fontSize(10)
          .fontColor(COLOR_PRIMARY)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor(COLOR_BTN_BG)
          .borderRadius(10)
          .onClick(() => {
            postCardAction(this, {
              action: 'message',
              params: { method: 'prevDay' }
            });
          })

        Text('刷新')
          .fontSize(10)
          .fontColor(COLOR_PRIMARY)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor(COLOR_BTN_BG)
          .borderRadius(10)
          .onClick(() => {
            postCardAction(this, {
              action: 'message',
              params: { method: 'refresh' }
            });
          })

        Text('下一日')
          .fontSize(10)
          .fontColor(COLOR_PRIMARY)
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor(COLOR_BTN_BG)
          .borderRadius(10)
          .onClick(() => {
            postCardAction(this, {
              action: 'message',
              params: { method: 'nextDay' }
            });
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding(10)
    .backgroundColor(COLOR_CARD_BG)
    .borderRadius(16)
  }
}
