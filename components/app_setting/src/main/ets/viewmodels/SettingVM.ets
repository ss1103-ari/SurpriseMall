import { promptAction, UIContext } from '@kit.ArkUI';import { promptAction, UIContext } from '@kit.ArkUI';

import { resolveResourceToString } from 'lib_foundation';import { resolveResourceToString } from 'lib_foundation';

import {import {

  common,  common,

  ConfigurationConstant,  ConfigurationConstant,

  EnvironmentCallback,  EnvironmentCallback,

} from '@kit.AbilityKit';} from '@kit.AbilityKit';

import { notificationManager } from '@kit.NotificationKit';import { notificationManager } from '@kit.NotificationKit';

import { BaseViewModel } from '../models/BaseViewModel';import { BaseViewModel } from '../models/BaseViewModel';

import { SettingItem, SettingGroup } from '../types/SettingItem';import { SettingItem, SettingGroup } from '../types/SettingItem';

import {import {

  SettingPageEnum,  SettingPageEnum,

  SettingType,  SettingType,

  SupportedSetting,  SupportedSetting,

} from '../types/SettingType';} from '../types/SettingType';

import {import {

  AboutModel,  AboutModel,

  AgreementModel,  AgreementModel,

  IFontModel,  IFontModel,

  WebModel,  WebModel,

} from '../models/CustomConfigModel';} from '../models/CustomConfigModel';

import { Logger } from '../common/Logger';import { Logger } from '../common/Logger';

import { FileUtils } from '../common/FileUtils';import { FileUtils } from '../common/FileUtils';

import { AppGalleryUtils } from '../common/AppGalleryUtils';import { AppGalleryUtils } from '../common/AppGalleryUtils';

import { lightDarkOptions } from '../constants/LightDarkOptions';import { lightDarkOptions } from '../constants/LightDarkOptions';

import { CommonConfirmDialog } from '../components/CommonConfirmDialog';import { CommonConfirmDialog } from '../components/CommonConfirmDialog';



const TAG = '[SettingViewModel]';const TAG = '[SettingViewModel]';



@ObservedV2@ObservedV2

export class SettingViewModel extends BaseViewModel {export class SettingViewModel extends BaseViewModel {

  @Trace settingList: SettingGroup[] = [];  @Trace settingList: SettingGroup[] = [];

  @Trace callbackId: number = 0;  @Trace callbackId: number = 0;

  public uiContext: UIContext | null = null;  public uiContext: UIContext | null = null;

  public context: common.UIAbilityContext | null = null;  public context: common.UIAbilityContext | null = null;

  private readonly PUSH_ITEM_ID = 'push_item_id';  private readonly PUSH_ITEM_ID = 'push_item_id';



  handleSettingList(list: SettingGroup[]) {  handleSettingList(list: SettingGroup[]) {

    this.settingList = list;    this.settingList = list;

    this.settingList.forEach((v: SettingGroup) => {    this.settingList.forEach((v: SettingGroup) => {

      v.list.forEach(async (item: SettingItem) => {      v.list.forEach(async (item: SettingItem) => {

        switch (item.supportedType) {        switch (item.supportedType) {

          case SupportedSetting.PRIVACY:          case SupportedSetting.PRIVACY:

            this.handlePrivacy(item);            this.handlePrivacy(item);

            break;            break;

          case SupportedSetting.PUSH_SWITCH:          case SupportedSetting.PUSH_SWITCH:

            this.handlePush(item);            this.handlePush(item);

            break;            break;

          case SupportedSetting.CLEAR_CACHE:          case SupportedSetting.CLEAR_CACHE:

            this.handleCache(item);            this.handleCache(item);

            break;            break;

          case SupportedSetting.LIGHT_DARK_MODE:          case SupportedSetting.LIGHT_DARK_MODE:

            this.handleDark(item);            this.handleDark(item);

            break;            break;

          case SupportedSetting.FONT_SIZE:          case SupportedSetting.FONT_SIZE:

            this.handleFont(item);            this.handleFont(item);

            break;            break;

          case SupportedSetting.CHECK_VERSION:          case SupportedSetting.CHECK_VERSION:

            this.handleVersionCheck(item);            this.handleVersionCheck(item);

            break;            break;

          case SupportedSetting.ABOUT:          case SupportedSetting.ABOUT:

            this.handleAbout(item);            this.handleAbout(item);

            break;            break;

          case SupportedSetting.WEB:          case SupportedSetting.WEB:

            this.handleWeb(item);            this.handleWeb(item);

            break;            break;

        }        }

      });      });

    });    });

  }  }



  handlePrivacy(item: SettingItem) {  handlePrivacy(item: SettingItem) {

    item    item

      .setType(SettingType.ROUTER)      .setType(SettingType.ROUTER)

      .setLabel(item.label ?? '隐私设置')      .setLabel(item.label ?? '隐私设置')

      .setRouterParam({ routerName: SettingPageEnum.SETTING_PRIVACY });      .setRouterParam({ routerName: SettingPageEnum.SETTING_PRIVACY });

    this.handleGlobalAgreement(item.extraParams as AgreementModel);    this.handleGlobalAgreement(item.extraParams as AgreementModel);

  }  }



  handlePush(item: SettingItem) {  handlePush(item: SettingItem) {

    const isOn = notificationManager.isNotificationEnabledSync();    const isOn = notificationManager.isNotificationEnabledSync();

    item    item

      .setType(SettingType.SWITCH)      .setType(SettingType.SWITCH)

      .setLabel(item.label ?? '通知开关')      .setLabel(item.label ?? '通知开关')

      .setSwitchValue(isOn)      .setSwitchValue(isOn)

      .setItemId(this.PUSH_ITEM_ID)      .setItemId(this.PUSH_ITEM_ID)

      .setClickEvent(() => {      .setClickEvent(() => {

        notificationManager.openNotificationSettings(        notificationManager.openNotificationSettings(

          this.uiContext?.getHostContext() as common.UIAbilityContext,          this.uiContext?.getHostContext() as common.UIAbilityContext,

        );        );

      });      });

  }  }



  async handleCache(item: SettingItem) {  async handleCache(item: SettingItem) {

    item    item

      .setType(SettingType.TEXT)      .setType(SettingType.TEXT)

      .setLabel(item.label ?? '清理缓存')      .setLabel(item.label ?? '清理缓存')

      .setClickEvent(() => {      .setClickEvent(() => {

        if (!this.uiContext) {        if (!this.uiContext) {

          return;          return;

        }        }

        CommonConfirmDialog.show({        CommonConfirmDialog.show({

          primaryTitle: '温馨提示',          primaryTitle: '温馨提示',

          content:          content:

            'APP使用过程中下载的图片、音频、视频等资源将被清除，不可还原。',            'APP使用过程中下载的图片、音频、视频等资源将被清除，不可还原。',

          confirm: () => {          confirm: () => {

            FileUtils.clearCache(this.uiContext?.getHostContext()!);            FileUtils.clearCache(this.uiContext?.getHostContext()!);

            setTimeout(async () => {            setTimeout(async () => {

              const cache: string = await this.getCache();              const cache: string = await this.getCache();

              item.setNormalText(cache);              item.setNormalText(cache);

              promptAction.showToast({ message: resolveResourceToString($r('app.string.toast_cache_cleared')) });              promptAction.showToast({ message: resolveResourceToString($r('app.string.toast_cache_cleared')) });

              if (item.onChange) {              if (item.onChange) {

                item.onChange(cache);                item.onChange(cache);

              }              }

            }, 400);            }, 400);

          },          },

        });        });

      });      });

    const cache = await this.getCache();    const cache = await this.getCache();

    item.setNormalText(cache);    item.setNormalText(cache);

  }  }



  handleDark(item: SettingItem) {  handleDark(item: SettingItem) {

    const options = item.selectOptions ?? lightDarkOptions;    const options = item.selectOptions ?? lightDarkOptions;

    if (item.selectIndex < options.length && item.selectIndex >= 0) {    if (item.selectIndex < options.length && item.selectIndex >= 0) {

      const colorMode = options[item.selectIndex]      const colorMode = options[item.selectIndex]

        .value as ConfigurationConstant.ColorMode;        .value as ConfigurationConstant.ColorMode;

      this.uiContext      this.uiContext

        ?.getHostContext()        ?.getHostContext()

        ?.getApplicationContext()        ?.getApplicationContext()

        .setColorMode(colorMode);        .setColorMode(colorMode);

    }    }



    item    item

      .setType(SettingType.SELECT)      .setType(SettingType.SELECT)

      .setLabel(item.label ?? '夜间模式')      .setLabel(item.label ?? '夜间模式')

      .setSelectOptions(item.selectOptions ?? lightDarkOptions)      .setSelectOptions(item.selectOptions ?? lightDarkOptions)

      .setSelectEvent((index: number) => {      .setSelectEvent((index: number) => {

        const colorMode = lightDarkOptions[index]        const colorMode = lightDarkOptions[index]

          .value as ConfigurationConstant.ColorMode;          .value as ConfigurationConstant.ColorMode;

        this.uiContext        this.uiContext

          ?.getHostContext()          ?.getHostContext()

          ?.getApplicationContext()          ?.getApplicationContext()

          .setColorMode(colorMode);          .setColorMode(colorMode);

        if (item.onChange) {        if (item.onChange) {

          item.onChange(colorMode);          item.onChange(colorMode);

        }        }

      });      });

  }  }



  handleFont(item: SettingItem) {  handleFont(item: SettingItem) {

    item    item

      .setType(SettingType.ROUTER)      .setType(SettingType.ROUTER)

      .setLabel(item.label ?? '字体大小')      .setLabel(item.label ?? '字体大小')

      .setRouterParam({ routerName: SettingPageEnum.SETTING_FONT });      .setRouterParam({ routerName: SettingPageEnum.SETTING_FONT });

    this.handleGlobalFont(item.extraParams as IFontModel);    this.handleGlobalFont(item.extraParams as IFontModel);

  }  }



  handleVersionCheck(item: SettingItem) {  handleVersionCheck(item: SettingItem) {

    item    item

      .setType(SettingType.TEXT)      .setType(SettingType.TEXT)

      .setLabel(item.label ?? '检测版本')      .setLabel(item.label ?? '检测版本')

      .setClickEvent(() => {      .setClickEvent(() => {

        const context =        const context =

          this.uiContext?.getHostContext() as common.UIAbilityContext;          this.uiContext?.getHostContext() as common.UIAbilityContext;

        if (!context) {        if (!context) {

          return;          return;

        }        }

        AppGalleryUtils.checkAppUpdate(context).then((resp: boolean) => {        AppGalleryUtils.checkAppUpdate(context).then((resp: boolean) => {

          if (resp) {          if (resp) {

            AppGalleryUtils.showUpdateDialog(context);            AppGalleryUtils.showUpdateDialog(context);

          } else {          } else {

            this.uiContext            this.uiContext

              ?.getPromptAction()              ?.getPromptAction()

              .showToast({ message: resolveResourceToString($r('app.string.toast_already_latest_version')) });              .showToast({ message: resolveResourceToString($r('app.string.toast_already_latest_version')) });

          }          }

          if (item.onChange) {          if (item.onChange) {

            item.onChange(resp);            item.onChange(resp);

          }          }

        });        });

      });      });

  }  }



  handleAbout(item: SettingItem) {  handleAbout(item: SettingItem) {

    item    item

      .setType(SettingType.ROUTER)      .setType(SettingType.ROUTER)

      .setLabel(item.label ?? '关于我们')      .setLabel(item.label ?? '关于我们')

      .setRouterParam({ routerName: SettingPageEnum.SETTING_ABOUT });      .setRouterParam({ routerName: SettingPageEnum.SETTING_ABOUT });

    this.handleGlobalAbout(item.extraParams as AboutModel);    this.handleGlobalAbout(item.extraParams as AboutModel);

  }  }



  handleWeb(item: SettingItem) {  handleWeb(item: SettingItem) {

    item.setRouterParam({    item.setRouterParam({

      routerName: SettingPageEnum.SETTING_AGREEMENT,      routerName: SettingPageEnum.SETTING_AGREEMENT,

      routerParams: (item.extraParams as WebModel).src,      routerParams: (item.extraParams as WebModel).src,

    });    });

  }  }



  handleGlobalAgreement(agreementInfo: AgreementModel) {  handleGlobalAgreement(agreementInfo: AgreementModel) {

    if (agreementInfo.userAgreement) {    if (agreementInfo.userAgreement) {

      this.configInfo.agreementModel.userAgreement =      this.configInfo.agreementModel.userAgreement =

        agreementInfo.userAgreement;        agreementInfo.userAgreement;

    }    }

    if (agreementInfo.privacyPolicy) {    if (agreementInfo.privacyPolicy) {

      this.configInfo.agreementModel.privacyPolicy =      this.configInfo.agreementModel.privacyPolicy =

        agreementInfo.privacyPolicy;        agreementInfo.privacyPolicy;

    }    }

    if (agreementInfo.thirtyItem) {    if (agreementInfo.thirtyItem) {

      this.configInfo.agreementModel.thirtyItem = agreementInfo.thirtyItem;      this.configInfo.agreementModel.thirtyItem = agreementInfo.thirtyItem;

    }    }

    if (agreementInfo.personalCollection) {    if (agreementInfo.personalCollection) {

      this.configInfo.agreementModel.personalCollection =      this.configInfo.agreementModel.personalCollection =

        agreementInfo.personalCollection;        agreementInfo.personalCollection;

    }    }

  }  }



  handleGlobalAbout(aboutModel: AboutModel) {  handleGlobalAbout(aboutModel: AboutModel) {

    if (aboutModel.icpText) {    if (aboutModel.icpText) {

      this.configInfo.aboutModel.icpText = aboutModel.icpText;      this.configInfo.aboutModel.icpText = aboutModel.icpText;

    }    }

    if (aboutModel.copyrightText) {    if (aboutModel.copyrightText) {

      this.configInfo.aboutModel.copyrightText = aboutModel.copyrightText;      this.configInfo.aboutModel.copyrightText = aboutModel.copyrightText;

    }    }

    if (aboutModel.hotline) {    if (aboutModel.hotline) {

      this.configInfo.aboutModel.hotline = aboutModel.hotline;      this.configInfo.aboutModel.hotline = aboutModel.hotline;

    }    }

  }  }



  handleGlobalFont(fontModel: IFontModel) {  handleGlobalFont(fontModel: IFontModel) {

    this.fontModel.followSystem = fontModel.followSystem ?? false;    this.fontModel.followSystem = fontModel.followSystem ?? false;

    this.fontModel.fontSizeRatio = fontModel.fontSizeRatio ?? 1;    this.fontModel.fontSizeRatio = fontModel.fontSizeRatio ?? 1;

    this.fontModel.onChange = () => {    this.fontModel.onChange = () => {

      fontModel.onChange?.(      fontModel.onChange?.(

        this.fontModel.followSystem,        this.fontModel.followSystem,

        this.fontModel.fontSizeRatio,        this.fontModel.fontSizeRatio,

        this.fontModel.sysFontSizeScale,        this.fontModel.sysFontSizeScale,

      );      );

    };    };

  }  }



  getLatestPushStatus() {  getLatestPushStatus() {

    const isOn = notificationManager.isNotificationEnabledSync();    const isOn = notificationManager.isNotificationEnabledSync();

    this.settingList.forEach((group: SettingGroup) => {    this.settingList.forEach((group: SettingGroup) => {

      group.list.forEach((item: SettingItem) => {      group.list.forEach((item: SettingItem) => {

        if (item.id === this.PUSH_ITEM_ID) {        if (item.id === this.PUSH_ITEM_ID) {

          const oldValue = item.switchV;          const oldValue = item.switchV;

          item.setSwitchValue(isOn);          item.setSwitchValue(isOn);

          if (item.onChange && oldValue !== isOn) {          if (item.onChange && oldValue !== isOn) {

            item.onChange(isOn);            item.onChange(isOn);

          }          }

        }        }

      });      });

    });    });

  }  }



  getCache(): Promise<string> {  getCache(): Promise<string> {

    return FileUtils.getCache().then((resp: number) => {    return FileUtils.getCache().then((resp: number) => {

      const cacheSize = (resp / 1024 / 1024).toFixed(2);      const cacheSize = (resp / 1024 / 1024).toFixed(2);

      return `${cacheSize}M`;      return `${cacheSize}M`;

    });    });

  }  }



  onConfigurationUpdate(): void {  onConfigurationUpdate(): void {

    if (!this.context) {    if (!this.context) {

      return;      return;

    }    }

    this.fontModel.sysFontSizeScale = this.context.config    this.fontModel.sysFontSizeScale = this.context.config

      ?.fontSizeScale as number;      ?.fontSizeScale as number;

    let environmentCallback: EnvironmentCallback = {    let environmentCallback: EnvironmentCallback = {

      onConfigurationUpdated: (config) => {      onConfigurationUpdated: (config) => {

        this.fontModel.sysFontSizeScale = config.fontSizeScale as number;        this.fontModel.sysFontSizeScale = config.fontSizeScale as number;

      },      },

      onMemoryLevel: () => {},      onMemoryLevel: () => {},

    };    };

    try {    try {

      this.callbackId = this.context      this.callbackId = this.context

        .getApplicationContext()        .getApplicationContext()

        .on('environment', environmentCallback);        .on('environment', environmentCallback);

    } catch (err) {    } catch (err) {

      Logger.error(      Logger.error(

        TAG,        TAG,

        `Failed to register applicationContext. err: ${JSON.stringify(err)}`,        `Failed to register applicationContext. err: ${JSON.stringify(err)}`,

      );      );

    }    }

  }  }



  offConfigurationUpdate() {  offConfigurationUpdate() {

    if (!this.context) {    if (!this.context) {

      return;      return;

    }    }

    this.context.getApplicationContext().off('environment', this.callbackId);    this.context.getApplicationContext().off('environment', this.callbackId);

  }  }

}}

