/**
 * 商品对比管理器
 * 负责管理对比功能的业务逻辑
 */

import { CompareProductItem, CompareParameter } from '../commons/Types';
import { CartIntegration } from './CartIntegration';

// 简单事件总线实现
type CompareEventType = 'update';
type CompareEventListener = () => void;

class CompareEventBus {
  private listeners: Map<CompareEventType, Set<CompareEventListener>> = new Map();
  on(type: CompareEventType, listener: CompareEventListener) {
    if (!this.listeners.has(type)) this.listeners.set(type, new Set());
    this.listeners.get(type)!.add(listener);
  }
  off(type: CompareEventType, listener: CompareEventListener) {
    this.listeners.get(type)?.delete(listener);
  }
  emit(type: CompareEventType) {
    this.listeners.get(type)?.forEach(fn => fn());
  }
}

export class ProductCompareManager {
  private static instance: ProductCompareManager;
  private selectedProducts: CompareProductItem[] = [];
  private readonly MAX_COMPARE_COUNT = 4; // 最多对比4个商品

  private eventBus = new CompareEventBus();
  private STORAGE_KEY = 'product_compare_selected';

  private constructor() {}

  /**
   * 获取单例实例
   */
  static getInstance(): ProductCompareManager {
    if (!ProductCompareManager.instance) {
      ProductCompareManager.instance = new ProductCompareManager();
      ProductCompareManager.instance.loadFromStorage();
    }
    return ProductCompareManager.instance;
  }

  /**
   * 添加商品到对比列表
   */
  addProduct(product: CompareProductItem): boolean {
    if (this.selectedProducts.length >= this.MAX_COMPARE_COUNT) {
      return false;
    }
    // 检查是否已存在
    if (this.selectedProducts.some(item => item.id === product.id)) {
      return false;
    }
    this.selectedProducts.push({ ...product, selected: true });
    this.saveToStorage();
    this.eventBus.emit('update');
    return true;
  }

  /**
   * 从对比列表移除商品
   */
  removeProduct(productId: string): boolean {
    const index = this.selectedProducts.findIndex(item => item.id === productId);
    if (index >= 0) {
      this.selectedProducts.splice(index, 1);
      this.saveToStorage();
      this.eventBus.emit('update');
      return true;
    }
    return false;
  }

  /**
   * 切换商品选中状态
   */
  toggleProduct(product: CompareProductItem): boolean {
    const existing = this.selectedProducts.find(item => item.id === product.id);
    if (existing) {
      this.removeProduct(product.id);
      return false;
    } else {
      return this.addProduct(product);
    }
  }

  /**
   * 批量添加商品
   */
  addProducts(products: CompareProductItem[]): number {
    let added = 0;
    for (const p of products) {
      if (this.addProduct(p)) added++;
      if (this.selectedProducts.length >= this.MAX_COMPARE_COUNT) break;
    }
    return added;
  }

  /**
   * 批量移除商品
   */
  removeProducts(productIds: string[]): number {
    let removed = 0;
    for (const id of productIds) {
      if (this.removeProduct(id)) removed++;
    }
    return removed;
  }

  /**
   * 获取已选商品列表
   */
  getSelectedProducts(): CompareProductItem[] {
    return [...this.selectedProducts];
  }

  /**
   * 检查商品是否已选中
   */
  isProductSelected(productId: string): boolean {
    return this.selectedProducts.some(item => item.id === productId);
  }

  /**
   * 获取已选商品数量
   */
  getSelectedCount(): number {
    return this.selectedProducts.length;
  }

  /**
   * 清空所有选中商品
   */
  clearAll(): void {
    this.selectedProducts = [];
    this.saveToStorage();
    this.eventBus.emit('update');
  }

  /**
   * 获取是否可以继续选择
   */
  canAddMore(): boolean {
    return this.selectedProducts.length < this.MAX_COMPARE_COUNT;
  }

  /**
   * 获取能添加的商品数量
   */
  getAvailableSlots(): number {
    return this.MAX_COMPARE_COUNT - this.selectedProducts.length;
  }

  /**
   * 事件监听
   */
  onUpdate(listener: CompareEventListener) {
    this.eventBus.on('update', listener);
  }
  offUpdate(listener: CompareEventListener) {
    this.eventBus.off('update', listener);
  }

  /**
   * 批量加入购物车（实际调用购物车API）
   */
  batchAddToCart(quantity: number = 1): Promise<{ success: boolean; ids: string[]; message: string }> {
    const cartIntegration = CartIntegration.getInstance();
    return cartIntegration.batchAddToCart(this.selectedProducts, quantity).then(result => {
      if (result.success) {
        this.clearAll();
      }
      return {
        success: result.success,
        ids: this.selectedProducts.map(p => p.id),
        message: result.message
      };
    });
  }

  /**
   * 本地持久化
   */
  saveToStorage() {
    try {
      const data = JSON.stringify(this.selectedProducts);
      // 这里假设有全局storage对象，实际可替换为ohos.storage等
      if (typeof localStorage !== 'undefined') {
        localStorage.setItem(this.STORAGE_KEY, data);
      }
    } catch {}
  }
  loadFromStorage() {
    try {
      if (typeof localStorage !== 'undefined') {
        const data = localStorage.getItem(this.STORAGE_KEY);
        if (data) {
          this.selectedProducts = JSON.parse(data);
        }
      }
    } catch {}
  }

  /**
   * 对比参数生成（模拟）
   * 实际应该从后端API获取
   */
  generateCompareParameters(): CompareParameter[] {
    return [
      {
        name: '价格',
        values: Object.fromEntries(
          this.selectedProducts.map(p => [p.skuCode, `${$r('app.string.symbol_yuan')}${p.price}`])
        )
      },
      {
        name: '销量',
        values: Object.fromEntries(
          this.selectedProducts.map(p => [p.skuCode, p.sales])
        )
      },
      {
        name: '评分',
        values: Object.fromEntries(
          this.selectedProducts.map(p => [p.skuCode, `${p.rating}分`])
        )
      }
    ];
  }
}
