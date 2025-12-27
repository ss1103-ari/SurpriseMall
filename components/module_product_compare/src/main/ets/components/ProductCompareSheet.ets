/**
 * 商品对比弹窗组件
 * 展示已选商品的对比信息
 */

import { CompareProductItem, CompareParameter } from '../commons/Types';
import { ProductCompareManager } from '../utils/ProductCompareManager';

@ComponentV2
export struct ProductCompareSheet {
  @Local
  compareManager: ProductCompareManager = ProductCompareManager.getInstance();
  @Local
  selectedProducts: CompareProductItem[] = [];
  @Local
  compareParameters: CompareParameter[] = [];
  @Local
  hoveredProductId: string = '';
  @Event
  onClose: () => void = () => {};
  @Event
  onConfirm: (products: CompareProductItem[]) => void = () => {};

  aboutToAppear() {
    this.updateCompareData();
    // 监听管理器更新事件
    this.compareManager.onUpdate(() => {
      this.updateCompareData();
    });
  }

  private updateCompareData() {
    this.selectedProducts = this.compareManager.getSelectedProducts();
    this.compareParameters = this.compareManager.generateCompareParameters();
  }

  build() {
    Column() {
      // 顶部操作栏
      Row() {
        Text($r('app.string.page_product_compare_title'))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.color_text_primary'));

        Blank();

        Button($r('app.string.symbol_close'))
          .type(ButtonType.Normal)
          .width(36)
          .height(36)
          .fontSize(20)
          .fontColor($r('app.color.color_text_secondary'))
          .backgroundColor($r('app.color.color_bg_page'))
          .onClick(() => {
            this.onClose();
          });
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })
      .margin({ bottom: 16 });

      // 对比内容
      if (this.selectedProducts.length === 0) {
        Column() {
          Image($r('app.media.ic_search_empty'))
            .width(100)
            .height(100);
          Text($r('app.string.empty_compare_selection'))
            .fontSize(14)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 12 });
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        Scroll() {
          Column({ space: 16 }) {
            // 商品卡片展示
            this.productsCardBuilder();

            // 对比参数表
            this.compareParametersBuilder();
          }
          .padding({ left: 16, right: 16 })
          .width('100%');
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off);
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
            this.compareManager.clearAll();
            this.updateCompareData();
          });

        Button($r('app.string.action_add_to_cart'))
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .fontColor($r('app.color.color_on_brand_primary'))
          .backgroundColor($r('app.color.color_brand_primary'))
          .onClick(() => {
            this.onConfirm(this.selectedProducts);
            this.onClose();
          });
      }
      .padding({ left: 16, right: 16, bottom: 16 })
      .width('100%');
    }
    .height('100%')
    .width('100%')
    .backgroundColor($r('app.color.color_bg_card'));
  }

  @Builder
  productsCardBuilder() {
    Swiper() {
      ForEach(this.selectedProducts, (item: CompareProductItem) => {
        Column({ space: 8 }) {
          Stack() {
            Image(item.banner)
              .width('100%')
              .aspectRatio(1)
              .borderRadius(8)
              .objectFit(ImageFit.Cover);

            Column() {
              Row() {
                Blank();
                Button($r('app.string.action_remove'))
                  .width(56)
                  .height(28)
                  .type(ButtonType.Normal)
                  .fontSize(12)
                  .backgroundColor($r('app.color.color_mask_60'))
                  .fontColor($r('app.color.color_on_brand_primary'))
                  .onClick(() => {
                    this.compareManager.removeProduct(item.id);
                    this.updateCompareData();
                  });
              }
              .width('100%')
              .padding(8);

              Blank();
            }
            .height('100%')
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween);
          }
          .alignContent(Alignment.TopRight);

          Text(item.title)
            .fontSize(13)
            .fontColor($r('app.color.color_text_primary'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontWeight(FontWeight.Medium);

          Row({ space: 8 }) {
            Text() {
              Span($r('app.string.symbol_yuan'))
              Span(item.price.toString())
            }
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_brand_primary'));

            if (item.dashPrice > item.price) {
              Text() {
                Span($r('app.string.symbol_yuan'))
                Span(item.dashPrice.toString())
              }
              .fontSize(11)
              .fontColor($r('app.color.color_text_secondary'))
              .decoration({
                type: TextDecorationType.LineThrough
              });
            }
          };

          Row({ space: 4 }) {
            Image($r('app.media.ic_star_filled'))
              .width(12)
              .height(12);
            Text() {
              Span(item.rating.toString())
              Span($r('app.string.unit_score'))
            }
            .fontSize(11)
            .fontColor($r('app.color.color_text_secondary'));
            Blank();
            Text() {
              Span($r('app.string.label_sold_prefix'))
              Span(item.sales.toString())
            }
            .fontSize(11)
            .fontColor($r('app.color.color_text_secondary'));
          }
          .width('100%');
        }
        .width('100%')
        .padding(12)
        .borderRadius(8)
        .backgroundColor($r('app.color.color_bg_page'));
      }, (item: CompareProductItem) => item.id);
    }
    .loop(false)
    .indicator(false)
    .displayCount(this.selectedProducts.length <= 2 ? this.selectedProducts.length : 2)
    .itemSpace(12);
  }

  @Builder
  compareParametersBuilder() {
    Column({ space: 12 }) {
      Text($r('app.string.section_compare_params'))
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.color_text_primary'));

      ForEach(this.compareParameters, (param: CompareParameter) => {
        Row() {
          Text(param.name)
            .width(70)
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
            .fontWeight(FontWeight.Medium);

          Row({ space: 8 }) {
            ForEach(this.selectedProducts, (product: CompareProductItem) => {
              Text(param.values[product.skuCode] ?? '-')
                .layoutWeight(1)
                .fontSize(12)
                .fontColor($r('app.color.color_text_primary'))
                .padding({ top: 8, bottom: 8, left: 4, right: 4 })
                .textAlign(TextAlign.Center)
                .borderRadius(4)
                .backgroundColor($r('app.color.color_bg_page'))
                .lineHeight(1.4);
            }, (item: CompareProductItem) => item.id);
          }
          .layoutWeight(1);
        }
        .width('100%')
        .alignItems(VerticalAlign.Center);
      }, (param: CompareParameter) => param.name);
    }
    .width('100%')
    .padding(12)
    .borderRadius(8)
    .backgroundColor($r('app.color.color_bg_page'));
  }
}
