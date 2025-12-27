import { util } from '@kit.ArkTS';
import { promptAction } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { functionalButtonComponentManager } from '@kit.ScenarioFusionKit';
import fs from '@ohos.file.fs';
import { iData, routerStack } from 'lib_foundation';
import { UserInfoModel } from 'lib_foundation';

@ObservedV2
export class EditProfileVM {
  @Trace
  avatar: ResourceStr = '';
  @Trace
  tempNickname: string = '';
  @Trace
  nickname: string = '';
  @Trace
  userInfo: UserInfoModel = iData.global.userInfo;

  @Computed
  get displayPhone(){
    if(!this.userInfo.phone){
      return ''
    }
    return `${this.userInfo.phone.substring(0, 3)}****${this.userInfo.phone.substring(7)}`;
  }

  initData() {
    this.avatar = this.userInfo.avatar;
    this.nickname = this.userInfo.nickname;
  }

  getAvatarSrc(
    error: BusinessError,
    data: functionalButtonComponentManager.ChooseAvatarResult,
  ) {
    promptAction.showToast({ message: $r('app.string.toast_avatar_not_supported') });
    return;
  }

  private resolveAvatarPath(uri: string): string | null {
    // 支持 file://，以及常见的 content://、datashare:// 形式
    if (!uri) {
      return null;
    }
    if (uri.startsWith('file://')) {
      return uri.slice('file://'.length);
    }
    if (uri.startsWith('content://')) {
      return uri; // 直接返回原 URI，供 Image 使用
    }
    if (uri.startsWith('datashare://')) {
      return uri; // 直接返回原 URI，供 Image 使用
    }
    // 兜底：如果看起来像绝对路径，直接返回
    if (uri.startsWith('/')) {
      return uri;
    }
    return null;
  }

  handleSave() {
    this.userInfo.avatar = this.avatar;
    this.userInfo.nickname = this.nickname;
    routerStack.pop();
  }
}
