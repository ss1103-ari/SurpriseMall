import { routerStack, RouterMap } from 'lib_foundation';
import { NavTitleBar } from 'lib_widget';
import { CategoryItem, HomeApis, ProductSummaryItem } from 'lib_network';
import { ProductCategory } from 'module_product_category';
import { LoneTakeAnimationsTransition, LongTakeTransitionParam } from 'module_transition';

@ComponentV2
export struct CategoryPageContent {
  @Param
  public pageName: string | undefined = '';
  @Param
  public initId: string = '';
  @Local
  isLoading: boolean = false;
  @Local
  categoryTabs: CategoryItem[] = [];
  @Local
  curIndex: number = 0;
  @Local
  productList: ProductSummaryItem[] = []

  private readonly SEARCH_ID = 'category_search'

  async getCategoryProductData(id: string) {
    this.isLoading = true;
    const res = await HomeApis.getCategoryProductList(id)
    if (res.code === 0) {
      this.productList = res.productList;
    }
    this.isLoading = false;
  }

  public aboutToAppear(): void {
    this.isLoading = true;
    HomeApis.getHomeConfig().then((res) => {
      if (res.code === 0) {
        this.categoryTabs = res.categoryList;

        if (!this.categoryTabs?.length) {
          this.productList = [];
          return;
        }

        const matchedIndex = this.categoryTabs.findIndex((item) => item.id === this.initId);
        const targetIndex = matchedIndex >= 0 ? matchedIndex : 0;

        this.curIndex = targetIndex;

        const subCategories = this.categoryTabs[targetIndex]?.subCategory ?? [];
        if (subCategories.length) {
          this.getCategoryProductData(subCategories[0].id)
        } else {
          this.productList = [];
        }
      }
    })
      .finally(() => {
        this.isLoading = false;
      })
  }

  build() {
    NavDestination() {
      Column() {
        NavTitleBar({
          title: $r('app.string.tab_category'),
        }) {
          Row() {
            Image($r('app.media.ic_search_filled'))
              .width(40)
              .height(40)
              .id(this.SEARCH_ID)
              .onClick(() => {
                routerStack.pushPath({name: RouterMap.PRODUCT_SEARCH});
              })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.End)
        }
        ProductCategory({
          initIndex: this.curIndex,
          categoryTabs: this.categoryTabs,
          productList: this.productList,
          isLoading: this.isLoading,
          handleSubCategoryChange: (id: string) => {
            this.getCategoryProductData(id);
          },
          handleClickCard: (item: ProductSummaryItem) => {
            routerStack.pushPath({ name: RouterMap.PRODUCT_SUBCATEGORY, param: item });
          },
        })
      }
      .width('100%')
      .height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP]);
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.background_color_grey'))
  }
}

@Builder
export function buildCategoryPage(pageName?: string, initId?: string) {
  CategoryPageContent({ pageName: pageName, initId: initId })
}
