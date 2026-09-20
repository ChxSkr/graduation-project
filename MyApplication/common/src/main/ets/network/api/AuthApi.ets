import { HttpClient, RequestOptions } from '../HttpClient';
import { UserInfo } from '../../models/User';

/**
 * 认证相关 API
 * 说明：账号由管理员统一导入开通，不提供自助注册
 */
export class AuthApi {
  /** 登录请求参数（userType 可选：STUDENT / TEACHER，缺省时后端按 学生→教师→管理员 顺序查找） */
  static login(account: string, password: string, userType?: string): Promise<LoginResponse> {
    const loginParams: Record<string, Object> = {
      'account': account as Object,
      'password': password as Object
    };
    if (userType !== undefined && userType !== '') {
      loginParams['userType'] = userType as Object;
    }
    const options: RequestOptions = {
      skipAuth: true
    };
    return HttpClient.post<LoginResponse>('/auth/login', loginParams, options);
  }
}

/** 登录响应 */
export interface LoginResponse {
  token: string;
  tokenPrefix: string;
  expiresIn: number;
  userInfo: UserInfo;
  /** 是否需要修改初始密码（首次登录为 true，需跳转强制改密页） */
  mustChangePassword?: boolean;
}
