import { http } from '@kit.NetworkKit';
import { ApiEnvelope } from '../model/Models';
import { SessionStore } from './SessionStore';

/** 原生鸿蒙端统一 API 入口。业务错误直接抛出后端 msg。 */
export class ApiClient {
  private static readonly BASE_URL: string = 'https://family.mingusone.com';

  static absoluteUrl(path: string): string {
    return ApiClient.BASE_URL + path;
  }

  static async request<T>(
    path: string,
    method: http.RequestMethod,
    body?: Object,
    authenticated: boolean = true
  ): Promise<T> {
    const request = http.createHttp();
    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };
    const token = SessionStore.getAccessToken();
    if (authenticated && token.length > 0) {
      headers['Authorization'] = `Bearer ${token}`;
    }

    const options: http.HttpRequestOptions = {
      method: method,
      header: headers,
      expectDataType: http.HttpDataType.STRING,
      connectTimeout: 15000,
      readTimeout: 30000
    };
    if (body !== undefined) {
      options.extraData = JSON.stringify(body);
    }

    try {
      const response = await request.request(ApiClient.BASE_URL + path, options);
      const text = typeof response.result === 'string' ? response.result : JSON.stringify(response.result);
      const envelope = JSON.parse(text) as ApiEnvelope<T>;
      if (response.responseCode < 200 || response.responseCode >= 300 || envelope.code !== '00000') {
        if (response.responseCode === 401 || (envelope.code && envelope.code.startsWith('A023'))) {
          SessionStore.clear();
        }
        throw new Error(envelope.msg || `请求失败：${response.responseCode}`);
      }
      return envelope.data;
    } finally {
      request.destroy();
    }
  }
}
