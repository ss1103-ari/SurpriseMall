import { Product } from '../commons/Model';
import { NumberStepper } from './basic/NumberStepper';
import { promptAction } from '@kit.ArkUI';
import { resolveResourceToString } from 'lib_foundation';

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
      Text(this.data.title)
        .width('100%')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .fontSize(14)
        .fontColor($r('app.color.color_text_primary'))

      Text(this.data.serviceDesc)
        .fontColor($r('app.color.color_text_tertiary'))
        .fontSize(12)
        .margin({ top: 2 })

      Row({ space: 4 }) {
        Text(this.data.skuDesc)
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
                promptAction.showToast({
                  message: resolveResourceToString($r('app.string.cart_toast_min_quantity')),
                  alignment: Alignment.Center,
                });
                return;
              }
              if (value > this.data.stock) {
                promptAction.showToast({
                  message: resolveResourceToString($r('app.string.cart_toast_max_stock')),
                  alignment: Alignment.Center,
                });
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
}