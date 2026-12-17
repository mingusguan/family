import { speechRecognizer } from '@kit.CoreSpeechKit';

/** 把按住说话的结果交给页面编辑，默认不持久化原始录音。 */
export interface SpeechDelegate {
  onRecognizedText: (text: string, isFinal: boolean) => void;
  onSpeechError: (message: string) => void;
  onListeningChanged: (listening: boolean) => void;
}

export class SpeechController {
  private engine: speechRecognizer.SpeechRecognitionEngine | undefined;
  private sessionId: string = '';

  async start(delegate: SpeechDelegate): Promise<void> {
    if (!this.engine) {
      this.engine = await speechRecognizer.createEngine({
        language: 'zh-CN',
        online: 1
      });
    }
    this.sessionId = `family-${Date.now()}`;
    this.engine.setListener({
      onStart: (sessionId: string, eventMessage: string) => {
        delegate.onListeningChanged(true);
      },
      onEvent: (sessionId: string, eventCode: number, eventMessage: string) => {},
      onResult: (sessionId: string, result: speechRecognizer.SpeechRecognitionResult) => {
        delegate.onRecognizedText(result.result, result.isFinal);
      },
      onComplete: (sessionId: string, eventMessage: string) => {
        delegate.onListeningChanged(false);
      },
      onError: (sessionId: string, errorCode: number, errorMessage: string) => {
        delegate.onListeningChanged(false);
        delegate.onSpeechError(errorMessage || `语音识别失败：${errorCode}`);
      }
    });
    this.engine.startListening({
      sessionId: this.sessionId,
      audioInfo: {
        audioType: 'pcm',
        sampleRate: 16000,
        soundChannel: 1,
        sampleBit: 16
      }
    });
  }

  stop(): void {
    if (this.engine && this.sessionId.length > 0) {
      this.engine.finish(this.sessionId);
    }
  }

  release(): void {
    if (this.engine) {
      if (this.sessionId.length > 0) {
        this.engine.cancel(this.sessionId);
      }
      this.engine.shutdown();
      this.engine = undefined;
    }
    this.sessionId = '';
  }
}
