import { HttpClient, RequestOptions } from '../HttpClient';
import { UserInfo } from '../../models/User';

/**
 * 认证相关 API
 * 说明：账号由管理员统一导入开通，不提供自助注册
 */
export class AuthApi {
  /** 登录请求参数 */
  static login(studentId: string, password: string): Promise<LoginResponse> {
    const loginParams: Record<string, Object> = {
      'studentId': studentId as Object,
      'password': password as Object
    };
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
