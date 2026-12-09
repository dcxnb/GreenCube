import UIAbility from '@ohos.app.ability.UIAbility';
import hilog from '@ohos.hilog';
import window from '@ohos.window';
import { AppState } from '../service/AppState';

export default class EntryAbility extends UIAbility {

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'GreenCube', 'Failed to load content: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, 'GreenCube', 'Content loaded successfully');
    });
    AppState.getInstance().init(this.context).catch((error: Error) => {
      hilog.error(0x0000, 'GreenCube', 'AppState init failed: %{public}s', error.message);
    });
  }

  onDestroy(): void {
    AppState.getInstance().shutdown();
    hilog.info(0x0000, 'GreenCube', 'Ability onDestroy');
  }
}
