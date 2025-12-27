import { ReviewMediaType } from './Enums';
import type { ResourceStr } from 'lib_foundation';

export interface ProductReviewItem {
  productId: string;
  userAvatar: ResourceStr;
  userName: string;
  skuCode: string;
  skuDesc: string[];
  rating: number;
  date: number; //时间戳
  content: string;
  mediaList: ReviewMediaItem[];
}

export interface ReviewMediaItem {
  uri: ResourceStr;
  type: ReviewMediaType;
}

export interface OrderSkuItem {
  productId: string;
  skuCode: string;
  skuDesc: ResourceStr;
  count: number;
  banner: ResourceStr;
  title: ResourceStr;
  serviceDesc: ResourceStr;
  dashPrice: number;
  price: number;
}

export interface ReviewDraft {
  shipmentRating: number;
  serviceRating: number;
  feedback: string;
  date: number;
  reviewList: SkuReview[];
}

export interface SkuReview {
  productId: string;
  skuCode: string;
  skuDesc: string;
  rating: number;
  content: string;
  mediaList: ReviewMediaItem[];
}
