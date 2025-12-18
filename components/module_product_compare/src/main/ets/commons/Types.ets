/**
 * 商品对比功能的类型定义
 */

/**
 * 待对比的商品项
 */
export interface CompareProductItem {
  id: string;                    // 商品ID
  skuCode: string;              // SKU编码
  title: string;                // 商品标题
  banner: ResourceStr;          // 商品图片
  price: number;                // 价格
  dashPrice: number;            // 原价
  rating: number;               // 评分
  ratingCount: number;          // 评价数
  sales: string;                // 销量
  specs?: Record<string, string>; // 规格信息
  selected?: boolean;           // 是否被选中
}

/**
 * 对比参数项
 */
export interface CompareParameter {
  name: string;                 // 参数名称
  values: Record<string, string>; // 不同商品的参数值 {skuCode: value}
}

/**
 * 对比结果
 */
export interface CompareResult {
  selectedProducts: CompareProductItem[];
  parameters: CompareParameter[];
}

/**
 * 对比配置选项
 */
export interface CompareSheetOptions {
  selectedProducts?: CompareProductItem[];
  onConfirm?: (selected: CompareProductItem[]) => void;
  onClose?: () => void;
  maxCompareCount?: number;
}
