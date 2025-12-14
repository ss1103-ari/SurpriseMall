import { Constants } from '../commons/Constants';
import { ProductInfo, ProductServiceItem } from '../commons/Types';

@ComponentV2
export struct ProductInfoCard {
  @Param
  productInfo: ProductInfo | undefined = undefined;
  @Param
  bgColor: ResourceColor = Constants.BACKGROUND_COLOR;
  @Param
  showPolicyOnly: boolean = false; // 仅展示退货/包邮费等政策摘要
  @Param
  showExtraOnly: boolean = false;  // 仅展示48小时发货/运费险 + 顶部标签行
  @Param
  showServices: boolean = true;    // 默认展示物流/服务信息；可用于顶部卡片隐藏两行小字

  build() {
    if (this.productInfo) {
      Column({ space: 12 }) {
        // 价格、销量
        if (!this.showPolicyOnly && !this.showExtraOnly) {
          Row() {
          Text() {
            Span('¥').priceTextStyle();
            Span(this.productInfo.price).priceTextStyle().fontSize(24);
            Span(' ').letterSpacing(4);
            Span('¥').dashPriceTextStyle();
            Span(this.productInfo.dashPrice).dashPriceTextStyle();
          }
          .margin({ right: 4 });

          Blank();
          Text(this.productInfo.sales).infoTextStyle().fontColor(Constants.FONT_COLOR_LEVEL2);
          }
          .width('100%')
          .alignItems(VerticalAlign.Bottom);
        }

        // 标题
        if (!this.showPolicyOnly && !this.showExtraOnly) {
          Text(this.productInfo.title)
            .width('100%')
            .fontWeight(FontWeight.Bold)
            .fontSize(20)
            .lineHeight(28)
            .fontColor(Constants.FONT_COLOR_LEVEL1)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }

        if (!this.showExtraOnly) {
          // 标签（常规）
          Row() {
            ForEach(this.productInfo.tags, (item: string) => {
              Row() {
                Text(item)
                  .fontSize(10)
                  .fontColor(Constants.THEME_COLOR)
                  .fontWeight(FontWeight.Medium);
              }
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .borderRadius($r('sys.float.corner_radius_level10'))
              .backgroundColor(Constants.BACKGROUND_COLOR_THEME);
            }, (item: string) => item);
          }
          .width('100%')
          .justifyContent(FlexAlign.Start);
        }


        // 分区展示 / 小字信息
        if (this.showPolicyOnly) {
          // 仅政策摘要：退货、包邮费上限（独立卡）
          this.serviceInfoBuilder(this.filterServices(['退货', '包邮费']))
        } else if (this.showExtraOnly) {
          // 将中部卡片的三行统一垂直间距
          Column({ space: 8 }) {
            // 顶部一栏：材质 | 类型 | 产地（固定值）
            this.extraMetaBuilder();
            // 第1行：48小时内发货 | 免运费
            this.serviceInfoBuilder(this.filterServices(['48小时', '免运费']))
            // 第2行：运费险 | 7天无理由
            this.serviceInfoBuilder(this.filterServices(['运费险', '7天']))
          }
        } else if (this.showServices) {
          // 默认展示全部小字信息（顶部卡片可通过 showServices=false 隐藏）
          this.serviceInfoBuilder(this.productInfo.logistics);
          this.serviceInfoBuilder(this.productInfo.service);
        }

      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 16 })
      .backgroundColor(this.bgColor)
      .borderRadius($r('sys.float.corner_radius_level11'))
      .shadow({ radius: 10, color: '#22000000', offsetX: 0, offsetY: 4 });
    }
  }

  filterServices(keywords: string[]): ProductServiceItem[] {
    const all: ProductServiceItem[] = [...(this.productInfo?.logistics ?? []), ...(this.productInfo?.service ?? [])]
    return all.filter((s: ProductServiceItem) => keywords.some(k => s.content.includes(k)))
  }

  @Builder
  extraMetaBuilder() {
    // 三个固定标签项：材质/类型/产地
    // 保持“三栏”布局，列宽统一为 1/3 | 1/3 | 1/3，并仅在列与列之间放置两条竖线（33%、66%）
  Row({ space: 16 }) {
      // 1) 材质（1/3）
      Row().width('34%') {
        Column({ space: 2 }) {
          Text('材质').infoTextStyle().fontColor(Constants.FONT_COLOR_LEVEL2)
          Text('针织').infoTextStyle().fontColor(Constants.FONT_COLOR_LEVEL3)
        }
      }

      // 竖线分隔（材质 | 类型）
      Column() {
        Blank().height(2)
        Row() {
          Text(' ')
            .width(1)
            .height(24)
            .backgroundColor($r('sys.color.comp_divider'))
        }
        Blank().height(2)
      }

      // 2) 类型（1/3）
      Row().width('33%') {
        Column({ space: 2 }) {
          Text('类型').infoTextStyle().fontColor(Constants.FONT_COLOR_LEVEL2)
          Text('女装').infoTextStyle().fontColor(Constants.FONT_COLOR_LEVEL3)
        }
      }

      // 竖线分隔（类型 | 产地）
      Column() {
        Blank().height(2)
        Row() {
          Text(' ')
            .width(1)
            .height(24)
            .backgroundColor($r('sys.color.comp_divider'))
        }
        Blank().height(2)
      }

      // 3) 产地（1/3）
      Row().width('33%') {
        Column({ space: 2 }) {
          Text('产地').infoTextStyle().fontColor(Constants.FONT_COLOR_LEVEL2)
          Text('广东').infoTextStyle().fontColor(Constants.FONT_COLOR_LEVEL3)
        }
      }
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
    .margin({ bottom: 0 })
  }

  @Builder
  serviceInfoBuilder(services: ProductServiceItem[]) {
    // 两项服务时：严格两列，左列 67% | 右列 33%，中间仅一条竖线；
    // 与上方“类型 | 产地”的分隔线（约 67% 位置）保持对齐。
    if (services.length === 2) {
      Row() {
        // 左列（66.66%）：例如“48小时内发货”或“运费险”
        Row().width('66.66%').padding({ right: 8 }) {
          Image(services[0].icon)
            .width(14)
            .height(10)
            .fillColor($r('sys.color.mask_tertiary'))
            .margin({ right: 8 });
          Text(services[0].content)
            .infoTextStyle()
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }

        // 竖线分隔（左 | 右）——与上方第二条竖线对齐
        Column().margin({ left: 2, right: 2 }) {
          Blank().height(2)
          Row() {
            Text(' ')
              .width(1)
              .height(24)
              .backgroundColor($r('sys.color.comp_divider'))
          }
          Blank().height(2)
        }

        // 右列（33.34%）：例如“免运费”或“7天无理由”
        Row().width('33.34%').padding({ left: 8 }) {
          Image(services[1].icon)
            .width(14)
            .height(10)
            .fillColor($r('sys.color.mask_tertiary'))
            .margin({ right: 8 });
          Text(services[1].content)
            .infoTextStyle()
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
    } else {
      // 其他情况：逐行展示（保持与旧行为一致）
      Column() {
        ForEach(services, (service: ProductServiceItem) => {
          Row() {
            Image(service.icon)
              .width(14)
              .height(10)
              .fillColor($r('sys.color.mask_tertiary'))
              .margin({ right: 8 });
            Text(service.content)
              .infoTextStyle();
          }
          .width('100%')
          .justifyContent(FlexAlign.Start);
        }, (item: ProductServiceItem) => item.content);
      }
      .alignItems(HorizontalAlign.Start);
    }
  }
}

@Extend(Span)
function priceTextStyle() {
  .fontSize(12)
  .fontWeight(FontWeight.Medium)
  .fontColor(Constants.THEME_COLOR);
}

@Extend(Span)
function dashPriceTextStyle() {
  .fontSize(12)
  .fontWeight(FontWeight.Regular)
  .fontColor(Constants.FONT_COLOR_LEVEL3)
  .decoration({
    type: TextDecorationType.LineThrough,
    color: '#66000000',
  });
}

@Extend(Text)
function infoTextStyle() {
  .fontSize(12)
  .lineHeight(18)
  .fontWeight(FontWeight.Regular)
  .fontColor(Constants.FONT_COLOR_LEVEL3);
}