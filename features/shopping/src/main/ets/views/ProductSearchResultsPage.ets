import { Style, cache, routerStack, RouterMap } from 'lib_foundation';
import { CommonSymbol, NavTitleBar } from 'lib_widget';
import { FilterSelectionItem, ProductFilter } from 'module_product_filter';
import { SearchBar } from 'module_product_search';
import { ProductWaterFlow } from 'product';
import { SortTypeMap } from '../commons/Enums';
import { SortBar } from '../components/SortBar';

@ComponentV2
struct ProductSearchResultsPage {
  @Local
  keywords: string = '';
  @Local
  vertical: boolean = false
  @Local
  sortType: SortTypeMap = SortTypeMap.DEFAULT
  @Local
  filterList: FilterSelectionItem[] = []
  @Local
  searchImg: PixelMap | undefined

  build() {
    NavDestination() {
      this.buildHeader()

      Row() {
        SortBar({
          handleSortTypeChange: (type) => {
            this.sortType = type
          },
        })
        Blank()
        Row() {
          Text($r('app.string.action_filter'))
            .fontSize($r('app.float.font_size_14'))
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ right: $r('app.float.space_s') })
          SymbolGlyph($r('sys.symbol.funnel'))
            .fontSize(16)
            .fontColor([$r('app.color.color_icon_secondary')])
        }
        .margin({
          right: $r('app.float.space_l'),
        })
        .onClick(() => {
          ProductFilter.show({
            initFilter: this.filterList,
            handleConfirm: (res) => {
              this.filterList = res
            },
          })
        })
      }
      .width($r('app.string.size_percent_full'))
      .padding({
        bottom: $r('app.float.space_m'),
        left: $r('app.float.space_m'),
      })
      .backgroundColor($r('app.color.color_bg_card'))

      Column() {
        ProductWaterFlow({
          keywords: this.keywords,
          sortType: this.sortType,
          filterList: this.filterList,
          showInitLoading: true,
          isVertical: this.vertical,
          handleProductClick: (id) => {
            routerStack.pushPath({
              name: RouterMap.PRODUCT_INFO,
              param: id,
            });
          },
        })
          .layoutWeight(1)
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM]);

      }
      .padding({
        left: $r('app.float.space_l'),
        right: $r('app.float.space_l'),
        top: $r('app.float.space_l'),
      })
      .layoutWeight(1)
      .backgroundColor($r('app.color.color_bg_page'))
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM]);
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.color_bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
    .onReady((context) => {
      const param = context.pathInfo.param as PixelMap | undefined
      if (param) {
        this.searchImg = param;
      } else {
        this.keywords = cache.search.lastSubmit;
      }
    })
  }

  @Builder
  buildHeader() {
    if (this.searchImg) {
      NavTitleBar({ title: $r('app.string.search_related_products_title'), bgColor: $r('app.color.color_bg_card') })
      Row() {
        Image(this.searchImg)
          .width(40)
          .height(40)
          .borderRadius($r('app.float.border_radius_s'))
          .margin({ right: $r('app.float.space_m') })
          .backgroundColor($r('app.color.color_bg_page'))
        Text($r('app.string.search_scan_related_products_desc'))
          .fontSize($r('app.float.font_size_14'))
          .fontColor($r('app.color.color_text_secondary'))
      }
      .width($r('app.string.size_percent_full'))
      .justifyContent(FlexAlign.Start)
      .alignItems(VerticalAlign.Center)
  .backgroundColor($r('app.color.color_bg_card'))
      .padding($r('app.float.space_l'))
    } else {
      Row() {
        SearchBar({
          searchWords: this.keywords,
          disabled: true,
          clickBack: () => {
            routerStack.pop(false);
          },
        })
          .layoutWeight(1)

        CommonSymbol({ src: this.vertical ? $r('sys.symbol.list_bullet') : $r('sys.symbol.grid') })
          .onClick(() => {
            this.vertical = !this.vertical;
          })
          .margin({ right: $r('app.float.space_l') })
      }
      .backgroundColor($r('app.color.background_color_white'))
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
      .padding({ bottom: $r('app.float.space_l') })

    }
  }
}

@Builder
export function buildProductSearchResultsPage() {
  ProductSearchResultsPage();
}
