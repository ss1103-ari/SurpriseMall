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
        .fontColor('#333333')
        .fontWeight(FontWeight.Medium)
        .fontSize(15)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(skuInfo.skuDesc)
        .fontSize(13)
        .fontColor('#999999')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .alignItems(HorizontalAlign.Start)
    .layoutWeight(1)

    Column({ space: 8 }) {
      Text('¥' + skuInfo.price)
        .fontSize(16)
        .fontColor('#333333')
        .fontWeight(FontWeight.Bold)
      Text('x' + skuInfo.count)
        .fontSize(13)
        .fontColor('#999999')
    }
    .width(60)
    .alignItems(HorizontalAlign.End)
  }
  .alignItems(VerticalAlign.Top)
  .width($r('app.string.size_percent_full'))
  .padding(12)
  .backgroundColor('#FAFAFA')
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
    }, (action: OrderAction, index: number) => index + action.label)
  }
  .width($r('app.string.size_percent_full'))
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
      .fontColor('#999999')
      .fontSize(12)
    
    Row() {
      Text(OrderUtil.getStatusLabel(order.orderInfo.status))
        .fontColor('#4CAF50')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
      Image($r('app.media.ic_arrow_right'))
        .width(12)
        .height(12)
        .fillColor('#4CAF50')
        .margin({ left: 4 })
    }
  }
  .width($r('app.string.size_percent_full'))
  .justifyContent(FlexAlign.SpaceBetween)
  .margin({ bottom: 12 })
  .padding({ bottom: 12 })
  .border({ width: { bottom: 1 }, color: '#F0F0F0' })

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
        Span('总价 ')
          .fontSize(12)
          .fontColor('#999999')
        Span('¥' + order.orderInfo.originalPrice)
          .fontSize(12)
          .fontColor('#999999')
          .decoration({ type: TextDecorationType.LineThrough })
      }
      
      Text() {
        Span('实付 ')
          .fontSize(13)
          .fontColor('#666666')
        Span('¥' + order.orderInfo.finalPrice)
          .fontSize(18)
          .fontColor('#18A999')
          .fontWeight(FontWeight.Bold)
      }
      .margin({ left: 16 })
    }
    .width($r('app.string.size_percent_full'))
    .justifyContent(FlexAlign.End)
    .alignItems(VerticalAlign.Center)
  }
  .margin({ bottom: 16 })

  if (order.logisticInfo.length) {
  }
}


