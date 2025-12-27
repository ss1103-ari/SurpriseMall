import { ProductOperationType, ReviewMediaType } from './Enums';
import type { ResourceStr } from 'lib_foundation';

export interface ProductInfo {
  id: string;
  banners: ResourceStr[];
  price: string;
  dashPrice: string;
  sales: ResourceStr;
  title: ResourceStr;
  tags: ResourceStr[];
  logistics: ProductServiceItem[];
  service: ProductServiceItem[];
  pictures: ResourceStr[];
  selectionInfo: ProductSelectionInfo;
}

export interface ProductServiceItem {
  icon: ResourceStr;
  content: ResourceStr;
}

export interface ProductSelectionInfo {
  defaultBanner: ResourceStr;
  basicPrice: string;
  priceRange: string;
  priceRemark: ResourceStr;
  totalPriceRemark: ResourceStr;
  services: ResourceStr[];
  skuItems: SkuItem[];
  specOptions: SpecOption[];
  specOptionWithImage: SpecOption | null;
}

export interface SkuItem {
  skuCode: string; // 库存保持单元编码 (唯一)
  specs: Record<string, string>; // 规格组合 (key to uuid)
  stock: number;
  price: number;
  dashPrice: number;
}

export interface SpecValue {
  id: string;
  text: ResourceStr;
  image?: ResourceStr;
}

export interface SpecOption {
  key: string;
  label: ResourceStr;
  values: SpecValue[];
}

export interface ProductReviewItem {
  productId: string;
  userAvatar: ResourceStr;
  userName: ResourceStr;
  skuCode: string;
  skuDesc: ResourceStr[];
  rating: number;
  date: number; //时间戳
  content: ResourceStr;
  mediaList: ReviewMediaItem[];
}

export interface ReviewMediaItem {
  uri: ResourceStr;
  type: ReviewMediaType;
}

export interface ProductReviewResp {
  reviewList: ProductReviewItem[];
  curPage: number;
  total: number;
  isFinal: boolean;
}

export interface ProductSaleOptions {
  productId: string;
  isLogin: boolean;
  cartProdNum?: number;
  operationType?: ProductOperationType;
  productInfo?: ProductInfo;
  clickCart?: () => void;
  handleAddCart?: (skuCode: string, count: number) => void;
  handlePayNow?: (skuCode: string, count: number) => void;
  handleNotLogin?: () => void;
  getProductInfo?: (data: ProductInfo) => void;
}
