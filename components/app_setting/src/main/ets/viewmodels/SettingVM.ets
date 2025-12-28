import { UIContext } from '@kit.ArkUI'
import { resolveResourceToString, type ResourceStr } from 'lib_foundation'
import { ToastUtils } from 'lib_foundation'
import { common, ConfigurationConstant, EnvironmentCallback } from '@kit.AbilityKit'
import { notificationManager } from '@kit.NotificationKit'

import { BaseViewModel } from '../models/BaseViewModel'
import { SettingItem, SettingGroup } from '../types/SettingItem'
import { SettingPageEnum, SettingType, SupportedSetting } from '../types/SettingType'
import { AboutModel, AgreementModel, IFontModel, WebModel } from '../models/CustomConfigModel'
import { Logger } from '../common/Logger'
import { FileUtils } from '../common/FileUtils'
import { AppGalleryUtils } from '../common/AppGalleryUtils'
import { lightDarkOptions } from '../constants/LightDarkOptions'
import type { IRouterParams } from '../types/SettingItem'
import { CommonConfirmDialog, type IConfirmDialogParams } from '../components/CommonConfirmDialog'

const TAG = '[SettingViewModel]'

interface ToastOptions {
  message: string
}

@ObservedV2
export class SettingViewModel extends BaseViewModel {
  @Trace settingList: SettingGroup[] = []
  @Trace callbackId: number = 0
  public uiContext: UIContext | null = null
  public context: common.UIAbilityContext | null = null
  private readonly PUSH_ITEM_ID = 'push_item_id'

  // ✅ 改成 for..of，避免 forEach 回调里使用 this 触发 arkts-no-standalone-this
  handleSettingList(list: SettingGroup[]) {
    this.settingList = list

    for (const group of this.settingList) {
      for (const item of group.list) {
        switch (item.supportedType) {
          case SupportedSetting.PRIVACY:
            this.handlePrivacy(item)
            break
          case SupportedSetting.PUSH_SWITCH:
            this.handlePush(item)
            break
          case SupportedSetting.CLEAR_CACHE:
            void this.handleCache(item)
            break
          case SupportedSetting.LIGHT_DARK_MODE:
            this.handleDark(item)
            break
          case SupportedSetting.FONT_SIZE:
            this.handleFont(item)
            break
          case SupportedSetting.CHECK_VERSION:
            this.handleVersionCheck(item)
            break
          case SupportedSetting.ABOUT:
            this.handleAbout(item)
            break
          case SupportedSetting.WEB:
            this.handleWeb(item)
            break
        }
      }
    }
  }

  handlePrivacy(item: SettingItem) {
    const param: IRouterParams = { routerName: SettingPageEnum.SETTING_PRIVACY }
    item
      .setType(SettingType.ROUTER)
      .setLabel(item.label ?? $r('app.string.setting_privacy_title'))
      .setRouterParam(param)

    this.handleGlobalAgreement(item.extraParams as AgreementModel)
  }

  handlePush(item: SettingItem) {
    const vm = this
    const isOn = notificationManager.isNotificationEnabledSync()

    item
      .setType(SettingType.SWITCH)
      .setLabel(item.label ?? $r('app.string.setting_item_push_notifications'))
      .setSwitchValue(isOn)
      .setItemId(this.PUSH_ITEM_ID)
      .setClickEvent(() => {
        // ✅ 回调里不直接用 this
        const ctx = vm.uiContext?.getHostContext() as common.UIAbilityContext | undefined
        if (!ctx) return
        notificationManager.openNotificationSettings(ctx)
      })
  }

  async handleCache(item: SettingItem) {
    const vm = this

    item
      .setType(SettingType.TEXT)
      .setLabel(item.label ?? $r('app.string.setting_clear_cache_title'))
      .setClickEvent(() => {
        const hostCtx = vm.uiContext?.getHostContext()
        if (!hostCtx) return

        const dialog: IConfirmDialogParams = {
          primaryTitle: $r('app.string.setting_title'),
          content: $r('app.string.setting_clear_cache_confirm'),
          confirm: () => {
            FileUtils.clearCache(hostCtx)

            setTimeout(() => {
              void SettingViewModel.getCacheText().then((cache) => {
                item.setNormalText(cache)

                const toast: ToastOptions = {
                  message: resolveResourceToString($r('app.string.toast_cache_cleared')),
                }
                ToastUtils.show(toast.message)

                if (item.onChange) item.onChange(cache)
              })
            }, 400)
          },
        }

        CommonConfirmDialog.show(dialog)
      })

    const cache = await SettingViewModel.getCacheText()
    item.setNormalText(cache)
  }

  handleDark(item: SettingItem) {
    const vm = this
    const options = item.selectOptions ?? lightDarkOptions

    if (item.selectIndex < options.length && item.selectIndex >= 0) {
      const colorMode = options[item.selectIndex].value as ConfigurationConstant.ColorMode
      vm.uiContext?.getHostContext()?.getApplicationContext()?.setColorMode(colorMode)
    }

    item
      .setType(SettingType.SELECT)
      .setLabel(item.label ?? $r('app.string.setting_item_push_notifications'))
      .setSelectOptions(item.selectOptions ?? lightDarkOptions)
      .setSelectEvent((index: number) => {
        const colorMode = lightDarkOptions[index].value as ConfigurationConstant.ColorMode
        vm.uiContext?.getHostContext()?.getApplicationContext()?.setColorMode(colorMode)
        if (item.onChange) item.onChange(colorMode)
      })
  }

  handleFont(item: SettingItem) {
    const param: IRouterParams = { routerName: SettingPageEnum.SETTING_FONT }
    item
      .setType(SettingType.ROUTER)
      .setLabel(item.label ?? $r('app.string.setting_font_size_title'))
      .setRouterParam(param)

    this.handleGlobalFont(item.extraParams as IFontModel)
  }

  handleVersionCheck(item: SettingItem) {
    const vm = this

    item
      .setType(SettingType.TEXT)
      .setLabel(item.label ?? $r('app.string.setting_about_version_info'))
      .setClickEvent(async () => {
        const ctx = vm.uiContext?.getHostContext() as common.UIAbilityContext | undefined
        if (!ctx) return

        const resp = await AppGalleryUtils.checkAppUpdate(ctx)
        if (resp) {
          AppGalleryUtils.showUpdateDialog(ctx)
        } else {
          const toast: ToastOptions = {
            message: resolveResourceToString($r('app.string.toast_already_latest_version')),
          }
          ToastUtils.show(toast.message, vm.uiContext)
        }

        if (item.onChange) item.onChange(resp)
      })
  }

  handleAbout(item: SettingItem) {
    const param: IRouterParams = { routerName: SettingPageEnum.SETTING_ABOUT }
    item
      .setType(SettingType.ROUTER)
      .setLabel(item.label ?? $r('app.string.setting_about_title'))
      .setRouterParam(param)

    this.handleGlobalAbout(item.extraParams as AboutModel)
  }

  handleWeb(item: SettingItem) {
    const raw = (item.extraParams as WebModel).src as ResourceStr
    const src: string = typeof raw === 'string' ? raw : resolveResourceToString(raw)

    const param: IRouterParams = {
      routerName: SettingPageEnum.SETTING_AGREEMENT,
      routerParams: src,
    }
    item.setRouterParam(param)
  }

  handleGlobalAgreement(agreementInfo: AgreementModel) {
    if (agreementInfo.userAgreement) this.configInfo.agreementModel.userAgreement = agreementInfo.userAgreement
    if (agreementInfo.privacyPolicy) this.configInfo.agreementModel.privacyPolicy = agreementInfo.privacyPolicy
    if (agreementInfo.thirtyItem) this.configInfo.agreementModel.thirtyItem = agreementInfo.thirtyItem
    if (agreementInfo.personalCollection) this.configInfo.agreementModel.personalCollection = agreementInfo.personalCollection
  }

  handleGlobalAbout(aboutModel: AboutModel) {
    if (aboutModel.icpText) this.configInfo.aboutModel.icpText = aboutModel.icpText
    if (aboutModel.copyrightText) this.configInfo.aboutModel.copyrightText = aboutModel.copyrightText
    if (aboutModel.hotline) this.configInfo.aboutModel.hotline = aboutModel.hotline
  }

  handleGlobalFont(fontModel: IFontModel) {
    const fm = this.fontModel // ✅ 回调里不要再写 this.fontModel
    fm.followSystem = fontModel.followSystem ?? false
    fm.fontSizeRatio = fontModel.fontSizeRatio ?? 1
    fm.onChange = () => {
      fontModel.onChange?.(fm.followSystem, fm.fontSizeRatio, fm.sysFontSizeScale)
    }
  }

  // ✅ 也改成 for..of，避免 forEach 回调里使用 this
  getLatestPushStatus() {
    const isOn = notificationManager.isNotificationEnabledSync()

    for (const group of this.settingList) {
      for (const item of group.list) {
        if (item.id === this.PUSH_ITEM_ID) {
          const oldValue = item.switchV
          item.setSwitchValue(isOn)
          if (item.onChange && oldValue !== isOn) item.onChange(isOn)
        }
      }
    }
  }

  private static getCacheText(): Promise<string> {
    return FileUtils.getCache().then((resp: number) => {
      const cacheSize = (resp / 1024 / 1024).toFixed(2)
      return `${cacheSize}M`
    })
  }

  getCache(): Promise<string> {
    return SettingViewModel.getCacheText()
  }

  onConfigurationUpdate(): void {
    if (!this.context) return

    const fm = this.fontModel
    fm.sysFontSizeScale = this.context.config?.fontSizeScale as number

    const environmentCallback: EnvironmentCallback = {
      onConfigurationUpdated: (config) => {
        fm.sysFontSizeScale = config.fontSizeScale as number
      },
      onMemoryLevel: () => {},
    }

    try {
      this.callbackId = this.context.getApplicationContext().on('environment', environmentCallback)
    } catch (err) {
      Logger.error(TAG, `Failed to register applicationContext. err: ${JSON.stringify(err)}`)
    }
  }

  offConfigurationUpdate() {
    if (!this.context) return
    this.context.getApplicationContext().off('environment', this.callbackId)
  }
}
