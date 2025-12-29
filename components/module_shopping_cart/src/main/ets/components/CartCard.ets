import { Product } from '../commons/Model';
import { NumberStepper } from './basic/NumberStepper';
import { promptAction } from '@kit.ArkUI';
import { resolveResourceToString, type ResourceStr } from 'lib_foundation';
import { ToastUtils } from 'lib_foundation';

@ComponentV2
export struct CartCard {
  // 卡片数据
  @Param data: Product = new Product();
  // 是否编辑态
  @Param isEdit: boolean = false;
  // 购物车商品数量变化的事件回调
  @Event onChangeCount: (skuCode: string) => void = (skuCode: string) => {
  };
  // 商品卡片事件回调
  @Event onCardClick: () => void = () => {
  };
  // 管理态，点击删除图标
  @Event onDelete: (skuCode: string) => void = (skuCode: string) => {
  };

  build() {
    Row({ space: 12 }) {
      this.checkboxBuilder();
      this.cardImgBuilder();
      this.cardInfoBuilder();
    }
    .alignItems(VerticalAlign.Top)
    .backgroundColor($r('app.color.color_bg_card'))
    .width('100%')
    .padding({
      left: 12,
      right: 12,
      top: 16,
      bottom: 16,
    })
    .borderRadius(8)
    .onClick(() => {
      this.onCardClick && this.onCardClick();
    })
  }

  @Builder
  checkboxBuilder() {
    Row() {
      Checkbox({ group: 'checkboxGroup', name: this.data.skuCode })
        .selectedColor($r('app.color.color_brand_secondary'))
        .shape(CheckBoxShape.CIRCLE)
        .select(this.data.isSelected)
        .onChange((value: boolean) => {
          this.data.isSelected = value;
        })
    }
    .alignSelf(ItemAlign.Stretch)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  cardImgBuilder() {
    Image(this.data.banner)
      .width(86)
      .height(86)
      .draggable(false)
      .objectFit(ImageFit.Cover)
      .borderRadius(8)
  }

  @Builder
  cardInfoBuilder() {
    Column() {
      Text(this.resolveText(this.data.title))
        .width('100%')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontSize(14)
        .fontColor($r('app.color.color_text_primary'))

      Text(this.resolveText(this.data.serviceDesc))
        .fontColor($r('app.color.color_text_tertiary'))
        .fontSize(12)
        .margin({ top: 2 })

      Row({ space: 4 }) {
        Text(this.resolveText(this.data.skuDesc))
          .fontColor($r('app.color.color_text_tertiary'))
          .fontSize(10)
        Image($r('app.media.ic_left_arrow'))
          .height(11)
          .objectFit(ImageFit.Contain)
          .rotate({ angle: -90 })
          .fillColor($r('app.color.color_text_tertiary'))
          .draggable(false)
      }
      .borderRadius(4)
      .margin({ top: 4 })
      .padding({
        top: 2,
        bottom: 2,
        left: 8,
        right: 8,
      })
      .backgroundColor($r('app.color.color_overlay_04'))

      Row() {
        Text() {
          Span($r('app.string.symbol_yuan')).fontSize(10).fontColor($r('app.color.color_brand_secondary'))
          Span(this.data.price.toString()).fontSize(16).fontColor($r('app.color.color_brand_secondary'))

          if (this.data.dashPrice) {
            Span($r('app.string.symbol_space')).letterSpacing(2)
            Span($r('app.string.symbol_yuan'))
              .decoration({
                type: TextDecorationType.LineThrough,
                color: $r('app.color.color_text_tertiary'),
              })
            Span(this.data.dashPrice.toString())
              .decoration({
                type: TextDecorationType.LineThrough,
                color: $r('app.color.color_text_tertiary'),
              })
          }
        }
        .fontSize(10)
        .fontColor($r('app.color.color_text_tertiary'))

        if (this.isEdit) {
          Button({ type: ButtonType.Normal, stateEffect: true }) {
            Image($r('app.media.ic_delete')).fillColor($r('app.color.color_on_brand_secondary')).width(14).height(14)
          }
          .padding(4)
          .backgroundColor($r('app.color.color_brand_secondary'))
          .borderRadius(4)
          .onClick(() => {
            this.onDelete && this.onDelete(this.data.skuCode);
          })
        } else {
          NumberStepper({
            value: this.data.count,
            max: this.data.stock,
            buttonType: ButtonType.Circle,
            onChange: (value) => {
              if (value <= 0) {
                ToastUtils.show(resolveResourceToString($r('app.string.cart_toast_min_quantity')));
                return;
              }
              if (value > this.data.stock) {
                ToastUtils.show(resolveResourceToString($r('app.string.cart_toast_max_stock')));
                return;
              }
              this.data.count = value;
              this.onChangeCount && this.onChangeCount(this.data.skuCode);
            },
          })
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .margin({ top: 12 })
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(HorizontalAlign.Start)
  }

  private resolveText(value: ResourceStr | string): ResourceStr {
    if (typeof value !== 'string') {
      return value;
    }
    // Migrate legacy Chinese strings to localized resources when possible.
    const legacyTitleMap: Record<string, ResourceStr> = {
      '时尚轻商务系列针织打底纯羊毛内搭': $r('app.string.mock_product_title_1'),
      '休闲简约经典商务衬衫T恤日系风高级感': $r('app.string.mock_product_title_2'),
    };
    if (legacyTitleMap[value]) {
      return legacyTitleMap[value];
    }
    const legacyServiceMap: Record<string, ResourceStr> = {
      '运费险｜7天无理由': $r('app.string.mock_service_desc_free_return_7days'),
      '运费险|7天无理由': $r('app.string.mock_service_desc_free_return_7days'),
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
