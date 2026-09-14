/**
 * 路由壳（entry HAP）
 *
 * HAR 模块不支持在 module.json5 中声明 pages，无法直接作为 @ohos.router 的跳转目标；
 * 因此页面路径在 entry 侧注册，真实实现位于 '@campus/feature-auth'。
 */
import { ChangeFirstPasswordPage as ChangeFirstPasswordPageImpl } from '@campus/feature-auth';

@Entry
@Component
struct ChangeFirstPasswordPage {
  build() {
    Column() {
      ChangeFirstPasswordPageImpl()
    }
    .width('100%')
    .height('100%')
  }
}
