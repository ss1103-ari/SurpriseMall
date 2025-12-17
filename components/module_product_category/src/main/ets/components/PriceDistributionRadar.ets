/**
 * 价格分布图组件 - 升级版
 * 展示不同价格段的商品分布，支持动态数据更新
 */

import { ProductSummaryItem, PriceDistribution } from '../commons/Types';
import { CategoryStatisticsUtil } from '../utils/CategoryStatisticsUtil';

@ComponentV2
export struct PriceDistributionRadar {
  @Param
  products: ProductSummaryItem[] = [];
  @Param
  isLoading: boolean = false;
  @Event
  onRangeSelect: (range: string) => void = () => {};
  @Local
  priceRanges: PriceDistribution[] = [];
  @Local
  selectedRange: string = '';
  @Local
  maxCount: number = 1;
  @Local
  totalProducts: number = 0;
  @Local
  avgPrice: number = 0;
  @Local
  avgRating: number = 0;
  @Local
  totalSales: number = 0;

  aboutToAppear() {
    this.updatePriceDistribution();
  }

  @Monitor('products')
  onProductsChange() {
    this.updatePriceDistribution();
  }

  private updatePriceDistribution() {
    if (this.products.length === 0) {
      this.priceRanges = [];
      this.totalProducts = 0;
      this.avgPrice = 0;
      this.avgRating = 0;
      this.totalSales = 0;
      return;
    }

    const distribution = CategoryStatisticsUtil.calculatePriceDistribution(this.products);
    const stats = CategoryStatisticsUtil.calculateCategoryStatistics('', '', this.products);

    this.priceRanges = distribution;
    this.totalProducts = this.products.length;
    this.avgPrice = stats.avgPrice;
    this.avgRating = stats.avgRating;
    this.totalSales = stats.totalSales;

    this.calculateMaxCount();
  }

  private calculateMaxCount() {
    this.maxCount = 1;
    let max = 1;
    for (let i = 0; i < this.priceRanges.length; i++) {
      if (this.priceRanges[i].count > max) {
        max = this.priceRanges[i].count;
      }
    }
    this.maxCount = max;
  }

  build() {
    Column({ space: 16 }) {
      // 标题和统计信息
      Row() {
        Column() {
          Text('价格分布')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.font_color_level1'));
          if (this.totalProducts > 0) {
            Text(`共${this.totalProducts}件，均价¥${this.avgPrice}`)
              .fontSize(12)
              .fontColor($r('app.color.font_color_level2'))
              .margin({ top: 4 });
          }
        };

        Blank();

        Row({ space: 8 }) {
          if (this.selectedRange !== '') {
            Button('重置')
              .height(28)
              .padding({ left: 8, right: 8 })
              .fontSize(12)
              .type(ButtonType.Normal)
              .fontColor($r('app.color.theme_color'))
              .backgroundColor($r('app.color.background_color_grey'))
              .onClick(() => {
                this.selectedRange = '';
                this.onRangeSelect('');
              });
          }

          if (this.totalProducts > 0) {
            Column({ space: 4 }) {
              Text(`评分${this.avgRating}`)
                .fontSize(12)
                .fontColor($r('app.color.font_color_level2'));
              Text(`已售${this.totalSales}`)
                .fontSize(12)
                .fontColor($r('app.color.font_color_level2'));
            }
            .alignItems(HorizontalAlign.End);
          }
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Top);

      if (this.isLoading) {
        Column() {
          LoadingProgress().width(32);
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center);
      } else {
        // 柱状图展示价格分布
        Column({ space: 12 }) {
          ForEach(this.priceRanges, (item: PriceDistribution) => {
            Row({ space: 8 }) {
              Text(item.range)
                .width(60)
                .fontSize(12)
                .fontColor($r('app.color.font_color_level2'));

              // 柱子背景和数据柱
              Stack() {
                Row()
                  .width('100%')
                  .height(24)
                  .backgroundColor('rgba(0,0,0,0.05)')
                  .borderRadius(4);

                if (this.maxCount > 0) {
                  Row()
                    .layoutWeight((item.count / this.maxCount))
                    .height(24)
                    .backgroundColor($r('app.color.theme_color'))
                    .borderRadius(4)
                    .opacity(0.8)
                    .animation({
                      duration: 500,
                      curve: Curve.EaseInOut,
                      playMode: PlayMode.Normal
                    });
                }
              }
              .layoutWeight(1)
              .height(24);

              Column({ space: 2 }) {
                Text(`${item.count}`)
                  .width(40)
                  .textAlign(TextAlign.End)
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.font_color_level1'));
                Text(`${Math.round(item.percentage)}%`)
                  .width(40)
                  .textAlign(TextAlign.End)
                  .fontSize(11)
                  .fontColor($r('app.color.font_color_level2'));
              }
              .alignItems(HorizontalAlign.End);
            }
            .width('100%')
            .alignItems(VerticalAlign.Center);
          }, (item: PriceDistribution) => item.range);
        }
        .width('100%')
        .padding(12)
        .borderRadius(8)
        .backgroundColor($r('app.color.background_color_grey'));

        // 价格段选择按钮组（支持滑动）
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.priceRanges, (item: PriceDistribution) => {
              Button(item.range)
                .height(32)
                .padding({ left: 10, right: 10 })
                .fontSize(12)
                .fontColor(
                  this.selectedRange === item.range ?
                    $r('sys.color.ohos_id_color_text_primary_contrary') :
                    $r('app.color.font_color_level2')
                )
                .backgroundColor(
                  this.selectedRange === item.range ?
                    $r('app.color.theme_color') :
                    $r('app.color.background_color_white')
                )
                .border({
                  width: 1,
                  color: this.selectedRange === item.range ?
                    $r('app.color.theme_color') :
                    $r('app.color.background_color_grey')
                })
                .borderRadius(4)
                .type(ButtonType.Normal)
                .animation({
                  duration: 200,
                  curve: Curve.EaseInOut,
                  playMode: PlayMode.Normal
                })
                .onClick(() => {
                  if (this.selectedRange === item.range) {
                    this.selectedRange = '';
                    this.onRangeSelect('');
                  } else {
                    this.selectedRange = item.range;
                    this.onRangeSelect(item.range);
                  }
                });
            }, (item: PriceDistribution) => item.range);
          }
          .width('100%')
          .padding(8);
        }
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring);
      }
    }
    .width('100%')
    .padding(16)
    .borderRadius(8)
    .backgroundColor($r('app.color.background_color_white'));
  }
}
