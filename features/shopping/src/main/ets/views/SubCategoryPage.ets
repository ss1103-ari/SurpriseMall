import { RouterMap, routerStack, Style, LazyDataSource } from 'lib_foundation';
import { FilterSelectionItem, ProductSummaryItem, ProductApis } from 'lib_network';
import { ProductCardItem } from 'lib_network/src/main/ets/types/responses/ProductResponse';
import { SortTypeMap } from '../commons/Enums';
import { SortBar } from '../components/SortBar';
import { PriceFilter, PriceRange } from '../components/PriceFilter';
import { CartApi, AddProductInfo } from 'module_shopping_cart';
import { promptAction } from '@kit.ArkUI';

// 对比商品项类型
interface CompareProductItem {
  id: string;
  title: string;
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
  title: string = ''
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
      title: item.title,
      banner: item.banner,
      price: item.price,
      dashPrice: item.dashPrice
    };
    return compareItem;
  }

  // 价格筛选相关方法（独立功能）
  private getPriceFilterText(): string {
    if (this.currentPriceRange.min === 0 && this.currentPriceRange.max === 0) {
      return '价格';
    }
    if (this.currentPriceRange.max === 999999) {
      return `¥${this.currentPriceRange.min}+`;
    }
    return `¥${this.currentPriceRange.min}-${this.currentPriceRange.max}`;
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
      promptAction.showToast({ 
        message: failCount > 0 
          ? `成功加入${successCount}件，${failCount}件失败` 
          : `成功加入${successCount}件商品到购物车` 
      });
    } else {
      promptAction.showToast({ message: '加入购物车失败，请重试' });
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
              .backgroundColor(this.hasPriceFilter() ? $r('app.color.theme_color') : $r('app.color.background_color_grey'))
              .fontColor(this.hasPriceFilter() ?
              $r('sys.color.ohos_id_color_text_primary_contrary') : $r('app.color.font_color_level1'))
              .margin({ left: 8 })
              .onClick(() => {
                // 关闭对比弹窗，打开价格筛选
                if (this.showCompareSheet) {
                  this.showCompareSheet = false;
                }
                this.showPriceFilter = true;
              })

            // 多选对比按钮
            Button(this.compareMode ? '取消' : '多选对比')
              .fontSize(14)
              .height(32)
              .padding({ left: 12, right: 12 })
              .type(ButtonType.Normal)
              .backgroundColor(this.compareMode ? $r('app.color.theme_color') : $r('app.color.background_color_grey'))
              .fontColor(this.compareMode ?
              $r('sys.color.ohos_id_color_text_primary_contrary') : $r('app.color.font_color_level1'))
              .onClick(() => {
                this.compareMode = !this.compareMode
                if (!this.compareMode) {
                  // 退出多选模式时不清空选择，保留已选商品
                }
              })
          }
          .width($r('app.string.size_percent_full'))
          .padding($r('app.float.space_m'))
          .backgroundColor($r('app.color.background_color_white'))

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
                Text('暂无商品')
                  .fontSize(14)
                  .fontColor($r('app.color.font_color_level2'))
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
      .backgroundColor($r('app.color.background_color_white'))
      .padding(16)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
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
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showCompareSheet = false
        })

      // 底部弹出内容
      Column() {
        this.compareSheetBuilder()
      }
      .width('100%')
      .height('60%')
      .backgroundColor($r('app.color.background_color_white'))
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
            .fontColor($r('app.color.font_color_level1'))
            .fontWeight(FontWeight.Medium)
            .fontSize(12)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text() {
            Span('¥')
            Span(item.price.toString()).fontSize(16)
            if (item.dashPrice) {
              Span(' ').letterSpacing(2)
              Span('¥' + item.dashPrice)
                .fontColor($r('app.color.font_color_level3'))
                .decoration({
                  type: TextDecorationType.LineThrough,
                  color: $r('app.color.font_color_level3')
                })
            }
          }
          .fontSize(12)
          .fontColor($r('app.color.theme_color'))
          .fontWeight(FontWeight.Medium)
        }
        .padding(8)
        .alignItems(HorizontalAlign.Start)
        .width('100%')
      }
      .borderRadius(16)
      .clip(true)
      .alignItems(HorizontalAlign.Start)
      .backgroundColor($r('app.color.background_color_white'))
      .width('100%')

      // 多选模式下显示复选框，贴顶对齐，减少空白
      if (this.compareMode) {
        Row() {
          // 使用refreshTrigger确保状态更新
          if (this.refreshTrigger >= 0 && this.compareManager.isProductSelected(item.productId)) {
            Stack() {
              Circle({ width: 24, height: 24 })
                .fill($r('app.color.theme_color'))
              Text('✓')
                .fontSize(16)
                .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
                .fontWeight(FontWeight.Bold)
            }
            .alignContent(Alignment.Center)
          } else {
            Circle({ width: 24, height: 24 })
              .stroke($r('app.color.font_color_level3'))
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
      Text(`已选 ${this.selectedCount}/4`)
        .fontSize(14)
        .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))

      Text('对比')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
    }
    .height(48)
    .padding({ left: 20, right: 20 })
    .backgroundColor($r('app.color.theme_color'))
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
          Text('商品对比')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.font_color_level1'))
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
        .padding({ left: 16 })

        // 关闭按钮 - 使用绝对定位
        Row() {
          Button('✕')
            .type(ButtonType.Normal)
            .width(36)
            .height(36)
            .fontSize(18)
            .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
            .backgroundColor($r('app.color.theme_color'))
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
          Text('暂未选择商品')
            .fontSize(14)
            .fontColor($r('app.color.font_color_level2'))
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
                        Button('移除')
                          .width(56)
                          .height(28)
                          .type(ButtonType.Normal)
                          .fontSize(12)
                          .backgroundColor('rgba(0,0,0,0.6)')
                          .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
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
                      .fontColor($r('app.color.font_color_level1'))
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .fontWeight(FontWeight.Medium)
                      .width('100%')

                    Row({ space: 8 }) {
                      Text(`¥${item.price}`)
                        .fontSize(15)
                        .fontWeight(FontWeight.Bold)
                        .fontColor($r('app.color.theme_color'))

                      if (item.dashPrice && item.dashPrice > item.price) {
                        Text(`¥${item.dashPrice}`)
                          .fontSize(11)
                          .fontColor($r('app.color.font_color_level2'))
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
                .backgroundColor($r('app.color.background_color_grey'))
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
        Button('清空')
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .fontColor($r('app.color.theme_color'))
          .backgroundColor($r('app.color.background_color_grey'))
          .onClick(() => {
            this.compareManager.clearAll()
          })

        Button('加入购物车')
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
          .backgroundColor($r('app.color.theme_color'))
          .onClick(() => {
            this.addAllToCart()
          })
      }
      .padding({ left: 16, right: 16, bottom: 16 })
      .width('100%')
    }
    .height('100%')
    .width('100%')
    .backgroundColor($r('app.color.background_color_white'))
  }
}