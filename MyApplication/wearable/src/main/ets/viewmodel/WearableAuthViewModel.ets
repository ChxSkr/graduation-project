import {
  ApiConfig,
  ApiError,
  AuthApi,
  LoginResponse,
  Logger,
  PrefKeys,
  PreferencesUtil,
  UserInfo
} from '@campus/common';

/**
 * 手表端登录结果
 * mustChangePassword 为 true 时表示账号仍处于初始密码状态，手表端不支持改密，需回到手机端处理。
 */
export interface WearableLoginResult {
  success: boolean;
  code: number;
  message: string;
  mustChangePassword: boolean;
}

/**
 * 手表端登录 ViewModel
 *
 * 鉴权完全复用后端 /auth/login 与既有 JWT 方案：
 * 登录成功后把 token 写入手表本地 Preferences（common 的 ApiConfig），
 * 后续 /health 请求由 HttpClient 自动带上 Authorization: Bearer <token>。
 */
export class WearableAuthViewModel {

  async login(account: string, password: string): Promise<WearableLoginResult> {
    try {
      const resp: LoginResponse = await AuthApi.login(account, password);
      if (resp.mustChangePassword === true) {
        // 初始密码账号必须先改密，手表端没有改密入口，清除 token 避免出现半登录态
        ApiConfig.clearToken();
        return {
          success: false,
          code: 0,
          message: '首次登录需先在手机端修改初始密码',
          mustChangePassword: true
        };
      }

      ApiConfig.saveToken(resp.token);
      const userInfo: UserInfo = resp.userInfo;
      const name: string = userInfo?.name ?? '';
      const sid: string = userInfo?.account ?? userInfo?.studentId ?? account;
      PreferencesUtil.putString(PrefKeys.USER_NAME, name);
      PreferencesUtil.putString(PrefKeys.STUDENT_ID, sid);
      PreferencesUtil.putString(PrefKeys.USER_TYPE, userInfo?.userType ?? 'STUDENT');
      Logger.info('Wearable login success: ' + sid);
      return { success: true, code: 0, message: '', mustChangePassword: false };
    } catch (e) {
      const err = e as ApiError;
      const message: string = err?.message ?? '登录失败，请重试';
      Logger.error('Wearable login failed: ' + message);
      return { success: false, code: err?.code ?? -1, message: message, mustChangePassword: false };
    }
  }

  /** 读取已保存的用户名（为空时页面显示「同学」） */
  getUserName(): string {
    return PreferencesUtil.getString(PrefKeys.USER_NAME, '');
  }
}
