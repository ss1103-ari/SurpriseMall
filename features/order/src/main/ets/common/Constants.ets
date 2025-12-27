import {
  OrderActionMap,
  OrderButtonStyleMap,
  OrderStatusMap,
  OrderTabsMap,
} from './Enums';
import { OrderStatusInfo, OrderType } from './Types';

/**
 * 订单状态 - 已取消
 */
export const ORDER_STATUS_COMPLETE: OrderStatusInfo = {
  status: OrderStatusMap.CANCELED,
  action: [
    {
      style: OrderButtonStyleMap.GREY,
      actionType: OrderActionMap.DELETE,
      label: $r('app.string.action_delete_order'),
    },
    {
      style: OrderButtonStyleMap.FULFILL,
      actionType: OrderActionMap.REORDER,
      label: $r('app.string.action_reorder'),
    },
  ],
};

/**
 * 订单状态 - 待支付
 */
export const ORDER_STATUS_PENDING_PAYMENT: OrderStatusInfo = {
  status: OrderStatusMap.PENDING_PAYMENT,
  action: [
    {
      style: OrderButtonStyleMap.GREY,
      actionType: OrderActionMap.CANCEL_ORDER,
      label: $r('app.string.action_cancel_order'),
    },
    {
      style: OrderButtonStyleMap.OUTLINE,
      actionType: OrderActionMap.UPDATE_ADDRESS,
      label: $r('app.string.action_update_address'),
      enableHide: true,
    },
    {
      style: OrderButtonStyleMap.FULFILL,
      actionType: OrderActionMap.IMMEDIATE_PAYMENT,
      label: $r('app.string.action_pay_now'),
    },
  ],
};

/**
 * 订单状态 - 待发货
 */
export const ORDER_STATUS_PENDING_SHIPMENT: OrderStatusInfo = {
  status: OrderStatusMap.PENDING_SHIPMENT,
  action: [
    {
      style: OrderButtonStyleMap.GREY,
      actionType: OrderActionMap.REQUEST_REFUND,
      label: $r('app.string.action_refund'),
    },
    {
      style: OrderButtonStyleMap.OUTLINE,
      actionType: OrderActionMap.UPDATE_ADDRESS,
      label: $r('app.string.action_update_address'),
      enableHide: true,
    },
    {
      style: OrderButtonStyleMap.FULFILL,
      actionType: OrderActionMap.URGE_SHIPMENT,
      label: $r('app.string.action_urge_shipment'),
    },
  ],
};

/**
 * 订单状态 - 待收货
 */
export const ORDER_STATUS_PENDING_RECEIPT: OrderStatusInfo = {
  status: OrderStatusMap.PENDING_RECEIPT,
  action: [
    {
      style: OrderButtonStyleMap.GREY,
      actionType: OrderActionMap.REQUEST_REFUND,
      label: $r('app.string.action_request_refund'),
    },
    {
      style: OrderButtonStyleMap.FULFILL,
      actionType: OrderActionMap.CONFIRM_RECEIPT,
      label: $r('app.string.action_confirm_receipt'),
    },
  ],
};

/**
 * 订单状态 - 待评价
 */
export const ORDER_STATUS_PENDING_REVIEW: OrderStatusInfo = {
  status: OrderStatusMap.PENDING_REVIEW,
  action: [
    {
      style: OrderButtonStyleMap.OUTLINE,
      actionType: OrderActionMap.REORDER,
      label: $r('app.string.action_reorder'),
    },
    {
      style: OrderButtonStyleMap.FULFILL,
      actionType: OrderActionMap.REVIEW,
      label: $r('app.string.action_review'),
    },
  ],
};

/**
 * 订单状态 - 已评价
 */
export const ORDER_STATUS_REVIEWED: OrderStatusInfo = {
  status: OrderStatusMap.REVIEWED,
  action: [
    {
      style: OrderButtonStyleMap.OUTLINE,
      actionType: OrderActionMap.REORDER,
      label: $r('app.string.action_reorder'),
    },
    {
      style: OrderButtonStyleMap.FULFILL,
      actionType: OrderActionMap.VIEW_REVIEW,
      label: $r('app.string.action_view_review'),
    },
  ],
};

/**
 * 订单状态 - 退款中
 */
export const ORDER_STATUS_REFUND_IN_PROGRESS: OrderStatusInfo = {
  status: OrderStatusMap.REFUND_IN_PROGRESS,
  action: [
    {
      style: OrderButtonStyleMap.FULFILL,
      actionType: OrderActionMap.CANCEL_REFUND,
      label: $r('app.string.action_cancel_refund'),
    },
  ],
};

/**
 * 订单状态 - 已退款
 */
export const ORDER_STATUS_REFUNDED: OrderStatusInfo = {
  status: OrderStatusMap.REFUNDED,
  action: [
    {
      style: OrderButtonStyleMap.GREY,
      actionType: OrderActionMap.DELETE,
      label: $r('app.string.action_delete_order'),
    },
  ],
};

export const ORDER_TAB_LIST: OrderType[] = [
  {
    type: OrderTabsMap.ALL,
    label: $r('app.string.tab_all'),
    statusInfo: [
      ORDER_STATUS_COMPLETE,
      ORDER_STATUS_PENDING_PAYMENT,
      ORDER_STATUS_PENDING_SHIPMENT,
      ORDER_STATUS_PENDING_RECEIPT,
      ORDER_STATUS_PENDING_REVIEW,
      ORDER_STATUS_REVIEWED,
      ORDER_STATUS_REFUND_IN_PROGRESS,
      ORDER_STATUS_REFUNDED,
    ],
  },
  {
    type: OrderTabsMap.PENDING_PAYMENT,
    label: $r('app.string.tab_pending_payment'),
    statusInfo: [ORDER_STATUS_PENDING_PAYMENT],
  },
  {
    type: OrderTabsMap.PENDING_SHIPMENT,
    label: $r('app.string.tab_pending_shipment'),
    statusInfo: [ORDER_STATUS_PENDING_SHIPMENT],
  },
  {
    type: OrderTabsMap.PENDING_RECEIPT,
    label: $r('app.string.tab_pending_receipt'),
    statusInfo: [ORDER_STATUS_PENDING_RECEIPT],
  },
  {
    type: OrderTabsMap.REVIEW,
    label: $r('app.string.tab_pending_review'),
    statusInfo: [ORDER_STATUS_PENDING_REVIEW, ORDER_STATUS_REVIEWED],
  },
  {
    type: OrderTabsMap.AFTER_SALE,
    label: $r('app.string.tab_refund_after_sale'),
    statusInfo: [ORDER_STATUS_REFUND_IN_PROGRESS, ORDER_STATUS_REFUNDED],
  },
];
