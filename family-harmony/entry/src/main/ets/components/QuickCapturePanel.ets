import { abilityAccessCtrl } from '@kit.AbilityKit';
import { common } from '@kit.AbilityKit';
import { http } from '@kit.NetworkKit';
import {
  AlbumMomentCreateRequest,
  Family,
  FamilyAlbum,
  FamilyAlbumCreateRequest,
  FamilyCreateRequest,
  MomentDraft,
  UploadedFile
} from '../model/Models';
import { ApiClient } from '../service/ApiClient';
import { DraftStore } from '../service/DraftStore';
import { MediaService } from '../service/MediaService';
import { SpeechController, SpeechDelegate } from '../service/SpeechController';

interface CaptureTarget {
  family: Family;
  album: FamilyAlbum;
}

@Component
export struct QuickCapturePanel {
  onClose: () => void = () => {};
  @State private capturedUri: string = '';
  @State private caption: string = '';
  @State private statusMessage: string = '';
  @State private targetLabel: string = '保存时会自动选择默认家庭相册';
  @State private busy: boolean = false;
  @State private listening: boolean = false;
  @State private draftCount: number = 0;
  private speech: SpeechController = new SpeechController();
  private currentDraftId: string = '';

  aboutToAppear(): void {
    this.refreshDraftCount();
  }

  aboutToDisappear(): void {
    this.speech.release();
  }

  private context(): common.UIAbilityContext {
    return this.getUIContext().getHostContext() as common.UIAbilityContext;
  }

  private refreshDraftCount(): void {
    this.draftCount = DraftStore.list(this.context()).length;
  }

  private resumeLatestDraft(): void {
    const drafts = DraftStore.list(this.context());
    if (drafts.length === 0) {
      return;
    }
    const draft = drafts[0];
    this.capturedUri = draft.imageUri;
    this.caption = draft.caption;
    this.currentDraftId = draft.id;
    this.statusMessage = '已恢复本机草稿，可以继续保存';
  }

  private async takePhoto(): Promise<void> {
    this.statusMessage = '';
    try {
      const uri = await MediaService.takePhoto(this.context());
      if (uri.length > 0) {
        this.capturedUri = uri;
      }
    } catch (error) {
      this.statusMessage = (error as Error).message || '无法打开相机';
    }
  }

  private async startVoice(): Promise<void> {
    if (this.listening || this.busy) {
      return;
    }
    const permission = await abilityAccessCtrl.createAtManager().requestPermissionsFromUser(
      this.context(),
      ['ohos.permission.MICROPHONE']
    );
    if (permission.authResults.length === 0 || permission.authResults[0] !== 0) {
      this.statusMessage = '没有麦克风权限，可以继续使用键盘输入';
      return;
    }
    this.statusMessage = '';
    const delegate: SpeechDelegate = {
      onRecognizedText: (text: string, isFinal: boolean) => {
        if (isFinal && text.length > 0) {
          this.caption = this.caption.length === 0 ? text : `${this.caption}${text}`;
        }
      },
      onSpeechError: (message: string) => {
        this.statusMessage = message;
      },
      onListeningChanged: (listening: boolean) => {
        this.listening = listening;
      }
    };
    try {
      await this.speech.start(delegate);
    } catch (error) {
      this.statusMessage = (error as Error).message || '当前设备无法使用语音识别，请手动输入';
    }
  }

  private stopVoice(): void {
    if (this.listening) {
      this.speech.stop();
    }
  }

  private async ensureTarget(): Promise<CaptureTarget> {
    let families = await ApiClient.request<Family[]>(
      '/api/v1/app/families',
      http.RequestMethod.GET
    );
    if (families.length === 0) {
      const createFamily: FamilyCreateRequest = {
        name: '我的家庭'
      };
      const family = await ApiClient.request<Family>(
        '/api/v1/app/families',
        http.RequestMethod.POST,
        createFamily
      );
      families = [family];
    }
    const family = families[0];
    let albums = await ApiClient.request<FamilyAlbum[]>(
      `/api/v1/app/families/${family.id}/albums`,
      http.RequestMethod.GET
    );
    if (albums.length === 0) {
      const createAlbum: FamilyAlbumCreateRequest = {
        name: '家庭瞬间'
      };
      const album = await ApiClient.request<FamilyAlbum>(
        `/api/v1/app/families/${family.id}/albums`,
        http.RequestMethod.POST,
        createAlbum
      );
      albums = [album];
    }
    return {
      family: family,
      album: albums[0]
    };
  }

  private formatDateTime(date: Date): string {
    const pad = (value: number): string => value < 10 ? `0${value}` : `${value}`;
    return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} `
      + `${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
  }

  private async saveMoment(): Promise<void> {
    if (this.capturedUri.length === 0) {
      this.statusMessage = '先拍下一张照片';
      return;
    }
    if (this.busy) {
      return;
    }
    this.busy = true;
    this.statusMessage = '正在保存到家庭相册…';
    try {
      const target = await this.ensureTarget();
      this.targetLabel = `${target.family.name} · ${target.album.name}`;
      const uploaded: UploadedFile = await MediaService.uploadImage(this.context(), this.capturedUri);
      const request: AlbumMomentCreateRequest = {
        familyId: target.family.id,
        albumId: target.album.id,
        description: this.caption.trim(),
        capturedAt: this.formatDateTime(new Date()),
        resources: [
          {
            mediaType: 'IMAGE',
            url: uploaded.url,
            originalName: uploaded.name || '家庭瞬间.jpg',
            mimeType: 'image/jpeg'
          }
        ]
      };
      await ApiClient.request<void>(
        '/api/v1/app/album/moments',
        http.RequestMethod.POST,
        request
      );
      if (this.currentDraftId.length > 0) {
        DraftStore.remove(this.context(), this.currentDraftId);
        this.currentDraftId = '';
        this.refreshDraftCount();
      }
      this.busy = false;
      this.onClose();
    } catch (error) {
      this.busy = false;
      if (this.currentDraftId.length === 0) {
        try {
          const draft = DraftStore.save(this.context(), this.capturedUri, this.caption);
          this.currentDraftId = draft.id;
          this.capturedUri = draft.imageUri;
          this.refreshDraftCount();
          this.statusMessage = '网络或服务暂时不可用，已保存为本机草稿，稍后可以继续上传';
        } catch (draftError) {
          this.statusMessage = (error as Error).message || '保存失败，请稍后重试';
        }
      } else {
        this.statusMessage = (error as Error).message || '仍未能上传，草稿已保留';
      }
    }
  }

  build() {
    Column() {
      Row() {
        Button('返回')
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.primary_dark'))
          .onClick(() => {
            this.onClose();
          })
        Text('随手记')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ left: 8 })
        Blank()
      }
      .width('100%')
      .height(56)

      Scroll() {
        Column({ space: 16 }) {
          if (this.draftCount > 0) {
            Row({ space: 12 }) {
              Text(`本机有 ${this.draftCount} 条未上传草稿`)
                .layoutWeight(1)
                .fontSize(14)
                .fontColor($r('app.color.primary_dark'))
              Button('继续')
                .height(36)
                .backgroundColor($r('app.color.accent'))
                .fontColor($r('app.color.text_primary'))
                .onClick(() => {
                  this.resumeLatestDraft();
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFF7E4')
            .borderRadius(14)
          }

          if (this.capturedUri.length > 0) {
            Image(this.capturedUri)
              .width('100%')
              .height(300)
              .objectFit(ImageFit.Cover)
              .borderRadius($r('app.float.card_radius'))
          } else {
            Column({ space: 10 }) {
              Text('把这一刻留下来')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.primary_dark'))
              Text('点击下方按钮直接打开系统相机')
                .fontSize(15)
                .fontColor($r('app.color.text_secondary'))
            }
            .width('100%')
            .height(240)
            .justifyContent(FlexAlign.Center)
            .backgroundColor($r('app.color.surface'))
            .borderRadius($r('app.float.card_radius'))
          }

          Button(this.capturedUri.length > 0 ? '重新拍摄' : '拍下此刻')
            .width('100%')
            .height(54)
            .onClick(() => {
              this.takePhoto();
            })

          TextArea({ placeholder: '想说的话（可选）', text: this.caption })
            .width('100%')
            .height(120)
            .onChange((value: string) => {
              this.caption = value;
            })

          Button(this.listening ? '正在听，松手结束' : '按住说话')
            .width('100%')
            .height(50)
            .type(ButtonType.Normal)
            .backgroundColor(this.listening ? $r('app.color.accent') : '#E7EFE7')
            .fontColor($r('app.color.primary_dark'))
            .onTouch((event: TouchEvent) => {
              if (event.type === TouchType.Down) {
                this.startVoice();
              } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
                this.stopVoice();
              }
            })

          Text(this.targetLabel)
            .width('100%')
            .fontSize(13)
            .fontColor($r('app.color.text_secondary'))

          if (this.statusMessage.length > 0) {
            Text(this.statusMessage)
              .width('100%')
              .fontSize(14)
              .fontColor(this.busy ? $r('app.color.primary') : $r('app.color.danger'))
          }

          Button(this.busy ? '正在保存…' : '保存到家庭相册')
            .width('100%')
            .height(54)
            .enabled(!this.busy)
            .onClick(() => {
              this.saveMoment();
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 32 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'))
  }
}
