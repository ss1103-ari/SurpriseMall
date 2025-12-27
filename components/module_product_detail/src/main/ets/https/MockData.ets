import { ReviewMediaType } from '../commons/Enums';
import { ProductInfo, ProductReviewItem } from '../commons/Types';

const MOCK_PRODUCT_SALES_3000: ResourceStr = $r('app.string.mock_product_sales_3000_plus');
const MOCK_PRODUCT_SALES_5000: ResourceStr = $r('app.string.mock_product_sales_5000_plus');

const MOCK_PRODUCT_TITLE_1: ResourceStr = $r('app.string.mock_product_detail_title_1');
const MOCK_PRODUCT_TITLE_2: ResourceStr = $r('app.string.mock_product_detail_title_2');

const MOCK_PRODUCT_TAG_RETURN_SHIPPING_DISCOUNT_5: ResourceStr = $r('app.string.mock_product_detail_tag_return_shipping_discount_5');
const MOCK_PRODUCT_TAG_7DAYS_NO_REASON: ResourceStr = $r('app.string.mock_product_detail_tag_7days_no_reason');

const MOCK_PRODUCT_LOGISTICS_48H_FREE_SHIPPING: ResourceStr = $r('app.string.mock_product_detail_logistics_48h_free_shipping');
const MOCK_PRODUCT_LOGISTICS_24H: ResourceStr = $r('app.string.mock_product_detail_logistics_24h_ship');
const MOCK_PRODUCT_SERVICE_FREIGHT_INSURANCE_7DAYS: ResourceStr = $r('app.string.mock_product_detail_service_freight_insurance_7days');
const MOCK_PRODUCT_LOGISTICS_48H: ResourceStr = $r('app.string.mock_product_detail_logistics_48h_ship');

const MOCK_PRODUCT_PRICE_REMARK_PAID: ResourceStr = $r('app.string.mock_product_detail_price_remark_paid');
const MOCK_PRODUCT_TOTAL_PRICE_REMARK_PAID: ResourceStr = $r('app.string.mock_product_detail_total_price_remark_paid');

const MOCK_PRODUCT_SPEC_LABEL_SIZE: ResourceStr = $r('app.string.mock_product_detail_spec_label_size');
const MOCK_PRODUCT_SPEC_LABEL_COLOR: ResourceStr = $r('app.string.mock_product_detail_spec_label_color');

const MOCK_PRODUCT_COLOR_PINK: ResourceStr = $r('app.string.mock_product_color_pink');
const MOCK_PRODUCT_COLOR_WHITE: ResourceStr = $r('app.string.mock_product_color_white');
const MOCK_PRODUCT_COLOR_YELLOW: ResourceStr = $r('app.string.mock_product_color_yellow');
const MOCK_PRODUCT_COLOR_GREEN: ResourceStr = $r('app.string.mock_product_color_green');
const MOCK_PRODUCT_COLOR_BLACK: ResourceStr = $r('app.string.mock_product_color_black');
const MOCK_PRODUCT_COLOR_LIGHT_BLUE_LONG_SLEEVE: ResourceStr = $r('app.string.mock_product_color_light_blue_long_sleeve');
const MOCK_PRODUCT_COLOR_DARK_BLUE_LONG_SLEEVE: ResourceStr = $r('app.string.mock_product_color_dark_blue_long_sleeve');

const MOCK_REVIEW_USER_ZHANG: ResourceStr = $r('app.string.mock_review_user_zhang');
const MOCK_REVIEW_USER_LI: ResourceStr = $r('app.string.mock_review_user_li');
const MOCK_REVIEW_USER_XIAO: ResourceStr = $r('app.string.mock_review_user_xiao');

const MOCK_REVIEW_CONTENT_1: ResourceStr = $r('app.string.mock_review_content_1');
const MOCK_REVIEW_CONTENT_2: ResourceStr = $r('app.string.mock_review_content_2');
const MOCK_REVIEW_CONTENT_3: ResourceStr = $r('app.string.mock_review_content_3');

export const PRODUCT_ITEM1: ProductInfo = {
  id: 'product_10001',
  banners: [
    $r('app.media.mock_pink'),
    $r('app.media.mock_white'),
    $r('app.media.mock_yellow'),
  ],
  price: '188',
  dashPrice: '200',
  sales: MOCK_PRODUCT_SALES_3000,
  title: MOCK_PRODUCT_TITLE_1,
  tags: [MOCK_PRODUCT_TAG_RETURN_SHIPPING_DISCOUNT_5],
  logistics: [
    {
      icon: $r('app.media.ic_truck'),
      content: MOCK_PRODUCT_LOGISTICS_48H_FREE_SHIPPING,
    },
  ],
  service: [{ icon: $r('app.media.ic_heart'), content: MOCK_PRODUCT_SERVICE_FREIGHT_INSURANCE_7DAYS }],
  pictures: [
    $r('app.media.mock_pink'),
    $r('app.media.mock_white'),
    $r('app.media.mock_yellow'),
    $r('app.media.mock_green'),
  ],
  selectionInfo: {
    defaultBanner: $r('app.media.mock_pink'),
    basicPrice: '188',
    priceRange: '188-200',
  priceRemark: MOCK_PRODUCT_PRICE_REMARK_PAID,
  totalPriceRemark: MOCK_PRODUCT_TOTAL_PRICE_REMARK_PAID,
  services: [MOCK_PRODUCT_SERVICE_FREIGHT_INSURANCE_7DAYS, MOCK_PRODUCT_LOGISTICS_48H],
    skuItems: [
      {
        skuCode: 'sku_100001',
        specs: { 'size': 'uuid_160_80A', 'color': 'uuid_pink' },
        stock: 10,
        price: 188,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100002',
        specs: { 'size': 'uuid_165_84A', 'color': 'uuid_pink' },
        stock: 10,
        price: 188,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100003',
        specs: { 'size': 'uuid_170_88A', 'color': 'uuid_pink' },
        stock: 10,
        price: 188,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100004',
        specs: { 'size': 'uuid_160_80A', 'color': 'uuid_white' },
        stock: 10,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100005',
        specs: { 'size': 'uuid_165_84A', 'color': 'uuid_white' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100006',
        specs: { 'size': 'uuid_170_88A', 'color': 'uuid_white' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100007',
        specs: { 'size': 'uuid_160_80A', 'color': 'uuid_stripe' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100008',
        specs: { 'size': 'uuid_165_84A', 'color': 'uuid_stripe' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100009',
        specs: { 'size': 'uuid_170_88A', 'color': 'uuid_stripe' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100010',
        specs: { 'size': 'uuid_160_80A', 'color': 'uuid_green' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100011',
        specs: { 'size': 'uuid_165_84A', 'color': 'uuid_green' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
      {
        skuCode: 'sku_100012',
        specs: { 'size': 'uuid_170_88A', 'color': 'uuid_green' },
        stock: 0,
        price: 200,
        dashPrice: 200,
      },
    ],
    specOptions: [
      {
        key: 'size',
        label: MOCK_PRODUCT_SPEC_LABEL_SIZE,
        values: [
          { id: 'uuid_160_80A', text: '160/80A' },
          { id: 'uuid_165_84A', text: '165/84A' },
          { id: 'uuid_170_88A', text: '170/88A' },
        ],
      },
    ],
    specOptionWithImage: {
      key: 'color',
      label: MOCK_PRODUCT_SPEC_LABEL_COLOR,
      values: [
        {
          id: 'uuid_pink',
          text: MOCK_PRODUCT_COLOR_PINK,
          image: $r('app.media.mock_pink'),
        },
        {
          id: 'uuid_white',
          text: MOCK_PRODUCT_COLOR_WHITE,
          image: $r('app.media.mock_white'),
        },
        {
          id: 'uuid_stripe',
          text: MOCK_PRODUCT_COLOR_YELLOW,
          image: $r('app.media.mock_yellow'),
        },
        {
          id: 'uuid_green',
          text: MOCK_PRODUCT_COLOR_GREEN,
          image: $r('app.media.mock_green'),
        },
      ],
    },
  },
};

export const PRODUCT_ITEM2: ProductInfo = {
  id: 'product_20001',
  banners: [],
  price: '98',
  dashPrice: '128',
  sales: MOCK_PRODUCT_SALES_5000,
  title: MOCK_PRODUCT_TITLE_2,
  tags: [MOCK_PRODUCT_TAG_7DAYS_NO_REASON],
  logistics: [
    { icon: $r('app.media.ic_truck'), content: MOCK_PRODUCT_LOGISTICS_24H },
  ],
  service: [{ icon: $r('app.media.ic_heart'), content: MOCK_PRODUCT_SERVICE_FREIGHT_INSURANCE_7DAYS }],
  pictures: [
    $r('app.media.mock2_white'),
    $r('app.media.mock2_shirt'),
    $r('app.media.mock2_blue'),
    $r('app.media.mock2_black'),
  ],
  selectionInfo: {
    defaultBanner: $r('app.media.mock2_white'),
    basicPrice: '98',
    priceRange: '98-128',
  priceRemark: MOCK_PRODUCT_PRICE_REMARK_PAID,
  totalPriceRemark: MOCK_PRODUCT_TOTAL_PRICE_REMARK_PAID,
  services: [MOCK_PRODUCT_SERVICE_FREIGHT_INSURANCE_7DAYS, MOCK_PRODUCT_LOGISTICS_48H],
    skuItems: [
      {
        skuCode: 'sku_200001',
        specs: { 'size': 'S', 'color': 'uuid_black' },
        stock: 10,
        price: 98,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200002',
        specs: { 'size': 'M', 'color': 'uuid_black' },
        stock: 10,
        price: 98,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200003',
        specs: { 'size': 'L', 'color': 'uuid_black' },
        stock: 10,
        price: 98,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200004',
        specs: { 'size': 'S', 'color': 'uuid_white' },
        stock: 10,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200005',
        specs: { 'size': 'M', 'color': 'uuid_white' },
        stock: 0,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200006',
        specs: { 'size': 'L', 'color': 'uuid_white' },
        stock: 0,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200007',
        specs: { 'size': 'S', 'color': 'uuid_blue' },
        stock: 0,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200008',
        specs: { 'size': 'M', 'color': 'uuid_blue' },
        stock: 10,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200009',
        specs: { 'size': 'L', 'color': 'uuid_blue' },
        stock: 0,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200010',
        specs: { 'size': 'S', 'color': 'uuid_shirt' },
        stock: 0,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200011',
        specs: { 'size': 'M', 'color': 'uuid_shirt' },
        stock: 0,
        price: 128,
        dashPrice: 128,
      },
      {
        skuCode: 'sku_200012',
        specs: { 'size': 'L', 'color': 'uuid_shirt' },
        stock: 0,
        price: 128,
        dashPrice: 128,
      },
    ],
    specOptions: [
      {
        key: 'size',
        label: MOCK_PRODUCT_SPEC_LABEL_SIZE,
        values: [
          { id: 'S', text: 'S' },
          { id: 'M', text: 'M' },
          { id: 'L', text: 'L' },
        ],
      },
    ],
    specOptionWithImage: {
      key: 'color',
      label: MOCK_PRODUCT_SPEC_LABEL_COLOR,
      values: [
        {
          id: 'uuid_black',
          text: MOCK_PRODUCT_COLOR_BLACK,
          image: $r('app.media.mock2_black'),
        },
        {
          id: 'uuid_white',
          text: MOCK_PRODUCT_COLOR_WHITE,
          image: $r('app.media.mock2_white'),
        },
        {
          id: 'uuid_blue',
          text: MOCK_PRODUCT_COLOR_LIGHT_BLUE_LONG_SLEEVE,
          image: $r('app.media.mock2_blue'),
        },
        {
          id: 'uuid_shirt',
          text: MOCK_PRODUCT_COLOR_DARK_BLUE_LONG_SLEEVE,
          image: $r('app.media.mock2_shirt'),
        },
      ],
    },
  },
};

export function getProductListMock(): ProductInfo[] {
  let arr: ProductInfo[] = [];
  for (let index = 0; index < 8; index++) {
    const element = JSON.parse(JSON.stringify(PRODUCT_ITEM1)) as ProductInfo;
    element.id = `product_1000${index + 1}`;
    const bannerList: ResourceStr[] = [
      $r('app.media.mock_pink'),
      $r('app.media.mock_white'),
      $r('app.media.mock_yellow'),
      $r('app.media.mock_green'),
    ];
    const first = bannerList.splice(index % 4, 1);
    bannerList.unshift(...first);
    element.banners = bannerList;
    arr.push(element);
  }
  for (let index = 0; index < 8; index++) {
    const element = JSON.parse(JSON.stringify(PRODUCT_ITEM2)) as ProductInfo;
    element.id = `product_2000${index + 1}`;
    const bannerList: ResourceStr[] = [
      $r('app.media.mock2_black'),
      $r('app.media.mock2_blue'),
      $r('app.media.mock2_shirt'),
      $r('app.media.mock2_white'),
    ];
    const first = bannerList.splice(index % 4, 1);
    bannerList.unshift(...first);
    element.banners = bannerList;
    arr.push(element);
  }
  return arr;
}

export const REVIEW_ITEM_MOCK1: ProductReviewItem = {
  productId: 'product_10001',
  userAvatar: $r('app.media.ic_default_avatar'),
  userName: MOCK_REVIEW_USER_ZHANG,
  skuCode: 'sku_100012',
  skuDesc: ['170/88A', MOCK_PRODUCT_COLOR_GREEN],
  rating: 5,
  date: 1704220800000, // 2023-11-01 00:00:00
  content: MOCK_REVIEW_CONTENT_1,
  mediaList: [],
};

export const REVIEW_ITEM_MOCK2: ProductReviewItem = {
  productId: 'product_10001',
  userAvatar: $r('app.media.ic_default_avatar'),
  userName: MOCK_REVIEW_USER_LI,
  skuCode: 'sku_100005',
  skuDesc: ['165/84A', MOCK_PRODUCT_COLOR_WHITE],
  rating: 4,
  date: 1703616000000, // 2023-10-25 00:00:00
  content: MOCK_REVIEW_CONTENT_2,
  mediaList: [],
};

export const REVIEW_ITEM_MOCK3: ProductReviewItem = {
  productId: 'product_10001',
  userAvatar: $r('app.media.ic_default_avatar'),
  userName: MOCK_REVIEW_USER_XIAO,
  skuCode: 'sku_100004',
  skuDesc: ['160/80A', MOCK_PRODUCT_COLOR_WHITE],
  rating: 5,
  date: 1704393600000, // 2023-11-02 00:00:00
  content: MOCK_REVIEW_CONTENT_3,
  mediaList: [],
};
