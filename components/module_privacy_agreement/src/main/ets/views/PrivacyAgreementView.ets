import { Logger } from 'module_ui_base'
import { AGREE_PRIVACY_KEY, PrivacyAgreementRouterMap } from '../commons/Enums'
import { PreferenceUtils } from '../utils/PreferenceUtils'

const TAG: string = '[PrivacyView]'

@ComponentV2
export struct PrivacyAgreementView {
  @Param
  stack: NavPathStack = new NavPathStack()
  @Param
  appIcon: ResourceStr = ''
  @Param
  appName: ResourceStr = ''
  @Param
  appDesc: ResourceStr = ''
  @Param
  themeColor: ResourceColor = $r('app.color.theme_color')
  @Param
  privacySummary: ResourceStr = $r('app.string.privacy_summary_default')
  @Param
  privacyLinkDesc: ResourceStr = $r('app.string.privacy_link_desc_default')
  @Param
  privacyLink: ResourceStr = $rawfile('privacy-statement.html')
  @Event
  handleConfirm: () => void
  @Local
  openSheet: boolean = false
  @Local
  isAgree: boolean = false

  aboutToAppear(): void {
    this.isAgree = PreferenceUtils.getInstance().get(AGREE_PRIVACY_KEY) as boolean;
    if (this.isAgree) {
      this.handleConfirm?.()
    }
  }

  build() {
    if (!this.isAgree) {
      Stack() {
        Column() {
          Scroll() {
            Column() {
              Image(this.appIcon)
                .width(72)
                .draggable(false)
                .margin({ top: 136 })
              Text(this.appName)
                .fontSize($r('sys.float.Title_L'))
                .fontWeight(FontWeight.Medium)
                .margin({
                  top: $r('app.string.space_xl'),
                  bottom: $r('app.string.space_xs'),
                })
              Text(this.appDesc)
                .fontSize($r('sys.float.Body_M'))
                .fontColor($r('app.color.color_text_secondary'))
            }
          }
          .align(Alignment.Top)
          .scrollBar(BarState.Off)
          .layoutWeight(1)

          Column() {
            Image($r('app.media.ic_security'))
              .width(16)
              .draggable(false)
            this.confirmContentBuilder()
            Row({ space: 16 }) {
              Button($r('app.string.action_cancel'))
                .fontColor(this.themeColor)
                .backgroundColor($r('app.color.color_bg_surface_secondary'))
                .height(40)
                .layoutWeight(1)
                .onClick(() => {
                  this.openSheet = true
                })
              Button($r('app.string.action_agree'))
                .height(40)
                .backgroundColor(this.themeColor)
                .layoutWeight(1)
                .onClick(() => {
                  PreferenceUtils.getInstance().put(AGREE_PRIVACY_KEY, true);
                  this.handleConfirm?.()
                })
            }
            .padding({
              top: $r('app.string.space_l'),
              bottom: $r('app.string.space_l'),
            })
          }
          .constraintSize({ maxWidth: 480 })
          .margin({
            top: $r('app.string.space_m'),
          })
        }
        .layoutWeight(1)
        .padding({
          left: $r('app.string.space_l'),
          right: $r('app.string.space_l'),
          bottom: $r('app.string.space_l'),
        })

        if (this.openSheet) {
          this.doubleCheckDialog()
        }
      }
      .height($r('app.string.size_percent_full'))
      .width($r('app.string.size_percent_full'))
    }
  }

  @Builder
  doubleCheckDialog() {
    Column() {
      Column() {
        Text(`${$r('app.string.privacy_need_agree_prefix')}${this.appName}`)
          .fontWeight(FontWeight.Bold)
          .fontSize(20)
          .margin({ top: $r('app.string.space_l') })
        this.confirmContentBuilder()
        Row({ space: 16 }) {
          Button($r('app.string.action_exit_app'))
            .fontColor(this.themeColor)
            .backgroundColor($r('app.color.color_bg_surface_secondary'))
            .height(40)
            .layoutWeight(1)
            .onClick(() => {
              try {
                this.getUIContext().getHostContext()?.getApplicationContext().killAllProcesses();
              } catch (err) {
                Logger.error(TAG, 'kill application failed. error:' + JSON.stringify(err))
              }

            })
          Button($r('app.string.action_agree_and_continue'))
            .height(40)
            .backgroundColor(this.themeColor)
            .layoutWeight(1)
            .onClick(() => {
              this.openSheet = false;
              PreferenceUtils.getInstance().put(AGREE_PRIVACY_KEY, true);
              this.handleConfirm?.()
            })
        }
        .padding({
          top: $r('app.string.space_l'),
          bottom: $r('app.string.space_l'),
        })
      }
      .padding($r('app.string.space_m'))
      .backgroundColor($r('app.color.color_bg_card'))
      .borderRadius($r('app.string.border_radius_32'))
    }
    .height($r('app.string.size_percent_full'))
    .width($r('app.string.size_percent_full'))
    .backgroundColor($r('app.color.color_mask_50'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .padding({
      left: $r('app.string.space_l'),
      right: $r('app.string.space_l'),
    })
    .justifyContent(FlexAlign.Center)

  }

  @Builder
  confirmContentBuilder() {
    Column() {
      Text() {
        Span(this.privacySummary)
          .fontColor($r('app.color.color_text_secondary'))
        Span(this.privacyLinkDesc)
          .fontColor(this.themeColor)
          .onClick(() => {
            this.stack.pushPath({ name: PrivacyAgreementRouterMap.PRIVACY_PREVIEW, param: this.privacyLink })
          })
        Span($r('app.string.symbol_full_stop_zh'))
          .fontColor($r('app.color.color_text_secondary'))
      }
      .fontSize($r('sys.float.Caption_M'))
      .margin({
        top: $r('app.string.space_l'),
        bottom: $r('app.string.space_s'),
      })

      Text($r('app.string.privacy_agree_tip'))
        .fontSize($r('sys.float.Caption_M'))
        .fontColor($r('app.color.color_text_secondary'))
    }
    .width('100%')
    .constraintSize({ maxWidth: 480 })
    .alignItems(HorizontalAlign.Start)
  }
}