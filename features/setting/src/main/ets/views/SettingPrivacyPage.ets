import {
  SettingGroup,
  SettingItem,
  SettingType,
  SupportedSetting,
  SettingView,
  WebModel,
} from 'app_setting'
import { preferences } from '@kit.ArkData'
import { routerStack } from 'lib_foundation'
import { NavTitleBar } from 'lib_widget'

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
    .setLabel('个性化推荐')
    .setSwitchValue(true)
    .setClickEvent((isOn) => {
      const value = !!isOn
      this.recommendItem.setSwitchValue(value)
      this.saveSwitchValue(this.recommendKey, value)
    })
  @Local noticeItem: SettingItem = new SettingItem()
    .setType(SettingType.SWITCH)
    .setLabel('通知开关')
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
        .setLabel('用户协议')
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: 'resource://rawfile/static/html/user-agreement.html' } as WebModel),
      new SettingItem()
        .setLabel('隐私政策')
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: 'resource://rawfile/static/html/privacy-policy.html' } as WebModel),
    ])
  @Local
  group4: SettingGroup = new SettingGroup()
    .setList([
      new SettingItem()
        .setLabel('第三方信息共享清单')
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: 'resource://rawfile/static/html/third-party-info.html' } as WebModel),
      new SettingItem()
        .setLabel('个人信息收集清单')
        .setSupportedType(SupportedSetting.WEB)
        .setExtraParams({ src: 'resource://rawfile/static/html/personal-info-collection.html' } as WebModel),
    ])

  aboutToAppear(): void {
    this.initPreferences()
    this.loadSwitchValues()
  }

  public build(): void {
    NavDestination() {
      Column() {
        NavTitleBar({ title: '隐私设置' })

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
      .backgroundColor('#FFF1F3F5')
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
