import { LanguageManager, LanguageType, LanguageConfig, iData, routerStack, RouterMap, WindowUtil, resolveResourceToString, ThemeManager, ThemeType } from 'lib_foundation'
import { LanguageSelector, NavTitleBar, CommonConfirmDialog } from 'lib_widget'

/**
 * 增强版设置页面 - 包含语言和主题切换
 */
@ComponentV2
export struct SettingPageEnhanced {
  /**
   * 统一弹窗状态，避免两个 boolean 在同一帧切换导致“先弹A再弹B/点了不弹”等串扰。
   */
  @State private activePopup: 'none' | 'language' | 'theme' = 'none'

  @State currentLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @State currentLanguageLabel: string = LanguageManager.getInstance().getLanguageLabel()

  @State currentTheme: ThemeType = ThemeManager.getInstance().getTheme()
  @State currentThemeLabel: string = ThemeManager.getInstance().getThemeLabel()

  private openLanguageSelector(): void {
    this.activePopup = 'none'
    // 下一轮再打开，规避同帧“关一个开一个”不生效/排队弹窗
    setTimeout(() => {
      this.activePopup = 'language'
    }, 0)
  }

  private openThemeSelector(): void {
    this.activePopup = 'none'
    setTimeout(() => {
      this.activePopup = 'theme'
    }, 0)
  }

  private closePopup(): void {
    this.activePopup = 'none'
  }

  build() {
    NavDestination() {
      Column() {
        NavTitleBar({ title: $r('app.string.setting_title') })

        Scroll() {
          Column({ space: 12 }) {
            // 账户与安全区域
            this.SettingGroup($r('app.string.setting_group_account_security'), () => {
              this.SettingItem($r('app.string.setting_item_profile'), '', true, () => {
                routerStack.pushPath({ name: RouterMap.USER_PROFILE_EDIT })
              })
              this.SettingItem($r('app.string.setting_privacy_title'), '', true, () => {
                routerStack.pushPath({ name: RouterMap.SETTING_PRIVACY })
              })
            })

            // 通知与显示区域
            this.SettingGroup($r('app.string.setting_group_notifications_display'), () => {
              this.SettingItem($r('app.string.setting_item_language_select'), this.currentLanguageLabel, true, () => {
                this.openLanguageSelector()
              })
              this.SettingItem($r('app.string.setting_item_theme_select'), this.currentThemeLabel, true, () => {
                this.openThemeSelector()
              })
              this.SettingSwitch($r('app.string.setting_item_push_notifications'), true)
            })

            // 存储与缓存区域
            this.SettingGroup($r('app.string.setting_group_storage_cache'), () => {
              this.SettingItem($r('app.string.setting_item_clear_cache'), '', false, () => {
                this.handleClearCache()
              })
              this.SettingItem($r('app.string.setting_item_clear_data'), '', false, () => {
                this.handleClearData()
              })
            })

            // 关于应用区域
            this.SettingGroup($r('app.string.setting_group_about_app'), () => {
              this.SettingItem($r('app.string.setting_item_about_us'), '', true)
              this.SettingItem($r('app.string.setting_item_privacy_policy'), '', true)
              this.SettingItem($r('app.string.setting_item_user_agreement'), '', true)
              this.SettingItem($r('app.string.setting_item_version'), $r('app.string.app_version_v1_0_0'), false)
            })

            Spacer()
          }
          .width('100%')
          .padding(16)
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        // 退出登录按钮
        if (iData.global.isLogin) {
          Button($r('app.string.logout_action'))
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontColor($r('app.color.color_text_primary'))
            .backgroundColor($r('app.color.color_bg_card'))
            .margin({ bottom: 20 })
            .onClick(() => {
              CommonConfirmDialog.show({
                content: $r('app.string.logout_confirm_content'),
                confirm: () => {
                  iData.global.userInfo.reset()
                  iData.global.isLogin = false
                  WindowUtil.toast(resolveResourceToString($r('app.string.logout_toast_success')))
                  routerStack.pop()
                },
              })
            })
        }
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
  .backgroundColor($r('app.color.color_bg_page'))
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .hideTitleBar(true)

    // 语言选择器弹窗
    if (this.activePopup === 'language') {
      Column() {
        // 半透明背景
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor($r('app.color.color_mask_50'))
          .onClick(() => {
            this.closePopup()
          })

        // 语言选择器面板
        Column() {
          Row({ space: 12 }) {
            Text($r('app.string.dialog_language_select_title'))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .layoutWeight(1)

            Button($r('app.string.symbol_close'))
              .width(40)
              .height(40)
              .backgroundColor(Color.Transparent)
              .onClick(() => {
                this.closePopup()
              })
          }
          .width('100%')
          .height(50)
          .padding({ left: 16, right: 16 })
          .alignItems(VerticalAlign.Center)

          Divider()
            .strokeWidth(1)
            .color($r('app.color.color_divider'))

          LanguageSelector()
            .layoutWeight(1)

          Button($r('app.string.action_confirm'))
            .width('90%')
            .height(44)
            .backgroundColor($r('app.color.color_brand_primary'))
            .borderRadius(8)
            .fontSize(16)
            .fontColor($r('app.color.color_on_brand_primary'))
            .margin({ top: 16, bottom: 20 })
            .onClick(() => {
              this.currentLanguage = LanguageManager.getInstance().getLanguage()
              this.currentLanguageLabel = LanguageManager.getInstance().getLanguageLabel()
              this.closePopup()
            })
        }
        .width('85%')
        .backgroundColor($r('app.color.color_bg_card'))
        .borderRadius(16)
        .padding(0)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .zIndex(999)
    }

    // 主题选择弹窗（仅控制显示，真正主题切换策略由 ThemeManager 自己决定）
    if (this.activePopup === 'theme') {
      Column() {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor($r('app.color.color_mask_50'))
          .onClick(() => {
            this.closePopup()
          })

        Column() {
          Row({ space: 12 }) {
            Text($r('app.string.dialog_theme_title'))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .layoutWeight(1)

            Button($r('app.string.symbol_close'))
              .width(40)
              .height(40)
              .backgroundColor(Color.Transparent)
              .onClick(() => {
                this.closePopup()
              })
          }
          .width('100%')
          .height(50)
          .padding({ left: 16, right: 16 })
          .alignItems(VerticalAlign.Center)

          Divider()
            .strokeWidth(1)
            .color($r('app.color.color_divider'))

          Column({ space: 8 }) {
            Button($r('app.string.theme_light'))
              .width('90%')
              .height(44)
              .borderRadius(8)
              .backgroundColor($r('app.color.color_bg_page'))
              .fontColor($r('app.color.color_text_primary'))
              .onClick(() => {
                ThemeManager.getInstance().setTheme(ThemeType.LIGHT)
                this.currentTheme = ThemeManager.getInstance().getTheme()
                this.currentThemeLabel = ThemeManager.getInstance().getThemeLabel()
              })

            Button($r('app.string.theme_dark'))
              .width('90%')
              .height(44)
              .borderRadius(8)
              .backgroundColor($r('app.color.color_bg_page'))
              .fontColor($r('app.color.color_text_primary'))
              .onClick(() => {
                ThemeManager.getInstance().setTheme(ThemeType.DARK)
                this.currentTheme = ThemeManager.getInstance().getTheme()
                this.currentThemeLabel = ThemeManager.getInstance().getThemeLabel()
              })
          }
          .layoutWeight(1)
          .width('100%')
          .padding({ top: 16 })
          .alignItems(HorizontalAlign.Center)

          Button($r('app.string.action_confirm'))
            .width('90%')
            .height(44)
            .backgroundColor($r('app.color.color_brand_primary'))
            .borderRadius(8)
            .fontSize(16)
            .fontColor($r('app.color.color_on_brand_primary'))
            .margin({ top: 16, bottom: 20 })
            .onClick(() => {
              this.currentTheme = ThemeManager.getInstance().getTheme()
              this.currentThemeLabel = ThemeManager.getInstance().getThemeLabel()
              this.closePopup()
            })
        }
        .width('85%')
        .backgroundColor($r('app.color.color_bg_card'))
        .borderRadius(16)
        .padding(0)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
      .zIndex(999)
    }
  }

  @Builder
  SettingGroup(title: ResourceStr, content: () => void) {
    Column({ space: 0 }) {
      Text(title)
        .fontSize(14)
        .fontColor($r('app.color.color_text_secondary'))
        .padding({ left: 16, bottom: 8 })

      Column() {
        content()
      }
      .width('100%')
      .backgroundColor($r('app.color.color_bg_card'))
      .borderRadius(12)
      .overflow(Overflow.Hidden)
    }
    .width('100%')
  }

  @Builder
  SettingItem(label: ResourceStr, value: string = '', hasArrow: boolean = true, onClick?: () => void) {
    Column() {
      Row({ space: 12 }) {
        Text(label)
          .fontSize(16)
          .fontColor($r('app.color.color_text_primary'))

        Spacer()

        if (value) {
          Text(value)
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
        }

        if (hasArrow) {
          Image($r('app.media.ic_arrow_right'))
            .width(16)
            .height(16)
            .fillColor($r('app.color.color_text_secondary'))
        }
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Divider()
        .strokeWidth(1)
        .color($r('app.color.color_divider'))
        .margin({ left: 16 })
    }
    .onClick(() => {
      if (onClick) {
        onClick()
      }
    })
  }

  @Builder
  SettingSwitch(label: ResourceStr, initialValue: boolean) {
    Row({ space: 12 }) {
      Text(label)
        .fontSize(16)
        .fontColor($r('app.color.color_text_primary'))

      Spacer()

      Toggle({ type: ToggleType.Switch, isOn: initialValue })
        .onChange((isOn) => {
          // 处理开关变化
        })
    }
    .width('100%')
    .height(50)
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)

    Divider()
      .strokeWidth(1)
      .color($r('app.color.color_divider'))
      .margin({ left: 16 })
  }

  /**
   * 清除缓存
   */
  private handleClearCache(): void {
    CommonConfirmDialog.show({
      title: $r('app.string.setting_clear_cache_title'),
      content: $r('app.string.setting_clear_cache_confirm'),
      confirm: () => {
        try {
          // TODO: 实现清除缓存逻辑
          WindowUtil.toast(resolveResourceToString($r('app.string.setting_clear_cache_toast_success')))
        } catch (err) {
          WindowUtil.toast(resolveResourceToString($r('app.string.setting_clear_cache_toast_failed')))
        }
      },
    })
  }

  /**
   * 清除数据
   */
  private handleClearData(): void {
    CommonConfirmDialog.show({
      title: $r('app.string.setting_clear_data_title'),
      content: $r('app.string.setting_clear_data_confirm'),
      confirm: () => {
        try {
          // TODO: 实现清除数据逻辑
          WindowUtil.toast(resolveResourceToString($r('app.string.setting_clear_data_toast_success')))
        } catch (err) {
          WindowUtil.toast(resolveResourceToString($r('app.string.setting_clear_data_toast_failed')))
        }
      },
    })
  }
}

@Builder
export function buildSettingPageEnhanced() {
  SettingPageEnhanced()
}
