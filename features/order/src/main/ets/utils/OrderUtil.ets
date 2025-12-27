import { common } from '@kit.AbilityKit';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { paymentService } from '@kit.PaymentKit';
import { Logger, resolveResourceToString, ResourceStr, RouterMap, routerStack, WindowUtil } from 'lib_foundation';
import { AddressInfo, OrderApis, OrderItem, OrderSkuItem } from 'lib_network';
import { OrderReviewReq } from 'lib_network';
import { CommonConfirmDialog, CustomServiceSheet } from 'lib_widget';
import { CartApi } from 'module_shopping_cart';
import {
  ORDER_STATUS_COMPLETE,
  ORDER_STATUS_PENDING_PAYMENT,
  ORDER_STATUS_PENDING_RECEIPT,
  ORDER_STATUS_PENDING_REVIEW,
  ORDER_STATUS_PENDING_SHIPMENT,
  ORDER_STATUS_REFUNDED,
  ORDER_STATUS_REFUND_IN_PROGRESS,
  ORDER_STATUS_REVIEWED,
} from '../common/Constants';
import {
  OrderActionMap,
  OrderShipmentMap,
  OrderStatusMap,
} from '../common/Enums';
import { OrderActionReq, OrderStatusInfo } from '../common/Types';

const TAG: string = '[OrderUtil]';

export class OrderUtil {
  public static getStatusLabel(status: number): ResourceStr {
    const labelMap: Map<OrderStatusMap, ResourceStr> = new Map([
      [OrderStatusMap.PENDING_PAYMENT, $r('app.string.order_status_pending_payment')],
      [OrderStatusMap.CANCELED, $r('app.string.order_status_canceled')],
      [OrderStatusMap.PENDING_SHIPMENT, $r('app.string.order_status_pending_shipment')],
      [OrderStatusMap.PENDING_RECEIPT, $r('app.string.order_status_pending_receipt')],
      [OrderStatusMap.PENDING_REVIEW, $r('app.string.order_status_pending_review')],
      [OrderStatusMap.REVIEWED, $r('app.string.order_status_reviewed')],
      [OrderStatusMap.REFUND_IN_PROGRESS, $r('app.string.order_status_refund_in_progress')],
      [OrderStatusMap.REFUNDED, $r('app.string.order_status_refunded')],
    ]);
    return labelMap.get(status) ?? '';
  }

  public static getReceiveMethodLabel(method: number): ResourceStr {
    if (method === OrderShipmentMap.EXPRESS) {
      return $r('app.string.order_receive_method_express');
    } else if (method === OrderShipmentMap.SELF_PICK_UP) {
      return $r('app.string.order_receive_method_self_pick_up');
    }
    return '';
  }

  public static getLogisticStatusLabel(status: number): ResourceStr {
    const labelMap: Map<number, ResourceStr> = new Map([
      [1, $r('app.string.order_logistic_status_pending_confirm')],
      [2, $r('app.string.order_logistic_status_shipped')],
      [3, $r('app.string.order_logistic_status_in_transit')],
      [4, $r('app.string.order_logistic_status_delivered')],
    ]);
    return labelMap.get(status) ?? '';
  }

  public static getButtonList(status: number) {
    const actionMap: Map<OrderStatusMap, OrderStatusInfo> = new Map([
      [OrderStatusMap.CANCELED, ORDER_STATUS_COMPLETE],
      [OrderStatusMap.PENDING_PAYMENT, ORDER_STATUS_PENDING_PAYMENT],
      [OrderStatusMap.PENDING_SHIPMENT, ORDER_STATUS_PENDING_SHIPMENT],
      [OrderStatusMap.PENDING_RECEIPT, ORDER_STATUS_PENDING_RECEIPT],
      [OrderStatusMap.PENDING_REVIEW, ORDER_STATUS_PENDING_REVIEW],
      [OrderStatusMap.REVIEWED, ORDER_STATUS_REVIEWED],
      [OrderStatusMap.REFUND_IN_PROGRESS, ORDER_STATUS_REFUND_IN_PROGRESS],
      [OrderStatusMap.REFUNDED, ORDER_STATUS_REFUNDED],
    ]);
    return actionMap.get(status)?.action ?? [];
  }

  public static handleOrderAction(
    actionType: OrderActionMap,
    param: OrderActionReq,
  ) {
    type Handler = (param: OrderActionReq) => void;
    const actionMap: Map<OrderActionMap, Handler> = new Map([
      [OrderActionMap.IMMEDIATE_PAYMENT, OrderUtil.handleImmediatePayment],
      [OrderActionMap.URGE_SHIPMENT, OrderUtil.handleUrgeShipment],
      [OrderActionMap.CONFIRM_RECEIPT, OrderUtil.handleConfirmReceipt],
      [OrderActionMap.CANCEL_ORDER, OrderUtil.handleCancelOrder],
      [OrderActionMap.UPDATE_ADDRESS, OrderUtil.handleUpdateAddress],
      [OrderActionMap.REVIEW, OrderUtil.handleReview],
      [OrderActionMap.VIEW_REVIEW, OrderUtil.handleViewReview],
      [
        OrderActionMap.CONTACT_CUSTOMER_SERVICE,
        OrderUtil.handleContactCustomerService,
      ],
      [OrderActionMap.REQUEST_REFUND, OrderUtil.handleRequestRefund],
      [OrderActionMap.CANCEL_REFUND, OrderUtil.handleCancelRefund],
      [OrderActionMap.REORDER, OrderUtil.handleReorder],
      [OrderActionMap.DELETE, OrderUtil.handleDelete],
    ]);
    const handler = actionMap.get(actionType);
    if (handler) {
      handler(param);
    } else {
      Logger.error(TAG, resolveResourceToString($r('app.string.error_invalid_action_type')) + actionType);
    }
  }

  /**
   * 立即支付
   * @param param
   */
  public static handleImmediatePayment(param: OrderActionReq) {
    const context: common.UIAbilityContext =
      getContext() as common.UIAbilityContext;
    paymentService
      .requestPayment(context, '')
      .then(() => {
      })
      .catch(() => {
      });
  }

  /**
   * 催发货
   * @param param
   */
  public static handleUrgeShipment(param: OrderActionReq) {
    // 处理催促发货逻辑
    WindowUtil.toast(resolveResourceToString($r('app.string.toast_urge_shipment_submitted')))
  }

  /**
   * 确认收货
   * @param param
   */
  public static handleConfirmReceipt(param: OrderActionReq) {
    CommonConfirmDialog.show({
      primaryTitle: $r('app.string.dialog_title_tips'),
      content: $r('app.string.dialog_confirm_receipt_content'),
      confirm: () => {
        OrderApis.updateDetail(param.orderNo, {
          status: OrderStatusMap.PENDING_REVIEW,
        }).then(() => {
          WindowUtil.toast(resolveResourceToString($r('app.string.toast_confirm_receipt_success')))
          param.callback?.();
        });
      },
    });
  }

  /**
   * 取消订单
   * @param param
   */
  public static handleCancelOrder(param: OrderActionReq) {
    CommonConfirmDialog.show({
      primaryTitle: $r('app.string.dialog_title_tips'),
      content: $r('app.string.dialog_cancel_order_content'),
      confirm: () => {
        OrderApis.updateDetail(param.orderNo, {
          status: OrderStatusMap.CANCELED,
        }).then((res) => {
          if (res.code === 0) {
            WindowUtil.toast(resolveResourceToString($r('app.string.toast_cancel_order_success')))
            param.callback?.();
          }
        });
      },
    });
  }

  /**
   * 更新地址
   * @param param
   */
  public static handleUpdateAddress(param: OrderActionReq) {
    OrderApis.updateDetail(param.orderNo, {
      addressInfo: param.data as AddressInfo,
    }).then((res) => {
      if (res.code === 0) {
        WindowUtil.toast(resolveResourceToString($r('app.string.toast_update_address_success')))
        param.callback?.();
      }
    });
  }

  /**
   * 评价商品
   * @param param
   */
  public static handleReview(param: OrderActionReq) {
    OrderApis.addComment(param.orderNo, param.data as OrderReviewReq).then(
      (res) => {
        if (res.code === 0) {
          WindowUtil.toast(resolveResourceToString($r('app.string.toast_add_review_success')))
          param.callback?.();
        }
      },
    );
  }

  /**
   * 查看商品评价
   * @param param
   */
  public static handleViewReview(param: OrderActionReq) {
    routerStack.pushPath({
      name: RouterMap.ORDER_REVIEW_INFO,
      param: param.data,
    });
  }

  /**
   * 联系客服
   * @param param
   */
  public static handleContactCustomerService(param: OrderActionReq) {
    CustomServiceSheet.show();
  }

  /**
   * 申请退款
   * @param param
   */
  public static handleRequestRefund(param: OrderActionReq) {
    CommonConfirmDialog.show({
      primaryTitle: $r('app.string.dialog_title_tips'),
      content: $r('app.string.dialog_request_refund_content'),
      confirm: () => {
        OrderApis.updateDetail(param.orderNo, {
          status: OrderStatusMap.REFUND_IN_PROGRESS,
        }).then((res) => {
          if (res.code === 0) {
            WindowUtil.toast(resolveResourceToString($r('app.string.toast_request_refund_success')))
            param.callback?.();
          }
        });
      },
    });
  }

  /**
   * 取消退款申请
   * @param param
   */
  public static handleCancelRefund(param: OrderActionReq) {
    const data = param.data as OrderItem;
    let status:number = 0
    if(data?.logisticInfo?.length === 1){
      status = OrderStatusMap.PENDING_SHIPMENT
    }else{
      status = OrderStatusMap.PENDING_RECEIPT
    }
    CommonConfirmDialog.show({
      primaryTitle: $r('app.string.dialog_title_tips'),
      content: $r('app.string.dialog_cancel_refund_content'),
      confirm: () => {
        OrderApis.updateDetail(param.orderNo, {
          status,
        }).then((res) => {
          if (res.code === 0) {
            WindowUtil.toast(resolveResourceToString($r('app.string.toast_cancel_refund_success')))
            param.callback?.();
          }
        });
      },
    });
  }

  /**
   * 重新下单，将本单商品加入购物车
   * @param param
   */
  public static handleReorder(param: OrderActionReq) {
    const data = param.data as OrderSkuItem[];
    if (data?.length) {
      let promises: Promise<string>[] = [];
      let skuTable: Record<string, string | number> = {};
      data.forEach((item) => {
        skuTable[item.skuCode] = item.count;
        const promise = CartApi.addSkuToCart(item.skuCode, item.count);
        promises.push(promise);
      });
      Promise.all(promises).then(() => {
        WindowUtil.toast(resolveResourceToString($r('app.string.toast_add_to_cart_success')))
        routerStack.pushPath({ name: RouterMap.PRODUCT_CART });
      });
    }
  }

  /**
   * 删除订单
   * @param param
   */
  public static handleDelete(param: OrderActionReq) {
    CommonConfirmDialog.show({
      primaryTitle: $r('app.string.dialog_title_tips'),
      content: $r('app.string.dialog_delete_order_content'),
      confirm: () => {
        OrderApis.deleteDetail(param.orderNo).then((res) => {
          if (res.code === 0) {
            WindowUtil.toast(resolveResourceToString($r('app.string.toast_delete_order_success')))
            param.callback?.();
          }
        });
      },
    });
  }

  /**
   * 复制订单号
   * @param orderNo
   */
  public static copyOrderNumber(orderNo: string) {
    const pasteboardData = pasteboard.createData(
      pasteboard.MIMETYPE_TEXT_PLAIN,
      orderNo,
    );
    const systemPasteboard = pasteboard.getSystemPasteboard();
    systemPasteboard
      .setData(pasteboardData)
      .then(() => {
        WindowUtil.toast(resolveResourceToString($r('app.string.toast_copy_success')))
      })
      .catch((err: BusinessError) => {
        WindowUtil.toast(resolveResourceToString($r('app.string.toast_copy_failed')))
        Logger.error(
          TAG,
          'copy order number failed. error:' + JSON.stringify(err),
        );
      });
  }
}
