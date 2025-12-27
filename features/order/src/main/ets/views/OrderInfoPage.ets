import { CommonLoading, CommonScroll, ContainerColumn } from 'lib_widget'
import { DiscountItem, OrderInfo, OrderItem, OrderSkuItem } from 'lib_network'
import { Formatter, iResourceMgr } from 'lib_foundation'
import { OrderFormItem } from '../components/OrderFormItem'
import { buildButtonList, buildOrderBaseInfoCard } from '../components/OrderInfoCard'
import { OrderUtil } from '../utils/OrderUtil'
import { OrderInfoPageVM } from '../viewModels/OrderInfoPageVM'
import { buildAddressInfo } from '../components/AddressInfoCard';
import { OrderActionMap, OrderStatusMap } from '../common/Enums';

@Builder
export function buildOrderInfoPage() {
  OrderInfoPageNew()
}

@ComponentV2
export struct OrderInfoPageNew {
  vm: OrderInfoPageVM = new OrderInfoPageVM()

  build() {
    NavDestination() {
      CommonScroll({ bgColor: $r('app.color.background_color_grey') }) {
        if (this.vm.isLoading) {
          CommonLoading()
        } else {
          if (this.vm.orderItem) {
            Column() {
              this.buildStatusLabel(this.vm.orderItem.orderInfo)
              if (this.vm.orderItem.orderInfo.status !== OrderStatusMap.REFUNDED) {
                this.buildAddressCard()
              }
              this.buildOrderInfo(this.vm.orderItem)
            }
          }
        }
      }

      if (!this.vm.isLoading) {
        this.buildBottomButton()
      }

    }
    .title($r('app.string.page_order_detail_title'))
    .onReady((context) => {
      const param = context.pathInfo.param as string | undefined
      if (param) {
        this.vm.getOrderItem(param)
      }
    })
  }

  @Builder
  buildStatusLabel(orderInfo: OrderInfo) {
    Column() {
      Text() {
        Span(OrderUtil.getStatusLabel(orderInfo.status))
        if (orderInfo.status === OrderStatusMap.REFUNDED) {
          Span($r('app.string.symbol_space')).letterSpacing(2)
          Span($r('app.string.symbol_yuan')).fontSize(16)
          Span(orderInfo.finalPrice.toString())
        }
      }
      .fontSize($r('app.float.font_size_24'))
      .fontColor($r('app.color.font_color_level1'))
      .fontWeight(FontWeight.Medium)

      if (orderInfo.status === OrderStatusMap.PENDING_PAYMENT) {
        Text() {
          Span($r('app.string.order_auto_cancel_prefix'))
          Span(this.vm.countdown).fontColor($r('app.color.theme_color'))
          Span($r('app.string.order_auto_cancel_suffix'))
        }
        .fontColor($r('app.color.font_color_level2'))
        .fontSize($r('app.float.font_size_12'))
        .margin({ top: $r('app.float.space_s') })
      }
    }
    .width($r('app.string.size_percent_full'))
    .alignItems(HorizontalAlign.Start)
    .padding({
      top: 12,
      bottom: 12,
    })
  }

  @Builder
  buildAddressCard() {
    ContainerColumn() {
      if (this.vm.logisticInfo) {
        Row({ space: 8 }) {
          Image(this.vm.logisticInfo.icon)
            .width(16)
            .height(16)
            .fillColor($r('app.color.theme_color'))
          Text(OrderUtil.getLogisticStatusLabel(this.vm.logisticInfo.status))
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.theme_color'))
          Text(this.vm.logisticInfo.desc)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.font_color_level1'))
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if(this.vm.enableExpressPage){
            Image($r('app.media.ic_arrow_right'))
              .width(16)
              .height(16)
          }
        }
        .onClick(() => {
          this.vm.jumpToExpressPage()
        })

        Divider().margin({ top: 12, bottom: 12 })
      }
      buildAddressInfo(this.vm.orderItem!.orderInfo.addressInfo, this.vm.enableEditAddress, () => {
        this.vm.handleOrderItem(OrderActionMap.UPDATE_ADDRESS)
      })
    }
  }

  @Builder
  buildOrderInfo(orderItem: OrderItem) {
    ContainerColumn() {
      if (orderItem.orderInfo.status === OrderStatusMap.REFUNDED) {
        Column({ space: 12 }) {
          OrderFormItem({
            label: $r('app.string.order_refund_to_huawei_pay'),
            labelColor: $r('app.color.font_color_level1'),
          }) {
            Text() {
              Span($r('app.string.symbol_yuan'))
              Span(orderItem.orderInfo.finalPrice.toString())
            }
            .fontSize($r('app.float.font_size_12'))
            .fontColor($r('app.color.font_color_level2'))
          }

          ForEach(orderItem.orderInfo.discounts, (discount: DiscountItem) => {
            OrderFormItem({
              labelColor: $r('app.color.font_color_level1'),
              label: $r('app.string.order_refund_to_coupon_pack'),
            }) {
              Text() {
                Span($r('app.string.symbol_yuan'))
                Span(discount.discountPrice.toString())
              }
              .fontSize($r('app.float.font_size_12'))
              .fontColor($r('app.color.font_color_level2'))
            }
          }, (discount: DiscountItem, index: number) => index + '_' + discount.type)
          Divider()
            .color($r('app.color.color_divider'))
            .margin({
              bottom: $r('app.float.space_l'),
            })
        }

      }
      Column({ space: 12 }) {
        ForEach(orderItem.skuInfo, (skuItem: OrderSkuItem) => {
          buildOrderBaseInfoCard(skuItem)
        }, (item: OrderSkuItem, index: number) => index + '__' + item.skuCode)
      }

    }

    ContainerColumn() {
      Column({ space: 12 }) {
        OrderFormItem({ label: $r('app.string.label_goods_amount') }) {
          Text() {
            Span($r('app.string.symbol_yuan'))
            Span(orderItem.orderInfo.originalPrice.toString())
          }
          .fontSize($r('app.float.font_size_12'))
          .fontColor($r('app.color.font_color_level2'))
        }

        OrderFormItem({ label: $r('app.string.label_discount') }) {
          Text() {
            Span($r('app.string.symbol_minus'))
            Span(' ')
            Span($r('app.string.symbol_yuan'))
            Span((orderItem.orderInfo.originalPrice - orderItem.orderInfo.finalPrice).toFixed(2))
          }
          .fontSize($r('app.float.font_size_12'))
          .fontColor($r('app.color.theme_color'))
        }

        OrderFormItem({ label: $r('app.string.label_paid_amount') }) {
          Text() {
            Span($r('app.string.symbol_yuan')).fontSize($r('app.float.font_size_12'))
            Span(orderItem.orderInfo.finalPrice.toString())
          }
          .fontSize($r('app.float.font_size_18'))
          .fontColor($r('app.color.font_color_level1'))
          .fontWeight(FontWeight.Medium)
        }
      }
    }

    ContainerColumn({ title: $r('app.string.section_order_info_title') }) {
      Column({ space: 12 }) {
        OrderFormItem({ label: $r('app.string.label_order_no') }) {
          Text(orderItem.orderInfo.orderNo)
            .fontSize($r('app.float.font_size_12'))
            .fontColor($r('app.color.font_color_level1'))
            .margin({ right: $r('app.float.space_m') })
          Text($r('app.string.action_copy'))
            .fontSize($r('app.float.font_size_10'))
            .borderWidth(1)
            .borderColor($r('app.color.theme_color'))
            .fontColor($r('app.color.theme_color'))
            .borderRadius($r('app.float.border_radius_capsule'))
            .padding({
              left: 8,
              right: 8,
              top: 4,
              bottom: 4,
            })
            .backgroundColor($r('app.color.background_color_white'))
            .onClick(() => {
              OrderUtil.copyOrderNumber(orderItem.orderInfo.orderNo)
            })
        }

        OrderFormItem({ label: $r('app.string.label_order_time') }) {
          Text(Formatter.formatFullDate(new Date(orderItem.orderInfo.orderTime)))
            .fontSize($r('app.float.font_size_12'))
            .fontColor($r('app.color.font_color_level1'))
        }
        OrderFormItem({
          label: $r('app.string.label_shipping_method'),
          content: OrderUtil.getReceiveMethodLabel(orderItem.orderInfo.receivingMethod),
        })
        OrderFormItem({ label: $r('app.string.label_user_remark') }) {
          Text(orderItem.orderInfo.remark ?? '')
            .fontSize($r('app.float.font_size_12'))
            .fontColor($r('app.color.font_color_level1'))
        }
      }

    }

  }

  @Builder
  buildBottomButton() {
    Row() {
      if (this.vm.orderItem) {
        buildButtonList(this.vm.orderItem.orderInfo, ControlSize.NORMAL, (action) => {
          this.vm.handleOrderItem(action)
        })
      }
    }
    .width($r('app.string.size_percent_full'))
    .backgroundColor($r('app.color.background_color_white'))
    .padding({
      left: $r('app.float.space_m'),
      right: $r('app.float.space_m'),
      top: $r('app.float.space_l'),
    })
  }

  @Builder
  buildDivider() {
    Divider()
      .color($r('app.color.color_divider'))
      .margin({
        top: $r('app.float.space_l'),
        bottom: $r('app.float.space_l'),
      })
  }
}
