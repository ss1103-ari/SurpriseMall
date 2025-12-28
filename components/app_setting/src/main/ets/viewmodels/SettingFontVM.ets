import type { UIContext } from '@kit.ArkUI';
import { fp2pxUtil } from '../common/FontUtils';
import { BaseViewModel } from '../models/BaseViewModel';
import { ToastUtils, resolveResourceToString } from 'lib_foundation';

@ObservedV2
export class SettingFontViewModel extends BaseViewModel {
  @Trace currentRatio: number = this.fontModel.fontSizeRatio;
  @Trace uiContext: UIContext | null = null;

  confirm(ratio: number) {
    this.currentRatio = ratio;
    this.fontModel.fontSizeRatio = ratio;
    ToastUtils.show(resolveResourceToString($r('app.string.toast_font_size_updated')), this.uiContext);
  }

  setUIContext(uiContext: UIContext) {
    this.uiContext = uiContext;
  }

  getDescFg(fg: number): number | string {
    return fp2pxUtil(fg);
  }
}
