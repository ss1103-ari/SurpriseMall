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
        Text('商品对比')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.font_color_level1'));

        Blank();

        Button('✕')
          .type(ButtonType.Normal)
          .width(36)
          .height(36)
          .fontSize(20)
          .fontColor($r('app.color.font_color_level2'))
          .backgroundColor($r('app.color.background_color_grey'))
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
          Text('暂未选择商品')
            .fontSize(14)
            .fontColor($r('app.color.font_color_level2'))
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
        Button('清空')
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .fontColor($r('app.color.theme_color'))
          .backgroundColor($r('app.color.background_color_grey'))
          .onClick(() => {
            this.compareManager.clearAll();
            this.updateCompareData();
          });

        Button('加入购物车')
          .layoutWeight(1)
          .height(44)
          .fontSize(16)
          .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
          .backgroundColor($r('app.color.theme_color'))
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
    .backgroundColor($r('app.color.background_color_white'));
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
                Button('移除')
                  .width(56)
                  .height(28)
                  .type(ButtonType.Normal)
                  .fontSize(12)
                  .backgroundColor('rgba(0,0,0,0.6)')
                  .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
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
            .fontColor($r('app.color.font_color_level1'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontWeight(FontWeight.Medium);

          Row({ space: 8 }) {
            Text(`¥${item.price}`)
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.theme_color'));

            if (item.dashPrice > item.price) {
              Text(`¥${item.dashPrice}`)
                .fontSize(11)
                .fontColor($r('app.color.font_color_level2'))
                .decoration({
                  type: TextDecorationType.LineThrough
                });
            }
          };

          Row({ space: 4 }) {
            Image($r('app.media.ic_star_filled'))
              .width(12)
              .height(12);
            Text(`${item.rating}分`)
              .fontSize(11)
              .fontColor($r('app.color.font_color_level2'));
            Blank();
            Text(`已售${item.sales}`)
              .fontSize(11)
              .fontColor($r('app.color.font_color_level2'));
          }
          .width('100%');
        }
        .width('100%')
        .padding(12)
        .borderRadius(8)
        .backgroundColor($r('app.color.background_color_grey'));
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
      Text('对比参数')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.font_color_level1'));

      ForEach(this.compareParameters, (param: CompareParameter) => {
        Row() {
          Text(param.name)
            .width(70)
            .fontSize(12)
            .fontColor($r('app.color.font_color_level2'))
            .fontWeight(FontWeight.Medium);

          Row({ space: 8 }) {
            ForEach(this.selectedProducts, (product: CompareProductItem) => {
              Text(param.values[product.skuCode] ?? '-')
                .layoutWeight(1)
                .fontSize(12)
                .fontColor($r('app.color.font_color_level1'))
                .padding({ top: 8, bottom: 8, left: 4, right: 4 })
                .textAlign(TextAlign.Center)
                .borderRadius(4)
                .backgroundColor($r('app.color.background_color_grey'))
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
    .backgroundColor($r('app.color.background_color_grey'));
  }
}
