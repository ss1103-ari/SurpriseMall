import { AppStorageV2 } from '@kit.ArkUI';
import { CommonConstants } from '../constants/CommonConstants';
import { FontModel } from '../models/FontModel';
import { CommonConfirmDialog } from './CommonConfirmDialog';
import { resolveResourceToString, ToastUtils } from 'lib_foundation';

@ComponentV2
export struct LogoutBtn {
  // 是否可见
  @Once @Param visible: boolean = false;
  // 退出登录api
  @Event signOutApi: () => Promise<void> = () => new Promise((resolve) => resolve());
  // 标记是否正在退出
  @Local isLoading: boolean = false;
  @Local fontModel: FontModel = AppStorageV2.connect(FontModel, () => new FontModel())!;

  build() {
    Column() {
      Button() {
        Row({ space: CommonConstants.SPACE_XS }) {
          LoadingProgress()
            .width(16)
            .aspectRatio(1)
            .color($r('app.color.color_icon_secondary'))
            .visibility(this.isLoading ? Visibility.Visible : Visibility.None)
          Text(this.signOutBtnLabel)
            .fontSize(this.fontModel.getFg(16))
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium)
            .maxFontScale(2)
        }
      }
      .width(CommonConstants.FULL_PERCENT)
      .backgroundColor($r('app.color.color_bg_card'))
      .padding({ top: CommonConstants.PADDING_M, bottom: CommonConstants.PADDING_M })
      .enabled(!this.isLoading)
      .onClick(() => {
        this.onSignOutBtnClick();
      })
    }
    .visibility(this.visible ? Visibility.Visible : Visibility.None)
    .margin({ top: CommonConstants.PADDING_L })
  }

  onSignOutBtnClick() {
    CommonConfirmDialog.show({
      content: $r('app.string.logout_confirm_content'),
      confirm: () => {
        this.isLoading = true;
        this.signOutApi()
          .then(() => {
            this.visible = false;
            ToastUtils.show(resolveResourceToString($r('app.string.logout_toast_success')), this.getUIContext());
          })
          .catch(() => {
            ToastUtils.show(resolveResourceToString($r('app.string.logout_toast_failed')), this.getUIContext());
          })
          .finally(() => {
            this.isLoading = false;
          });
      },
    })
  }

  @Computed
  get signOutBtnLabel() {
    if (this.isLoading) {
      return $r('app.string.logout_loading')
    }
    return $r('app.string.logout_action')
  }
}