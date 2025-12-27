import { BaseResponse } from './BaseResponse';
import type { ResourceStr } from 'lib_foundation';

export interface ProductSkuItem {
  productId: string;
  skuCode: string;
  skuDesc: ResourceStr;
  stock: number;
  banner: string;
  title: ResourceStr;
  serviceDesc: ResourceStr;
  price: number;
  dashPrice?: number;
}

export interface LabelItem {
  preset: number;
  data: ResourceStr;
}

export interface ProductCardItem {
  categoryId: string;
  productId: string;
  price: number;
  dashPrice?: number;
  title: ResourceStr;
  banner: ResourceStr;
  promotion: ResourceStr[];
  label: LabelItem[];
  summary: ProductItemSummary;
  sales: number;
}

export interface ProductItemSummary {
  size: ResourceStr[];
  minPrice: number;
  maxPrice: number;
  place: ResourceStr;
}

export interface ProductListResp extends BaseResponse {
  list: ProductCardItem[];
  curPage: number;
  total: number;
  isFinal: boolean;
}

export interface ProductCollectStatusResp extends BaseResponse {
  status: number; // 0:未收藏 1：已收藏
}
