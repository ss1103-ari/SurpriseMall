import { RouterMap, routerStack, Style, LazyDataSource, resolveResourceToString, type ResourceStr, ToastUtils } from 'lib_foundation';
import { FilterSelectionItem, ProductSummaryItem, ProductApis } from 'lib_network';
import { ProductCardItem } from 'lib_network/src/main/ets/types/responses/ProductResponse';
import { SortTypeMap } from '../commons/Enums';
import { SortBar } from '../components/SortBar';
import { PriceFilter, PriceRange } from '../components/PriceFilter';
import { CartApi, AddProductInfo } from 'module_shopping_cart';
import { promptAction } from '@kit.ArkUI';

interface ToastOptions {
  message: string;
}

// 对比商品项类型
interface CompareProductItem {
  id: string;
  title: ResourceStr;
  banner: ResourceStr;
  price: number;
  dashPrice?: number;
}

// 简化的对比管理类
class SimpleCompareManager {
  private selectedProducts: CompareProductItem[] = [];
  private readonly MAX_COUNT = 4;
  private updateCallback?: () => void;

  addProduct(product: CompareProductItem): boolean {
    if (this.selectedProducts.length >= this.MAX_COUNT) {
      return false;
    }
    if (this.selectedProducts.some(item => item.id === product.id)) {
      return false;
    }
    this.selectedProducts.push(product);
    this.notifyUpdate();
    return true;
  }

  removeProduct(productId: string): boolean {
    const index = this.selectedProducts.findIndex(item => item.id === productId);
    if (index >= 0) {
      this.selectedProducts.splice(index, 1);
      this.notifyUpdate();
      return true;
    }
    return false;
  }

  toggleProduct(product: CompareProductItem): boolean {
    const existing = this.selectedProducts.find(item => item.id === product.id);
    if (existing) {
      this.removeProduct(product.id);
      return false;
    } else {
      return this.addProduct(product);
    }
  }

  isProductSelected(productId: string): boolean {
    return this.selectedProducts.some(item => item.id === productId);
  }

  getSelectedCount(): number {
    return this.selectedProducts.length;
  }

  getSelectedProducts(): CompareProductItem[] {
    return [...this.selectedProducts];
  }

  clearAll(): void {
    this.selectedProducts = [];
    this.notifyUpdate();
  }

  setUpdateCallback(callback: () => void): void {
    this.updateCallback = callback;
  }

  private notifyUpdate(): void {
    if (this.updateCallback) {
      this.updateCallback();
    }
  }
}

@Builder
export function buildSubCategoryPage() {
  SubCategoryPage()
}

@ComponentV2
export struct SubCategoryPage {
  @Local
  title: ResourceStr = ''
  @Local
  curCategoryId: string = ''
  @Local
  vertical: boolean = false
  @Local
  sortType: SortTypeMap = SortTypeMap.DEFAULT
  @Local
  filterList: FilterSelectionItem[] = []
  @Local
  compareMode: boolean = false
  @Local
  selectedCount: number = 0
  @Local
  showCompareSheet: boolean = false
  @Local
  refreshTrigger: number = 0
  @Local
  showPriceFilter: boolean = false
  @Local
  currentPriceRange: PriceRange = { min: 0, max: 0 }
  @Local
  dataList: LazyDataSource<ProductCardItem> = new LazyDataSource()
  @Local
  reachEnd: boolean = false
  @Local
  isLoading: boolean = false
  @Local
  curPage: number = 1
  scroller: Scroller = new Scroller()
  compareManager: SimpleCompareManager = new SimpleCompareManager()

  aboutToAppear(): void {
    // 监听对比管理器的更新
    this.compareManager.setUpdateCallback(() => {
      this.selectedCount = this.compareManager.getSelectedCount()
      this.refreshTrigger++ // 强制刷新UI
    })
    this.selectedCount = this.compareManager.getSelectedCount()
    this.refreshList()
  }

  async refreshList() {
    this.curPage = 1
    this.reachEnd = false
    this.dataList.clear()
    await this.getDataList()
  }

  async getDataList() {
    if (this.reachEnd) {
      return
    }
    this.isLoading = true
    const res = await ProductApis.getProductList({
      curPage: this.curPage,
      categoryId: this.curCategoryId,
      sortType: this.sortType,
      filterList: this.filterList,
    })
    if (res.list.length) {
      // 应用价格筛选（独立功能，不影响对比）
      const filteredList = this.filterByPrice(res.list);
      
      this.reachEnd = res.isFinal
      filteredList.forEach((item) => {
        this.dataList.pushData(item)
      })
      this.curPage++
    }
    this.isLoading = false
  }

  convertToCompareItem(item: ProductCardItem): CompareProductItem {
    const compareItem: CompareProductItem = {
      id: item.productId,
      title: resolveResourceToString(item.title),
      banner: item.banner,
      price: item.price,
      dashPrice: item.dashPrice
    };
    return compareItem;
  }

  // 价格筛选相关方法(独立功能)
  private getPriceFilterText(): ResourceStr {
    if (this.currentPriceRange.min === 0 && this.currentPriceRange.max === 0) {
      return $r('app.string.filter_price');
    }
    if (this.currentPriceRange.max === 999999) {
      return resolveResourceToString($r('app.string.symbol_yuan')) + this.currentPriceRange.min + '+';
    }
    return resolveResourceToString($r('app.string.symbol_yuan')) + this.currentPriceRange.min + '-' + this.currentPriceRange.max;
  }

  private hasPriceFilter(): boolean {
    return this.currentPriceRange.min > 0 || this.currentPriceRange.max > 0;
  }

  private handlePriceFilterApply(range: PriceRange): void {
    this.currentPriceRange = range;
    this.showPriceFilter = false;
    // 确保对比弹窗不会同时显示
    if (this.showCompareSheet) {
      this.showCompareSheet = false;
    }
    this.refreshList();
  }

  private filterByPrice(items: ProductCardItem[]): ProductCardItem[] {
    if (!this.hasPriceFilter()) {
      return items;
    }

    return items.filter(item => {
      const price = item.price;
      const min = this.currentPriceRange.min;
      const max = this.currentPriceRange.max === 999999 ? Number.MAX_VALUE : this.currentPriceRange.max;
      
      return price >= min && price <= max;
    });
  }

  // 批量加入购物车
  async addAllToCart(): Promise<void> {
    const products = this.compareManager.getSelectedProducts();
    if (products.length === 0) {
      return;
    }

    let successCount = 0;
    let failCount = 0;

    // 逐个添加商品到购物车
    for (const product of products) {
      try {
        // 使用新的addProductToCart方法，传递完整商品信息
        const productInfo: AddProductInfo = {
          productId: product.id,
          title: product.title,
          banner: product.banner,
          price: product.price,
          dashPrice: product.dashPrice,
          count: 1
        };
        await CartApi.addProductToCart(productInfo);
        successCount++;
      } catch (error) {
        console.error(`[加入购物车失败] productId: ${product.id}, error: ${error}`);
        failCount++;
      }
    }

    // 更新购物车数据
    const newCartData = await CartApi.getCartData();
    console.info(`[购物车更新] total: ${newCartData.total}, cards: ${newCartData.cards.length}`);

    if (successCount > 0) {
      // 避免模板字符串在 ArkTS 下被误解析（/regex 或算术表达式类型问题）；同时保持 i18n
      const successMsg = resolveResourceToString($r('app.string.action_confirm'))
      const failMsg = resolveResourceToString($r('app.string.action_cancel'))
      let message: string
      if (failCount > 0) {
        message = successMsg + ': ' + String(successCount) + ', ' + failMsg + ': ' + String(failCount)
      } else {
        message = successMsg + ': ' + String(successCount)
      }
      const toast: ToastOptions = { message: message }
  ToastUtils.show(toast.message)
    } else {
      const toast: ToastOptions = {
        message: resolveResourceToString($r('app.string.toast_add_cart_failed')),
      }
  ToastUtils.show(toast.message)
    }
    
    // 清空对比列表并关闭弹窗
    this.compareManager.clearAll();
    this.showCompareSheet = false;
  }

  build() {
    NavDestination() {
      Stack() {
        Column() {
          Row() {
            SortBar({
              handleSortTypeChange: (type) => {
                this.sortType = type
                this.refreshList()
              },
            })

            // 价格筛选按钮（独立功能）
            Button(this.getPriceFilterText())
              .fontSize(14)
              .height(32)
              .padding({ left: 12, right: 12 })
              .type(ButtonType.Normal)
              .backgroundColor(this.hasPriceFilter() ? $r('app.color.color_brand_primary') : $r('app.color.color_bg_page'))
              .fontColor(this.hasPriceFilter() ?
              $r('app.color.color_on_brand_primary') : $r('app.color.color_text_primary'))
              .margin({ left: 8 })
              .onClick(() => {
                // 关闭对比弹窗，打开价格筛选
                if (this.showCompareSheet) {
                  this.showCompareSheet = false;
                }
                this.showPriceFilter = true;
              })

            // 多选对比按钮
            Button(this.compareMode ? $r('app.string.action_cancel') : $r('app.string.action_multi_select_compare'))
              .fontSize(14)
              .height(32)
              .padding({ left: 12, right: 12 })
              .type(ButtonType.Normal)
              .backgroundColor(this.compareMode ? $r('app.color.color_brand_primary') : $r('app.color.color_bg_page'))
              .fontColor(this.compareMode ?
              $r('app.color.color_on_brand_primary') : $r('app.color.color_text_primary'))
              .onClick(() => {
                this.compareMode = !this.compareMode
                if (!this.compareMode) {
                  // 退出多选模式时不清空选择，保留已选商品
                }
              })
          }
          .width($r('app.string.size_percent_full'))
          .padding($r('app.float.space_m'))
          .backgroundColor($r('app.color.color_bg_card'))

          Column() {
            if (this.isLoading && this.dataList.isEmpty()) {
              LoadingProgress()
                .width('100%')
                .height(4)
                .margin({ top: 0 })
            } else if (!this.dataList.totalCount()) {
              Column({ space: 12 }) {
                Image($r('app.media.ic_search_empty'))
                  .width(120)
                  .height(120)
                Text($r('app.string.empty_product_list'))
                  .fontSize(14)
                  .fontColor($r('app.color.color_text_secondary'))
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
              .padding({ top: 80 })
            } else {
              WaterFlow({ scroller: this.scroller }) {
                LazyForEach(this.dataList, (item: ProductCardItem, index: number) => {
                  FlowItem() {
                    this.productCardBuilder(item)
                  }
                  .id(item.productId)
                  .gesture(
                    LongPressGesture({ repeat: false, duration: 500 })
                      .onAction(() => {
                        if (!this.compareMode) {
                          this.compareMode = true
                          // 长按时自动选中当前商品
                          this.compareManager.toggleProduct(this.convertToCompareItem(item))
                        }
                      })
                  )
                  .onClick(() => {
                    if (this.compareMode) {
                      // 多选模式下切换选中状态
                      this.compareManager.toggleProduct(this.convertToCompareItem(item))
                    } else {
                      // 正常模式下跳转详情
                      routerStack.pushPath({ name: RouterMap.PRODUCT_INFO, param: item.productId })
                    }
                  })
                }, (item: ProductCardItem) => item.productId)
              }
              .cachedCount(4)
              .columnsTemplate('1fr 1fr')
              .columnsGap(12)
              .rowsGap(12)
              .onReachEnd(() => {
                this.getDataList()
              })
              .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
            }
          }
          .padding({
            left: $r('app.float.space_l'),
            right: $r('app.float.space_l'),
            top: $r('app.float.space_l'),
          })
          .backgroundColor(Style.BACKGROUND_COLOR_GREY)
          .layoutWeight(1)
        }

        // 对比悬浮按钮
        if (this.selectedCount > 0) {
          this.compareFloatingButtonBuilder()
        }

        // 价格筛选弹窗（使用自定义弹窗避免与bindSheet冲突）
        if (this.showPriceFilter) {
          this.priceFilterDialogBuilder()
        }

        // 对比弹窗
        if (this.showCompareSheet) {
          this.compareDialogBuilder()
        }
      }
      .alignContent(Alignment.BottomEnd)
    }
    .title(this.title)
    .onReady((context) => {
      const param = context.pathInfo.param as ProductSummaryItem | undefined
      if (param) {
        this.title = param.title
        this.curCategoryId = param.id
      }
    })
  }

  @Builder
  priceFilterDialogBuilder() {
    Column() {
      Column() {
        PriceFilter({
          onFilterApply: (range: PriceRange) => {
            this.handlePriceFilterApply(range)
          }
        })
      }
      .width('90%')
      .borderRadius(16)
      .backgroundColor($r('app.color.color_bg_card'))
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.color_mask_50'))
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.showPriceFilter = false
    })
  }

  @Builder
  compareDialogBuilder() {
    Column() {
      // 半透明背景遮罩
      Column()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor($r('app.color.color_mask_50'))
        .onClick(() => {
          this.showCompareSheet = false
        })

      // 底部弹出内容
      Column() {
        this.compareSheetBuilder()
      }
      .width('100%')
      .height('60%')
      .backgroundColor($r('app.color.color_bg_card'))
      .borderRadius({ topLeft: 16, topRight: 16 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.End)
  }

  @Builder
  priceFilterSheetBuilder() {
    PriceFilter({
      onFilterApply: (range: PriceRange) => {
        this.handlePriceFilterApply(range)
      }
    })
  }

  @Builder
  productCardBuilder(item: ProductCardItem) {
    Stack() {
      Column() {
        Image(item.banner)
          .width('100%')
          .aspectRatio(1)
          .borderRadius({ topLeft: 16, topRight: 16 })
          .objectFit(ImageFit.Cover)

        Column({ space: 8 }) {
          Text(item.title)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium)
            .fontSize(12)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text() {
            Span($r('app.string.symbol_yuan'))
            Span(item.price.toString()).fontSize(16)
            if (item.dashPrice) {
              Span($r('app.string.symbol_space')).letterSpacing(2)
              Span($r('app.string.symbol_yuan'))
              Span(item.dashPrice.toString())
                .fontColor($r('app.color.color_text_tertiary'))
                .decoration({
                  type: TextDecorationType.LineThrough,
                  color: $r('app.color.color_text_tertiary')
                })
            }
          }
          .fontSize(12)
          .fontColor($r('app.color.color_brand_primary'))
          .fontWeight(FontWeight.Medium)
        }
        .padding(8)
        .alignItems(HorizontalAlign.Start)
        .width('100%')
      }
      .borderRadius(16)
      .clip(true)
      .alignItems(HorizontalAlign.Start)
  .backgroundColor($r('app.color.color_bg_card'))
      .width('100%')

      // 多选模式下显示复选框，贴顶对齐，减少空白
      if (this.compareMode) {
        Row() {
          // 使用refreshTrigger确保状态更新
          if (this.refreshTrigger >= 0 && this.compareManager.isProductSelected(item.productId)) {
            Stack() {
              Circle({ width: 24, height: 24 })
                .fill($r('app.color.color_brand_primary'))
              Text($r('app.string.symbol_check'))
                .fontSize(16)
                .fontColor($r('app.color.color_on_brand_primary'))
                .fontWeight(FontWeight.Bold)
            }
            .alignContent(Alignment.Center)
          } else {
            Circle({ width: 24, height: 24 })
              .stroke($r('app.color.color_text_tertiary'))
              .strokeWidth(2)
              .fillOpacity(0)
          }
        }
        .padding({ top: 8, right: 8 })
        .width('100%')
        .justifyContent(FlexAlign.End)
        .alignItems(VerticalAlign.Top)
      }
    }
    .width('100%')
    .opacity(this.compareMode ? (this.refreshTrigger >= 0 && this.compareManager.isProductSelected(item.productId) ? 1 : 0.5) : 1)
  }

  @Builder
  compareFloatingButtonBuilder() {
    Row({ space: 8 }) {
      Text() {
        Span($r('app.string.label_selected'))
        Span(' ')
        Span(this.selectedCount.toString())
        Span('/4')
      }
      .fontSize(14)
      .fontColor($r('app.color.color_on_brand_primary'))

      Text($r('app.string.action_compare'))
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.color_on_brand_primary'))
    }
    .height(48)
    .padding({ left: 20, right: 20 })
    .backgroundColor($r('app.color.color_brand_primary'))
    .borderRadius(24)
    .margin({ right: 16, bottom: 80 })
    .onClick(() => {
      if (this.selectedCount >= 2) {
        // 关闭价格筛选弹窗，打开对比弹窗
        if (this.showPriceFilter) {
          this.showPriceFilter = false;
        }
        this.showCompareSheet = true;
      }
    })
  }

  @Builder
  compareSheetBuilder() {
    Column() {
      // 顶部操作栏 - 使用Stack定位确保按钮完整显示
      Stack() {
        Row({ space: 8 }) {
          Text($r('app.string.page_product_compare_title'))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_text_primary'))
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .padding({ left: 16 })

        // 关闭按钮 - 使用绝对定位
        Row() {
          Button($r('app.string.symbol_close'))
            .type(ButtonType.Normal)
            .width(36)
            .height(36)
            .fontSize(18)
            .fontColor($r('app.color.color_on_brand_primary'))
            .backgroundColor($r('app.color.color_brand_primary'))
            .borderRadius(18)
            .onClick(() => {
              this.showCompareSheet = false
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.End)
        .padding({ right: 12 })
      }
      .width('100%')
      .height(56)
      .alignContent(Alignment.Center)
      .padding({ top: 32, bottom: 16 })

      if (this.compareManager.getSelectedCount() === 0) {
        Column() {
          Image($r('app.media.ic_search_empty'))
            .width(100)
            .height(100)
          Text($r('app.string.empty_compare_selection'))
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 12 })
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        Scroll() {
          Column({ space: 16 }) {
            // 商品卡片展示 - 使用refreshTrigger确保更新
            Swiper() {
              ForEach(this.compareManager.getSelectedProducts(), (item: CompareProductItem) => {
                Column({ space: 8 }) {
                  Stack() {
                    Image(item.banner)
                      .width('100%')
                      .height(140)
                      .borderRadius(8)
                      .objectFit(ImageFit.Cover)

                    Column() {
                      Row() {
                        Blank()
                        Button($r('app.string.action_remove'))
                          .width(56)
                          .height(28)
                          .type(ButtonType.Normal)
                          .fontSize(12)
                          .backgroundColor($r('app.color.color_mask_60'))
                          .fontColor($r('app.color.color_on_brand_primary'))
                          .onClick(() => {
                            this.compareManager.removeProduct(item.id)
                            // 移除后可能需要关闭弹窗
                            if (this.compareManager.getSelectedCount() === 0) {
                              this.showCompareSheet = false
                            }
                          })
                      }
                      .width('100%')
                      .padding(8)

                      Blank()
                    }
                    .height('100%')
                    .width('100%')
                    .justifyContent(FlexAlign.SpaceBetween)
                  }
                  .alignContent(Alignment.Top)
                  .height(140)

                  Column({ space: 4 }) {
                    Text(item.title)
                      .fontSize(13)
                      .fontColor($r('app.color.color_text_primary'))
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .fontWeight(FontWeight.Medium)
                      .width('100%')

                    Row({ space: 8 }) {
                      Text() {
                        Span($r('app.string.symbol_yuan'))
                        Span(item.price.toString())
                      }
                      .fontSize(15)
                      .fontWeight(FontWeight.Bold)
                      .fontColor($r('app.color.color_brand_primary'))

                      if (item.dashPrice && item.dashPrice > item.price) {
                        Text() {
                          Span($r('app.string.symbol_yuan'))
                          Span(item.dashPrice.toString())
                        }
                        .fontSize(11)
                        .fontColor($r('app.color.color_text_secondary'))
                        .decoration({
                          type: TextDecorationType.LineThrough
                        })
                      }
                    }
                    .width('100%')
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding(8)
                .borderRadius(8)
                .backgroundColor($r('app.color.color_bg_page'))
              }, (item: CompareProductItem) => item.id + '_' + this.refreshTrigger)
            }
            .loop(false)
            .indicator(false)
            .displayCount(this.compareManager.getSelectedCount() <= 2 ?
            this.compareManager.getSelectedCount() : 2)
            .itemSpace(8)
            .height(260)
          }
          .padding({ left: 12, right: 12 })
          .width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }

      // 底部操作按钮
      Row({ space: 12 }) {
        Button($r('app.string.action_clear'))
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .fontColor($r('app.color.color_brand_primary'))
          .backgroundColor($r('app.color.color_bg_page'))
          .onClick(() => {
            this.compareManager.clearAll()
          })

        Button($r('app.string.action_add_to_cart'))
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .fontColor($r('app.color.color_on_brand_primary'))
          .backgroundColor($r('app.color.color_brand_primary'))
          .onClick(() => {
            this.addAllToCart()
          })
      }
      .padding({ left: 16, right: 16, bottom: 16 })
      .width('100%')
    }
    .height('100%')
    .width('100%')
    .backgroundColor($r('app.color.color_bg_card'))
  }
}