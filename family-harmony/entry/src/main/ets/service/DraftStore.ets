import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { fileIo } from '@kit.CoreFileKit';
import { MomentDraft } from '../model/Models';

/** 网络失败时只保存照片和用户编辑后的文字，不保存语音原始录音。 */
export class DraftStore {
  private static read(context: common.UIAbilityContext): MomentDraft[] {
    const store = preferences.getPreferencesSync(context, { name: 'moment_drafts' });
    const json = store.getSync('drafts', '[]') as string;
    if (json.length === 0) {
      return [];
    }
    return JSON.parse(json) as MomentDraft[];
  }

  private static write(context: common.UIAbilityContext, drafts: MomentDraft[]): void {
    const store = preferences.getPreferencesSync(context, { name: 'moment_drafts' });
    store.putSync('drafts', JSON.stringify(drafts));
    store.flush();
  }

  static list(context: common.UIAbilityContext): MomentDraft[] {
    return DraftStore.read(context);
  }

  static save(context: common.UIAbilityContext, sourceUri: string, caption: string): MomentDraft {
    const id = `${Date.now()}`;
    const localUri = `${context.filesDir}/moment-draft-${id}.jpg`;
    const sourceFile = fileIo.openSync(sourceUri, fileIo.OpenMode.READ_ONLY);
    try {
      fileIo.copyFileSync(sourceFile.fd, localUri);
    } finally {
      fileIo.closeSync(sourceFile);
    }
    const draft: MomentDraft = {
      id: id,
      imageUri: `file://${localUri}`,
      caption: caption,
      createdAt: Date.now()
    };
    const drafts = DraftStore.read(context);
    drafts.push(draft);
    DraftStore.write(context, drafts);
    return draft;
  }

  static remove(context: common.UIAbilityContext, draftId: string): void {
    const drafts = DraftStore.read(context);
    const remaining: MomentDraft[] = [];
    drafts.forEach((draft: MomentDraft) => {
      if (draft.id === draftId) {
        try {
          fileIo.unlinkSync(draft.imageUri.replace('file://', ''));
        } catch (error) {
          // 图片不存在时仍移除索引，避免坏草稿永久阻塞后续上传。
        }
      } else {
        remaining.push(draft);
      }
    });
    DraftStore.write(context, remaining);
  }
}
