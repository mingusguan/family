import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';

/** 只持久化会话令牌，不保存账号密码。 */
export class SessionStore {
  private static store: preferences.Preferences | undefined;
  private static accessToken: string = '';

  static initialize(context: common.Context): void {
    SessionStore.store = preferences.getPreferencesSync(context, {
      name: 'family_session'
    });
    SessionStore.accessToken = SessionStore.store.getSync('accessToken', '') as string;
  }

  static getAccessToken(): string {
    return SessionStore.accessToken;
  }

  static saveAccessToken(token: string): void {
    SessionStore.accessToken = token;
    if (!SessionStore.store) {
      return;
    }
    SessionStore.store.putSync('accessToken', token);
    SessionStore.store.flush();
  }

  static clear(): void {
    SessionStore.saveAccessToken('');
  }
}
