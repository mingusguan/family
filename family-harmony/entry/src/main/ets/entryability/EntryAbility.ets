import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { SessionStore } from '../service/SessionStore';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    SessionStore.initialize(this.context);
    this.acceptLaunchAction(want);
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.acceptLaunchAction(want);
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index');
  }

  private acceptLaunchAction(want: Want): void {
    if (want.parameters && want.parameters['action'] === 'quick-capture') {
      AppStorage.setOrCreate('quickAction', 'quick-capture');
    }
  }
}
