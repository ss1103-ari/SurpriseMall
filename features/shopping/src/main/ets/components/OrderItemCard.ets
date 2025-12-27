import { iResourceMgr, Style } from 'lib_foundation';
import { OrderSkuItem } from 'lib_network';

@ComponentV2
export struct OrderItemCard {
  @Param
  sku: OrderSkuItem | undefined = undefined;

  build() {
    if (this.sku) {
      Row() {
        Image(iResourceMgr.resolveUri(this.sku.banner as string))
          .width(100)
          .height(100)
          .objectFit(ImageFit.Cover)
          .borderRadius(12)
          .margin({ right: 14 })
          .backgroundColor($r('app.color.color_bg_grey_light'))
          .shadow({ radius: 8, color: $r('app.color.color_overlay_04'), offsetX: 0, offsetY: 2 });
        Column() {
          Text(this.sku.title)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontSize(15)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium)
            .lineHeight(22);
          
          Row() {
            Text(this.sku.skuDesc)
              .fontSize(12)
              .fontColor($r('app.color.color_text_secondary'))
              .backgroundColor($r('app.color.color_bg_grey_light'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis });
            Text() {
              Span($r('app.string.symbol_multiply'))
              Span(this.sku.count.toString())
            }
            .fontSize(13)
            .fontColor($r('app.color.color_text_tertiary'))
            .margin({ left: 8 });
          }
          .margin({ top: 8 });
          
          Blank();
          
          Row() {
            Text(this.sku.serviceDesc)
              .fontSize(11)
              .fontColor($r('app.color.color_success'))
              .backgroundColor($r('app.color.color_success_bg'))
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(3);
          };
        }
        .layoutWeight(1)
        .margin({ right: 14 })
        .height('100%')
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start);

        Column() {
          Text() {
            Span($r('app.string.symbol_yuan')).fontSize(13).fontWeight(FontWeight.Medium);
            Span(this.sku.price.toString()).fontSize(18).fontWeight(FontWeight.Bold);
          }
          .fontColor($r('app.color.color_brand_secondary'))
          .margin({ bottom: 6 });

          Text() {
            Span($r('app.string.symbol_yuan')).fontSize(11);
            Span(this.sku.dashPrice.toString()).fontSize(11);
          }
          .decoration({
            type: TextDecorationType.LineThrough,
            color: $r('app.color.color_text_disabled'),
          })
          .fontColor($r('app.color.color_text_disabled'));
        }
        .height('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .height(100)
      .padding(14)
  .backgroundColor($r('app.color.color_bg_card'))
      .borderRadius(12)
  .shadow({ radius: 12, color: $r('app.color.color_overlay_04'), offsetX: 0, offsetY: 2 })
      .margin({ bottom: 12 });
    }

  }
}

@Extend(Text)
function textSecondaryStyle() {
  .fontColor(Style.FONT_COLOR_LEVEL3)
  .fontSize(Style.FONT_SIZE_12)
  .margin({ top: 4 });
}

@Extend(Text)
function textThirdlyStyle() {
  .fontColor(Style.FONT_COLOR_LEVEL3)
  .fontSize(Style.FONT_SIZE_10);
}