/**
 * 路由壳（entry HAP）
 *
 * HAR 模块不支持在 module.json5 中声明 pages，无法直接作为 @ohos.router 的跳转目标；
 * 因此页面路径在 entry 侧注册，真实实现位于 '@campus/feature-schedule'。
 */
import { CourseDetailPage as CourseDetailPageImpl } from '@campus/feature-schedule';

@Entry
@Component
struct CourseDetailPage {
  build() {
    Column() {
      CourseDetailPageImpl()
    }
    .width('100%')
    .height('100%')
  }
}
