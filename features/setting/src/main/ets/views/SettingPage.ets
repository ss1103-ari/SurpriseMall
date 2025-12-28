import { LanguageManager, LanguageType, LanguageConfig, iData, routerStack, RouterMap, WindowUtil, ThemeManager, ThemeType, THEME_CONFIGS, ThemeConfig, resolveResourceToString, ResourceStr } from 'lib_foundation'
import { LanguageSelector, NavTitleBar, CommonConfirmDialog } from 'lib_widget'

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

interface AgreementParam {
  label: ResourceStr
  url: string
}

/**
 * 增强版设置页面 - 包含语言和主题切换
 */
@ComponentV2
export struct SettingPage {
  @Local
  private activePopup: 'none' | 'language' | 'theme' = 'none'
  @Local
  private showPopup: boolean = false
  @Local
  currentLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @Local
  currentLanguageLabel: ResourceStr = LanguageManager.getInstance().getLanguageLabel()
  @Local
  currentTheme: ThemeType = ThemeManager.getInstance().getTheme()
  @Local
  currentThemeLabel: ResourceStr = ThemeManager.getInstance().getThemeLabel()

  @Local
  pendingLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @Local
  pendingTheme: ThemeType = ThemeManager.getInstance().getTheme()

  private openLanguageSelector(): void {
    this.activePopup = 'none'
    this.showPopup = false
    // 延迟到下一帧，避免同帧切换导致弹窗串场
    setTimeout(() => {
      this.activePopup = 'language'
      this.showPopup = true
    }, 0)
  }

  private openThemeSelector(): void {
    this.activePopup = 'none'
    this.showPopup = false
    setTimeout(() => {
      this.activePopup = 'theme'
      this.showPopup = true
    }, 0)
  }

  private closePopup(): void {
    this.showPopup = false
    this.activePopup = 'none'
  }

  build() {
    NavDestination() {
      Column() {
        NavTitleBar({ title: $r('app.string.page_setting_title') })

        Scroll() {
          Column({ space: 12 }) {
            // 账户与安全区域
            Column({ space: 0 }) {
              Text($r('app.string.section_account_security'))
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .padding({ left: 16, bottom: 8 })

              Column() {
                // 个人信息
                Column() {
                  Row({ space: 12 }) {
                    Text($r('app.string.item_profile'))
                      .fontSize(16)
                      .fontColor($r('app.color.color_text_primary'))

                    Column()
                      .layoutWeight(1)

                    Image($r('app.media.ic_arrow_right'))
                      .width(16)
                      .height(16)
                      .fillColor($r('app.color.color_text_secondary'))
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
                  routerStack.pushPath({ name: RouterMap.USER_PROFILE_EDIT })
                })

                // 隐私设置
                Column() {
                  Row({ space: 12 }) {
                    Text($r('app.string.item_privacy'))
                      .fontSize(16)
                      .fontColor($r('app.color.color_text_primary'))

                    Column()
                      .layoutWeight(1)

                    Image($r('app.media.ic_arrow_right'))
                      .width(16)
                      .height(16)
                      .fillColor($r('app.color.color_text_secondary'))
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
                  routerStack.pushPath({ name: RouterMap.SETTING_PRIVACY })
                })
              }
              .width('100%')
              .backgroundColor($r('app.color.color_bg_card'))
              .borderRadius(12)
            }
            .width('100%')

            // 通知与显示区域
            Column({ space: 0 }) {
              Text($r('app.string.section_notification_display'))
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .padding({ left: 16, bottom: 8 })

              Column() {
                // 语言选择
                Row({ space: 12 }) {
                  Text($r('app.string.item_language'))
                    .fontSize(16)
                    .fontColor($r('app.color.color_text_primary'))

                  Text(this.currentLanguageLabel)
                    .fontSize(14)
                    .fontColor($r('app.color.color_text_secondary'))
                    .layoutWeight(1)

                  Image($r('app.media.ic_arrow_right'))
                    .width(16)
                    .height(16)
                    .fillColor($r('app.color.color_text_secondary'))
                }
                .width('100%')
                .height(50)
                .padding({ left: 16, right: 16 })
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.pendingLanguage = this.currentLanguage
                  this.openLanguageSelector()
                })

                Divider()
                  .strokeWidth(1)
                  .color($r('app.color.color_divider'))
                  .margin({ left: 16 })

                // 主题选择
                Row({ space: 12 }) {
                  Text($r('app.string.item_theme'))
                    .fontSize(16)
                    .fontColor($r('app.color.color_text_primary'))

                  Text(this.currentThemeLabel)
                    .fontSize(14)
                    .fontColor($r('app.color.color_text_secondary'))
                    .layoutWeight(1)

                  Image($r('app.media.ic_arrow_right'))
                    .width(16)
                    .height(16)
                    .fillColor($r('app.color.color_text_secondary'))
                }
                .width('100%')
                .height(50)
                .padding({ left: 16, right: 16 })
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.pendingTheme = this.currentTheme
                  this.openThemeSelector()
                })

                Divider()
                  .strokeWidth(1)
                  .color($r('app.color.color_divider'))
                  .margin({ left: 16 })
                Row({ space: 12 }) {
                  Text($r('app.string.item_push'))
                    .fontSize(16)
                    .fontColor($r('app.color.color_text_primary'))

                  Column()
                    .layoutWeight(1)

                  Toggle({ type: ToggleType.Switch, isOn: true })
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
              .width('100%')
              .backgroundColor($r('app.color.color_bg_card'))
              .borderRadius(12)
            }
            .width('100%')

            // 存储与缓存区域
            Column({ space: 0 }) {
              Text($r('app.string.section_storage_cache'))
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .padding({ left: 16, bottom: 8 })

              Column() {
                // 清除缓存
                Column() {
                  Row({ space: 12 }) {
                    Text($r('app.string.item_clear_cache'))
                      .fontSize(16)
                      .fontColor($r('app.color.color_text_primary'))

                    Column()
                      .layoutWeight(1)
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
                  this.handleClearCache()
                })

                // 清除数据
                Column() {
                  Row({ space: 12 }) {
                    Text($r('app.string.item_clear_data'))
                      .fontSize(16)
                      .fontColor($r('app.color.color_text_primary'))

                    Column()
                      .layoutWeight(1)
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
                  this.handleClearData()
                })
              }
              .width('100%')
              .backgroundColor($r('app.color.color_bg_card'))
              .borderRadius(12)
            }
            .width('100%')

            // 关于应用区域
            Column({ space: 0 }) {
              Text($r('app.string.section_about_app'))
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .padding({ left: 16, bottom: 8 })

              Column() {
                this.buildSettingItem($r('app.string.item_about_us'), '', true, () => {
                  const param: AgreementParam = { label: $r('app.string.item_about_us'), url: localizedHtml('about-us', true) }
                  routerStack.pushPathByName(RouterMap.SETTING_AGREEMENT, param)
                })
                this.buildSimpleSettingItem($r('app.string.item_version'), $r('app.string.app_version_value'))
              }
              .width('100%')
              .backgroundColor($r('app.color.color_bg_card'))
              .borderRadius(12)
            }
            .width('100%')

            Column()
              .layoutWeight(1)
          }
          .width('100%')
          .padding(16)
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        // 退出登录按钮
        if (iData.global.isLogin) {
          Button($r('app.string.action_logout'))
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontColor($r('app.color.color_text_primary'))
            .backgroundColor($r('app.color.color_bg_card'))
            .margin({ bottom: 20, left: '5%', right: '5%' })
            .onClick(() => {
              CommonConfirmDialog.show({
                content: $r('app.string.dialog_logout_confirm'),
                confirm: () => {
                  iData.global.userInfo.reset()
                  iData.global.isLogin = false
                  WindowUtil.toast(resolveResourceToString($r('app.string.toast_logout_success')))
                  routerStack.pop()
                },
              })
            })
        }
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.color_bg_page'))
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .hideTitleBar(true)
    .bindContentCover($$this.showPopup, this.popupBuilder(), {
      modalTransition: ModalTransition.DEFAULT,
      onWillDismiss: () => {
        this.closePopup()
      },
    })
  }

  @Builder
  popupBuilder() {
    if (this.activePopup === 'language') {
      this.languageSelectorBuilder()
    } else if (this.activePopup === 'theme') {
      this.themeSelectorBuilder()
    }
  }

  @Builder
  languageSelectorBuilder() {
    Stack() {
      // 背景遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')
        .onClick(() => {
          this.closePopup()
        })

      // 内容层
      Column() {
        Column({ space: 0 }) {
          Row() {
            Text($r('app.string.dialog_language_title'))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.color_text_primary'))

            Blank()

            Text($r('app.string.symbol_close'))
              .fontSize(20)
              .fontColor($r('app.color.color_text_secondary'))
              .onClick(() => {
                this.closePopup()
              })
          }
          .width('100%')
          .height(44)
          .padding({ left: 16, right: 16 })
          .alignItems(VerticalAlign.Center)

          Divider()
            .strokeWidth(1)
            .color($r('app.color.color_divider'))

          Column() {
            ForEach(LanguageManager.getInstance().getLanguages(), (config: LanguageConfig, index: number) => {
              Column() {
                Row({ space: 12 }) {
                  Column({ space: 4 }) {
                    Text(config.label)
                      .fontSize(16)
                      .fontColor(this.pendingLanguage === config.code ? $r('app.color.color_brand_primary') : $r('app.color.color_text_primary'))
                      .fontWeight(this.pendingLanguage === config.code ? FontWeight.Medium : FontWeight.Normal)

                    Text(config.name)
                      .fontSize(12)
                      .fontColor($r('app.color.color_text_secondary'))
                  }
                  .layoutWeight(1)

                  if (this.pendingLanguage === config.code) {
                    Text($r('app.string.symbol_check'))
                      .fontSize(20)
                      .fontColor($r('app.color.color_brand_primary'))
                      .fontWeight(FontWeight.Bold)
                  }
                }
                .width('100%')
                .height(56)
                .padding({ left: 16, right: 16 })
                .alignItems(VerticalAlign.Center)

                if (index !== LanguageManager.getInstance().getLanguages().length - 1) {
                  Divider()
                    .strokeWidth(1)
                    .color($r('app.color.color_divider'))
                    .margin({ left: 16, right: 16 })
                }
              }
              .onClick(() => {
                this.pendingLanguage = config.code
              })
            })
          }

          Row({ space: 12 }) {
            Button($r('app.string.common_cancel'))
              .layoutWeight(1)
              .height(44)
              .backgroundColor($r('app.color.color_bg_page'))
              .borderRadius(8)
              .fontSize(16)
              .fontColor($r('app.color.color_text_primary'))
              .onClick(() => {
                this.closePopup()
              })

            Button($r('app.string.common_confirm'))
              .layoutWeight(1)
              .height(44)
              .backgroundColor($r('app.color.color_brand_primary'))
              .borderRadius(8)
              .fontSize(16)
              .fontColor($r('app.color.color_on_brand_primary'))
              .onClick(() => {
                LanguageManager.getInstance().setLanguage(this.pendingLanguage)
                this.currentLanguage = LanguageManager.getInstance().getLanguage()
                this.currentLanguageLabel = LanguageManager.getInstance().getLanguageLabel()
                WindowUtil.toast(resolveResourceToString($r('app.string.toast_language_changed_restart')))
                this.closePopup()
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 8 })
        }
        .width('85%')
        .backgroundColor($r('app.color.color_bg_card'))
        .borderRadius(16)
        .shadow({ radius: 20, color: '#33000000', offsetX: 0, offsetY: 4 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  themeSelectorBuilder() {
    Stack() {
      // 背景遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0, 0, 0, 0.4)')
        .onClick(() => {
          this.closePopup()
        })

      // 内容层
      Column() {
        Column({ space: 0 }) {
          Row() {
            Text($r('app.string.dialog_theme_title'))
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.color_text_primary'))

            Blank()

            Text($r('app.string.symbol_close'))
              .fontSize(20)
              .fontColor($r('app.color.color_text_secondary'))
              .onClick(() => {
                this.closePopup()
              })
          }
          .width('100%')
          .height(44)
          .padding({ left: 16, right: 16 })
          .alignItems(VerticalAlign.Center)

          Divider()
            .strokeWidth(1)
            .color($r('app.color.color_divider'))

          Column() {
            ForEach(ThemeManager.getInstance().getThemeConfigs(), (config: ThemeConfig, index: number) => {
              this.buildThemeOption(config, index === ThemeManager.getInstance().getThemeConfigs().length - 1)
            })
          }

          Row({ space: 12 }) {
            Button($r('app.string.common_cancel'))
              .layoutWeight(1)
              .height(44)
              .backgroundColor($r('app.color.color_bg_page'))
              .borderRadius(8)
              .fontSize(16)
              .fontColor($r('app.color.color_text_primary'))
              .onClick(() => {
                this.closePopup()
              })

            Button($r('app.string.common_confirm'))
              .layoutWeight(1)
              .height(44)
              .backgroundColor($r('app.color.color_brand_primary'))
              .borderRadius(8)
              .fontSize(16)
              .fontColor($r('app.color.color_on_brand_primary'))
              .onClick(() => {
                ThemeManager.getInstance().setTheme(this.pendingTheme)
                this.currentTheme = ThemeManager.getInstance().getTheme()
                this.currentThemeLabel = ThemeManager.getInstance().getThemeLabel()
                this.closePopup()
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 12, bottom: 8 })
        }
        .width('85%')
        .backgroundColor($r('app.color.color_bg_card'))
        .borderRadius(16)
        .shadow({ radius: 20, color: '#33000000', offsetX: 0, offsetY: 4 })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildSimpleSettingItem(label: ResourceStr, value: ResourceStr = '') {
    Column() {
      Row({ space: 12 }) {
        Text(label)
          .fontSize(16)
          .fontColor($r('app.color.color_text_primary'))

        Column()
          .layoutWeight(1)

        if (value) {
          Text(value)
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
        }

        Image($r('app.media.ic_arrow_right'))
          .width(16)
          .height(16)
          .fillColor($r('app.color.color_text_secondary'))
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
  }

  @Builder
  buildSettingItem(label: ResourceStr, value: ResourceStr = '', hasArrow: boolean = true, onClickCallback?: () => void) {
    Column() {
      Row({ space: 12 }) {
        Text(label)
          .fontSize(16)
          .fontColor($r('app.color.color_text_primary'))

        if (value) {
          Text(value)
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
            .layoutWeight(1)
        } else {
          Column()
            .layoutWeight(1)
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
      if (onClickCallback) {
        onClickCallback()
      }
    })
  }

  @Builder
  buildSettingSwitch(label: string, initialValue: boolean) {
    Row({ space: 12 }) {
      Text(label)
        .fontSize(16)
        .fontColor($r('app.color.color_text_primary'))

      Column()
        .layoutWeight(1)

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

  @Builder
  buildLanguageOption(config: LanguageConfig, isLast: boolean) {
    Column() {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(config.label)
            .fontSize(16)
            .fontColor(this.currentLanguage === config.code ? $r('app.color.color_brand_primary') : $r('app.color.color_text_primary'))
            .fontWeight(this.currentLanguage === config.code ? FontWeight.Medium : FontWeight.Normal)
          
          Text(config.name)
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 选中指示器
        if (this.pendingLanguage === config.code) {
          Text($r('app.string.symbol_check'))
            .fontSize(20)
            .fontColor($r('app.color.color_brand_primary'))
            .fontWeight(FontWeight.Bold)
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      // 分割线（最后一项不显示）
      if (!isLast) {
        Divider()
          .strokeWidth(1)
          .color($r('app.color.color_divider'))
          .margin({ left: 16, right: 16 })
      }
    }
    .onClick(() => {
      this.pendingLanguage = config.code
    })
  }

  @Builder
  buildThemeOption(config: ThemeConfig, isLast: boolean) {
    Column() {
      Row({ space: 12 }) {
        Text(config.label)
          .fontSize(16)
          .fontColor(this.pendingTheme === config.code ? $r('app.color.color_brand_primary') : $r('app.color.color_text_primary'))
          .fontWeight(this.pendingTheme === config.code ? FontWeight.Medium : FontWeight.Normal)

        Column()
          .layoutWeight(1)

        // 选中指示器
        if (this.pendingTheme === config.code) {
          Text($r('app.string.symbol_check'))
            .fontSize(20)
            .fontColor($r('app.color.color_brand_primary'))
            .fontWeight(FontWeight.Bold)
            .transition(
              TransitionEffect.OPACITY.animation({ duration: 300 })
                .combine(TransitionEffect.scale({ x: 0.5, y: 0.5 }).animation({ duration: 300 }))
            )
        }
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)
      .transition(
        TransitionEffect.OPACITY.animation({ duration: 300 })
      )

      // 分割线（最后一项不显示）
      if (!isLast) {
        Divider()
          .strokeWidth(1)
          .color($r('app.color.color_divider'))
      }
    }
    .onClick(() => {
      this.pendingTheme = config.code
    })
  }
  private handleClearCache(): void {
    CommonConfirmDialog.show({
      content: $r('app.string.dialog_clear_cache_confirm'),
      confirm: () => {
        try {
          // TODO: 实现清除缓存逻辑
          WindowUtil.toast(resolveResourceToString($r('app.string.toast_cache_cleared')))
        } catch (err) {
          WindowUtil.toast(resolveResourceToString($r('app.string.toast_clear_cache_failed')))
        }
      },
    })
  }

  /**
   * 清除数据
   */
  private handleClearData(): void {
    CommonConfirmDialog.show({
      content: $r('app.string.dialog_clear_data_confirm'),
      confirm: () => {
        try {
          // TODO: 实现清除数据逻辑
          WindowUtil.toast(resolveResourceToString($r('app.string.toast_data_cleared')))
        } catch (err) {
          WindowUtil.toast(resolveResourceToString($r('app.string.toast_clear_data_failed')))
        }
      },
    })
  }
}

@Builder
export function buildSettingPage() {
  SettingPage()
}
