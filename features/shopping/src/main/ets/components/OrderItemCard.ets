import { iResourceMgr, Style, resolveResourceToString, type ResourceStr } from 'lib_foundation';
import { OrderSkuItem } from 'lib_network';

@ComponentV2
export struct OrderItemCard {
  @Param
  sku: OrderSkuItem | undefined = undefined;

  build() {
    if (this.sku) {
      Row() {
        Image(this.getBanner(this.sku))
          .width(100)
          .height(100)
          .objectFit(ImageFit.Cover)
          .borderRadius(12)
          .margin({ right: 14 })
          .backgroundColor($r('app.color.color_bg_grey_light'))
          .shadow({ radius: 8, color: $r('app.color.color_overlay_04'), offsetX: 0, offsetY: 2 });
        Column() {
          Text(this.resolveText(this.sku.title))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontSize(15)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium)
            .lineHeight(22);
          
          Row() {
            Text(this.resolveText(this.sku.skuDesc))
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
            Text(this.resolveText(this.sku.serviceDesc))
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

  private getBanner(sku: OrderSkuItem): ResourceStr {
    if (typeof sku.banner !== 'string') {
      return sku.banner;
    }
    if (sku.banner.startsWith('app://') && sku.banner.includes('/spec/')) {
      const imgPath: string | undefined = sku.banner.split('/spec/')[1];
      const imgUrl = imgPath?.split('.')[0];
      if (imgUrl) {
        const path: string = 'app.media.' + imgUrl;
        return $r(path);
      }
    }
    return iResourceMgr.resolveUri(sku.banner);
  }

  private resolveText(value: ResourceStr): ResourceStr {
    if (typeof value !== 'string') {
      return value;
    }
    const legacyTitleMap: Record<string, ResourceStr> = {
      '时尚轻商务系列针织打底纯羊毛内搭': $r('app.string.mock_product_title_1'),
      '休闲简约经典商务衬衫T恤日系风高级感': $r('app.string.mock_product_title_2'),
      '時尚輕商務系列針織打底純羊毛內搭': $r('app.string.mock_product_title_1'),
      '休閒簡約經典商務襯衫T恤日系風高階感': $r('app.string.mock_product_title_2'),
      'Fashion light business knit wool inner': $r('app.string.mock_product_title_1'),
      'Casual minimalist classic business shirt': $r('app.string.mock_product_title_2'),
      'ファッション軽ビジネスシリーズニット下着純ウールインナー': $r('app.string.mock_product_title_1'),
      'カジュアルシンプル定番ビジネスシャツTシャツ日系風高級感': $r('app.string.mock_product_title_2'),
    };
    if (legacyTitleMap[value]) {
      return legacyTitleMap[value];
    }
    const legacyServiceMap: Record<string, ResourceStr> = {
      '运费险｜7天无理由': $r('app.string.mock_service_desc_free_return_7days'),
      '运费险|7天无理由': $r('app.string.mock_service_desc_free_return_7days'),
      '運費險｜7天無理由': $r('app.string.mock_service_desc_free_return_7days'),
      'Shipping insurance | 7-day free return': $r('app.string.mock_service_desc_free_return_7days'),
      '送料保険｜7日間無条件返品': $r('app.string.mock_service_desc_free_return_7days'),
    };
    if (legacyServiceMap[value]) {
      return legacyServiceMap[value];
    }
    const normalizedSkuDesc = value.replace('；', ';');
    if (normalizedSkuDesc.includes(';')) {
      const parts = normalizedSkuDesc.split(';');
      if (parts.length >= 2) {
        const color = parts[0].trim();
        const size = parts.slice(1).join(';').trim();

        const colorIdMap: Record<string, string> = {
          '粉色': 'pink',
          '白色': 'white',
          '黑色': 'black',
          '浅蓝色长袖': 'light_blue_long_sleeve',
          '淺藍色長袖': 'light_blue_long_sleeve',
          'Pink': 'pink',
          'White': 'white',
          'Black': 'black',
          'Light blue (long sleeve)': 'light_blue_long_sleeve',
          'ピンク': 'pink',
          'ホワイト': 'white',
          'ブラック': 'black',
          'ライトブルー長袖': 'light_blue_long_sleeve',
        };
        const skuDescMap: Record<string, ResourceStr> = {
          'pink_160_80a': $r('app.string.mock_sku_desc_pink_160_80a'),
          'pink_165_84a': $r('app.string.mock_sku_desc_pink_165_84a'),
          'pink_170_88a': $r('app.string.mock_sku_desc_pink_170_88a'),
          'white_160_80a': $r('app.string.mock_sku_desc_white_160_80a'),
          'black_s': $r('app.string.mock_sku_desc_black_s'),
          'black_m': $r('app.string.mock_sku_desc_black_m'),
          'black_l': $r('app.string.mock_sku_desc_black_l'),
          'white_s': $r('app.string.mock_sku_desc_white_s'),
          'light_blue_long_sleeve_s': $r('app.string.mock_sku_desc_light_blue_long_sleeve_s'),
        };

        const colorId = colorIdMap[color];
        const sizeKey = (size.includes('/')
          ? size.replace(/\s+/g, '').replace('/', '_').toLowerCase()
          : size.toLowerCase());
        const skuRes = skuDescMap[`${colorId}_${sizeKey}`];
        if (skuRes) {
          return skuRes;
        }

        const colorResMap: Record<string, ResourceStr> = {
          '粉色': $r('app.string.mock_product_color_pink'),
          '白色': $r('app.string.mock_product_color_white'),
          '黑色': $r('app.string.mock_product_color_black'),
          '浅蓝色长袖': $r('app.string.mock_product_color_light_blue_long_sleeve'),
          '淺藍色長袖': $r('app.string.mock_product_color_light_blue_long_sleeve'),
          'Pink': $r('app.string.mock_product_color_pink'),
          'White': $r('app.string.mock_product_color_white'),
          'Black': $r('app.string.mock_product_color_black'),
          'Light blue (long sleeve)': $r('app.string.mock_product_color_light_blue_long_sleeve'),
          'ピンク': $r('app.string.mock_product_color_pink'),
          'ホワイト': $r('app.string.mock_product_color_white'),
          'ブラック': $r('app.string.mock_product_color_black'),
          'ライトブルー長袖': $r('app.string.mock_product_color_light_blue_long_sleeve'),
        };
        const colorRes = colorResMap[color];
        if (colorRes) {
          const sep = resolveResourceToString($r('app.string.symbol_semicolon'));
          return resolveResourceToString(colorRes) + sep + size;
        }
      }
    }
    return value;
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
