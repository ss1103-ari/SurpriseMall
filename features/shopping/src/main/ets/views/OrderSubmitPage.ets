import { routerStack, Style } from 'lib_foundation';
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
        title: '确认订单',
        titleColor: $r('app.color.font_color_level1_invert'),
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
        title: '金额明细',
      })
        .backgroundColor(Color.White)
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
      colors: [[0x1A18A999, 0.1], [0x00f1f3f5, 0.5]],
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
              Span('预留电话');
              Span(' ').letterSpacing(2);
              Span(this.vm.SHOP_PHONE).fontColor('#18A999');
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
        label: '配送服务',
        content: this.vm.ShippingLabel,
      });
      this.infoItemBuilder({
        label: '优惠券',
        content: '-¥' + this.vm.discountPrice,
        contentColor: '#18A999',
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
        label: '订单总金额',
        content: '¥' + this.vm.finalPrice,
      });
      this.infoItemBuilder({
        label: '备注',
        content: this.vm.remark,
        callback: () => {
          this.showRemarkSheet = true;
        },
      });
    }
    .containerStyle()
    .bindSheet($$this.showRemarkSheet, this.remarkEditSheet(), {
      height: 400,
      title: { title: '订单备注' },
      backgroundColor: Style.BACKGROUND_COLOR,
      onWillDismiss: (action) => {
        this.vm.remarkCache = '';
        action.dismiss();
      },
    });
  }

  @Builder
  paymentBuilder() {
    Row() {
      Image($r('app.media.ic_huawei_pay'))
        .height(24)
        .borderRadius(8)
        .margin({ right: 12 })

      Text('华为支付').formContentStyle().fontSize(16)
      Blank()
      Radio({ value: '华为支付', group: 'payment' })
        .checked(true)
        .radioStyle({ checkedBackgroundColor: '#18A999' })
    }
    .containerStyle();
  }

  @Builder
  bottomButtonBuilder() {
    Column() {
      Row() {
        Column() {
          Row() {
            Text('共')
              .fontSize(12)
              .fontColor('#666666');
            Text(this.vm.totalProductCount.toString())
              .fontSize(14)
              .fontColor('#18A999')
              .fontWeight(FontWeight.Medium)
              .margin({ left: 2, right: 2 });
            Text('件')
              .fontSize(12)
              .fontColor('#666666');
          }
          .margin({ bottom: 4 });
          
          Text() {
            Span('合计 ')
              .fontSize(13)
              .fontColor('#333333');
            Span('¥')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#18A999');
            Span(this.vm.finalPrice.toString())
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#18A999');
          };

          Row() {
            Text('明细')
              .fontColor('#18A999')
              .fontSize(12);
            Image($r('sys.media.ohos_ic_public_arrow_up'))
              .width(14)
              .height(14)
              .fillColor('#18A999')
              .margin({ left: 4 });
          }
          .margin({ top: 4 })
          .onClick(() => {
            this.showPriceDetail = !this.showPriceDetail;
          });
        }
        .alignItems(HorizontalAlign.Start);
        
        Blank();

        Button('提交订单')
          .width(140)
          .height(48)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .backgroundColor('#18A999')
          .borderRadius(24)
          .shadow({ radius: 16, color: 'rgba(76, 175, 80, 0.3)', offsetX: 0, offsetY: 4 })
          .onClick(() => {
            this.vm.onSubmit();
          });
      }
      .width('100%')
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .padding({
      top: 12,
      bottom: 12,
      left: 16,
      right: 16,
    })
    .shadow({ radius: 16, color: 'rgba(0,0,0,0.08)', offsetX: 0, offsetY: -2 });
  }

  @Builder
  infoItemBuilder($$: InfoBuilderParam) {
    Row() {
      Text($$.label)
        .fontColor('#666666')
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
    .border({ width: { bottom: 1 }, color: '#F0F0F0' });
  }

  @Builder
  priceDetailPopupBuilder() {
    Column({ space: 14 }) {
      this.PopupContentItem('商品金额', this.vm.totalDashPrice);
      if (this.vm.totalPrice < this.vm.totalDashPrice) {
        this.PopupContentItem('活动优惠', this.vm.totalDashPrice - this.vm.totalPrice, true);
      }
      if (this.vm.discountPrice) {
        this.PopupContentItem('优惠券', this.vm.discountPrice, true);
      }
      Row() {
        Text('合计')
          .fontColor($r('sys.color.ohos_id_color_text_primary'))
          .fontWeight(FontWeight.Medium);

        Text() {
          Span('¥').fontSize(12);
          Span(this.vm.finalPrice.toString());
        }
        .fontColor('#18A999')
        .fontWeight(FontWeight.Medium);
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween);
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('sys.color.white'));
  }

  @Builder
  PopupContentItem(label: string, value: number, isDiscount: boolean = false) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor($r('sys.color.ohos_id_color_text_tertiary'))
        .fontWeight(FontWeight.Regular);

      Text() {
        if (isDiscount) {
          Span('-')
        }
        Span(`¥${value}`)
      }
      .fontSize(14)
      .fontColor($r('sys.color.ohos_id_color_text_primary'))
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
          TextArea({ text: this.vm.remark, placeholder: '选填，建议先与商家沟通后再填写' })
            .width('100%')
            .height(120)
            .caretColor('#18A999')
            .fontColor(Style.FONT_COLOR_LEVEL1)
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

      Button('确定')
        .width('100%')
        .height(40)
        .margin({ bottom: $r('app.string.space_m') })
        .backgroundColor('#18A999')
        .onClick(() => {
          this.vm.remark = this.vm.remarkCache;
          this.showRemarkSheet = false;
        });
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor(Style.BACKGROUND_COLOR);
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
  .backgroundColor('#FFFFFF')
  .padding(16)
  .borderRadius(16)
  .width('100%')
  .margin({ bottom: 12 })
  .shadow({ radius: 12, color: 'rgba(0,0,0,0.04)', offsetX: 0, offsetY: 2 });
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
  label: string = '';
  content: string = '';
  contentColor?: ResourceColor;
  callback?: () => void;
}