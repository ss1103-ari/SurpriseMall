import { MessageGroup, MessageItem } from '../commons/Types';

const MOCK_NOTICE_GROUP_SYSTEM = $r('app.string.mock_notice_group_system');
const MOCK_NOTICE_GROUP_LOGISTICS = $r('app.string.mock_notice_group_logistics');
const MOCK_NOTICE_GROUP_ACTIVITY = $r('app.string.mock_notice_group_activity');
const MOCK_NOTICE_GROUP_CUSTOMER_SERVICE = $r('app.string.mock_notice_group_customer_service');

const MOCK_NOTICE_LATEST_DOUBLE11 = $r('app.string.mock_notice_latest_double11');
const MOCK_NOTICE_LATEST_SHIPPED_3DAYS = $r('app.string.mock_notice_latest_shipped_3days');
const MOCK_NOTICE_LATEST_WELCOME_COUPON = $r('app.string.mock_notice_latest_welcome_coupon');
const MOCK_NOTICE_LATEST_REFUND_PROCESSING = $r('app.string.mock_notice_latest_refund_processing');

const MOCK_MESSAGE_TITLE_SYSTEM_NOTICE = $r('app.string.mock_message_title_system_notice');
const MOCK_MESSAGE_CONTENT_DOUBLE11_FULL = $r('app.string.mock_message_content_double11_full');
const MOCK_MESSAGE_TITLE_SYSTEM_MAINTENANCE = $r('app.string.mock_message_title_system_maintenance');
const MOCK_MESSAGE_CONTENT_SYSTEM_MAINTENANCE = $r('app.string.mock_message_content_system_maintenance');

const MOCK_MESSAGE_TITLE_VERSION_UPDATE = $r('app.string.mock_message_title_version_update');
const MOCK_MESSAGE_CONTENT_VERSION_UPDATE = $r('app.string.mock_message_content_version_update');

const MOCK_MESSAGE_TITLE_SHIPMENT_NOTICE = $r('app.string.mock_message_title_shipping_notice');
const MOCK_MESSAGE_CONTENT_SHIPMENT_NOTICE = $r('app.string.mock_message_content_shipping_notice');
const MOCK_MESSAGE_TITLE_OUT_FOR_DELIVERY = $r('app.string.mock_message_title_delivering');
const MOCK_MESSAGE_CONTENT_OUT_FOR_DELIVERY = $r('app.string.mock_message_content_delivering');
const MOCK_MESSAGE_TITLE_DELIVERED_SUCCESS = $r('app.string.mock_message_title_signed_success');
const MOCK_MESSAGE_CONTENT_DELIVERED_SUCCESS = $r('app.string.mock_message_content_signed_success');

const MOCK_MESSAGE_TITLE_NEW_USER_EXCLUSIVE = $r('app.string.mock_message_title_new_user');
const MOCK_MESSAGE_CONTENT_NEW_USER_EXCLUSIVE = $r('app.string.mock_message_content_new_user');
const MOCK_MESSAGE_TITLE_FLASH_SALE = $r('app.string.mock_message_title_flash_sale');
const MOCK_MESSAGE_CONTENT_FLASH_SALE = $r('app.string.mock_message_content_flash_sale');
const MOCK_MESSAGE_TITLE_MEMBER_EXCLUSIVE = $r('app.string.mock_message_title_member_only');
const MOCK_MESSAGE_CONTENT_MEMBER_EXCLUSIVE = $r('app.string.mock_message_content_member_only');
const MOCK_MESSAGE_TITLE_HOLIDAY_SALE = $r('app.string.mock_message_title_holiday_sale');
const MOCK_MESSAGE_CONTENT_HOLIDAY_SALE = $r('app.string.mock_message_content_holiday_sale');

const MOCK_MESSAGE_TITLE_RETURN_PROCESSING = $r('app.string.mock_message_title_return_processing');
const MOCK_MESSAGE_CONTENT_RETURN_PROCESSING = $r('app.string.mock_message_content_return_processing');
const MOCK_MESSAGE_TITLE_PRODUCT_INQUIRY = $r('app.string.mock_message_title_question_consult');
const MOCK_MESSAGE_CONTENT_PRODUCT_INQUIRY = $r('app.string.mock_message_content_question_consult');
const MOCK_MESSAGE_TITLE_COMPLAINT_FEEDBACK = $r('app.string.mock_message_title_complaint_feedback');
const MOCK_MESSAGE_CONTENT_COMPLAINT_FEEDBACK = $r('app.string.mock_message_content_complaint_feedback');

export const MOCK_MESSAGE_GROUP: MessageGroup[] = [
  {
    type: 1,
    title: MOCK_NOTICE_GROUP_SYSTEM,
    icon: $r('app.media.ic_notice_system'),
    latestContent: MOCK_NOTICE_LATEST_DOUBLE11,
    latestTime: Date.now() - 10000,
    unreadCount: 2,
  },

  {
    type: 2,
    title: MOCK_NOTICE_GROUP_LOGISTICS,
    icon: $r('app.media.ic_notice_express'),
    latestContent: MOCK_NOTICE_LATEST_SHIPPED_3DAYS,
    latestTime: Date.now() - 7200000,
    unreadCount: 1,
  },
  {
    type: 3,
    title: MOCK_NOTICE_GROUP_ACTIVITY,
    icon: $r('app.media.ic_notice_activity'),
    latestContent: MOCK_NOTICE_LATEST_WELCOME_COUPON,
    latestTime: Date.now() - 72000000,
    unreadCount: 3,
  },
  {
    type: 4,
    title: MOCK_NOTICE_GROUP_CUSTOMER_SERVICE,
    icon: $r('app.media.ic_notice_custom_service'),
    latestContent: MOCK_NOTICE_LATEST_REFUND_PROCESSING,
    latestTime: Date.now() - 72000000,
    unreadCount: 3,
  },
];

export const MOCK_MESSAGE_LIST: MessageItem[] = [
  // 系统消息 (type: 1)
  {
    id: 'sys_001',
    type: 1,
    title: MOCK_MESSAGE_TITLE_SYSTEM_NOTICE,
    content: MOCK_MESSAGE_CONTENT_DOUBLE11_FULL,
    timestamp: Date.now() - 10000,
    isRead: false,
  },
  {
    id: 'sys_002',
    type: 1,
    title: MOCK_MESSAGE_TITLE_SYSTEM_MAINTENANCE,
    content: MOCK_MESSAGE_CONTENT_SYSTEM_MAINTENANCE,
    timestamp: Date.now() - 86400000,
    isRead: false,
  },
  {
    id: 'sys_003',
    type: 1,
    title: MOCK_MESSAGE_TITLE_VERSION_UPDATE,
    content: MOCK_MESSAGE_CONTENT_VERSION_UPDATE,
    timestamp: Date.now() - 172800000,
    isRead: true,
  },

  // 物流消息 (type: 2)
  {
    id: 'log_001',
    type: 2,
    title: MOCK_MESSAGE_TITLE_SHIPMENT_NOTICE,
    content: MOCK_MESSAGE_CONTENT_SHIPMENT_NOTICE,
    timestamp: Date.now() - 7200000,
    isRead: false,
  },
  {
    id: 'log_002',
    type: 2,
    title: MOCK_MESSAGE_TITLE_OUT_FOR_DELIVERY,
    content: MOCK_MESSAGE_CONTENT_OUT_FOR_DELIVERY,
    timestamp: Date.now() - 3600000,
    isRead: true,
  },
  {
    id: 'log_003',
    type: 2,
    title: MOCK_MESSAGE_TITLE_DELIVERED_SUCCESS,
    content: MOCK_MESSAGE_CONTENT_DELIVERED_SUCCESS,
    timestamp: Date.now() - 1800000,
    isRead: true,
  },

  // 活动推送 (type: 3)
  {
    id: 'act_001',
    type: 3,
    title: MOCK_MESSAGE_TITLE_NEW_USER_EXCLUSIVE,
    content: MOCK_MESSAGE_CONTENT_NEW_USER_EXCLUSIVE,
    timestamp: Date.now() - 72000000,
    isRead: false,
  },
  {
    id: 'act_002',
    type: 3,
    title: MOCK_MESSAGE_TITLE_FLASH_SALE,
    content: MOCK_MESSAGE_CONTENT_FLASH_SALE,
    timestamp: Date.now() - 86400000,
    isRead: false,
  },
  {
    id: 'act_003',
    type: 3,
    title: MOCK_MESSAGE_TITLE_MEMBER_EXCLUSIVE,
    content: MOCK_MESSAGE_CONTENT_MEMBER_EXCLUSIVE,
    timestamp: Date.now() - 172800000,
    isRead: false,
  },
  {
    id: 'act_004',
    type: 3,
    title: MOCK_MESSAGE_TITLE_HOLIDAY_SALE,
    content: MOCK_MESSAGE_CONTENT_HOLIDAY_SALE,
    timestamp: Date.now() - 259200000,
    isRead: true,
  },

  // 客服消息 (type: 4)
  {
    id: 'cs_001',
    type: 4,
    title: MOCK_MESSAGE_TITLE_RETURN_PROCESSING,
    content: MOCK_MESSAGE_CONTENT_RETURN_PROCESSING,
    timestamp: Date.now() - 72000000,
    isRead: false,
  },
  {
    id: 'cs_002',
    type: 4,
    title: MOCK_MESSAGE_TITLE_PRODUCT_INQUIRY,
    content: MOCK_MESSAGE_CONTENT_PRODUCT_INQUIRY,
    timestamp: Date.now() - 144000000,
    isRead: false,
  },
  {
    id: 'cs_003',
    type: 4,
    title: MOCK_MESSAGE_TITLE_COMPLAINT_FEEDBACK,
    content: MOCK_MESSAGE_CONTENT_COMPLAINT_FEEDBACK,
    timestamp: Date.now() - 216000000,
    isRead: false,
  },
];
