/**
 * 分类统计和数据可视化工具
 * 用于生成价格分布数据和图表数据
 */

import { ProductSummaryItem, PriceDistribution, CategoryStatistics } from '../commons/Types';

export class CategoryStatisticsUtil {
  /**
   * 计算价格范围分布
   */
  static calculatePriceDistribution(products: ProductSummaryItem[]): PriceDistribution[] {
    if (products.length === 0) {
      return [];
    }

    const prices = products
      .map(p => p.price || 0)
      .filter(p => p > 0)
      .sort((a, b) => a - b);

    if (prices.length === 0) {
      return [];
    }

    // 定义价格范围
    interface PriceRange {
      min: number;
      max: number;
      label: string;
    }
    const ranges: PriceRange[] = [
      { min: 0, max: 100, label: '0-100元' },
      { min: 100, max: 300, label: '100-300元' },
      { min: 300, max: 500, label: '300-500元' },
      { min: 500, max: 1000, label: '500-1000元' },
      { min: 1000, max: 999999, label: '1000元+' }
    ];

    const distribution: PriceDistribution[] = ranges.map((range: PriceRange): PriceDistribution => {
      const count = prices.filter((p: number) => p >= range.min && p < range.max).length;
      const item: PriceDistribution = {
        range: range.label,
        count: count,
        percentage: (count / products.length) * 100
      };
      return item;
    }).filter((item: PriceDistribution) => item.count > 0);

    return distribution;
  }

  /**
   * 计算分类统计数据
   */
  static calculateCategoryStatistics(
    categoryId: string,
    categoryName: string,
    products: ProductSummaryItem[]
  ): CategoryStatistics {
    const priceDistribution = CategoryStatisticsUtil.calculatePriceDistribution(products);
    const prices: number[] = products.map((p: ProductSummaryItem) => p.price || 0).filter((p: number) => p > 0);
    const avgPrice = prices.length > 0 ? prices.reduce((a: number, b: number) => a + b, 0) / prices.length : 0;
    const ratings: number[] = products.map((p: ProductSummaryItem) => p.rating || 0).filter((r: number) => r > 0);
    const avgRating = ratings.length > 0 ? ratings.reduce((a: number, b: number) => a + b, 0) / ratings.length : 0;
    const sales: number[] = products.map((p: ProductSummaryItem) => {
      const salesStr = p.sales || '0';
      const match = salesStr.match(/\d+/);
      return match ? parseInt(match[0]) : 0;
    });
    const totalSales = sales.reduce((a: number, b: number) => a + b, 0);

    const result: CategoryStatistics = {
      categoryId,
      categoryName,
      totalProducts: products.length,
      avgPrice: Math.round(avgPrice * 100) / 100,
      priceDistribution,
      avgRating: Math.round(avgRating * 100) / 100,
      totalSales
    };
    return result;
  }

  /**
   * 生成雷达图数据
   * 返回5个维度的数据：价格、销量、评分、库存、新品率
   */
  static generateRadarChartData(stats: CategoryStatistics) {
    interface RadarChartData {
      dimensions: string[];
      values: number[];
    }
    const maxPrice = 1000;
    const normalizedPrice = Math.min(stats.avgPrice, maxPrice) / maxPrice * 100;
    const normalizedSales = Math.min(stats.totalSales / 1000, 100);
    const normalizedRating = (stats.avgRating / 5) * 100;
    const avgStock = Math.min(stats.totalProducts * 10, 100);
    const newProductRate = Math.min(stats.totalProducts * 5, 100);

    const radarData: RadarChartData = {
      dimensions: ['价格', '销量', '评分', '库存', '活跃度'],
      values: [
        100 - normalizedPrice, // 价格越低越好，所以取反
        normalizedSales,
        normalizedRating,
        avgStock,
        newProductRate
      ]
    };
    return radarData;
  }

  /**
   * 获取价格段显示标签
   */
  static getPriceRangeLabels(): string[] {
    return ['0-100', '100-300', '300-500', '500-1000', '1000+'];
  }

  /**
   * 格式化价格分布数据用于展示
   */
  static formatPriceDistribution(dist: PriceDistribution[]) {
    interface FormattedDistribution {
      labels: string[];
      values: number[];
    }
    const formattedData: FormattedDistribution = {
      labels: dist.map((d: PriceDistribution) => d.range),
      values: dist.map((d: PriceDistribution) => d.percentage)
    };
    return formattedData;
  }
}
