import {
  AddressInfo,
  LogisticsItem,
  OrderExpressInfo,
  OrderItem,
  OrderSkuItem,
} from '../../types/responses/OrderResponse';

import type { ResourceStr } from 'lib_foundation'
import { resolveResourceToString } from 'lib_foundation'

const MOCK_SKU_DESC_PINK_160_80A: ResourceStr = $r('app.string.mock_sku_desc_pink_160_80a');
const MOCK_SKU_DESC_WHITE_160_80A: ResourceStr = $r('app.string.mock_sku_desc_white_160_80a');
const MOCK_SKU_TITLE_1: ResourceStr = $r('app.string.mock_product_title_1');
const MOCK_SERVICE_DESC_FREE_RETURN_7DAYS: ResourceStr = $r('app.string.mock_service_desc_free_return_7days');

const MOCK_ADDRESS_NAME_ZHANGSAN: ResourceStr = $r('app.string.mock_address_name_zhangsan');
const MOCK_ADDRESS_CITY_BEIJING: ResourceStr = $r('app.string.mock_address_city_beijing');
const MOCK_ADDRESS_DETAIL_HAIDIAN: ResourceStr = $r('app.string.mock_address_detail_haidian');

const MOCK_LOGISTICS_DESC_ORDER_SUBMITTED: ResourceStr = $r('app.string.mock_logistics_desc_order_submitted');
const MOCK_LOGISTICS_DESC_COURIER_PICKUP: ResourceStr = $r('app.string.mock_logistics_desc_courier_pickup');
const MOCK_LOGISTICS_DESC_IN_TRANSIT: ResourceStr = $r('app.string.mock_logistics_desc_in_transit');
const MOCK_LOGISTICS_DESC_OUT_FOR_DELIVERY: ResourceStr = $r('app.string.mock_logistics_desc_out_for_delivery');
const MOCK_LOGISTICS_DESC_SIGNED: ResourceStr = $r('app.string.mock_logistics_desc_signed');

const MOCK_EXPRESS_NAME_XX: ResourceStr = $r('app.string.mock_express_name_xx');
const MOCK_CITY_NANJING: ResourceStr = $r('app.string.mock_city_nanjing');

const MOCK_REMARK_SHIP_SOON: ResourceStr = $r('app.string.mock_remark_ship_soon');
const MOCK_REMARK_DELIVER_SOON: ResourceStr = $r('app.string.mock_remark_deliver_soon');
const MOCK_REMARK_ITEM_PROBLEM_REFUND: ResourceStr = $r('app.string.mock_remark_item_problem_refund');

const MOCK_LOGISTICS_DESC_SELF_PICKUP: ResourceStr = $r('app.string.mock_logistics_desc_self_pickup');

const mockSku1: OrderSkuItem = {
  productId: 'product_10001',
  skuCode: 'sku_100001',
  skuDesc: MOCK_SKU_DESC_PINK_160_80A,
  count: 1,
  banner: $r('app.media.mock_pink'),
  title: MOCK_SKU_TITLE_1,
  serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
  price: 200,
  dashPrice: 200,
};

const mockSku2: OrderSkuItem = {
  productId: 'product_10001',
  skuCode: 'sku_100004',
  skuDesc: MOCK_SKU_DESC_WHITE_160_80A,
  count: 2,
  banner: $r('app.media.mock_white'),
  title: MOCK_SKU_TITLE_1,
  serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
  price: 200,
  dashPrice: 200,
};

const mockAddress: AddressInfo = {
  name: resolveResourceToString(MOCK_ADDRESS_NAME_ZHANGSAN),
  cellphone: '12300000000',
  address: resolveResourceToString(MOCK_ADDRESS_DETAIL_HAIDIAN),
  city: resolveResourceToString(MOCK_ADDRESS_CITY_BEIJING),
  latitude: 39.95,
  longitude: 116.30,
};


const mockLogistic1: LogisticsItem = {
  icon: $r('app.media.ic_car'),
  status: 1,
  desc: MOCK_LOGISTICS_DESC_ORDER_SUBMITTED,
  time: '2025-03-01 09:00:00',
};

const mockLogistic2: LogisticsItem = {
  icon: $r('app.media.ic_car'),
  status: 2,
  desc: MOCK_LOGISTICS_DESC_COURIER_PICKUP,
  time: '2025-03-01 17:00:00',
};

const mockLogistic3: LogisticsItem = {
  icon: $r('app.media.ic_car'),
  status: 3,
  desc: MOCK_LOGISTICS_DESC_IN_TRANSIT,
  time: '2025-03-02 10:00:00',
};

const mockLogistic4: LogisticsItem = {
  icon: $r('app.media.ic_car'),
  status: 3,
  desc: MOCK_LOGISTICS_DESC_OUT_FOR_DELIVERY,
  time: '2025-03-02 20:00:00',
};

const mockLogistic5: LogisticsItem = {
  icon: $r('app.media.ic_car'),
  status: 4,
  desc: MOCK_LOGISTICS_DESC_SIGNED,
  time: '2025-03-03 10:00:00',
};

export const mockExpress: OrderExpressInfo = {
  orderId: '',
  expressName: resolveResourceToString(MOCK_EXPRESS_NAME_XX),
  expressNo: 'HW12345678',
  sendPosition: resolveResourceToString(MOCK_CITY_NANJING),
  getPosition: resolveResourceToString(MOCK_ADDRESS_CITY_BEIJING),
  origins: {
    latitude: 31.975,
    longitude: 118.78,
  },
  destination: {
    latitude: 31.976,
    longitude: 118.86,
  },
  waypoints: [
    { longitude: 118.78, latitude: 31.982 },
    { longitude: 118.79, latitude: 31.985 },
    { longitude: 118.80, latitude: 31.978 },
  ],
}

export class MockOrderData {
  static orderList: OrderItem[] = [
    {
      orderInfo: {
        status: 1, // 已取消
        orderNo: '20231012001',
        addressInfo: mockAddress,
        orderTime: 1697020800000, // 2023-10-12 00:00:00
        remark: resolveResourceToString(MOCK_REMARK_SHIP_SOON),
        originalPrice: 200,
        finalPrice: 180,
        discounts: [
          {
            type: 1,
            discountPrice: 20,
          },
        ],
        refundTime: '2023-10-13 10:00:00',
        receivingMethod: 0,
      },
      logisticInfo: [],
      skuInfo: [mockSku1],
    },
    {
      orderInfo: {
        status: 2, // 待发货
        orderNo: '20231012002',
        addressInfo: mockAddress,
        orderTime: 1697020800000, // 2023-10-12 00:00:00
        originalPrice: 200,
        finalPrice: 180,
        receivingMethod: 0,
        discounts: [
          {
            type: 1,
            discountPrice: 20,
          },
        ],
      },
      logisticInfo: [mockLogistic1],
      skuInfo: [mockSku1],
    },
    {
      orderInfo: {
        status: 3, // 待收货
        receivingMethod: 0,
        orderNo: '20231012003',
        addressInfo: mockAddress,
        orderTime: 1697020800000, // 2023-10-12 00:00:00
        remark: resolveResourceToString(MOCK_REMARK_DELIVER_SOON),
        originalPrice: 200,
        finalPrice: 180,
        discounts: [
          {
            type: 1,
            discountPrice: 20,
          },
        ],
      },
      logisticInfo: [mockLogistic3, mockLogistic2, mockLogistic1],
      skuInfo: [mockSku1],
    },
    {
      orderInfo: {
        status: 4, // 待评价
        receivingMethod: 0,
        orderNo: '20231012004',
        addressInfo: mockAddress,
        orderTime: 1697020800000, // 2023-10-12 00:00:00
        remark: resolveResourceToString(MOCK_REMARK_DELIVER_SOON),
        originalPrice: 200,
        finalPrice: 180,
        discounts: [
          {
            type: 1,
            discountPrice: 20,
          },
        ],
      },
      logisticInfo: [
        mockLogistic5,
        mockLogistic4,
        mockLogistic3,
        mockLogistic2,
        mockLogistic1,
      ],
      skuInfo: [mockSku1],
    },
    {
      orderInfo: {
        status: 4, // 待评价
        receivingMethod: 0,
        orderNo: '20231112004',
        addressInfo: mockAddress,
        orderTime: 1697020800000, // 2023-10-12 00:00:00
        remark: resolveResourceToString(MOCK_REMARK_DELIVER_SOON),
        originalPrice: 600,
        finalPrice: 580,
        discounts: [
          {
            type: 1,
            discountPrice: 20,
          },
        ],
      },
      logisticInfo: [
        mockLogistic5,
        mockLogistic4,
        mockLogistic3,
        mockLogistic2,
        mockLogistic1,
      ],
      skuInfo: [mockSku1, mockSku2],
    },
    {
      orderInfo: {
        status: 6, // 退款/售后
        receivingMethod: 1,
        orderNo: '20231012005',
        addressInfo: mockAddress,
        orderTime: 1697020800000, // 2023-10-12 00:00:00
  remark: resolveResourceToString(MOCK_REMARK_ITEM_PROBLEM_REFUND),
        originalPrice: 200,
        finalPrice: 180,
        discounts: [
          {
            type: 1,
            discountPrice: 20,
          },
        ],
        refundTime: '2023-10-13 10:00:00',
      },
      logisticInfo: [
        {
          icon: $r('app.media.ic_car'),
          status: 4,
          desc: MOCK_LOGISTICS_DESC_SELF_PICKUP,
          time: '2025-03-03 10:00:00',
        }
      ],
      skuInfo: [mockSku1],
    },
    {
      orderInfo: {
        status: 7, // 已退款
        receivingMethod: 1,
        orderNo: '20231012006',
        addressInfo: mockAddress,
        orderTime: 1697020800000, // 2023-10-12 00:00:00
  remark: resolveResourceToString(MOCK_REMARK_ITEM_PROBLEM_REFUND),
        originalPrice: 200,
        finalPrice: 180,
        discounts: [
          {
            type: 1,
            discountPrice: 20,
          },
        ],
        refundTime: '2023-10-13 10:00:00',
      },
      logisticInfo: [
        mockLogistic5,
        mockLogistic4,
        mockLogistic3,
        mockLogistic2,
        mockLogistic1,
      ],
      skuInfo: [mockSku1],
    },
  ];
  static  DEFAULT_LATITUDE = 31.97;
  static  DEFAULT_LONGITUDE = 118.75;
}
