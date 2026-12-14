import http from '@ohos.net.http';
import fs from '@ohos.file.fs';
import util from '@ohos.util';
import { ApiConfig, ApiResult } from './ApiConfig';
import { Logger } from '../utils/Logger';

/**
 * HTTP 客户端工具类
 * 基于 @ohos.net.http 封装，提供 GET/POST/PUT/DELETE 方法
 * 自动处理 JWT Token 注入、统一响应解析、错误处理
 */
export class HttpClient {
  /**
   * 通用请求方法
   * @param method 请求方法 GET/POST/PUT/DELETE
   * @param path 接口路径（不含 baseURL，如 /user/info）
   * @param data 请求参数（GET/DELETE 作为 query；POST/PUT 作为 body）
   * @param options 可选配置
   */
  static request<T>(
    method: http.RequestMethod,
    path: string,
    data?: Record<string, Object> | string,
    options?: RequestOptions
  ): Promise<T> {
    return new Promise<T>((resolve, reject) => {
      const url = ApiConfig.buildUrl(path);
      const httpReq = http.createHttp();

      // 构造 header
      const header: Record<string, string> = {
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      };

      // 注入 Token
      const token = ApiConfig.getToken();
      if (token && !(options && options.skipAuth)) {
        header['Authorization'] = 'Bearer ' + token;
      }

      // 附加自定义 header
      if (options && options.headers) {
        for (const key of Object.keys(options.headers)) {
          header[key] = options.headers[key];
        }
      }

      // 请求体
      let body: string = '';
      if (method === http.RequestMethod.POST || method === http.RequestMethod.PUT) {
        // 注意：extraData 传空字符串会导致 @ohos.net.http 报错（网络连接失败）
        // 因此无参数时发送 {} 作为请求体，后端无 @RequestBody 的接口会忽略它
        body = data ? (typeof data === 'string' ? data : JSON.stringify(data)) : '{}';
      }

      // 处理成功响应（箭头函数）
      const handleSuccess = (resp: http.HttpResponse): void => {
        try {
          httpReq.destroy();
          const statusCode = resp.responseCode;
          const resultStr = typeof resp.result === 'string' ? resp.result : JSON.stringify(resp.result);
          Logger.debug(`HTTP [${method}] ${path} → ${statusCode}`);

          if (statusCode === 401) {
            // Token 失效，清除并返回未登录错误
            ApiConfig.clearToken();
            const err: ApiError = { code: 401, message: '未登录或登录已过期', path: path };
            reject(err);
            return;
          }

          if (statusCode < 200 || statusCode >= 300) {
            const err: ApiError = {
              code: statusCode,
              message: HttpClient.tryParseMessage(resultStr) || `请求失败 (${statusCode})`,
              path: path
            };
            reject(err);
            return;
          }

          // 解析后端统一响应
          const result: ApiResult<T> = JSON.parse(resultStr);
          if (result.code !== 200 && result.code !== 201) {
            const err: ApiError = {
              code: result.code,
              message: result.message || '业务处理失败',
              path: path
            };
            reject(err);
            return;
          }

          resolve(result.data);
        } catch (e) {
          Logger.error(`HTTP 响应解析失败: ${JSON.stringify(e)} | path=${path}`);
          const err: ApiError = {
            code: 500,
            message: '响应解析失败',
            path: path
          };
          reject(err);
        }
      };

      // 处理网络错误（箭头函数）
      const handleError = (reason: Error): void => {
        httpReq.destroy();
        Logger.error(`HTTP 请求失败 [${method}] ${path}: ${reason.message}`);
        const err: ApiError = {
          code: -1,
          message: '网络连接失败，请检查网络后重试',
          path: path
        };
        reject(err);
      };

      // 发起请求
      if (method === http.RequestMethod.GET || method === http.RequestMethod.DELETE) {
        // GET/DELETE：参数拼到 query
        const queryStr = data ? HttpClient.buildQuery(data as Record<string, Object>) : '';
        const finalUrl = queryStr ? url + (url.includes('?') ? '&' : '?') + queryStr : url;
        const options: http.HttpRequestOptions = {
          method: method,
          header: header,
          connectTimeout: ApiConfig.TIMEOUT,
          readTimeout: ApiConfig.TIMEOUT,
          expectDataType: http.HttpDataType.STRING
        };
        httpReq.request(finalUrl, options).then(handleSuccess).catch(handleError);
      } else {
        // POST/PUT：参数放 body
        const options: http.HttpRequestOptions = {
          method: method,
          header: header,
          extraData: body,
          connectTimeout: ApiConfig.TIMEOUT,
          readTimeout: ApiConfig.TIMEOUT,
          expectDataType: http.HttpDataType.STRING
        };
        httpReq.request(url, options).then(handleSuccess).catch(handleError);
      }
    });
  }

  /**
   * GET 请求
   */
  static get<T>(path: string, params?: Record<string, Object>, options?: RequestOptions): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.GET, path, params, options);
  }

  /**
   * POST 请求
   */
  static post<T>(path: string, body?: Record<string, Object> | string, options?: RequestOptions): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.POST, path, body, options);
  }

  /**
   * PUT 请求
   */
  static put<T>(path: string, body?: Record<string, Object>, options?: RequestOptions): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.PUT, path, body, options);
  }

  /**
   * DELETE 请求
   */
  static delete<T>(path: string, params?: Record<string, Object>, options?: RequestOptions): Promise<T> {
    return HttpClient.request<T>(http.RequestMethod.DELETE, path, params, options);
  }

  /**
   * 上传文件（multipart/form-data）
   *
   * @ohos.net.http 不提供表单封装，这里手工拼装 multipart 报文：
   * `[头部分] + [文件二进制] + [结束边界]`，整体以 ArrayBuffer 作为请求体发出。
   * 这样无需先拷贝文件到沙箱，也不依赖 request.agent 的前后台上传任务。
   *
   * @param path 接口路径（如 /user/avatar）
   * @param filePath 本地文件路径或相册 uri
   * @param options 附加配置（表单字段名、是否跳过鉴权）
   */
  static uploadFile<T>(path: string, filePath: string, options?: UploadOptions): Promise<T> {
    return new Promise<T>((resolve, reject) => {
      const url = ApiConfig.buildUrl(path);
      const httpReq = http.createHttp();

      // 1. 读取文件字节；失败直接短路，避免发出空报文
      let fileBytes: Uint8Array;
      try {
        fileBytes = HttpClient.readFileBytes(filePath);
      } catch (e) {
        httpReq.destroy();
        Logger.error(`上传前读取文件失败: ${filePath} | ${JSON.stringify(e)}`);
        const readErr: ApiError = { code: -2, message: '无法读取所选图片，请重新选择', path: path };
        reject(readErr);
        return;
      }

      // 2. 拼装 multipart 报文
      const boundary = `----CampusLife${Date.now()}`;
      const fieldName = options && options.fieldName ? options.fieldName : 'file';
      // 后端按「原始文件名的扩展名」做白名单校验，因此文件名必须带扩展名
      const fileName = HttpClient.resolveUploadFileName(filePath);
      const mimeType = HttpClient.resolveMimeType(fileName);

      const encoder = new util.TextEncoder();
      const headBytes: Uint8Array = encoder.encodeInto(
        `--${boundary}\r\n`
          + `Content-Disposition: form-data; name="${fieldName}"; filename="${fileName}"\r\n`
          + `Content-Type: ${mimeType}\r\n\r\n`
      );
      const tailBytes: Uint8Array = encoder.encodeInto(`\r\n--${boundary}--\r\n`);

      const bodyBytes = new Uint8Array(headBytes.length + fileBytes.length + tailBytes.length);
      bodyBytes.set(headBytes, 0);
      bodyBytes.set(fileBytes, headBytes.length);
      bodyBytes.set(tailBytes, headBytes.length + fileBytes.length);

      // 3. 构造 header（注意必须用 multipart 的 Content-Type 覆盖默认的 application/json）
      const header: Record<string, string> = {
        'Content-Type': `multipart/form-data; boundary=${boundary}`,
        'Accept': 'application/json'
      };
      const token = ApiConfig.getToken();
      if (token && !(options && options.skipAuth)) {
        header['Authorization'] = 'Bearer ' + token;
      }

      // 4. 响应处理（与 request 保持一致：401 清 Token、非 2xx 与业务码非 200/201 均视为失败）
      const handleSuccess = (resp: http.HttpResponse): void => {
        try {
          httpReq.destroy();
          const statusCode = resp.responseCode;
          const resultStr = typeof resp.result === 'string' ? resp.result : JSON.stringify(resp.result);
          Logger.debug(`HTTP [UPLOAD] ${path} → ${statusCode}`);

          if (statusCode === 401) {
            ApiConfig.clearToken();
            const err: ApiError = { code: 401, message: '未登录或登录已过期', path: path };
            reject(err);
            return;
          }
          if (statusCode < 200 || statusCode >= 300) {
            const err: ApiError = {
              code: statusCode,
              message: HttpClient.tryParseMessage(resultStr) || `上传失败 (${statusCode})`,
              path: path
            };
            reject(err);
            return;
          }

          const result: ApiResult<T> = JSON.parse(resultStr);
          if (result.code !== 200 && result.code !== 201) {
            const err: ApiError = {
              code: result.code,
              message: result.message || '上传失败',
              path: path
            };
            reject(err);
            return;
          }
          resolve(result.data);
        } catch (e) {
          Logger.error(`上传响应解析失败: ${JSON.stringify(e)} | path=${path}`);
          const err: ApiError = { code: 500, message: '上传响应解析失败', path: path };
          reject(err);
        }
      };

      const handleError = (reason: Error): void => {
        httpReq.destroy();
        Logger.error(`上传请求失败 [POST] ${path}: ${reason.message}`);
        const err: ApiError = { code: -1, message: '上传失败，请检查网络后重试', path: path };
        reject(err);
      };

      const reqOptions: http.HttpRequestOptions = {
        method: http.RequestMethod.POST,
        header: header,
        extraData: bodyBytes.buffer as ArrayBuffer,
        connectTimeout: ApiConfig.UPLOAD_TIMEOUT,
        readTimeout: ApiConfig.UPLOAD_TIMEOUT,
        expectDataType: http.HttpDataType.STRING
      };
      httpReq.request(url, reqOptions).then(handleSuccess).catch(handleError);
    });
  }

  /**
   * 读取文件全部字节
   * 相册 uri 与沙箱路径均可直接打开（photoAccessHelper 选择器已隐式授权）
   */
  private static readFileBytes(filePath: string): Uint8Array {
    const file = fs.openSync(filePath, fs.OpenMode.READ_ONLY);
    try {
      const stat = fs.statSync(file.fd);
      const size: number = stat.size;
      if (size <= 0) {
        throw new Error('file is empty');
      }
      const buffer = new ArrayBuffer(size);
      const readLength = fs.readSync(file.fd, buffer);
      const bytes = new Uint8Array(buffer);
      return readLength === size ? bytes : bytes.slice(0, readLength);
    } finally {
      fs.closeSync(file);
    }
  }

  /**
   * 从路径 / uri 中解析文件名，缺失扩展名时兜底 .jpg
   * （后端按扩展名白名单校验，这里保证一定能通过格式检查）
   */
  private static resolveUploadFileName(filePath: string): string {
    const slashIndex = filePath.lastIndexOf('/');
    let name = slashIndex >= 0 ? filePath.substring(slashIndex + 1) : filePath;
    const queryIndex = name.indexOf('?');
    if (queryIndex >= 0) {
      name = name.substring(0, queryIndex);
    }
    if (name.length === 0) {
      name = 'avatar.jpg';
    } else if (name.indexOf('.') < 0) {
      name = name + '.jpg';
    }
    return name;
  }

  /**
   * 按扩展名推断 MIME 类型
   */
  private static resolveMimeType(fileName: string): string {
    const dotIndex = fileName.lastIndexOf('.');
    const ext = dotIndex >= 0 ? fileName.substring(dotIndex + 1).toLowerCase() : 'jpg';
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'bmp':
        return 'image/bmp';
      default:
        return 'image/jpeg';
    }
  }

  /**
   * 将对象拼为 query string
   */
  private static buildQuery(params: Record<string, Object>): string {
    if (!params || Object.keys(params).length === 0) {
      return '';
    }
    const parts: string[] = [];
    for (const key of Object.keys(params)) {
      const val = params[key];
      if (val === undefined || val === null) continue;
      parts.push(encodeURIComponent(key) + '=' + encodeURIComponent(String(val)));
    }
    return parts.join('&');
  }

  /**
   * 尝试从错误响应体中提取 message
   */
  private static tryParseMessage(str: string): string {
    try {
      const obj: Record<string, Object> = JSON.parse(str);
      if (obj && typeof obj.message === 'string') {
        return obj.message as string;
      }
    } catch (e) {
      // ignore
    }
    return '';
  }
}

/**
 * 请求附加选项
 */
export interface RequestOptions {
  /** 跳过 Token 注入（用于登录接口） */
  skipAuth?: boolean;
  /** 自定义请求头 */
  headers?: Record<string, string>;
}

/**
 * 文件上传附加选项
 */
export interface UploadOptions {
  /** 表单字段名，默认 file（需与后端 @RequestParam 一致） */
  fieldName?: string;
  /** 跳过 Token 注入 */
  skipAuth?: boolean;
}

/**
 * API 错误
 */
export interface ApiError {
  code: number;
  message: string;
  path: string;
}
