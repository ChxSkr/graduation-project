import { Logger } from '../utils/Logger';

/** 无参数跳转时使用的空参数对象（ArkTS 要求对象字面量具有明确类型） */
const EMPTY_PARAMS: Record<string, Object> = {};

export class AppRouter {
  static push(stack: NavPathStack, routeName: string, param?: object): void {
    try {
      stack.pushPathByName(routeName, param ?? EMPTY_PARAMS);
    } catch (e) {
      Logger.error('push failed: ' + routeName + ', ' + JSON.stringify(e));
    }
  }

  static pop(stack: NavPathStack): void {
    try {
      stack.pop();
    } catch (e) {
      Logger.error('pop failed: ' + JSON.stringify(e));
    }
  }

  static replace(stack: NavPathStack, routeName: string, param?: object): void {
    try {
      stack.replacePathByName(routeName, param ?? EMPTY_PARAMS);
    } catch (e) {
      Logger.error('replace failed: ' + routeName + ', ' + JSON.stringify(e));
    }
  }

  static popToRoot(stack: NavPathStack): void {
    try {
      stack.popToIndex(0);
    } catch (e) {
      Logger.error('popToRoot failed: ' + JSON.stringify(e));
    }
  }

  static canPop(stack: NavPathStack): boolean {
    return stack.size() > 1;
  }
}
