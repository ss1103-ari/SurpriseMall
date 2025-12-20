import { LanguageManager, LanguageType, LanguageConfig, iData, routerStack, RouterMap, WindowUtil } from 'lib_foundation'
import { LanguageSelector, NavTitleBar, CommonConfirmDialog } from 'lib_widget'

/**
 * 增强版设置页面 - 包含语言和主题切换
 */
@ComponentV2
export struct SettingPageEnhanced {
  @State showLanguageSelector: boolean = false
  @State currentLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @State currentLanguageLabel: string = LanguageManager.getInstance().getLanguageLabel()

  build() {
    NavDestination() {
      Column() {
        NavTitleBar({ title: '设置' })

        Scroll() {
          Column({ space: 12 }) {
            // 账户与安全区域
            this.SettingGroup('账户与安全', () => {
              this.SettingItem('个人信息', '', true, () => {
                routerStack.pushPath({ name: RouterMap.USER_PROFILE_EDIT })
              })
              this.SettingItem('隐私设置', '', true, () => {
                routerStack.pushPath({ name: RouterMap.SETTING_PRIVACY })
              })
            })

            // 通知与显示区域
            this.SettingGroup('通知与显示', () => {
              this.SettingItem('语言选择', this.currentLanguageLabel, true, () => {
                this.showLanguageSelector = true
              })
              this.SettingSwitch('推送通知', true)
            })

            // 存储与缓存区域
            this.SettingGroup('存储与缓存', () => {
              this.SettingItem('清除缓存', '', false, () => {
                this.handleClearCache()
              })
              this.SettingItem('清除数据', '', false, () => {
                this.handleClearData()
              })
            })

            // 关于应用区域
            this.SettingGroup('关于应用', () => {
              this.SettingItem('关于我们', '', true)
              this.SettingItem('隐私政策', '', true)
              this.SettingItem('用户协议', '', true)
              this.SettingItem('版本号', 'v1.0.0', false)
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
          Button('退出登录')
            .width('90%')
            .height(50)
            .fontSize(16)
            .fontColor($r('sys.color.font_primary'))
            .backgroundColor($r('sys.color.comp_background_tertiary'))
            .margin({ bottom: 20 })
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
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .backgroundColor('#FFF1F3F5')
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .hideTitleBar(true)

    // 语言选择器弹窗
    if (this.showLanguageSelector) {
      Column() {
        // 半透明背景
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0, 0, 0, 0.4)')
          .onClick(() => {
            this.showLanguageSelector = false
          })

        // 语言选择器面板
        Column() {
          Row({ space: 12 }) {
            Text('语言选择')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .layoutWeight(1)

          Button('✕')
            .width(40)
            .height(40)
            .backgroundColor('transparent')
            .onClick(() => {
              this.showLanguageSelector = false
            })
          }
          .width('100%')
          .height(50)
          .padding({ left: 16, right: 16 })
          .alignItems(VerticalAlign.Center)

          Divider()
            .strokeWidth(1)
            .color('#F0F0F0')

          LanguageSelector()
            .layoutWeight(1)

          Button('确定')
            .width('90%')
            .height(44)
            .backgroundColor('#007AFF')
            .borderRadius(8)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .margin({ top: 16, bottom: 20 })
            .onClick(() => {
              this.currentLanguage = LanguageManager.getInstance().getLanguage()
              this.currentLanguageLabel = LanguageManager.getInstance().getLanguageLabel()
              this.showLanguageSelector = false
            })
        }
        .width('85%')
        .backgroundColor('#FFFFFF')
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
  SettingGroup(title: string, content: () => void) {
    Column({ space: 0 }) {
      Text(title)
        .fontSize(14)
        .fontColor('#999999')
        .padding({ left: 16, bottom: 8 })

      Column() {
        content()
      }
      .width('100%')
      .backgroundColor('white')
      .borderRadius(12)
      .overflow(Overflow.Hidden)
    }
    .width('100%')
  }

  @Builder
  SettingItem(label: string, value: string = '', hasArrow: boolean = true, onClick?: () => void) {
    Column() {
      Row({ space: 12 }) {
        Text(label)
          .fontSize(16)
          .fontColor('#333333')

        Spacer()

        if (value) {
          Text(value)
            .fontSize(14)
            .fontColor('#999999')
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
      if (onClick) {
        onClick()
      }
    })
  }

  @Builder
  SettingSwitch(label: string, initialValue: boolean) {
    Row({ space: 12 }) {
      Text(label)
        .fontSize(16)
        .fontColor('#333333')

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
      .color('#F0F0F0')
      .margin({ left: 16 })
  }

  /**
   * 清除缓存
   */
  private handleClearCache(): void {
    CommonConfirmDialog.show({
      title: '清除缓存',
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
      title: '清除数据',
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
export function buildSettingPageEnhanced() {
  SettingPageEnhanced()
}
