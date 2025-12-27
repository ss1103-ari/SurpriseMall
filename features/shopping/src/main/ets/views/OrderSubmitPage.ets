import { routerStack, Style } from 'lib_foundation';
import type { ResourceStr } from 'lib_foundation';
import { ShippingOption } from '../commons/Enums';
import { OrderSubmitVM } from '../viewmodel/OrderSubmitVM';
import { ShippingInfoButton } from '../components/ShippingInfoButton';
import { AddressManage } from 'module_address_manage';
import { OrderItemCard } from '../components/OrderItemCard';
import { Coupons } from 'module_coupons';
import { PopupSheet } from 'module_shopping_cart';
import { NavTitleBar } from 'lib_widget';
import { OrderSkuItem, PreOrderInfoReq } from 'lib_network';

@Builder
export function buildOrderSubmitPage() {
  OrderSubmitPage()
}

@ComponentV2
export struct OrderSubmitPage {
  vm: OrderSubmitVM = new OrderSubmitVM();
  @Local
  showPriceDetail: boolean = false;
  @Local
  popupMaskHeight: Length = '';
  @Local
  showRemarkSheet: boolean = false;

  build() {
    NavDestination() {
      NavTitleBar({
        title: $r('app.string.page_order_submit_title'),
        titleColor: $r('app.color.color_text_on_primary'),
      })

      Scroll() {
        Column() {
          if (this.vm.isLoading) {
            LoadingProgress().width(32).height(32);
          } else {
            this.shippingInfoBuilder();
            this.productInfoBuilder();
            this.paymentBuilder()
          }
        }
      }
      .align(Alignment.Top)
      .edgeEffect(EdgeEffect.Spring)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .padding(16);

      PopupSheet({
        visible: this.showPriceDetail!!,
        cornerRadius: 12,
        maskHeight: this.popupMaskHeight,
        customContentBuilder: () => {
          this.priceDetailPopupBuilder();
        },
        title: $r('app.string.sheet_amount_detail_title'),
      })
        .backgroundColor($r('app.color.color_bg_card'))
        .onAreaChange((_ov, nv) => {
          if (nv.globalPosition.y) {
            this.popupMaskHeight = nv.globalPosition.y;
          }
        });

      this.bottomButtonBuilder();
    }
    .onReady((context) => {
      const params = context.pathInfo.param as PreOrderInfoReq | undefined;
      if (params) {
        this.vm.initData(params);
      }
    })
    .hideTitleBar(true)
    .linearGradient({
      colors: [
        [$r('app.color.color_order_submit_gradient_0'), 0.1],
        [$r('app.color.color_order_submit_gradient_1'), 0.5],
      ],
    });
  }

  @Builder
  shippingInfoBuilder() {
    Column() {
      ShippingInfoButton({
        onShippingIndexChange: (index) => {
          this.vm.shippingIndex = index;
        },
      })
        .margin({ bottom: 16 });
      if (this.vm.shippingIndex === ShippingOption.EXPRESS) {
        AddressManage({
          navPathStack: routerStack,
          isSelectMode: true,
          onSelect: (data) => {
            this.vm.customerAddress = data.province + data.city + data.district + data.street + data.detail;
            this.vm.customerName = data.name;
            this.vm.customerPhone = data.phone;
            this.vm.city = data.city;
            this.vm.getPosition = {
              latitude: data.latitude,
              longitude: data.longitude,
            }
          },
        }) {
          Row() {
            Image($r('app.media.ic_address'))
              .width(24)
              .margin({ right: 16 });
            Row() {
              Column() {
                Text(this.vm.customerAddress).addressInfoStyle();
                Text(this.vm.customerName + ' ' + this.vm.customerPhone).customerLabelStyle();
              }
              .layoutWeight(1)
              .margin({ right: 16 })
              .alignItems(HorizontalAlign.Start);

              Image($r('sys.media.ohos_ic_public_arrow_right')).arrowStyle();
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.SpaceBetween);
          };
        };
      } else if (this.vm.shippingIndex === ShippingOption.SELF_PICK_UP) {
        Row() {
          Image($r('app.media.shop'))
            .width(24)
            .margin({ right: 16 });
          Column() {
            Text(this.vm.SHOP_ADDRESS).addressInfoStyle();
            Text() {
              Span($r('app.string.label_reserved_phone'));
              Span($r('app.string.symbol_space')).letterSpacing(2);
              Span(this.vm.SHOP_PHONE).fontColor($r('app.color.color_brand_secondary'));
            }.customerLabelStyle();
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start);
        };
      }
    }.containerStyle();
  }

  @Builder
  productInfoBuilder() {
    Column() {
      List() {
        ForEach(this.vm.skuList, (item: OrderSkuItem) => {
          ListItem() {
            OrderItemCard({
              sku: item,
            });
          };
        }, (item: OrderSkuItem, index: number) => index + '__' + item.skuCode);
      };

      this.infoItemBuilder({
        label: $r('app.string.label_delivery_service'),
        content: this.vm.ShippingLabel,
      });
      this.infoItemBuilder({
        label: $r('app.string.label_coupon'),
        content: '-¥' + this.vm.discountPrice,
        contentColor: $r('app.color.color_brand_secondary'),
        callback: () => {
          Coupons.select({
            totalMoney: this.vm.totalPrice,
            selectId: this.vm.discountId,
            confirm: (data) => {
              this.vm.discountPrice = Number(data.reduce.toFixed(2));
            },
          });
        },
      });
      this.infoItemBuilder({
        label: $r('app.string.label_order_total_amount'),
        content: '¥' + this.vm.finalPrice,
      });
      this.infoItemBuilder({
        label: $r('app.string.label_remark'),
        content: this.vm.remark,
        callback: () => {
          this.showRemarkSheet = true;
        },
      });
    }
    .containerStyle()
    .bindSheet($$this.showRemarkSheet, this.remarkEditSheet(), {
      height: 400,
      title: { title: $r('app.string.sheet_order_remark_title') },
      backgroundColor: $r('app.color.color_bg_page'),
      onWillDismiss: (action) => {
        this.vm.remarkCache = '';
        action.dismiss();
      },
    });
  }

  @Builder
  paymentBuilder() {
    Row() {
      Text($r('app.string.payment_huawei_pay')).formContentStyle().fontSize(16)
      Blank()
      Radio({ value: 'huawei_pay', group: 'payment' })
        .checked(true)
        .radioStyle({ checkedBackgroundColor: $r('app.color.color_brand_secondary') })
    }
    .containerStyle();
  }

  @Builder
  bottomButtonBuilder() {
    Column() {
      Row() {
        Column() {
          Row() {
            Text($r('app.string.label_total_count_prefix'))
              .fontSize(12)
              .fontColor($r('app.color.color_text_tertiary'));
            Text(this.vm.totalProductCount.toString())
              .fontSize(14)
              .fontColor($r('app.color.color_brand_secondary'))
              .fontWeight(FontWeight.Medium)
              .margin({ left: 2, right: 2 });
            Text($r('app.string.label_total_count_suffix'))
              .fontSize(12)
              .fontColor($r('app.color.color_text_tertiary'));
          }
          .margin({ bottom: 4 });
          
          Text() {
            Span($r('app.string.label_total_inline'))
              .fontSize(13)
              .fontColor($r('app.color.color_text_primary'));
            Span($r('app.string.symbol_yuan'))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.color_brand_secondary'));
            Span(this.vm.finalPrice.toString())
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.color_brand_secondary'));
          };

          Row() {
            Text($r('app.string.action_view_detail'))
              .fontColor($r('app.color.color_brand_secondary'))
              .fontSize(12);
            Image($r('sys.media.ohos_ic_public_arrow_up'))
              .width(14)
              .height(14)
              .fillColor($r('app.color.color_brand_secondary'))
              .margin({ left: 4 });
          }
          .margin({ top: 4 })
          .onClick(() => {
            this.showPriceDetail = !this.showPriceDetail;
          });
        }
        .alignItems(HorizontalAlign.Start);
        
        Blank();

        Button($r('app.string.action_submit_order'))
          .width(140)
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .backgroundColor($r('app.color.color_brand_secondary'))
          .borderRadius(24)
          .shadow({ radius: 16, color: $r('app.color.color_success_bg'), offsetX: 0, offsetY: 4 })
          .onClick(() => {
            this.vm.onSubmit();
          });
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .backgroundColor($r('app.color.color_bg_card'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .padding({
      top: 12,
      bottom: 12,
      left: 16,
      right: 16,
    })
    .shadow({ radius: 16, color: $r('app.color.color_overlay_08'), offsetX: 0, offsetY: -2 });
  }

  @Builder
  infoItemBuilder($$: InfoBuilderParam) {
    Row() {
      Text($$.label)
        .fontColor($r('app.color.color_text_tertiary'))
        .fontSize(14)
        .fontWeight(FontWeight.Medium)

      Blank().constraintSize({ minWidth: 48 })

      Text($$.content)
        .formContentStyle($$.contentColor)
        .layoutWeight(1)
        .textAlign(TextAlign.End)
      if ($$.callback) {
        Image($r('sys.media.ohos_ic_public_arrow_right'))
          .arrowStyle()
          .onClick(() => {
            $$.callback?.();
          });
      }
    }
    .alignItems(VerticalAlign.Center)
    .width('100%')
    .padding({ top: 14, bottom: 14 })
    .border({ width: { bottom: 1 }, color: $r('app.color.color_divider') });
  }

  @Builder
  priceDetailPopupBuilder() {
    Column({ space: 14 }) {
      this.PopupContentItem($r('app.string.label_goods_amount'), this.vm.totalDashPrice);
      if (this.vm.totalPrice < this.vm.totalDashPrice) {
        this.PopupContentItem($r('app.string.label_promo_discount'), this.vm.totalDashPrice - this.vm.totalPrice, true);
      }
      if (this.vm.discountPrice) {
        this.PopupContentItem($r('app.string.label_coupon'), this.vm.discountPrice, true);
      }
      Row() {
        Text($r('app.string.label_total'))
          .fontColor($r('app.color.color_text_primary'))
          .fontWeight(FontWeight.Medium);

        Text() {
          Span($r('app.string.symbol_yuan')).fontSize(12);
          Span(this.vm.finalPrice.toString());
        }
        .fontColor($r('app.color.color_brand_secondary'))
        .fontWeight(FontWeight.Medium);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.color_bg_card'));
  }

  @Builder
  PopupContentItem(label: ResourceStr, value: number, isDiscount: boolean = false) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.color_text_tertiary'))
        .fontWeight(FontWeight.Regular);

      Text() {
        if (isDiscount) {
          Span($r('app.string.symbol_minus'))
        }
        Span($r('app.string.symbol_yuan'))
        Span(value.toString())
      }
      .fontSize(14)
      .fontColor($r('app.color.color_text_primary'))
      .fontWeight(FontWeight.Medium);
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween);
  }

  @Builder
  remarkEditSheet() {
    Column() {
      Scroll() {
        Column() {
          TextArea({ text: this.vm.remark, placeholder: $r('app.string.remark_placeholder') })
            .width('100%')
            .height(120)
            .caretColor($r('app.color.color_brand_secondary'))
            .fontColor($r('app.color.color_text_primary'))
            .fontSize(Style.FONT_SIZE_14)
            .placeholderFont({ size: Style.FONT_SIZE_14 })
            .maxLength(100)
            .showCounter(true)
            .barState(BarState.Off)
            .enterKeyType(EnterKeyType.Done)
            .onChange((value: string) => {
              this.vm.remarkCache = value;
            })
            .borderRadius(12)
            .backgroundColor($r('app.color.background_color_grey_light'));
        }
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .edgeEffect(EdgeEffect.Spring)
      .scrollBar(BarState.Off)

      Button($r('app.string.action_confirm'))
        .width('100%')
        .height(40)
        .margin({ bottom: $r('app.string.space_m') })
        .backgroundColor($r('app.color.color_brand_secondary'))
        .onClick(() => {
          this.vm.remark = this.vm.remarkCache;
          this.showRemarkSheet = false;
        });
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.color_bg_page'));
  }
}

@Extend(Image)
function arrowStyle() {
  .height(20)
  .width(20)
  .fillColor(Style.ICON_COLOR_GREY);
}

@Styles
function containerStyle() {
  .backgroundColor($r('app.color.color_bg_card'))
  .padding(16)
  .borderRadius(16)
  .width('100%')
  .margin({ bottom: 12 })
  .shadow({ radius: 12, color: $r('app.color.color_overlay_04'), offsetX: 0, offsetY: 2 });
}

@Extend(Text)
function addressInfoStyle() {
  .fontColor(Style.FONT_COLOR_LEVEL1)
  .fontWeight(FontWeight.Medium)
  .maxLines(1)
  .textOverflow({ overflow: TextOverflow.Ellipsis })
  .margin({ bottom: 2 });
}

@Extend(Text)
function customerLabelStyle() {
  .fontColor(Style.FONT_COLOR_LEVEL3)
  .fontSize(Style.FONT_SIZE_14)
  .maxLines(1)
  .textOverflow({ overflow: TextOverflow.Ellipsis });
}

@Extend(Text)
function formContentStyle(color?: ResourceColor) {
  .fontColor(color ? color : Style.FONT_COLOR_LEVEL1)
  .fontSize(Style.FONT_SIZE_14)
  .fontWeight(FontWeight.Medium)
  .lineHeight(20)
}

class InfoBuilderParam {
  label: ResourceStr = '';
  content: ResourceStr = '';
  contentColor?: ResourceColor;
  callback?: () => void;
}