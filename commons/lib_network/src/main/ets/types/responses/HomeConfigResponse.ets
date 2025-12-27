import { BaseResponse } from './BaseResponse';
import type { ResourceStr } from 'lib_foundation';

export interface HomeConfigResp extends BaseResponse {
  categoryList: CategoryItem[];
  searchList: ResourceStr[];
}

export interface CategoryProductListResp extends BaseResponse {
  productList: ProductSummaryItem[];
}

export interface CategoryItem {
  id: string;
  label: ResourceStr;
  iconUrl: ResourceStr;
  subCategory?: SubCategoryItem[];
}

export interface SubCategoryItem {
  id: string;
  label: ResourceStr;
}

export interface ProductSummaryItem {
  banner: ResourceStr;
  title: ResourceStr;
  subCategoryId: string;
  id: string;
}
