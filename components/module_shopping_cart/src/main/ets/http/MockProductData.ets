import type { ProductSkuItem } from '../commons/Model';
import { resolveResourceToString, type ResourceStr } from 'lib_foundation';

function buildSkuDesc(colorKey: ResourceStr, size: string): string {
  const color = resolveResourceToString(colorKey);
  const semicolon = resolveResourceToString($r('app.string.symbol_semicolon'));
  return color + semicolon + size;
}

export class MockProductData {
  public static readonly PRODUCT_SKU_TABLE: ProductSkuItem[] = [
    {
      skuCode: 'sku_100001',
      productId: 'product_10001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_pink'), '160/80A'),
      stock: 10,
      banner: $r('app.media.mock_pink'),
      title: $r('app.string.mock_product_title_1'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 188,
      dashPrice: 200,
    },
    {
      skuCode: 'sku_100002',
      productId: 'product_10001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_pink'), '165/84A'),
      stock: 10,
      banner: $r('app.media.mock_pink'),
      title: $r('app.string.mock_product_title_1'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 188,
    },
    {
      skuCode: 'sku_100003',
      productId: 'product_10001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_pink'), '170/88A'),
      stock: 10,
      banner: $r('app.media.mock_pink'),
      title: $r('app.string.mock_product_title_1'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 188,
    },
    {
      skuCode: 'sku_100004',
      productId: 'product_10001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_white'), '160/80A'),
      stock: 10,
      banner: $r('app.media.mock_white'),
      title: $r('app.string.mock_product_title_1'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 200,
    },
    {
      skuCode: 'sku_200001',
      productId: 'product_20001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_black'), 'S'),
      stock: 10,
      banner: $r('app.media.mock2_black'),
      title: $r('app.string.mock_product_title_2'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 98,
    },
    {
      skuCode: 'sku_200002',
      productId: 'product_20001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_black'), 'M'),
      stock: 10,
      banner: $r('app.media.mock2_black'),
      title: $r('app.string.mock_product_title_2'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 200,
    },
    {
      skuCode: 'sku_200003',
      productId: 'product_20001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_black'), 'L'),
      stock: 10,
      banner: $r('app.media.mock2_black'),
      title: $r('app.string.mock_product_title_2'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 98,
    },
    {
      skuCode: 'sku_200004',
      productId: 'product_20001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_white'), 'S'),
      stock: 10,
      banner: $r('app.media.mock2_white'),
      title: $r('app.string.mock_product_title_2'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 128,
    },
    {
      skuCode: 'sku_200008',
      productId: 'product_20001',
      skuDesc: buildSkuDesc($r('app.string.mock_product_color_light_blue_long_sleeve'), 'S'),
      stock: 10,
      banner: $r('app.media.mock2_blue'),
      title: $r('app.string.mock_product_title_2'),
      serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
      price: 128,
    },
  ];
}
