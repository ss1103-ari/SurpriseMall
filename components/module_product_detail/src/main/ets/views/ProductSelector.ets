import { LengthMetrics, promptAction } from '@kit.ArkUI';
import { Constants } from '../commons/Constants';
import { ProductSelectorVM } from '../viewmodels/ProductSelectorVM';
import { SpecViewModel } from '../commons/Models';
import { ProductOperationType } from '../commons/Enums';
import { ProductInfo } from '../commons/Types';

@ComponentV2
export struct ProductSelector {
  @Param
  productInfo: ProductInfo | undefined = undefined;
  @Param
  operationType: ProductOperationType = ProductOperationType.ADD_TO_CART;
  @Event
  handleCancel: () => void;
  @Event
  handleAddCart: (skuCode: string, count: number) => void;
  @Event
  handlePayNow: (skuCode: string, count: number) => void;
  vm: ProductSelectorVM = new ProductSelectorVM();

  async aboutToAppear() {
    if (this.productInfo) {
      this.vm.initData(this.productInfo.id);
    }
  }

  build() {
    Column() {
      if (this.vm.stockInfo) {
        Scroll() {
          Column() {
            this.headerInfoBuilder();
            this.specsInfoBuilder();
            this.amountInfoBuilder();
          }
        }
        .align(Alignment.Top)
        .padding({ bottom: 12 })
        .layoutWeight(1)

        this.bottomOperationBuilder();
      }
    }
    .width('100%')
    .height('100%')
  .backgroundColor($r('app.color.color_bg_card'))
    .alignItems(HorizontalAlign.Start)
    .padding(16)
    .borderRadius({
      topLeft: 32,
      topRight: 32,
    })
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP]);
  }

  @Builder
  headerInfoBuilder() {
    Row() {
      if (this.vm.stockInfo) {
        // banner图
        Image(this.vm.selectorBanner)
          .width(112)
          .height(112)
          .borderRadius(8)
          .margin({ right: 12 });
        // 价格标签
        Column() {
          Text() {
            Span($r('app.string.label_paid_prefix'));
            Span(' ');
            Span($r('app.string.symbol_yuan'));
            Span(this.vm.curPrice.toString()).fontSize(24);
            if (!this.vm.curSku) {
              Span($r('app.string.label_from'));
            }
          }
          .fontColor(Constants.THEME_COLOR)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .margin({ bottom: 4 });

          Text() {
            Span($r('app.string.symbol_yuan'));
            Span(this.vm.curDashPrice.toString());
          }
          .fontSize(12)
          .fontColor($r('app.color.color_text_primary'))
          .decoration({ type: TextDecorationType.LineThrough })
          .margin({ bottom: 20 });

          ForEach(this.vm.stockInfo.services, (str: string) => {
            Text(str)
              .fontColor($r('app.color.color_text_tertiary'))
              .fontSize(12);
          }, (item: string) => item);
        }
        .justifyContent(FlexAlign.Start)
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 16 });
      }
    }
    .width('100%')
    .height('auto')
    .alignItems(VerticalAlign.Top)
    .margin({ bottom: 20 });
  }

  @Builder
  specsInfoBuilder() {
    Column() {
      ForEach(Array.from(this.vm.specViewListMap), (item: [string, SpecViewModel[]]) => {
        Text(item[1][0]?.label ?? '').specKeyTextStyle();
        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
          ForEach(item[1], (item: SpecViewModel) => {
            Row() {
              if (item.image) {
                Image(item.image).height(32).width(32);
              }
              Text() {
                Span(item.value);
                Span(item.isTempOutOfStock || item.isOutOfStock ? $r('app.string.product_selector_out_of_stock_suffix') : '');
              }
              .fontColor(item.isSelected ? Constants.THEME_COLOR : $r('app.color.color_text_primary'))
              .fontSize(14)
              .margin(8);
            }
            .borderRadius(4)
            .borderWidth(1)
            .flexShrink(1)
            .borderColor(item.isSelected ? Constants.THEME_COLOR : $r('app.color.color_border_default'))
            .backgroundColor(item.isSelected ? $r('app.color.color_bg_grey_light') : $r('app.color.color_bg_surface_secondary'))
            .opacity(item.isOutOfStock || item.isTempOutOfStock ? 0.5 : 1)
            .onClick(() => {
              this.vm.handleSpecClick(item);
            });
          }, (item: SpecViewModel, index: number) => index + '__' + JSON.stringify(item));
        }
        .margin({ bottom: 24 });
      }, (item: [string, SpecViewModel[]], index: number) => index + '__' + JSON.stringify(item));
    }
    .alignItems(HorizontalAlign.Start);

  }

  @Builder
  amountInfoBuilder() {
    Row() {
      Text($r('app.string.label_quantity')).specKeyTextStyle();
      Row() {
        Image($r('app.media.ic_minus'))
          .amountOperatorIconStyle()
          .fillColor(this.vm.selectedCount <= 1 ? $r('app.color.color_text_disabled') : $r('app.color.color_text_primary'))
          .onClick(() => {
            this.vm.handleCountChange(false);
          });

        Text(this.vm.selectedCount.toString())
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
          .margin(4)
          .padding(4)
          .borderRadius(0)
          .width(32)
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.color_bg_page'));

        Image($r('app.media.ic_plus'))
          .amountOperatorIconStyle()
          .fillColor(
            !this.vm.curSku || this.vm.curSku && this.vm.selectedCount >= this.vm.curSku.stock ?
              $r('app.color.color_text_disabled') :
              $r('app.color.color_text_primary'))
          .onClick(() => {
            this.vm.handleCountChange();
          });
      }
      .backgroundColor($r('app.color.color_bg_page'))
      .borderRadius(5)
      .margin({ right: 10 });
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween);
  }

  @Builder
  bottomOperationBuilder() {
    Button(this.vm.enableConfirm ? $r('app.string.action_confirm') : $r('app.string.label_temp_out_of_stock'))
      .width('100%')
      .height(40)
      .backgroundColor(this.vm.enableConfirm ? Constants.THEME_COLOR : $r('app.color.color_text_disabled'))
      .fontColor($r('app.color.color_text_on_primary'))
      .onClick(() => {
        if (!this.vm.curSku) {
          promptAction.showToast({ message: $r('app.string.toast_spec_not_selected') });
          return;
        }
        if (this.vm.enableConfirm) {
          if (this.operationType === ProductOperationType.ADD_TO_CART) {
            this.handleAddCart?.(this.vm.curSku.skuCode, this.vm.selectedCount);
          } else {
            this.handlePayNow?.(this.vm.curSku.skuCode, this.vm.selectedCount);
          }
        }
      })
      .margin({ bottom: $r('app.string.space_l') })
  }
}

@Extend(Text)
function specKeyTextStyle() {
  .fontSize(16)
  .fontWeight(FontWeight.Medium)
  .fontColor($r('app.color.color_text_primary'))
  .margin({ bottom: 12 });
}

@Extend(Image)
function amountOperatorIconStyle() {
  .width(16)
  .height(16)
  .margin({
    left: 12,
    right: 12,
  })
  .objectFit(ImageFit.Contain)
  .fillColor($r('app.color.color_text_primary'));
}