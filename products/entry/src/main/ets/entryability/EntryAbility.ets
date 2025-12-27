import ConfigurationConstant from '@ohos.app.ability.ConfigurationConstant';
import UIAbility from '@ohos.app.ability.UIAbility';
import { KeyboardAvoidMode } from '@ohos.arkui.UIContext';
import window from '@ohos.window';
import { Logger, ThemeManager } from 'lib_foundation';
import { LoneTakeAnimationsTransition } from 'module_transition';

const TAG: string = '[EntryAbility]'

export default class EntryAbility extends UIAbility {
  onCreate(): void {
    // 保存 context 到全局
    globalThis.context = this.context;
    
    // 初始化 ThemeManager 并应用用户保存的主题
    // ThemeManager 会自动从存储中加载用户设置的主题
    ThemeManager.getInstance();
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // 保存 windowStage 到全局
    globalThis.windowStage = windowStage;
    
    LoneTakeAnimationsTransition.init(windowStage);

    windowStage.loadContent('views/Index', (): void => {
      try {
        windowStage
          .getMainWindowSync()
          .getUIContext()
          .setKeyboardAvoidMode(KeyboardAvoidMode.OFFSET_WITH_CARET);
      } catch (err) {
        Logger.error(TAG, JSON.stringify(err))
      }
    });
  }
}
