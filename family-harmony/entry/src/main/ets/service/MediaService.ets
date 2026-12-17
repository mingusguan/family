import { camera, cameraPicker } from '@kit.CameraKit';
import { common } from '@kit.AbilityKit';
import { request } from '@kit.BasicServicesKit';
import { ApiEnvelope, UploadedFile } from '../model/Models';
import { ApiClient } from './ApiClient';
import { SessionStore } from './SessionStore';

interface UploadResponseHeader {
  responseCode: number;
  body: string;
}

/** 调用系统相机并上传图片；不会把非官方平台视频直链纳入相册。 */
export class MediaService {
  static async takePhoto(context: common.UIAbilityContext): Promise<string> {
    const profile: cameraPicker.PickerProfile = {
      cameraPosition: camera.CameraPosition.CAMERA_POSITION_BACK
    };
    const result = await cameraPicker.pick(
      context,
      [cameraPicker.PickerMediaType.PHOTO],
      profile
    );
    if (result.resultCode !== 0 || result.resultUri.length === 0) {
      return '';
    }
    return result.resultUri;
  }

  static uploadImage(context: common.UIAbilityContext, uri: string): Promise<UploadedFile> {
    const url = ApiClient.absoluteUrl('/api/v1/files');
    const token = SessionStore.getAccessToken();
    const config: request.UploadConfig = {
      url: url,
      method: 'POST',
      header: {
        'Authorization': `Bearer ${token}`,
        'Accept': 'application/json'
      },
      files: [
        {
          filename: `moment-${Date.now()}.jpg`,
          name: 'file',
          uri: uri,
          type: 'image/jpeg'
        }
      ],
      data: []
    };

    return new Promise<UploadedFile>((resolve, reject) => {
      let responseBody = '';
      request.uploadFile(context, config).then((task: request.UploadTask) => {
        task.on('headerReceive', (header: object) => {
          const uploadHeader = header as UploadResponseHeader;
          responseBody = uploadHeader.body || '';
        });
        task.on('complete', (states: Array<request.TaskState>) => {
          if (responseBody.length === 0) {
            const stateMessage = states.length > 0 ? states[0].message : '上传响应为空';
            reject(new Error(stateMessage || '图片上传失败'));
            return;
          }
          try {
            const envelope = JSON.parse(responseBody) as ApiEnvelope<UploadedFile>;
            if (envelope.code !== '00000') {
              reject(new Error(envelope.msg || '图片上传失败'));
              return;
            }
            resolve(envelope.data);
          } catch (error) {
            reject(new Error('无法解析图片上传结果'));
          }
        });
      }).catch((error: Error) => {
        reject(new Error(error.message || '图片上传失败'));
      });
    });
  }
}
