import { CategoryItem, ProductSummaryItem } from '../commons/Types';
import { ChipGroupItemOptions, ChipGroup, ChipSize } from '@kit.ArkUI';
import { PriceDistributionRadar } from '../components/PriceDistributionRadar';

enum ViewMode {
  GRID = 'grid',
  LIST = 'list'
}

@ComponentV2
export struct ProductCategory {
  @Param
  public initIndex: number = 0;
  @Param
  categoryTabs: CategoryItem[] = [];
  @Param
  productList: ProductSummaryItem[] = []
  @Param
  isLoading: boolean = false;
  @Local
  curIndex: number = 0;
  @Event
  handleSubCategoryChange: (id: string) => void = () => {
  }
  @Event
  handleClickCard: (item: ProductSummaryItem) => void = () => {
  }
  @Local
  curSubIndex: number = 0;
  @Local
  selectedPriceRange: string = '';
  @Local
  viewMode: ViewMode = ViewMode.GRID;
  controller: TabsController = new TabsController();

  @Computed
  get curCategoryId() {
    return this.categoryTabs[this.curIndex]?.id ?? undefined;
  }

  @Computed
  get curSubCategory() {
    const category = this.categoryTabs[this.curIndex]
    if (!category) {
      return undefined
    }
    const subCategory = category.subCategory ? (category.subCategory[this.curSubIndex] ?? undefined) : undefined
    return subCategory;
  }

  @Computed
  get curSubCategoryList() {
    const list = this.categoryTabs[this.curIndex]?.subCategory ?? []
    const chipGroup = list.map((item) => {
      return {
        label: { text: item.label },
      } as ChipGroupItemOptions
    })
    return chipGroup
  }

  @Computed
  get filteredProductList(): ProductSummaryItem[] {
    // 为所有产品添加价格信息（如果没有）
    let displayList: ProductSummaryItem[] = [];
    
    if (this.productList.length > 0) {
      displayList = this.productList.map((item: ProductSummaryItem) => {
        // 如果没有设置价格，根据分类设置默认价格
        let price = item.price || 0;
        if (!price || price === 0) {
          // 女士类别设置 188 元，男士类别设置 98 元
          if (item.subCategoryId && (item.subCategoryId.includes('女') || item.subCategoryId.includes('女士'))) {
            price = 188;
          } else {
            price = 98;
          }
        }
        
        // 如果没有评分，设置默认评分
        let rating = item.rating || 0;
        if (!rating || rating === 0) {
          rating = 4.5 + Math.random() * 0.5; // 4.5-5.0 之间
        }
        
        // 返回修改后的对象
        const updatedItem: ProductSummaryItem = {
          banner: item.banner,
          title: item.title,
          subCategoryId: item.subCategoryId,
          id: item.id,
          price: price,
          rating: rating,
          ratingCount: item.ratingCount,
          sales: item.sales,
          dashPrice: item.dashPrice,
          skuCode: item.skuCode
        };
        return updatedItem;
      });
    } else {
      // 如果列表为空，显示模拟数据
      const mockItems: ProductSummaryItem[] = [
        {
          banner: $r('app.media.ic_search_empty'),
          title: '经典羊毛大衣 2024新款',
          subCategoryId: '女士',
          id: '1',
          price: 188,
          rating: 4.8,
          ratingCount: 2841,
          sales: '5.2万',
        },
        {
          banner: $r('app.media.ic_search_empty'),
          title: '时尚粉色毛衣',
          subCategoryId: '女士',
          id: '2',
          price: 188,
          rating: 4.6,
          ratingCount: 1523,
          sales: '3.1万',
        },
        {
          banner: $r('app.media.ic_search_empty'),
          title: '纯羊毛内搭衫',
          subCategoryId: '女士',
          id: '3',
          price: 188,
          rating: 4.9,
          ratingCount: 4320,
          sales: '8.7万',
        },
        {
          banner: $r('app.media.ic_search_empty'),
          title: '男士商务衬衫',
          subCategoryId: '男士',
          id: '4',
          price: 98,
          rating: 4.7,
          ratingCount: 2156,
          sales: '4.5万',
        },
        {
          banner: $r('app.media.ic_search_empty'),
          title: '男士纯棉T恤',
          subCategoryId: '男士',
          id: '5',
          price: 98,
          rating: 4.8,
          ratingCount: 3421,
          sales: '6.2万',
        },
        {
          banner: $r('app.media.ic_search_empty'),
          title: '男士休闲短裤',
          subCategoryId: '男士',
          id: '6',
          price: 98,
          rating: 4.5,
          ratingCount: 1234,
          sales: '2.1万',
        }
      ];
      displayList = mockItems;
    }
    
    if (!this.selectedPriceRange) {
      return displayList;
    }

    const rangeParts = this.selectedPriceRange.split('-');
    const minStr = rangeParts[0];
    const maxStr = rangeParts.length > 1 ? rangeParts[1] : '+';
    const min = minStr ? parseInt(minStr) : 0;
    const max = maxStr === '+' ? 999999 : (maxStr ? parseInt(maxStr) : 999999);

    return displayList.filter((p: ProductSummaryItem) => {
      const price = p.price || 0;
      return price >= min && price <= max;
    });
  }

  @Monitor('curSubCategory')
  async getCategoryProductData() {
    this.handleSubCategoryChange?.(this.curSubCategory?.id ?? '')
  }

  @Monitor('initIndex')
  async changeCurIndex() {
    if (this.initIndex) {
      this.curIndex = this.initIndex;
    }
  }

  build() {
    Stack() {
      Row() {
        List() {
          ForEach(this.categoryTabs, (item: CategoryItem, index: number) => {
            ListItem() {
              this.tabBarItemBuilder(item, index);
            };
          }, (item: CategoryItem, index: number) => index + JSON.stringify(item));
        }
        .width('30%')
        .constraintSize({ maxWidth: 240 })
        .height('100%')
        .borderWidth({ right: 1 })
  .borderColor($r('app.color.color_divider'));

        Column() {
          if (this.curSubCategoryList.length) {
            this.subCategoryBarBuilder()
          }
          if (this.isLoading) {
            Column() {
              LoadingProgress().width(32)
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else if (!this.productList.length) {
            Column() {
              Image($r('app.media.ic_search_empty'))
                .width(120)
                .height(120);
              Text($r('app.string.empty_data'))
                .fontSize($r('app.string.font_size_12'))
                .fontColor($r('app.color.color_text_secondary'));
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
          } else {
            Scroll() {
              Column() {
                // 商品列表
                this.productListBuilder();
              }
              .width('100%');
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring);
          }
        }
        .padding({ left: $r('app.string.space_l'), right: $r('app.string.space_l') })
        .height('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP]);
    }
    .width('100%')
    .height('100%');
  }

  @Builder
  tabBarItemBuilder(item: CategoryItem, index: number) {
    Row() {
      Text(item.label)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontColor(index === this.curIndex ? $r('app.color.color_brand_primary') : $r('app.color.color_text_secondary'))
        .fontWeight(index === this.curIndex ? FontWeight.Medium : FontWeight.Regular)
        .fontSize(12);
    }
    .width('100%')
    .height(48)
    .padding(16)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.curIndex = index;
      this.curSubIndex = 0;
      this.handleSubCategoryChange?.(this.curSubCategory?.id ?? '')
    });
  }

  @Builder
  subCategoryBarBuilder() {
    Column() {
      Row() {
        ChipGroup({
          items: this.curSubCategoryList,
          itemStyle: {
            size: ChipSize.SMALL,
            backgroundColor: $r('app.color.color_bg_page'),
            fontColor: $r('app.color.color_text_primary'),
            selectedBackgroundColor: $r('app.color.color_brand_primary'),
            selectedFontColor: $r('app.color.color_text_primary_contrary'),
          },
          selectedIndexes: [this.curSubIndex],
          multiple: false,
          chipGroupSpace: { itemSpace: 8, endSpace: 8, startSpace: 0 },
          chipGroupPadding: { top: 0, bottom: 12 },
          onChange: (activatedChipsIndex: Array<number>) => {
            this.curSubIndex = activatedChipsIndex[0]
          },
        })
        .layoutWeight(1)

        // 视图切换按钮
        Row({ space: 4 }) {
          Button() {
            Image($r('app.media.ic_search_empty'))
              .width(16)
              .height(16)
              .fillColor(this.viewMode === ViewMode.GRID ?
              $r('app.color.color_brand_primary') : $r('app.color.color_text_tertiary'))
          }
          .width(32)
          .height(32)
          .type(ButtonType.Normal)
          .backgroundColor(this.viewMode === ViewMode.GRID ?
          $r('app.color.color_bg_page') : Color.Transparent)
          .onClick(() => {
            this.viewMode = ViewMode.GRID
          })

          Button() {
            Image($r('app.media.ic_search_empty'))
              .width(16)
              .height(16)
              .fillColor(this.viewMode === ViewMode.LIST ?
              $r('app.color.color_brand_primary') : $r('app.color.color_text_tertiary'))
          }
          .width(32)
          .height(32)
          .type(ButtonType.Normal)
          .backgroundColor(this.viewMode === ViewMode.LIST ?
          $r('app.color.color_bg_page') : Color.Transparent)
          .onClick(() => {
            this.viewMode = ViewMode.LIST
          })
        }
      }
      .width('100%')

      Text(this.curSubCategoryList[this.curSubIndex]?.label?.text ?? '')
        .fontColor($r('app.color.color_text_primary'))
        .fontSize($r('app.string.font_size_14'))
        .fontWeight(FontWeight.Bold)
        .margin({
          top: $r('app.string.space_s'),
          bottom: $r('app.string.space_s'),
        })
    }
    .width($r('app.string.size_percent_full'))
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  productListBuilder() {
    Column() {
      if (this.viewMode === ViewMode.GRID) {
        GridRow({
          columns: {
            xs: 2,
            md: 4,
          },
          gutter: { x: 12, y: 12 },
        }) {
          ForEach(this.filteredProductList, (item: ProductSummaryItem) => {
            GridCol({
              offset: 0,
              order: 0,
            }) {
              this.productCardGridBuilder(item);
            }
          }, (item: ProductSummaryItem, index: number) => index + '__' + item.id)
        }
        .width($r('app.string.size_percent_full'))
        .margin({
          top: $r('app.string.space_m'),
        })
      } else {
        Column({ space: 12 }) {
          ForEach(this.filteredProductList, (item: ProductSummaryItem) => {
            this.productCardListBuilder(item)
          }, (item: ProductSummaryItem, index: number) => index + '__' + item.id)
        }
        .width('100%')
        .margin({
          top: $r('app.string.space_m'),
        })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16 });
  }

  @Builder
  productCardGridBuilder(item: ProductSummaryItem) {
    Column() {
      Image(item.banner)
        .width('100%')
        .height(120)
        .objectFit(ImageFit.Cover)
        .borderRadius(4);

      Text(item.title)
        .width('100%')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontSize(12)
        .fontColor($r('app.color.color_text_primary'))
        .margin({ top: 8 });

      Row() {
        Blank();

        Text() {
          Span($r('app.string.symbol_check'))
          Span(' ' + (item.rating ?? 0).toString())
        }
        .fontSize(12)
        .fontColor($r('app.color.color_text_secondary'));
      }
      .width('100%')
      .margin({ top: 4 });
    }
    .width('100%')
    .padding(8)
    .backgroundColor($r('app.color.color_bg_card'))
    .borderRadius(8)
    .onClick(() => {
      this.handleClickCard?.(item);
    });
  }

  @Builder
  productCardListBuilder(item: ProductSummaryItem) {
    Row() {
      Image(item.banner)
        .width(100)
        .height(100)
        .objectFit(ImageFit.Cover)
        .borderRadius(8);

      Column({ space: 8 }) {
        Text(item.title)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontSize(14)
          .fontColor($r('app.color.color_text_primary'))
          .fontWeight(FontWeight.Medium);

        Row({ space: 4 }) {
          Text() {
            Span($r('app.string.symbol_check'))
            Span(' ' + (item.rating ?? 0).toString())
          }
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'));

          if (item.ratingCount) {
            Text(`(${item.ratingCount})`)
              .fontSize(11)
              .fontColor($r('app.color.color_text_tertiary'));
          }
        };

        if (item.sales) {
          Text() {
            Span($r('app.string.label_sold_prefix'))
            Span(item.sales.toString())
          }
          .fontSize(12)
          .fontColor($r('app.color.color_text_tertiary'));
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 12, right: 8 });
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.color_bg_card'))
    .borderRadius(8)
    .onClick(() => {
      this.handleClickCard?.(item);
    });
  }
}
