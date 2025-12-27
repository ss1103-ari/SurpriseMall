import { loginComponentManager } from '@kit.AccountKit';
import { promptAction } from '@kit.ArkUI';
import { iData, RouterMap, routerStack, resolveResourceToString, LanguageManager, LanguageType } from 'lib_foundation';
import { IPrivacyText } from '../models/IPrivacyText';
import { IColor } from '../commons/CommonConst';
import { CommonConfirmDialog } from 'module_ui_base';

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

@ComponentV2
export struct OtherLoginPage {
  @Event
  public onFinish: () => void = () => {
  };
  @Local
  private isAccepted: boolean = false;
  @Local
  private isFinish: boolean = false;
  @Local
  private verifyCodeTime: number = 0;
  @Local
  private phone: string = '';
  @Local
  private smsCode: string = '';
  private privacyTexts: IPrivacyText[] = [
    {
      text: $r('app.string.login_privacy_prefix'),
      type: loginComponentManager.TextType.PLAIN_TEXT,
    },
    {
      text: $r('app.string.login_user_agreement_title'),
      type: loginComponentManager.TextType.RICH_TEXT,
      extraParams: {
        'label': resolveResourceToString($r('app.string.login_user_agreement_label')),
        'url': localizedHtml('user-agreement', true),
      },
    },
    {
      text: $r('app.string.login_privacy_conjunction'),
      type: loginComponentManager.TextType.PLAIN_TEXT,
    },
    {
      text: $r('app.string.login_privacy_policy_title'),
      type: loginComponentManager.TextType.RICH_TEXT,
      extraParams: {
        'label': resolveResourceToString($r('app.string.login_privacy_policy_label')),
        'url': localizedHtml('privacy-policy', true),
      },
    },
  ];

  public aboutToDisappear(): void {
    if (!this.isFinish) {
      this.onFinish();
    }
  }

  public build(): void {
    NavDestination() {
      Column() {
        Scroll() {
          Column() {
            Column() {
              Image($r('app.media.login_logo'))
                .width(72)
                .height(72)
                .draggable(false)
                .objectFit(ImageFit.Contain)
                .margin({ top: 62 })
              TextInput({ text: this.phone, placeholder: $r('app.string.login_phone_placeholder') })
                .height(40)
                .width('100%')
                .type(InputType.Number)
                .placeholderColor($r('app.color.color_text_secondary'))
                .caretColor(IColor.THEME_PRIMARY)
                .maxLength(11)
                .fontColor(IColor.BLACK_TRANSPARENT_90)
                .borderRadius($r('sys.float.corner_radius_level10'))
                .borderWidth(1)
                .borderColor(IColor.BLACK_TRANSPARENT_20)
                .padding({
                  top: 0,
                  bottom: 0,
                  left: 20,
                  right: 20,
                })
                .maxLines(1)
                .backgroundColor(IColor.WHITE)
                .onChange((value: string) => this.phone = value)
                .margin({ top: 62 })
              Row() {
                TextInput({ text: this.smsCode, placeholder: $r('app.string.login_sms_code_placeholder') })
                  .layoutWeight(1)
                  .type(InputType.Number)
                  .placeholderColor($r('app.color.color_text_secondary'))
                  .caretColor(IColor.THEME_PRIMARY)
                  .maxLength(6)
                  .borderRadius(0)
                  .fontColor(IColor.BLACK_TRANSPARENT_90)
                  .fontSize(16)
                  .padding(0)
                  .maxLines(1)
                  .backgroundColor(IColor.WHITE)
                  .onChange((value: string) => this.smsCode = value)
                if (this.verifyCodeTime === 0) {
                  Text($r('app.string.login_get_sms_code'))
                    .fontSize(16)
                    .fontColor(IColor.THEME_PRIMARY)
                    .onClick(() => this.getVerifyCode())
                } else {
                  Text(`${this.verifyCodeTime}${$r('app.string.login_sms_code_resend_suffix')}`)
                    .fontSize(16)
                    .fontColor(IColor.BLACK_TRANSPARENT_40)
                }
              }
              .width('100%')
              .height(40)
              .alignItems(VerticalAlign.Center)
              .borderRadius(20)
              .borderWidth(1)
              .borderColor(IColor.BLACK_TRANSPARENT_20)
              .padding({ left: 20, right: 20 })
              .margin({ top: 12 })

              Button($r('app.string.login_action_login'))
                .width('100%')
                .height(40)
                .backgroundColor(IColor.THEME_PRIMARY)
                .margin({ top: 36 })
                .onClick(() => this.onMockLogin())

              Text($r('app.string.login_other_methods'))
                .fontSize(14)
                .fontColor(IColor.BLACK_TRANSPARENT_40)
                .margin({ top: 36 })
              Image($r('app.media.huawei_logo'))
                .width(40)
                .height(40)
                .draggable(false)
                .borderRadius(40)
                .objectFit(ImageFit.Cover)
                .margin({ top: 24 })
                .onClick(() => {
                  this.isFinish = true;
                  routerStack.replacePathByName(RouterMap.USER_LOGIN, this.onFinish);
                })
              Text($r('app.string.login_huawei_quick_login'))
                .fontSize(14)
                .fontColor(IColor.BLACK_TRANSPARENT_40)
                .margin({ top: 12 })
            }
            .width('100%')
            .constraintSize({ maxWidth: 360 })
            .alignItems(HorizontalAlign.Center)
            .justifyContent(FlexAlign.Start)

            Row() {
              Checkbox()
                .width(20)
                .height(20)
                .shape(CheckBoxShape.CIRCLE)
                .select(this.isAccepted)
                .selectedColor(IColor.THEME_PRIMARY)
                .margin({
                  left: 0,
                  right: 14,
                  top: 0,
                  bottom: 0,
                })
                .onChange((value: boolean) => this.isAccepted = value)
              Text() {
                ForEach(this.privacyTexts, (text: IPrivacyText) => {
                  if (text.type === loginComponentManager.TextType.PLAIN_TEXT && text.text) {
                    Span(text.text)
                      .fontColor(IColor.BLACK_TRANSPARENT_60)
                  } else if (text?.type === loginComponentManager.TextType.RICH_TEXT && text.text) {
                    Span(text.text)
                      .fontColor(IColor.LINK)
                      .fontWeight(600)
                      .onClick(() => {
                        if (text.extraParams) {
                          routerStack.pushPathByName(RouterMap.SETTING_AGREEMENT, text.extraParams);
                        }
                      })
                  }
                }, (item: IPrivacyText, index: number) => index + '__' + JSON.stringify(item))
              }
              .layoutWeight(1)
              .fontSize(12)
            }
            .alignItems(VerticalAlign.Center)
            .constraintSize({ minHeight: 56, maxWidth: 360 })
          }
          .width('100%')
          .constraintSize({ minHeight: '100%' })
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(HorizontalAlign.Center)
          .padding({ left: 16, right: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .backgroundColor($r('app.color.color_bg_page'))
    }
    .onReady((ctx: NavDestinationContext) => {
      if (ctx.pathInfo.param) {
        this.onFinish = ctx.pathInfo.param as () => void;
      }
    })
  }

  private getVerifyCode(): void {
    if (this.verifyCodeTime > 0) {
      return;
    }

    CommonConfirmDialog.show({
      content: $r('app.string.login_sms_code_mock_tip'),
      confirm: () => {
        this.verifyCodeTime = 60;
        const timerId: number = setInterval(() => {
          this.verifyCodeTime--;
          if (this.verifyCodeTime <= 0) {
            clearInterval(timerId);
          }
        }, 1000);
      },
    })
  }

  private onMockLogin(): void {
    if (!this.verify()) {
      return;
    }
    iData.global.isLogin = true;
    iData.global.userInfo.reset();
    iData.global.userInfo.nickname = '华为用户';
    iData.global.userInfo.anonymousPhone = '123******00';
    iData.global.userInfo.phone = '12345678900';
    iData.global.userInfo.avatar = '';
  promptAction.showToast({ message: $r('app.string.login_toast_mock_success') });
    this.onFinish();
    this.isFinish = true;
    routerStack.pop();
  }

  private verify(): boolean {
    if (!this.isAccepted) {
      promptAction.showToast({ message: $r('app.string.login_toast_need_accept_privacy') });
      return false;
    }
    if (!this.phone || !this.smsCode) {
      promptAction.showToast({ message: $r('app.string.login_toast_phone_or_code_empty') });
      return false;
    }
    if (!/^\d{6}$/.test(this.smsCode)) {
      promptAction.showToast({ message: $r('app.string.login_toast_sms_code_invalid') });
      return false;
    }
    if (!/^1[3-9]\d{9}$/.test(this.phone)) {
      promptAction.showToast({ message: $r('app.string.login_toast_phone_invalid') });
      return false;
    }
    return true;
  }
}

@Builder
export function buildOtherLoginPage() {
  OtherLoginPage()
}
