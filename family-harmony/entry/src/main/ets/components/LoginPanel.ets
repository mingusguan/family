import { http } from '@kit.NetworkKit';
import { ApiClient } from '../service/ApiClient';
import { SessionStore } from '../service/SessionStore';
import { LoginRequest, LoginResult } from '../model/Models';

@Component
export struct LoginPanel {
  onLoggedIn: () => void = () => {};
  @State private username: string = '';
  @State private password: string = '';
  @State private submitting: boolean = false;
  @State private errorMessage: string = '';

  private async login(): Promise<void> {
    if (this.username.trim().length === 0 || this.password.length === 0) {
      this.errorMessage = '请输入账号和密码';
      return;
    }
    this.submitting = true;
    this.errorMessage = '';
    const request: LoginRequest = {
      username: this.username.trim(),
      password: this.password
    };
    try {
      const result = await ApiClient.request<LoginResult>(
        '/api/v1/auth/app/login',
        http.RequestMethod.POST,
        request,
        false
      );
      SessionStore.saveAccessToken(result.accessToken);
      this.password = '';
      this.onLoggedIn();
    } catch (error) {
      this.errorMessage = (error as Error).message || '登录失败，请稍后重试';
    } finally {
      this.submitting = false;
    }
  }

  build() {
    Column({ space: 18 }) {
      Text('同檐时光')
        .fontSize(34)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.text_primary'))
      Text('记录此刻，也记录家里的味道')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))
      TextInput({ placeholder: '账号', text: this.username })
        .height(52)
        .onChange((value: string) => {
          this.username = value;
          this.errorMessage = '';
        })
      TextInput({ placeholder: '密码', text: this.password })
        .type(InputType.Password)
        .height(52)
        .onChange((value: string) => {
          this.password = value;
          this.errorMessage = '';
        })
      if (this.errorMessage.length > 0) {
        Text(this.errorMessage)
          .fontSize(14)
          .fontColor($r('app.color.danger'))
      }
      Button(this.submitting ? '正在登录…' : '登录')
        .width('100%')
        .height(52)
        .enabled(!this.submitting)
        .onClick(() => {
          this.login();
        })
    }
    .width('100%')
    .padding($r('app.float.page_padding'))
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.page_background'))
  }
}
