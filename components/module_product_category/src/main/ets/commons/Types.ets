import type { ResourceStr } from 'lib_foundation';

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
  price?: number;
  rating?: number;
  ratingCount?: number;
  sales?: string;
  dashPrice?: number;
  skuCode?: string;
}

// 价格分布数据
export interface PriceDistribution {
  range: string;        // 价格范围（如 '0-100'）
  count: number;        // 该范围内的商品数量
  percentage: number;   // 百分比
}

// 分类统计数据
export interface CategoryStatistics {
  categoryId: string;
  categoryName: string;
  totalProducts: number;
  avgPrice: number;
  priceDistribution: PriceDistribution[];
  avgRating: number;
  totalSales: number;
}

