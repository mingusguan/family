import { http } from '@kit.NetworkKit';
import { ApiClient } from '../service/ApiClient';
import { SessionStore } from '../service/SessionStore';
import {
  LoginRequest,
  LoginResult,
  RegisterRequest,
  SmsChallenge,
  SmsCodeRequest,
  SmsLoginRequest
} from '../model/Models';

@Component
export struct LoginPanel {
  onLoggedIn: () => void = () => {};
  @State private mode: string = 'sms';
  @State private phone: string = '';
  @State private code: string = '';
  @State private challengeId: string = '';
  @State private username: string = '';
  @State private nickname: string = '';
  @State private password: string = '';
  @State private submitting: boolean = false;
  @State private sendingCode: boolean = false;
  @State private countdown: number = 0;
  @State private errorMessage: string = '';
  @State private hintMessage: string = '首次使用，验证手机号即可完成注册。';
  private countdownTimer: number = -1;

  aboutToDisappear(): void {
    if (this.countdownTimer >= 0) {
      clearInterval(this.countdownTimer);
      this.countdownTimer = -1;
    }
  }

  private switchMode(mode: string): void {
    if (this.submitting || this.sendingCode) {
      return;
    }
    this.mode = mode;
    this.errorMessage = '';
    this.hintMessage = mode === 'sms' ? '首次使用，验证手机号即可完成注册。' :
      mode === 'password' ? '使用账号和密码登录。' : '创建账号后即可记录家庭瞬间和食谱。';
  }

  private startCountdown(): void {
    this.countdown = 60;
    if (this.countdownTimer >= 0) {
      clearInterval(this.countdownTimer);
    }
    this.countdownTimer = setInterval(() => {
      if (this.countdown <= 1) {
        clearInterval(this.countdownTimer);
        this.countdownTimer = -1;
        this.countdown = 0;
      } else {
        this.countdown--;
      }
    }, 1000);
  }

  private async sendCode(): Promise<void> {
    if (!/^1[3-9][0-9]{9}$/.test(this.phone)) {
      this.errorMessage = '请输入中国大陆 11 位手机号';
      return;
    }
    this.sendingCode = true;
    this.errorMessage = '';
    const request: SmsCodeRequest = { phone: this.phone };
    try {
      const result = await ApiClient.request<SmsChallenge>(
        '/api/v1/auth/app/sms/code',
        http.RequestMethod.POST,
        request,
        false
      );
      this.challengeId = result.challengeId;
      this.startCountdown();
      this.hintMessage = '验证码已发送，5 分钟内有效。';
    } catch (error) {
      this.errorMessage = (error as Error).message || '验证码发送失败，请稍后重试';
    } finally {
      this.sendingCode = false;
    }
  }

  private saveLogin(result: LoginResult): void {
    SessionStore.saveAccessToken(result.accessToken);
    this.password = '';
    this.code = '';
    this.onLoggedIn();
  }

  private async smsLogin(): Promise<void> {
    if (!/^1[3-9][0-9]{9}$/.test(this.phone)) {
      this.errorMessage = '请输入中国大陆 11 位手机号';
      return;
    }
    if (this.challengeId.length === 0) {
      this.errorMessage = '请先获取短信验证码';
      return;
    }
    if (!/^[0-9]{6}$/.test(this.code)) {
      this.errorMessage = '请输入 6 位短信验证码';
      return;
    }
    this.submitting = true;
    this.errorMessage = '';
    const request: SmsLoginRequest = {
      phone: this.phone,
      code: this.code,
      challengeId: this.challengeId
    };
    try {
      const result = await ApiClient.request<LoginResult>(
        '/api/v1/auth/app/sms/login',
        http.RequestMethod.POST,
        request,
        false
      );
      this.saveLogin(result);
    } catch (error) {
      this.errorMessage = (error as Error).message || '登录失败，请稍后重试';
    } finally {
      this.submitting = false;
    }
  }

  private async passwordLogin(): Promise<void> {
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
      this.saveLogin(result);
    } catch (error) {
      this.errorMessage = (error as Error).message || '登录失败，请稍后重试';
    } finally {
      this.submitting = false;
    }
  }

  private async register(): Promise<void> {
    if (this.username.trim().length < 4 || this.nickname.trim().length < 2
      || this.password.length < 6) {
      this.errorMessage = '请填写 4 位以上账号、2 位以上昵称和至少 6 位密码';
      return;
    }
    this.submitting = true;
    this.errorMessage = '';
    const request: RegisterRequest = {
      username: this.username.trim(),
      nickname: this.nickname.trim(),
      password: this.password
    };
    try {
      const result = await ApiClient.request<LoginResult>(
        '/api/v1/auth/app/register',
        http.RequestMethod.POST,
        request,
        false
      );
      this.saveLogin(result);
    } catch (error) {
      this.errorMessage = (error as Error).message || '注册失败，请稍后重试';
    } finally {
      this.submitting = false;
    }
  }

  @Builder
  private modeButton(label: string, value: string) {
    Button(label)
      .layoutWeight(1)
      .height(42)
      .fontSize(14)
      .fontWeight(this.mode === value ? FontWeight.Bold : FontWeight.Medium)
      .fontColor(this.mode === value ? Color.White : '#2563EB')
      .backgroundColor(this.mode === value ? '#2563EB' : Color.Transparent)
      .borderRadius(10)
      .onClick(() => {
        this.switchMode(value);
      })
  }

  @Builder
  private fieldLabel(label: string) {
    Text(label)
      .width('100%')
      .fontSize(13)
      .fontWeight(FontWeight.Medium)
      .fontColor('#48586A')
  }

  build() {
    Column() {
      Scroll() {
        Column({ space: 18 }) {
          Row({ space: 12 }) {
            Image($r('app.media.brand_symbol')).width(46).height(46)
            Column({ space: 2 }) {
              Text('同檐时光').fontSize(21).fontWeight(FontWeight.Bold).fontColor('#172033')
              Text('把家的日常认真留下来').fontSize(12).fontColor('#667085')
            }
            .alignItems(HorizontalAlign.Start)
            Blank()
          }
          .width('100%')
          .padding({ top: 14 })

          Column({ space: 14 }) {
            Row({ space: 8 }) {
              Row().width(24).height(2).backgroundColor('#2563EB')
              Text('家庭记录，不必等到特别的日子').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#2563EB')
            }
            Text('把可爱瞬间和\n家里的味道留下来。')
              .width('100%')
              .fontSize(31)
              .lineHeight(42)
              .fontWeight(FontWeight.Bold)
              .fontColor('#0B1220')
            Text('随手拍下宝宝的此刻，也把想为家人做的那道菜，慢慢收进自己的食谱。')
              .width('100%')
              .fontSize(15)
              .lineHeight(24)
              .fontColor('#667085')
          }
          .width('100%')
          .padding(22)
          .alignItems(HorizontalAlign.Start)
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#E4E7EC' })
          .borderRadius(24)

          Column({ space: 14 }) {
            Row({ space: 4 }) {
              this.modeButton('短信登录', 'sms')
              this.modeButton('密码登录', 'password')
              this.modeButton('注册', 'register')
            }
            .width('100%')
            .padding(4)
            .backgroundColor('#EFF4FF')
            .borderRadius(12)

            Text(this.hintMessage).width('100%').fontSize(13).lineHeight(20).fontColor('#667085')

            if (this.mode === 'sms') {
              Column({ space: 6 }) {
                this.fieldLabel('手机号')
                TextInput({ placeholder: '中国大陆手机号', text: this.phone })
                  .type(InputType.PhoneNumber)
                  .maxLength(11)
                  .height(48)
                  .fontSize(15)
                  .backgroundColor(Color.White)
                  .border({ width: 1, color: '#E4E7EC' })
                  .borderRadius(10)
                  .onChange((value: string) => {
                    this.phone = value;
                    this.errorMessage = '';
                  })
              }.width('100%')
              Column({ space: 6 }) {
                this.fieldLabel('短信验证码')
                Row({ space: 8 }) {
                  TextInput({ placeholder: '6 位验证码', text: this.code })
                    .type(InputType.Number)
                    .maxLength(6)
                    .layoutWeight(1)
                    .height(48)
                    .fontSize(15)
                    .backgroundColor(Color.White)
                    .border({ width: 1, color: '#E4E7EC' })
                    .borderRadius(10)
                    .onChange((value: string) => {
                      this.code = value;
                      this.errorMessage = '';
                    })
                  Button(this.sendingCode ? '发送中…' :
                    this.countdown > 0 ? `${this.countdown} 秒后重发` : '获取验证码')
                    .height(48)
                    .fontSize(14)
                    .fontColor('#2563EB')
                    .backgroundColor('#EFF4FF')
                    .borderRadius(12)
                    .enabled(!this.sendingCode && !this.submitting && this.countdown === 0)
                    .onClick(() => {
                      this.sendCode();
                    })
                }.width('100%')
              }.width('100%')
            } else {
              Column({ space: 6 }) {
                this.fieldLabel('账号')
                TextInput({ placeholder: '请输入账号', text: this.username })
                  .maxLength(20)
                  .height(48)
                  .fontSize(15)
                  .backgroundColor(Color.White)
                  .border({ width: 1, color: '#E4E7EC' })
                  .borderRadius(10)
                  .onChange((value: string) => {
                    this.username = value;
                    this.errorMessage = '';
                  })
              }.width('100%')
              if (this.mode === 'register') {
                Column({ space: 6 }) {
                  this.fieldLabel('昵称')
                  TextInput({ placeholder: '家人怎么称呼你', text: this.nickname })
                    .maxLength(20)
                    .height(48)
                    .fontSize(15)
                    .backgroundColor(Color.White)
                    .border({ width: 1, color: '#E4E7EC' })
                    .borderRadius(10)
                    .onChange((value: string) => {
                      this.nickname = value;
                      this.errorMessage = '';
                    })
                }.width('100%')
              }
              Column({ space: 6 }) {
                this.fieldLabel('密码')
                TextInput({ placeholder: '至少 6 位密码', text: this.password })
                  .type(InputType.Password)
                  .maxLength(32)
                  .height(48)
                  .fontSize(15)
                  .backgroundColor(Color.White)
                  .border({ width: 1, color: '#E4E7EC' })
                  .borderRadius(10)
                  .onChange((value: string) => {
                    this.password = value;
                    this.errorMessage = '';
                  })
              }.width('100%')
            }

            if (this.errorMessage.length > 0) {
              Text(this.errorMessage)
                .width('100%')
                .fontSize(13)
                .padding(10)
                .fontColor('#BB2E2E')
                .backgroundColor('#FFF2F2')
                .borderRadius(10)
            }

            Button(this.submitting ? '请稍候…' :
              this.mode === 'sms' ? '登录 / 注册' : this.mode === 'password' ? '登录' : '创建账号')
              .width('100%')
              .height(50)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
              .backgroundColor('#2563EB')
              .borderRadius(12)
              .enabled(!this.submitting && !this.sendingCode)
              .onClick(() => {
                if (this.mode === 'sms') {
                  this.smsLogin();
                } else if (this.mode === 'password') {
                  this.passwordLogin();
                } else {
                  this.register();
                }
              })

            Text('继续即表示同意按隐私政策处理账号与家庭内容。')
              .width('100%')
              .fontSize(12)
              .lineHeight(18)
              .fontColor('#98A2B3')
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .padding(18)
          .backgroundColor('#F8FAFF')
          .border({ width: 1, color: '#E4E7EC' })
          .borderRadius(20)
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 32 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
  }
}
