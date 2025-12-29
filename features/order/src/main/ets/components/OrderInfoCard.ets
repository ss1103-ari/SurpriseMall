import { iResourceMgr, RouterMap, routerStack } from 'lib_foundation';
import { OrderInfo, OrderItem, OrderSkuItem } from 'lib_network';
import { OrderActionMap, OrderShipmentMap } from '../common/Enums';
import { MyButtonModifier, OrderAction } from '../common/Types';
import { formatFullDate } from '../utils';
import { OrderUtil } from '../utils/OrderUtil';

/**
 * 订单中单个商品信息卡片
 * @param skuInfo
 */
@Builder
export function buildOrderBaseInfoCard(skuInfo: OrderSkuItem) {
  Row() {
    Image(iResourceMgr.resolveUri(skuInfo.banner))
      .width(70)
      .height(70)
      .borderRadius(8)
      .margin({ right: 12 })
    Column({ space: 6 }) {
      Text(skuInfo.title)
        .fontColor($r('app.color.color_text_primary'))
        .fontWeight(FontWeight.Medium)
        .fontSize(15)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(skuInfo.skuDesc)
        .fontSize(13)
        .fontColor($r('app.color.color_text_secondary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)

    Column({ space: 8 }) {
      Text() {
        Span($r('app.string.symbol_yuan'))
        Span(`${skuInfo.price}`)
      }
        .fontSize(16)
        .fontColor($r('app.color.color_text_primary'))
        .fontWeight(FontWeight.Bold)
      Text() {
        Span($r('app.string.symbol_multiply'))
        Span(`${skuInfo.count}`)
      }
        .fontSize(13)
        .fontColor($r('app.color.color_text_secondary'))
    }
    .width(60)
    .alignItems(HorizontalAlign.End)
  }
  .alignItems(VerticalAlign.Top)
  .width('100%')
  .padding(12)
  .backgroundColor($r('app.color.color_bg_surface'))
  .borderRadius(8)
}

/**
 * 订单操作按钮列表
 * @param orderInfo
 * @param buttonSize
 */
@Builder
export function buildButtonList(orderInfo: OrderInfo, buttonSize: ControlSize = ControlSize.NORMAL,
  callback?: (action: OrderActionMap) => void) {
  Row({ space: buttonSize === ControlSize.NORMAL ? 12 : 8 }) {
    ForEach(OrderUtil.getButtonList(orderInfo.status), (action: OrderAction) => {
      if (buttonSize === ControlSize.SMALL || (buttonSize === ControlSize.NORMAL && !action.enableHide)) {
        if (!(orderInfo.receivingMethod === OrderShipmentMap.SELF_PICK_UP &&
          action.actionType === OrderActionMap.UPDATE_ADDRESS)) {
          Button(action.label)
            .attributeModifier(new MyButtonModifier(action.style, buttonSize))
            .onClick(() => {
              callback?.(action.actionType)
            })
        }
      }
    }, (action: OrderAction, index: number) => index + '_label')
  }
  .width('100%')
  .justifyContent(FlexAlign.End)
}

/**
 * 订单列表页卡片
 * @param order
 */
@Builder
export function buildOrderInfoCard(order: OrderItem) {
  Row() {
    Text(formatFullDate(new Date(order.orderInfo.orderTime)))
      .fontColor($r('app.color.color_text_secondary'))
      .fontSize(12)
    
    Row() {
      Text(OrderUtil.getStatusLabel(order.orderInfo.status))
        .fontColor($r('app.color.color_success'))
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
      Image($r('app.media.ic_arrow_right'))
        .width(12)
        .height(12)
        .fillColor($r('app.color.color_success'))
        .margin({ left: 4 })
    }
  }
  .width('100%')
  .justifyContent(FlexAlign.SpaceBetween)
  .margin({ bottom: 12 })
  .padding({ bottom: 12 })
  .border({ width: { bottom: 1 }, color: $r('app.color.color_divider') })

  Column({ space: 8 }) {
    ForEach(order.skuInfo, (skuInfo: OrderSkuItem) => {
      Column() {
        buildOrderBaseInfoCard(skuInfo)
      }
      .onClick(() => {
        routerStack.pushPath({ name: RouterMap.ORDER_INFO, param: order.orderInfo.orderNo })
      })
    }, (item: OrderSkuItem, index: number) => index + '__' + item.skuCode)
    
    Row() {
      Text() {
        Span($r('app.string.label_total_price'))
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'))
        Span($r('app.string.symbol_space'))
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'))
        Span($r('app.string.symbol_yuan'))
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'))
          .decoration({ type: TextDecorationType.LineThrough })
        Span(`${order.orderInfo.originalPrice}`)
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'))
          .decoration({ type: TextDecorationType.LineThrough })
      }
      
      Text() {
        Span($r('app.string.label_amount_paid'))
          .fontSize(13)
          .fontColor($r('app.color.color_text_tertiary'))
        Span($r('app.string.symbol_space'))
          .fontSize(13)
          .fontColor($r('app.color.color_text_tertiary'))
        Span($r('app.string.symbol_yuan'))
          .fontSize(18)
          .fontColor($r('app.color.color_brand_secondary'))
          .fontWeight(FontWeight.Bold)
        Span(`${order.orderInfo.finalPrice}`)
          .fontSize(18)
          .fontColor($r('app.color.color_brand_secondary'))
          .fontWeight(FontWeight.Bold)
      }
      .margin({ left: 16 })
    }
    .width('100%')
    .justifyContent(FlexAlign.End)
    .alignItems(VerticalAlign.Center)
  }
  .margin({ bottom: 16 })

  if (order.logisticInfo.length) {
  }
}


