import { promptAction, UIContext } from '@kit.ArkUI'
import { resolveResourceToString, type ResourceStr } from 'lib_foundation'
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
import { CommonConfirmDialog } from '../components/CommonConfirmDialog'

const TAG = '[SettingViewModel]'

// ✅ 给对象字面量一个“显式类型壳”，避免 arkts-no-untyped-obj-literals
interface RouterParam {
  routerName: SettingPageEnum
  routerParams?: string
}

interface ToastOptions {
  message: string
}

interface ConfirmDialogOptions {
  primaryTitle: ResourceStr | string
  content: ResourceStr | string
  confirm: () => void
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
    const param: RouterParam = { routerName: SettingPageEnum.SETTING_PRIVACY }
    item
      .setType(SettingType.ROUTER)
      .setLabel(item.label ?? '隐私设置')
      .setRouterParam(param)

    this.handleGlobalAgreement(item.extraParams as AgreementModel)
  }

  handlePush(item: SettingItem) {
    const vm = this
    const isOn = notificationManager.isNotificationEnabledSync()

    item
      .setType(SettingType.SWITCH)
      .setLabel(item.label ?? '通知开关')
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
      .setLabel(item.label ?? '清理缓存')
      .setClickEvent(() => {
        const hostCtx = vm.uiContext?.getHostContext()
        if (!hostCtx) return

        const dialog: ConfirmDialogOptions = {
          primaryTitle: '温馨提示',
          content: 'APP使用过程中下载的图片、音频、视频等资源将被清除，不可还原。',
          confirm: () => {
            FileUtils.clearCache(hostCtx)

            setTimeout(() => {
              void SettingViewModel.getCacheText().then((cache) => {
                item.setNormalText(cache)

                const toast: ToastOptions = {
                  message: resolveResourceToString($r('app.string.toast_cache_cleared')),
                }
                promptAction.showToast(toast)

                if (item.onChange) item.onChange(cache)
              })
            }, 400)
          },
        }

        CommonConfirmDialog.show(dialog as unknown as Record<string, unknown>)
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
      .setLabel(item.label ?? '夜间模式')
      .setSelectOptions(item.selectOptions ?? lightDarkOptions)
      .setSelectEvent((index: number) => {
        const colorMode = lightDarkOptions[index].value as ConfigurationConstant.ColorMode
        vm.uiContext?.getHostContext()?.getApplicationContext()?.setColorMode(colorMode)
        if (item.onChange) item.onChange(colorMode)
      })
  }

  handleFont(item: SettingItem) {
    const param: RouterParam = { routerName: SettingPageEnum.SETTING_FONT }
    item
      .setType(SettingType.ROUTER)
      .setLabel(item.label ?? '字体大小')
      .setRouterParam(param)

    this.handleGlobalFont(item.extraParams as IFontModel)
  }

  handleVersionCheck(item: SettingItem) {
    const vm = this

    item
      .setType(SettingType.TEXT)
      .setLabel(item.label ?? '检测版本')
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
          vm.uiContext?.getPromptAction()?.showToast(toast)
        }

        if (item.onChange) item.onChange(resp)
      })
  }

  handleAbout(item: SettingItem) {
    const param: RouterParam = { routerName: SettingPageEnum.SETTING_ABOUT }
    item
      .setType(SettingType.ROUTER)
      .setLabel(item.label ?? '关于我们')
      .setRouterParam(param)

    this.handleGlobalAbout(item.extraParams as AboutModel)
  }

  handleWeb(item: SettingItem) {
    const param: RouterParam = {
      routerName: SettingPageEnum.SETTING_AGREEMENT,
      routerParams: (item.extraParams as WebModel).src,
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
