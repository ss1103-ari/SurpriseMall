import { Context } from '../common/Context';
import { TitleBar } from '../common/TitleBar';
import { buildLoadingMask } from '../common/CommonBuilders';
import { parseAddressByText } from '../common/AddressManageUtil';
import { ParsedAddressDTO } from '../model/ParsedAddressDTO';
import { AddressDTO } from '../model/AddressDTO';
import { AddressVM } from '../viewmodel/AddressVM';
import { Config, IColor, IFontSize, IStyle, Operation, ShippingAddressErrorCode } from '../common/CommonConst';
import { resolveResourceToString } from 'lib_foundation'

import shippingAddress from '@hms.core.account.shippingAddress';
import pasteboard from '@ohos.pasteboard';
import i18n from '@ohos.i18n';
import { PromptAction, MeasureUtils } from '@ohos.arkui.UIContext';
import { sceneMap } from '@kit.MapKit';
import { BusinessError } from '@ohos.base';
import { CommonConfirmDialog } from 'module_ui_base';

@ComponentV2
struct AddressEditPage {
  @Param
  public ctx: Context = new Context();
  @Local
  private address: AddressVM = new AddressVM();
  @Local
  private clipboardText: string = '';
  @Local
  private isSelectingDistrict: boolean = false;
  @Local
  private isSelectingAddress: boolean = false;
  @Local
  private isResolvingClipboardText: boolean = false;
  @Local
  private hasChange: boolean = false;

  @Monitor('clipboardText','address.name','address.phone','address.province','address.city','address.district','address.street','address.detail')
  handleEdit() {
    this.hasChange = true
  }

  @Computed
  private get isFocusable(): boolean {
    return !this.isSelectingDistrict && !this.isSelectingAddress;
  }

  @Computed
  private get showLoadingMask(): boolean {
    return this.ctx.addressMgr.isLoading ||
    this.isSelectingDistrict ||
    this.isSelectingAddress ||
    this.isResolvingClipboardText;
  }

  private promptAction: PromptAction = this.getUIContext().getPromptAction();
  private systemPasteboard: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
  private formatNational: i18n.PhoneNumberFormat = new i18n.PhoneNumberFormat('CN', { type: 'NATIONAL' });
  private measure: MeasureUtils = this.getUIContext().getMeasureUtils();

  public aboutToAppear(): void {
    if (this.ctx.operation === Operation.EDIT && this.ctx.editingAddressDTO) {
      this.address.assignFromDTO(this.ctx.editingAddressDTO);
    }
  }

  public build(): void {
    NavDestination() {
      Column() {
        Stack() {
          this.buildMainContent();
          if (this.showLoadingMask) {
            buildLoadingMask(this.ctx.addressMgr.isLoading || this.isResolvingClipboardText);
          }
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.color_bg_page'))
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
    }
    .title(this.ctx.operation === Operation.EDIT ? $r('app.string.page_address_edit_title_edit') : $r('app.string.page_address_edit_title_create'))
    .onBackPressed(() => {
      if (this.hasChange) {
        CommonConfirmDialog.show({
          content: $r('app.string.address_edit_confirm_discard'),
          confirm: () => {
            this.ctx.navPathStack.pop()
          },
        })
        return true
      }
      return false
    })
  }

  @Builder
  private buildMainContent(): void {
    Column() {
      Scroll() {
        Column() {
          // 收货人 & 手机号码
          Column() {
            Row() {
              Text($r('app.string.address_field_receiver'))
                .width(56)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .textAlign(TextAlign.Start)
                .margin({ right: 24 })
              TextInput({ text: this.address.name, placeholder: $r('app.string.address_placeholder_receiver') })
                .layoutWeight(1)
                .placeholderColor($r('app.color.color_text_secondary'))
                .caretColor($r('app.color.color_brand_primary'))
                .maxLength(25)
                .fontColor($r('app.color.color_text_primary'))
                .fontSize(14)
                .placeholderFont({ size: 14 })
                .borderRadius(0)
                .padding(0)
                .maxLines(1)
                .backgroundColor($r('app.color.color_bg_card'))
                .onChange((value: string) => this.address.name = value)
                .focusable(this.isFocusable)
            }
            .width('100%')
            .height(48)
            .alignItems(VerticalAlign.Center)

            Divider()
              .height(IStyle.DIVIDER_HEIGHT)
              .backgroundColor($r('app.color.color_divider'))
            Row() {
              Text($r('app.string.address_field_phone'))
                .width(56)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .textAlign(TextAlign.Start)
                .margin({ right: 24 })
              TextInput({ text: this.address.phone, placeholder: $r('app.string.address_placeholder_phone') })
                .layoutWeight(1)
                .type(InputType.PhoneNumber)
                .placeholderColor($r('app.color.color_text_secondary'))
                .caretColor($r('app.color.color_brand_primary'))
                .maxLength(11)
                .fontColor($r('app.color.color_text_primary'))
                .fontSize(14)
                .placeholderFont({ size: 14 })
                .borderRadius(0)
                .padding(0)
                .maxLines(1)
                .backgroundColor($r('app.color.color_bg_card'))
                .onChange((value: string) => this.address.phone = value)
                .focusable(this.isFocusable)
            }
            .width('100%')
            .height(48)
            .alignItems(VerticalAlign.Center)
          }
          .width('100%')
          .backgroundColor($r('app.color.color_bg_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })

          // 所在区域 & 详细地址
          Column() {
            Row() {
              Text($r('app.string.address_field_region'))
                .width(56)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .textAlign(TextAlign.Start)
                .margin({ right: 24 })
              TextInput({ text: this.address.region, placeholder: $r('app.string.address_placeholder_region') })
                .layoutWeight(1)
                .placeholderColor($r('app.color.color_text_secondary'))
                .placeholderFont({ size: 14 })
                .caretColor($r('app.color.color_brand_primary'))
                .fontColor($r('app.color.color_text_primary'))
                .fontSize(14)
                .borderRadius(0)
                .padding(0)
                .maxLines(1)
                .backgroundColor($r('app.color.color_bg_card'))
                .onChange((value: string) => {
                  this.address.province = value;
                  this.address.city = '';
                  this.address.district = '';
                  this.address.street = '';
                })
                .focusable(this.isFocusable)
            }
            .width('100%')
            .height(48)
            .alignItems(VerticalAlign.Center)

            Divider()
              .height(IStyle.DIVIDER_HEIGHT)
              .backgroundColor($r('app.color.color_divider'))
            Row() {
              Text($r('app.string.address_field_detail'))
                .width(56)
                .height(48)
                .fontSize(14)
                .fontColor($r('app.color.color_text_secondary'))
                .textAlign(TextAlign.Start)
                .margin({ right: 24 })
              TextArea({ text: this.address.detail, placeholder: $r('app.string.address_placeholder_detail') })
                .selectedBackgroundColor($r('app.color.color_brand_primary'))
                .layoutWeight(1)
                .placeholderColor($r('app.color.color_text_secondary'))
                .placeholderFont({ size: 14 })
                .caretColor($r('app.color.color_brand_primary'))
                .fontColor($r('app.color.color_text_primary'))
                .fontSize(14)
                .maxLength(60)
                .showCounter(true, { thresholdPercentage: 50, highlightBorder: false })
                .barState(BarState.Off)
                .onChange((value: string) => this.address.detail = value)
                .borderRadius(0)
                .padding({
                  top: (48 - this.measureTextHeight(resolveResourceToString($r('app.string.address_field_detail')), 14)) / 2,
                  bottom: 12,
                  left: 0,
                  right: 0,
                })
                .backgroundColor($r('app.color.color_bg_card'))
                .height(80)
                .focusable(this.isFocusable)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          }
          .width('100%')
          .backgroundColor($r('app.color.color_bg_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .margin({ top: IStyle.CARD_GAP })

          // 设为默认地址
          Row() {
            Text($r('app.string.address_action_set_default'))
              .fontSize(14)
              .fontColor($r('app.color.color_text_secondary'))
            Toggle({ type: ToggleType.Switch, isOn: this.address.isDefault })
              .selectedColor($r('app.color.color_brand_secondary'))
              .onChange((isOn: boolean) => {
                this.address.isDefault = isOn;
              })
          }
          .width('100%')
          .height(48)
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.SpaceBetween)
          .backgroundColor($r('app.color.color_bg_card'))
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .margin({ top: IStyle.CARD_GAP })
        }
        .width('100%')
        .constraintSize({ minHeight: '100%' })
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Start)
        .padding(IStyle.CARD_GAP)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Auto)
      .edgeEffect(EdgeEffect.None)

      this.buildSaveButton();
    }
    .height('100%')
  }

  @Builder
  private buildSaveButton(): void {
    Column() {
      Row() {
        Button($r('app.string.action_save'))
          .width('80%')
          .height(40)
          .fontWeight(500)
          .backgroundColor($r('app.color.color_brand_secondary'))
          .onClick(() => {
            if (this.verify()) {
              const address: AddressDTO = this.address.toDTO();
              this.ctx.operation === Operation.CREATE ?
                this.ctx.addressMgr.create(address, () => this.ctx.navPathStack.pop()) :
                this.ctx.addressMgr.update(address, () => this.ctx.navPathStack.pop());
            }
          })
      }
      .width('100%')
      .height(52)
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
    }
    .backgroundColor($r('app.color.color_bg_card'))
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
  }

  private handleSelectDistrict(): void {
    if (this.isSelectingDistrict || this.isSelectingAddress) {
      return;
    }
    this.isSelectingDistrict = true;
    this.getUIContext().getFocusController().clearFocus();
    const options: sceneMap.DistrictSelectOptions = {
      countryCode: 'CN',
      language: 'zh',
      cancelCallback: () => this.isSelectingDistrict = false,
    };
    sceneMap.selectDistrict(this.getUIContext().getHostContext(), options)
      .then((result: sceneMap.DistrictSelectResult) => {
        this.address.clearRegion();
        for (let district of result.districts) {
          switch (district.adminLevel) {
            case 'COUNTRY':
              this.address.countryCode = district.countryCode ?? '';
              this.address.country = district.name ?? '';
              break;
            case 'ADMINISTRATIVE_AREA_LEVEL_1':
              this.address.province = district.name ?? '';
              break;
            case 'ADMINISTRATIVE_AREA_LEVEL_2':
              this.address.city = district.name ?? '';
              break;
            case 'ADMINISTRATIVE_AREA_LEVEL_3':
              this.address.district = district.name ?? '';
              break;
            case 'ADMINISTRATIVE_AREA_LEVEL_4':
              this.address.street = district.name ?? '';
              this.address.latitude = district.location?.latitude ?? this.address.latitude;
              this.address.longitude = district.location?.longitude ?? this.address.longitude;
              break;
          }
        }
      })
      .catch((e: BusinessError<void>) => this.showErrorToast(e))
      .finally(() => this.isSelectingDistrict = false);
  }

  private handleSelectAddress(): void {
    if (this.isSelectingDistrict || this.isSelectingAddress) {
      return;
    }
    this.isSelectingAddress = true;
    this.getUIContext().getFocusController().clearFocus();
    shippingAddress.chooseAddress(this.getUIContext().getHostContext())
      .then((info: shippingAddress.AddressInfo) => {
        // 根据官方文档，当前收货地址仅支持中国境内
        this.address.countryCode = 'CN';
        this.address.country = resolveResourceToString($r('app.string.country_china'));
        this.address.name = info.userName;
        this.address.phone = this.formatNational.format(info.mobileNumber).replace(/\s+/g, '');
        this.address.detail = info.detailedAddress ?? '';
        this.address.province = info.provinceName;
        this.address.city = info.cityName;
        this.address.district = info.districtName;
        this.address.street = info.streetName ?? '';
        this.promptAction.showToast({ message: resolveResourceToString($r('app.string.address_toast_get_huawei_success')) });
      })
      .catch((e: BusinessError<void>) => {
        // 用户未完成操作就退出了地址管理服务
        if (e.code === ShippingAddressErrorCode.USER_CANCELED) {
          return;
        }
        this.showErrorToast(e)
      })
      .finally(() => this.isSelectingAddress = false);
  }

  private async handlePasteButtonOnClickResult(result: PasteButtonOnClickResult): Promise<void> {
    try {
      if (!this.isResolvingClipboardText && this.systemPasteboard.hasDataSync()) {
        const data: pasteboard.PasteData = this.systemPasteboard.getDataSync();
        const text: string | undefined = data.getPrimaryText()?.slice(0, Config.ADDRESS_PARSE_TEXT_CHAR_LIMIT);
        if (text) {
          this.clipboardText = text;
        } else if (result !== PasteButtonOnClickResult.SUCCESS) {
          this.getUIContext().getFocusController().clearFocus();
          this.showErrorToast(resolveResourceToString($r('app.string.toast_clipboard_permission_failed')));
        }
      }
    } catch (e) {
      this.showErrorToast(e);
    }
  }

  private handleResolvingClipboardText(): void {
    if (!this.clipboardText || this.isResolvingClipboardText) {
      return;
    }
    this.isResolvingClipboardText = true;
    this.getUIContext().getFocusController().clearFocus();
    parseAddressByText(this.clipboardText)
      .then((result: ParsedAddressDTO) => {
        let isSuccess: boolean = false;
        if (result.name) {
          this.address.name = result.name;
          isSuccess = true;
        }
        if (result.phone) {
          this.address.phone = result.phone;
          isSuccess = true;
        }
        if (result.hasCompleteLocation()) {
          this.address.countryCode = result.countryCode;
          this.address.country = result.country;
          this.address.province = result.province;
          this.address.city = result.city;
          this.address.district = result.district;
          this.address.street = result.street;
          this.address.detail = result.detail;
          isSuccess = true;
        }
        this.promptAction.showToast({ message: isSuccess ? resolveResourceToString($r('app.string.toast_parse_success')) : resolveResourceToString($r('app.string.toast_parse_failed')) });
      })
      .catch((e: BusinessError<void>) => {
        this.showErrorToast(e);
      })
      .finally(() => this.isResolvingClipboardText = false);
  }

  private showErrorToast(error: BusinessError<void> | string): void {
    if (!Config.IS_DEV) {
      return;
    }
    let message: string = '';
    if (typeof error === 'string') {
      message = 'error: ' + error;
    } else if (!error.code) {
      message = 'error: ' + error.message;
    } else {
      message = `code: ${error.code}, msg: ${error.message}`;
    }
    this.promptAction.showToast({
      message: message,
      backgroundBlurStyle: BlurStyle.NONE,
      backgroundColor: $r('app.color.color_bg_card'),
      textColor: $r('app.color.color_text_primary'),
    });
  }

  private measureTextHeight(text: string, fontSizeVP: number): number {
    const size: SizeOptions = this.measure.measureTextSize({ textContent: text, fontSize: fontSizeVP });
    const heightPX: number = size.height as number;
    return heightPX ? this.getUIContext().px2vp(heightPX) : 0;
  }

  private verify(): boolean {
    if (!this.address.name) {
      this.promptAction.showToast({ message: resolveResourceToString($r('app.string.address_validate_receiver_required')) });
      return false;
    }
    if (!this.address.phone) {
      this.promptAction.showToast({ message: resolveResourceToString($r('app.string.address_validate_phone_required')) });
      return false;
    }
    if (!this.address.region) {
      this.promptAction.showToast({ message: resolveResourceToString($r('app.string.address_validate_region_required')) });
      return false;
    }
    if (!this.address.detail) {
      this.promptAction.showToast({ message: resolveResourceToString($r('app.string.address_validate_detail_required')) });
      return false;
    }
    return true;
  }
}

@Builder
export function buildAddressEditPage(_: string, context: Context) {
  AddressEditPage({ ctx: context })
}
