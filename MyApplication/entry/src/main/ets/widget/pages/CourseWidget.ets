/**
 * 今日课表卡片（ArkTS 动态卡片 UI）
 *
 * 三点约束说明：
 * 1. 卡片 UI 跑在独立渲染进程，只能用标注「卡片能力」的接口，因此本文件**不 import**
 *    `@campus/common`（其 barrel 里含网络 / 本地存储等不可用于卡片的模块，会把整包拖进来），
 *    颜色与配色就地声明。
 * 2. 卡片只负责渲染，不拉数据：数据由 EntryFormAbility 通过 formBindingData 注入 LocalStorage。
 * 3. 尺寸声明为 2*2 与 2*4，两者行数相同（都是 2 行），只是宽度不同，故一套自适应布局即可覆盖。
 */

/**
 * 与 EntryFormAbility.buildPayload 推送的字段一一对应
 *
 * 注：这里必须带 `export`。ArkTS 里不含 export 的文件属于全局命名空间，
 * 本应用有两张卡片 UI（本文件与 CourseWidgetDay.ets），若都无 export 会导致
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

/** 卡片一次最多渲染的课程条数，需与 EntryFormAbility 的 MAX_WIDGET_COURSES 对齐 */
const MAX_VISIBLE_COURSES: number = 3;

let storage: LocalStorage = new LocalStorage();

@Entry(storage)
@Component
struct CourseWidget {
  @LocalStorageProp('title') title: string = '今日课表';
  @LocalStorageProp('subtitle') subtitle: string = '';
  @LocalStorageProp('hasCourse') hasCourse: boolean = false;
  @LocalStorageProp('emptyText') emptyText: string = '今天没有课';
  @LocalStorageProp('coursesJson') coursesJson: string = '[]';
  @LocalStorageProp('moreText') moreText: string = '';

  /** 解析宿主推来的课程数组；解析失败按空列表处理，避免卡片整体白屏 */
  private getCourses(): WidgetCourse[] {
    try {
      return JSON.parse(this.coursesJson) as WidgetCourse[];
    } catch (e) {
      return [];
    }
  }

  build() {
    Column() {
      // 标题行：左标题 + 右周次
      Row() {
        Text(this.title)
          .fontSize(13)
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
      .margin({ bottom: 8 })

      if (this.hasCourse) {
        // 课程列表
        Column({ space: 6 }) {
          ForEach(
            this.getCourses().slice(0, MAX_VISIBLE_COURSES),
            (course: WidgetCourse, index: number) => {
              Row() {
                // 左侧色条：用课程自身颜色，缺失时回落主色
                Column()
                  .width(3)
                  .height(26)
                  .backgroundColor(course.color && course.color.length > 0 ? course.color : COLOR_PRIMARY)
                  .borderRadius(2)

                Column({ space: 2 }) {
                  Row() {
                    Text(course.name)
                      .fontSize(13)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(COLOR_TEXT_PRIMARY)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)

                    if (course.state === 'ongoing') {
                      Text('进行中')
                        .fontSize(9)
                        .fontColor('#FFFFFF')
                        .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                        .backgroundColor(COLOR_PRIMARY)
                        .borderRadius(6)
                        .margin({ left: 4 })
                    }
                  }
                  .width('100%')

                  Text(course.room + ' · ' + course.section)
                    .fontSize(10)
                    .fontColor(COLOR_TEXT_SECONDARY)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
                .margin({ left: 8 })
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

        if (this.moreText.length > 0) {
          Text(this.moreText)
            .fontSize(10)
            .fontColor(COLOR_TEXT_TERTIARY)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 4 })
        }
      } else {
        // 空态 / 未登录 / 加载中
        Column() {
          Text(this.emptyText)
            .fontSize(12)
            .fontColor(COLOR_TEXT_SECONDARY)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor(COLOR_CARD_BG)
    .borderRadius(16)
    .onClick(() => {
      // 点卡片拉起应用（路由到课表页由应用侧承接）
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: { targetPage: 'pages/schedule/SchedulePage' }
      });
    })
  }
}
