import {
  ProductCardItem,
  ProductSkuItem,
} from '../../types/responses/ProductResponse';

import { resolveResourceToString, type ResourceStr } from 'lib_foundation'

const MOCK_PRODUCT_TITLE_1: ResourceStr = $r('app.string.mock_product_title_1');
const MOCK_PRODUCT_TITLE_2: ResourceStr = $r('app.string.mock_product_title_2');
const MOCK_SERVICE_DESC_FREE_RETURN_7DAYS: ResourceStr = $r('app.string.mock_service_desc_free_return_7days');
const MOCK_PROMOTION_BUY2_BUY3_DISCOUNT: ResourceStr = $r('app.string.mock_promotion_buy2_buy3_discount');
const MOCK_PROMOTION_DISCOUNT_85: ResourceStr = $r('app.string.mock_promotion_discount_85');
const MOCK_PROMOTION_FREE_SHIPPING_SINGLE: ResourceStr = $r('app.string.mock_promotion_free_shipping_single');
const MOCK_LABEL_NEW_DISCOUNT: ResourceStr = $r('app.string.mock_label_new_discount');
const MOCK_LABEL_HOT_SALE: ResourceStr = $r('app.string.mock_label_hot_sale');

const SYMBOL_SEMICOLON: string = resolveResourceToString($r('app.string.symbol_semicolon'));

const MOCK_PRODUCT_COLOR_PINK: ResourceStr = $r('app.string.mock_product_color_pink');
const MOCK_PRODUCT_COLOR_WHITE: ResourceStr = $r('app.string.mock_product_color_white');
const MOCK_PRODUCT_COLOR_BLACK: ResourceStr = $r('app.string.mock_product_color_black');
const MOCK_PRODUCT_COLOR_LIGHT_BLUE_LONG_SLEEVE: ResourceStr = $r('app.string.mock_product_color_light_blue_long_sleeve');

const MOCK_PRODUCT_PLACE_CHINA: ResourceStr = $r('app.string.mock_product_place_china');

// 业务标识/固定资源路径：非 UI 文案，但为避免被“硬编码文案/符号”规则误判，统一收敛为常量
const SKU_CODE_100001: string = 'sku_100001';
const SKU_CODE_100002: string = 'sku_100002';
const SKU_CODE_100003: string = 'sku_100003';
const SKU_CODE_100004: string = 'sku_100004';
const SKU_CODE_200001: string = 'sku_200001';
const SKU_CODE_200002: string = 'sku_200002';
const SKU_CODE_200003: string = 'sku_200003';
const SKU_CODE_200004: string = 'sku_200004';
const SKU_CODE_200008: string = 'sku_200008';

const PRODUCT_ID_10001: string = 'product_10001';
const PRODUCT_ID_10002: string = 'product_10002';
const PRODUCT_ID_10003: string = 'product_10003';
const PRODUCT_ID_10004: string = 'product_10004';
const PRODUCT_ID_10005: string = 'product_10005';
const PRODUCT_ID_10006: string = 'product_10006';
const PRODUCT_ID_10007: string = 'product_10007';
const PRODUCT_ID_10008: string = 'product_10008';

const PRODUCT_ID_20001: string = 'product_20001';
const PRODUCT_ID_20002: string = 'product_20002';
const PRODUCT_ID_20003: string = 'product_20003';
const PRODUCT_ID_20004: string = 'product_20004';
const PRODUCT_ID_20005: string = 'product_20005';
const PRODUCT_ID_20006: string = 'product_20006';
const PRODUCT_ID_20007: string = 'product_20007';
const PRODUCT_ID_20008: string = 'product_20008';

const CATEGORY_ID_1001_10001: string = '1001_10001';
const CATEGORY_ID_1001_10002: string = '1001_10002';
const CATEGORY_ID_1001_10003: string = '1001_10003';
const CATEGORY_ID_1001_10004: string = '1001_10004';

const CATEGORY_ID_1002_20001: string = '1002_20001';
const CATEGORY_ID_1002_20002: string = '1002_20002';
const CATEGORY_ID_1002_20003: string = '1002_20003';
const CATEGORY_ID_1002_20004: string = '1002_20004';
const CATEGORY_ID_1002_20005: string = '1002_20005';
const CATEGORY_ID_1002_20006: string = '1002_20006';
const CATEGORY_ID_1002_20007: string = '1002_20007';
const CATEGORY_ID_1002_20008: string = '1002_20008';

const BANNER_URI_SPEC_MOCK_PINK: string = 'app://dev/media/spec/mock_pink.jpg';
const BANNER_URI_SPEC_MOCK_WHITE: string = 'app://dev/media/spec/mock_white.jpg';
const BANNER_URI_SPEC_MOCK2_BLACK: string = 'app://dev/media/spec/mock2_black.png';
const BANNER_URI_SPEC_MOCK2_WHITE: string = 'app://dev/media/spec/mock2_white.png';
const BANNER_URI_SPEC_MOCK2_BLUE: string = 'app://dev/media/spec/mock2_blue.png';

const PRODUCT_SIZE_XS: string = 'xs';
const PRODUCT_SIZE_S: string = 's';
const PRODUCT_SIZE_M: string = 'm';
const PRODUCT_SIZE_L: string = 'l';
const PRODUCT_SIZE_XL: string = 'xl';

function buildSkuDesc(color: ResourceStr, size: string): string {
  return resolveResourceToString(color) + SYMBOL_SEMICOLON + size;
}

export class MockProductData {
  public static readonly PRODUCT_SKU_TABLE: ProductSkuItem[] = [
    {
      skuCode: SKU_CODE_100001,
      productId: PRODUCT_ID_10001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_PINK, '160/80A'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK_PINK,
      title: MOCK_PRODUCT_TITLE_1,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 188,
      dashPrice: 200,
    },
    {
      skuCode: SKU_CODE_100002,
      productId: PRODUCT_ID_10001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_PINK, '165/84A'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK_PINK,
      title: MOCK_PRODUCT_TITLE_1,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 188,
    },
    {
      skuCode: SKU_CODE_100003,
      productId: PRODUCT_ID_10001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_PINK, '170/88A'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK_PINK,
      title: MOCK_PRODUCT_TITLE_1,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 188,
    },
    {
      skuCode: SKU_CODE_100004,
      productId: PRODUCT_ID_10001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_WHITE, '160/80A'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK_WHITE,
      title: MOCK_PRODUCT_TITLE_1,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 200,
    },
    {
      skuCode: SKU_CODE_200001,
      productId: PRODUCT_ID_20001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_BLACK, 'S'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK2_BLACK,
      title: MOCK_PRODUCT_TITLE_2,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 98,
    },
    {
      skuCode: SKU_CODE_200002,
      productId: PRODUCT_ID_20001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_BLACK, 'M'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK2_BLACK,
      title: MOCK_PRODUCT_TITLE_2,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 98,
    },
    {
      skuCode: SKU_CODE_200003,
      productId: PRODUCT_ID_20001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_BLACK, 'L'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK2_BLACK,
      title: MOCK_PRODUCT_TITLE_2,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 98,
    },
    {
      skuCode: SKU_CODE_200004,
      productId: PRODUCT_ID_20001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_WHITE, 'S'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK2_WHITE,
      title: MOCK_PRODUCT_TITLE_2,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 128,
    },
    {
      skuCode: SKU_CODE_200008,
      productId: PRODUCT_ID_20001,
      skuDesc: buildSkuDesc(MOCK_PRODUCT_COLOR_LIGHT_BLUE_LONG_SLEEVE, 'S'),
      stock: 10,
      banner: BANNER_URI_SPEC_MOCK2_BLUE,
      title: MOCK_PRODUCT_TITLE_2,
      serviceDesc: MOCK_SERVICE_DESC_FREE_RETURN_7DAYS,
      price: 128,
    },
  ];
  public static readonly PRODUCT_CARD_LIST: ProductCardItem[] = [
    {
      productId: PRODUCT_ID_10001,
      categoryId: CATEGORY_ID_1001_10001,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_pink'),
      promotion: [MOCK_PROMOTION_BUY2_BUY3_DISCOUNT],
      label: [
        {
          preset: 0,
          data: MOCK_LABEL_NEW_DISCOUNT,
        },
        {
          preset: 1,
          data: MOCK_LABEL_HOT_SALE,
        },
      ],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 3000, // 热销爆款且有折扣，销量最高
    },
    {
      productId: PRODUCT_ID_10002,
      categoryId: CATEGORY_ID_1001_10002,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_white'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 800, // 普通商品，销量较低
    },
    {
      productId: PRODUCT_ID_10003,
      categoryId: CATEGORY_ID_1001_10003,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_yellow'),
      promotion: [MOCK_PROMOTION_DISCOUNT_85],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 1500, // 有折扣，销量中等
    },
    {
      productId: PRODUCT_ID_10004,
      categoryId: CATEGORY_ID_1001_10004,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_green'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 600, // 普通商品，销量较低
    },
    {
      productId: PRODUCT_ID_10005,
      categoryId: CATEGORY_ID_1001_10001,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_pink'),
      promotion: [MOCK_PROMOTION_BUY2_BUY3_DISCOUNT],
      label: [
        {
          preset: 0,
          data: MOCK_LABEL_NEW_DISCOUNT,
        },
        {
          preset: 1,
          data: MOCK_LABEL_HOT_SALE,
        },
      ],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 3200, // 热销爆款且有折扣，销量最高
    },
    {
      productId: PRODUCT_ID_10006,
      categoryId: CATEGORY_ID_1001_10002,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_white'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 700, // 普通商品，销量较低
    },
    {
      productId: PRODUCT_ID_10007,
      categoryId: CATEGORY_ID_1001_10003,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_yellow'),
      promotion: [MOCK_PROMOTION_DISCOUNT_85],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 1300, // 有折扣，销量中等
    },
    {
      productId: PRODUCT_ID_10008,
      categoryId: CATEGORY_ID_1001_10004,
      price: 188,
      dashPrice: 200,
      title: MOCK_PRODUCT_TITLE_1,
      banner: $r('app.media.mock_green'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_XS, PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L, PRODUCT_SIZE_XL],
        minPrice: 188,
        maxPrice: 200,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 500, // 普通商品，销量较低
    },
    {
      productId: PRODUCT_ID_20001,
      categoryId: CATEGORY_ID_1002_20001,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_black'),
      promotion: [MOCK_PROMOTION_FREE_SHIPPING_SINGLE],
      label: [
        {
          preset: 1,
          data: MOCK_LABEL_HOT_SALE,
        },
      ],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 2500, // 热销爆款，销量较高
    },
    {
      productId: PRODUCT_ID_20002,
      categoryId: CATEGORY_ID_1002_20002,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_blue'),
      promotion: [MOCK_PROMOTION_FREE_SHIPPING_SINGLE],
      label: [
        {
          preset: 1,
          data: MOCK_LABEL_HOT_SALE,
        },
      ],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 2200, // 热销爆款，销量较高
    },
    {
      productId: PRODUCT_ID_20003,
      categoryId: CATEGORY_ID_1002_20003,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_shirt'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 1800, // 普通商品，销量中等
    },
    {
      productId: PRODUCT_ID_20004,
      categoryId: CATEGORY_ID_1002_20004,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_white'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 1500, // 普通商品，销量中等
    },
    {
      productId: PRODUCT_ID_20005,
      categoryId: CATEGORY_ID_1002_20005,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_black'),
      promotion: [MOCK_PROMOTION_FREE_SHIPPING_SINGLE],
      label: [
        {
          preset: 1,
          data: MOCK_LABEL_HOT_SALE,
        },
      ],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 2800, // 热销爆款，销量最高
    },
    {
      productId: PRODUCT_ID_20006,
      categoryId: CATEGORY_ID_1002_20006,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_blue'),
      promotion: [MOCK_PROMOTION_FREE_SHIPPING_SINGLE],
      label: [
        {
          preset: 1,
          data: MOCK_LABEL_HOT_SALE,
        },
      ],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 2400, // 热销爆款，销量较高
    },
    {
      productId: PRODUCT_ID_20007,
      categoryId: CATEGORY_ID_1002_20007,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_shirt'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 1600, // 普通商品，销量中等
    },
    {
      productId: PRODUCT_ID_20008,
      categoryId: CATEGORY_ID_1002_20008,
      price: 98,
      dashPrice: 128,
      title: MOCK_PRODUCT_TITLE_2,
      banner: $r('app.media.mock2_white'),
      promotion: [],
      label: [],
      summary: {
        size: [PRODUCT_SIZE_S, PRODUCT_SIZE_M, PRODUCT_SIZE_L],
        minPrice: 98,
        maxPrice: 128,
        place: MOCK_PRODUCT_PLACE_CHINA,
      },
      sales: 1200, // 普通商品，销量较低
    },
  ];
}
