import {
  SettingGroup,
  SettingItem,
  SettingType,
  SupportedSetting,
  SettingView,
  WebModel,
} from 'app_setting'
import { preferences } from '@kit.ArkData'
import { routerStack, LanguageManager, LanguageType } from 'lib_foundation'
import { NavTitleBar } from 'lib_widget'

function localizedHtml(name: string, allowLocalized: boolean = false): string {
  if (!allowLocalized) {
    return `resource://rawfile/static/html/${name}.html`
  }
  const lang = LanguageManager.getInstance().getLanguage()
  let suffix = ''
  if (lang === LanguageType.ZH_TW) {
    suffix = '-zh-TW'
  } else if (lang === LanguageType.JA_JP) {
    suffix = '-ja-JP'
  } else if (lang === LanguageType.EN_US) {
    suffix = '-en-US'
  }
  return `resource://rawfile/static/html/${name}${suffix}.html`
}

@Builder
export function buildSettingPrivacyPage() {
  SettingPrivacyPage()
}

@ComponentV2
export struct SettingPrivacyPage {
  private pref?: preferences.Preferences
  private readonly recommendKey: string = 'privacy_recommend_on'
  private readonly noticeKey: string = 'privacy_notice_on'
  @Local
  stack: NavPathStack = routerStack
  @Local recommendItem: SettingItem = new SettingItem()
    .setType(SettingType.SWITCH)
    .setLabel($r('app.string.privacy_setting_personalized_recommendation'))
    .setSwitchValue(true)
    .setClickEvent((isOn) => {
      const value = !!isOn
      this.recommendItem.setSwitchValue(value)
      this.saveSwitchValue(this.recommendKey, value)
    })
  @Local noticeItem: SettingItem = new SettingItem()
    .setType(SettingType.SWITCH)
    .setLabel($r('app.string.privacy_setting_notifications_toggle'))
    .setSwitchValue(true)
    .setClickEvent((isOn) => {
      const value = !!isOn
      this.noticeItem.setSwitchValue(value)
      this.saveSwitchValue(this.noticeKey, value)
    })
  @Local
  group1: SettingGroup = new SettingGroup()
    .setList([this.recommendItem])
  @Local
  group2: SettingGroup = new SettingGroup()
    .setList([this.noticeItem])
  @Local
  group3: SettingGroup = new SettingGroup()
    .setList([
      new SettingItem()
        .setLabel($r('app.string.setting_item_user_agreement'))
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: localizedHtml('user-agreement', true) } as WebModel),
      new SettingItem()
        .setLabel($r('app.string.setting_item_privacy_policy'))
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: localizedHtml('privacy-policy', true) } as WebModel),
    ])
  @Local
  group4: SettingGroup = new SettingGroup()
    .setList([
      new SettingItem()
        .setLabel($r('app.string.privacy_setting_third_party_info_sharing_list'))
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: localizedHtml('third-party-info', true) } as WebModel),
      new SettingItem()
        .setLabel($r('app.string.privacy_setting_personal_info_collection_list'))
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: localizedHtml('personal-info-collection', true) } as WebModel),
    ])

  aboutToAppear(): void {
    this.initPreferences()
    this.loadSwitchValues()
  }

  public build(): void {
    NavDestination() {
      Column() {
        NavTitleBar({ title: $r('app.string.setting_privacy_title') })

        SettingView({
          pathStack: this.stack,
          settingList: [this.group1, this.group2, this.group3, this.group4],
        })
          .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .backgroundColor($r('app.color.color_bg_page'))
    }
    .hideTitleBar(true)
  }

  private initPreferences(): void {
    if (this.pref) {
      return
    }

    try {
      this.pref = preferences.getPreferencesSync(getContext(), { name: 'setting_privacy' })
    } catch (err) {
      console.error(`[SettingPrivacy] initPreferences error: ${JSON.stringify(err)}`)
    }
  }

  private loadSwitchValues(): void {
    if (!this.pref) {
      return
    }

    try {
      const recommend = this.pref.getSync(this.recommendKey, this.recommendItem.switchV) as boolean
      this.recommendItem.setSwitchValue(!!recommend)
      const notice = this.pref.getSync(this.noticeKey, this.noticeItem.switchV) as boolean
      this.noticeItem.setSwitchValue(!!notice)
    } catch (err) {
      console.error(`[SettingPrivacy] loadSwitchValues error: ${JSON.stringify(err)}`)
    }
  }

  private saveSwitchValue(key: string, value: boolean): void {
    if (!this.pref) {
      return
    }

    try {
      this.pref.putSync(key, value)
      this.pref.flush()
    } catch (err) {
      console.error(`[SettingPrivacy] saveSwitchValue error: ${JSON.stringify(err)}`)
    }
  }
}
