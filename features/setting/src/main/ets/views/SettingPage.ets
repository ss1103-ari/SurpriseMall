import { LanguageManager, LanguageType, LanguageConfig, iData, routerStack, RouterMap, WindowUtil, ThemeManager, ThemeType, THEME_CONFIGS, ThemeConfig } from 'lib_foundation'
import { LanguageSelector, NavTitleBar, CommonConfirmDialog } from 'lib_widget'

interface AgreementParam {
  label: string
  url: string
}

/**
 * 增强版设置页面 - 包含语言和主题切换
 */
@ComponentV2
export struct SettingPage {
  @Local
  showLanguageSelector: boolean = false
  @Local
  showThemeSelector: boolean = false
  @Local
  currentLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @Local
  currentLanguageLabel: string = LanguageManager.getInstance().getLanguageLabel()
  @Local
  currentTheme: ThemeType = ThemeManager.getInstance().getTheme()
  @Local
  currentThemeLabel: string = ThemeManager.getInstance().getThemeLabel()

  build() {
    NavDestination() {
      Column() {
        NavTitleBar({ title: '设置' })

        Scroll() {
          Column({ space: 12 }) {
            // 账户与安全区域
            Column({ space: 0 }) {
              Text('账户与安全')
                .fontSize(14)
                .fontColor('#999999')
                .padding({ left: 16, bottom: 8 })

              Column() {
                // 个人信息
                Column() {
                  Row({ space: 12 }) {
                    Text('个人信息')
                      .fontSize(16)
                      .fontColor('#333333')

                    Column()
                      .layoutWeight(1)

                    Image($r('app.media.ic_arrow_right'))
                      .width(16)
                      .height(16)
                      .fillColor('#999999')
                  }
                  .width('100%')
                  .height(50)
                  .padding({ left: 16, right: 16 })
                  .alignItems(VerticalAlign.Center)

                  Divider()
                    .strokeWidth(1)
                    .color('#F0F0F0')
                    .margin({ left: 16 })
                }
                .onClick(() => {
                  routerStack.pushPath({ name: RouterMap.USER_PROFILE_EDIT })
                })

                // 隐私设置
                Column() {
                  Row({ space: 12 }) {
                    Text('隐私设置')
                      .fontSize(16)
                      .fontColor('#333333')

                    Column()
                      .layoutWeight(1)

                    Image($r('app.media.ic_arrow_right'))
                      .width(16)
                      .height(16)
                      .fillColor('#999999')
                  }
                  .width('100%')
                  .height(50)
                  .padding({ left: 16, right: 16 })
                  .alignItems(VerticalAlign.Center)

                  Divider()
                    .strokeWidth(1)
                    .color('#F0F0F0')
                    .margin({ left: 16 })
                }
                .onClick(() => {
                  routerStack.pushPath({ name: RouterMap.SETTING_PRIVACY })
                })
              }
              .width('100%')
              .backgroundColor('white')
              .borderRadius(12)
            }
            .width('100%')

            // 通知与显示区域
            Column({ space: 0 }) {
              Text('通知与显示')
                .fontSize(14)
                .fontColor('#999999')
                .padding({ left: 16, bottom: 8 })

              Column() {
                // 语言选择
                Row({ space: 12 }) {
                  Text('语言选择')
                    .fontSize(16)
                    .fontColor('#333333')

                  Text(this.currentLanguageLabel)
                    .fontSize(14)
                    .fontColor('#999999')
                    .layoutWeight(1)

                  Image($r('app.media.ic_arrow_right'))
                    .width(16)
                    .height(16)
                    .fillColor('#999999')
                }
                .width('100%')
                .height(50)
                .padding({ left: 16, right: 16 })
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.showLanguageSelector = true
                })

                Divider()
                  .strokeWidth(1)
                  .color('#F0F0F0')
                  .margin({ left: 16 })

                // 主题选择
                Row({ space: 12 }) {
                  Text('主题设置')
                    .fontSize(16)
                    .fontColor('#333333')

                  Text(this.currentThemeLabel)
                    .fontSize(14)
                    .fontColor('#999999')
                    .layoutWeight(1)

                  Image($r('app.media.ic_arrow_right'))
                    .width(16)
                    .height(16)
                    .fillColor('#999999')
                }
                .width('100%')
                .height(50)
                .padding({ left: 16, right: 16 })
                .alignItems(VerticalAlign.Center)
                .onClick(() => {
                  this.showThemeSelector = true
                })

                Divider()
                  .strokeWidth(1)
                  .color('#F0F0F0')
                  .margin({ left: 16 })
                Row({ space: 12 }) {
                  Text('推送通知')
                    .fontSize(16)
                    .fontColor('#333333')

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
                  .color('#F0F0F0')
                  .margin({ left: 16 })
              }
              .width('100%')
              .backgroundColor('white')
              .borderRadius(12)
            }
            .width('100%')

            // 存储与缓存区域
            Column({ space: 0 }) {
              Text('存储与缓存')
                .fontSize(14)
                .fontColor('#999999')
                .padding({ left: 16, bottom: 8 })

              Column() {
                // 清除缓存
                Column() {
                  Row({ space: 12 }) {
                    Text('清除缓存')
                      .fontSize(16)
                      .fontColor('#333333')

                    Column()
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .height(50)
                  .padding({ left: 16, right: 16 })
                  .alignItems(VerticalAlign.Center)

                  Divider()
                    .strokeWidth(1)
                    .color('#F0F0F0')
                    .margin({ left: 16 })
                }
                .onClick(() => {
                  this.handleClearCache()
                })

                // 清除数据
                Column() {
                  Row({ space: 12 }) {
                    Text('清除数据')
                      .fontSize(16)
                      .fontColor('#333333')

                    Column()
                      .layoutWeight(1)
                  }
                  .width('100%')
                  .height(50)
                  .padding({ left: 16, right: 16 })
                  .alignItems(VerticalAlign.Center)

                  Divider()
                    .strokeWidth(1)
                    .color('#F0F0F0')
                    .margin({ left: 16 })
                }
                .onClick(() => {
                  this.handleClearData()
                })
              }
              .width('100%')
              .backgroundColor('white')
              .borderRadius(12)
            }
            .width('100%')

            // 关于应用区域
            Column({ space: 0 }) {
              Text('关于应用')
                .fontSize(14)
                .fontColor('#999999')
                .padding({ left: 16, bottom: 8 })

              Column() {
                this.buildSettingItem('关于我们', '', true, () => {
                  const param: AgreementParam = { label: '关于我们', url: 'resource://rawfile/static/html/authentication-terms.html' }
                  routerStack.pushPathByName(RouterMap.SETTING_AGREEMENT, param)
                })
                this.buildSettingItem('用户协议', '', true, () => {
                  const param: AgreementParam = { label: '用户协议', url: 'resource://rawfile/static/html/user-agreement.html' }
                  routerStack.pushPathByName(RouterMap.SETTING_AGREEMENT, param)
                })
                this.buildSimpleSettingItem('版本号', 'v1.0.0')
              }
              .width('100%')
              .backgroundColor('white')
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
          Button('退出登录')
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontColor($r('sys.color.font_primary'))
            .backgroundColor($r('sys.color.comp_background_tertiary'))
            .margin({ bottom: 20, left: '5%', right: '5%' })
            .onClick(() => {
              CommonConfirmDialog.show({
                content: '确认退出账号登录吗？',
                confirm: () => {
                  iData.global.userInfo.reset()
                  iData.global.isLogin = false
                  WindowUtil.toast('已退出登录')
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
      .backgroundColor('#FFF1F3F5')
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])

      // 主题选择弹框
      if (this.showThemeSelector) {
        Column() {
          Column({ space: 0 }) {
            Row() {
              Text('选择主题')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')

              Blank()

              Text('✕')
                .fontSize(20)
                .fontColor('#999999')
                .onClick(() => {
                  this.showThemeSelector = false
                })
            }
            .width('100%')
            .height(44)
            .padding({ left: 16, right: 16 })
            .alignItems(VerticalAlign.Center)

            Divider()
              .strokeWidth(1)
              .color('#F0F0F0')

            Column() {
              ForEach(THEME_CONFIGS, (config: ThemeConfig, index: number) => {
                this.buildThemeOption(config, index === THEME_CONFIGS.length - 1)
              })
            }
          }
          .width('100%')
          .backgroundColor('white')
          .borderRadius(16)
        }
        .width('80%')
        .padding(12)
        .transition(
          TransitionEffect.OPACITY.animation({ duration: 300 })
            .combine(TransitionEffect.scale({ x: 0.8, y: 0.8 }).animation({ duration: 300 }))
        )
      }
    }
    .hideTitleBar(true)
  }

  @Builder
  buildSimpleSettingItem(label: string, value: string = '') {
    Column() {
      Row({ space: 12 }) {
        Text(label)
          .fontSize(16)
          .fontColor('#333333')

        Column()
          .layoutWeight(1)

        if (value) {
          Text(value)
            .fontSize(14)
            .fontColor('#999999')
        }

        Image($r('app.media.ic_arrow_right'))
          .width(16)
          .height(16)
          .fillColor('#999999')
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Divider()
        .strokeWidth(1)
        .color('#F0F0F0')
        .margin({ left: 16 })
    }
  }

  @Builder
  buildSettingItem(label: string, value: string = '', hasArrow: boolean = true, onClickCallback?: () => void) {
    Column() {
      Row({ space: 12 }) {
        Text(label)
          .fontSize(16)
          .fontColor('#333333')

        if (value) {
          Text(value)
            .fontSize(14)
            .fontColor('#999999')
            .layoutWeight(1)
        } else {
          Column()
            .layoutWeight(1)
        }

        if (hasArrow) {
          Image($r('app.media.ic_arrow_right'))
            .width(16)
            .height(16)
            .fillColor('#999999')
        }
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Divider()
        .strokeWidth(1)
        .color('#F0F0F0')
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
        .fontColor('#333333')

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
      .color('#F0F0F0')
      .margin({ left: 16 })
  }

  @Builder
  buildLanguageOption(config: LanguageConfig, isLast: boolean) {
    Column() {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(config.label)
            .fontSize(16)
            .fontColor(this.currentLanguage === config.code ? '#007AFF' : '#000000')
            .fontWeight(this.currentLanguage === config.code ? FontWeight.Medium : FontWeight.Normal)
          
          Text(config.name)
            .fontSize(12)
            .fontColor('#999999')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 选中指示器
        if (this.currentLanguage === config.code) {
          Text('✓')
            .fontSize(20)
            .fontColor('#007AFF')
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
          .color('#F0F0F0')
          .margin({ left: 16, right: 16 })
      }
    }
    .onClick(() => {
      this.currentLanguage = config.code
      LanguageManager.getInstance().setLanguage(config.code)
    })
  }

  @Builder
  buildThemeOption(config: ThemeConfig, isLast: boolean) {
    Column() {
      Row({ space: 12 }) {
        Text(config.label)
          .fontSize(16)
          .fontColor(this.currentTheme === config.code ? '#007AFF' : '#333333')
          .fontWeight(this.currentTheme === config.code ? FontWeight.Medium : FontWeight.Normal)

        Column()
          .layoutWeight(1)

        // 选中指示器
        if (this.currentTheme === config.code) {
          Text('✓')
            .fontSize(20)
            .fontColor('#007AFF')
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
          .color('#F0F0F0')
      }
    }
    .onClick(() => {
      this.currentTheme = config.code
      this.currentThemeLabel = ThemeManager.getInstance().getThemeLabel()
      ThemeManager.getInstance().setTheme(config.code)
    })
  }
  private handleClearCache(): void {
    CommonConfirmDialog.show({
      content: '确定要清除应用缓存吗？',
      confirm: () => {
        try {
          // TODO: 实现清除缓存逻辑
          WindowUtil.toast('缓存已清除')
        } catch (err) {
          WindowUtil.toast('清除缓存失败')
        }
      },
    })
  }

  /**
   * 清除数据
   */
  private handleClearData(): void {
    CommonConfirmDialog.show({
      content: '清除后将无法恢复，确认继续？',
      confirm: () => {
        try {
          // TODO: 实现清除数据逻辑
          WindowUtil.toast('数据已清除')
        } catch (err) {
          WindowUtil.toast('清除数据失败')
        }
      },
    })
  }
}

@Builder
export function buildSettingPage() {
  SettingPage()
}
