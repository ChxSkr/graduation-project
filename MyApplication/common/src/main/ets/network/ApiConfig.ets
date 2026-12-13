import { PreferencesUtil } from '../database/PreferencesUtil';
import { PrefKeys } from '../constants/AppConstants';

/**
 * 后端 API 配置
 *
 * 服务器地址支持运行时切换：设置页保存后写入 Preferences，重启仍生效；
 * 未设置时回退到 DEFAULT_BASE_URL（构建期可改此处作为默认兜底）。
 */
export class ApiConfig {
  /**
   * 默认后端服务器基础地址（换网络时可在 设置 → 服务器地址 中修改）
   * 10.0.2.2 是鸿蒙模拟器（QEMU 用户态网络）访问宿主机回环地址的固定网关，
   * 宿主机 Docker 已将后端 8080 映射到 0.0.0.0，模拟器内可直接访问。
   */
  static readonly DEFAULT_BASE_URL: string = 'http://10.0.2.2:8080/api';

  /** 当前地址缓存，避免每次请求都读 Preferences */
  private static baseUrlCache: string = '';

  /** 请求超时时间（毫秒） */
  static readonly TIMEOUT: number = 15000;

  /** 文件上传超时时间（毫秒）：上传体积远大于普通请求，单独放宽 */
  static readonly UPLOAD_TIMEOUT: number = 60000;

  /** Token 相关存储 key */
  static readonly TOKEN_KEY: string = 'auth_token';

  /**
   * 获取当前服务器基础地址（已持久化的自定义地址优先，否则用默认值）
   */
  static getBaseUrl(): string {
    if (ApiConfig.baseUrlCache.length > 0) {
      return ApiConfig.baseUrlCache;
    }
    const saved: string = PreferencesUtil.getString(PrefKeys.API_BASE_URL, '');
    ApiConfig.baseUrlCache = saved.length > 0 ? saved : ApiConfig.DEFAULT_BASE_URL;
    return ApiConfig.baseUrlCache;
  }

  /**
   * 保存服务器地址并立即生效
   * @returns 地址格式非法时返回 false（不改动现有配置）
   */
  static setBaseUrl(url: string): boolean {
    const normalized: string = ApiConfig.normalizeBaseUrl(url);
    if (normalized.length === 0) {
      return false;
    }
    PreferencesUtil.putString(PrefKeys.API_BASE_URL, normalized);
    ApiConfig.baseUrlCache = normalized;
    return true;
  }

  /**
   * 恢复默认服务器地址
   */
  static resetBaseUrl(): void {
    PreferencesUtil.remove(PrefKeys.API_BASE_URL);
    ApiConfig.baseUrlCache = ApiConfig.DEFAULT_BASE_URL;
  }

  /**
   * 校验并规范化服务器地址：必须以 http:// 或 https:// 开头，去掉末尾斜杠
   * @returns 合法地址；非法时返回空字符串
   */
  static normalizeBaseUrl(url: string): string {
    const trimmed: string = url.trim();
    if (!trimmed.startsWith('http://') && !trimmed.startsWith('https://')) {
      return '';
    }
    const hostStart: number = trimmed.indexOf('://') + 3;
    if (trimmed.length <= hostStart) {
      return '';
    }
    let result: string = trimmed;
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  /**
   * 获取完整 URL
   */
  static buildUrl(path: string): string {
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    return ApiConfig.getBaseUrl() + (path.startsWith('/') ? path : '/' + path);
  }

  /**
   * 将后端返回的相对文件地址（如 /uploads/avatar/xxx.jpg）转为完整可访问 URL
   * 说明：后端 context-path 为 /api，静态资源同样挂在 /api 下，故与接口地址拼接方式一致
   */
  static buildFileUrl(path: string): string {
    return ApiConfig.buildUrl(path);
  }

  /**
   * 保存 token
   */
  static saveToken(token: string): void {
    PreferencesUtil.putString(ApiConfig.TOKEN_KEY, token);
  }

  /**
   * 获取 token
   */
  static getToken(): string {
    return PreferencesUtil.getString(ApiConfig.TOKEN_KEY, '');
  }

  /**
   * 清除 token
   */
  static clearToken(): void {
    PreferencesUtil.remove(ApiConfig.TOKEN_KEY);
  }

  /**
   * 判断是否已登录
   */
  static isLoggedIn(): boolean {
    return ApiConfig.getToken().length > 0;
  }
}

/**
 * 统一响应结构（与后端 Result<T> 对应）
 */
export interface ApiResult<T> {
  code: number;
  message: string;
  data: T;
  timestamp?: number;
}

/**
 * 分页响应结构（与后端 PageResult<T> 对应）
 */
export interface ApiPageResult<T> {
  records: T[];
  total: number;
  current: number;
  size: number;
  pages: number;
}
