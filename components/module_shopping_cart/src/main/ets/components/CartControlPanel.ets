import { CommonConfirmDialog } from 'module_ui_base';
import { PopupSheet } from './PopupSheet';

@ComponentV2
export struct CartControlPanel {
  // 是否是编辑态
  @Param isEdit: boolean = false;
  // 是否是子页面路由
  @Param isChildRoute: boolean = false;
  // 总价
  @Param totalPrice: number = 0;
  // 优惠
  @Param discountAmount: number = 0;
  // 选择的商品个数
  @Param quantity: number = 0;
  // 全选的回调事件
  @Event onSelectAll: () => void = () => {
  };
  // 删除事件
  @Event onDelete: () => void = () => {
  };
  // 结算
  @Event onCheckout: () => void = () => {
  };
  @Local visible: boolean = false;
  @Local popupMaskHeight: Length = '';

  build() {
    Column() {
      Row() {
        Row() {
          CheckboxGroup({ group: 'checkboxGroup' })
            .selectedColor($r('app.color.color_brand_secondary'))
            .checkboxShape(CheckBoxShape.CIRCLE)
            .onChange((event: CheckboxGroupResult) => {
              this.visible = false;
              this.onSelectAll && this.onSelectAll();
            })
          Text($r('app.string.action_select_all'))
            .fontColor($r('app.color.color_text_secondary'))
            .fontSize(13)
            .baselineOffset(-1)
            .margin({ left: 8, right: 8 })
        }

        Row() {
          if (this.isEdit) {
            // 删除
            this.DeleteBtn();
          } else {
            // 总价大于0，需要展示明细
            if (this.totalPrice > 0) {
              this.TotalCostDetailView();
            } else {
              this.TotalView();
            }
            // 结算按钮
            this.CheckoutBtn();
          }
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.End)
      }
      .width('100%')
      .height(60)
      .borderWidth(this.isChildRoute ? { top: 0.1 } : {})
  .borderColor($r('app.color.color_divider'))
  .backgroundColor($r('app.color.color_bg_card'))
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 16, right: 16 })

      PopupSheet({
        visible: this.visible!!,
        cornerRadius: 12,
        maskHeight: this.popupMaskHeight,
        customContentBuilder: () => {
          this.PopupContentBuilder();
        },
        title: $r('app.string.sheet_amount_detail_title'),
      })
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .backgroundColor($r('app.color.color_bg_card'))
    .onAreaChange((ov, nv) => {
      if (nv.globalPosition.y) {
        this.popupMaskHeight = nv.globalPosition.y;
      }
    })
  }

  @Builder
  DeleteBtn() {
    Button($r('app.string.action_delete'))
      .width(80)
      .backgroundColor($r('app.color.color_brand_primary'))
      .margin({ left: 16 })
      .onClick(() => {
        CommonConfirmDialog.show({
          content: $r('app.string.cart_delete_confirm'),
          confirm: () => {
            this.onDelete();
          },
        })
      })
  }

  @Builder
  TotalView() {
    Row() {
      Text($r('app.string.label_total_prefix'))
        .fontSize(12)
        .fontColor($r('app.color.color_text_primary'))
      Text($r('app.string.symbol_yuan'))
        .fontSize(12)
        .fontColor($r('app.color.color_brand_secondary'))
        .fontWeight(FontWeight.Medium)
      Text(this.totalPrice.toString())
        .fontSize(16)
        .fontColor($r('app.color.color_brand_secondary'))
        .fontWeight(FontWeight.Medium)
    }
    .justifyContent(FlexAlign.End)
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  TotalCostDetailView() {
    Column({ space: 4 }) {
      Row() {
        Text($r('app.string.cart_selected_count_with_quantity', this.quantity))
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'))
        this.TotalView();
      }
      .justifyContent(FlexAlign.End)
      .alignItems(VerticalAlign.Center)

      Row() {
        if (this.discountAmount) {
          Text() {
            Span($r('app.string.label_total_discount_prefix'))
            Span(this.discountAmount.toString())
          }
          .fontSize(10).fontColor($r('app.color.color_brand_secondary'))
          .margin({ right: 8 })
        }
        Text($r('app.string.action_view_detail'))
          .fontSize(10)
          .fontColor($r('app.color.color_brand_secondary'))
          .margin({ right: 2 })
        Image($r('app.media.ic_left_arrow'))
          .height(12)
          .objectFit(ImageFit.Contain)
          .rotate({ angle: 90 })
          .fillColor($r('app.color.color_brand_secondary'))
          .draggable(false)
      }
      .onClick(() => {
        this.visible = !this.visible;
      })
    }
    .alignItems(HorizontalAlign.End)
  }

  @Builder
  CheckoutBtn() {
    Button() {
      Text($r('app.string.action_checkout'))
        .fontSize(13)
        .fontColor($r('app.color.color_on_brand_secondary'))
        .fontWeight(500)
    }
    .width(80)
    .height(32)
    .type(ButtonType.Normal)
    .backgroundColor($r('app.color.color_brand_secondary'))
    .borderRadius(21)
    .margin({ left: 16 })
    .onClick(() => {
      this.onCheckout && this.onCheckout();
    })
  }

  @Builder
  PopupContentBuilder() {
    Column({ space: 14 }) {
      this.PopupContentItem($r('app.string.label_goods_amount'), this.totalPrice + (this.discountAmount || 0));
      // 是否有优惠
      if (this.discountAmount) {
        this.PopupContentItem($r('app.string.label_promo_discount'), this.discountAmount);
      }
      // 合计
      Row() {
        Text($r('app.string.label_total'))
          .fontSize(16)
          .fontColor($r('app.color.color_text_primary'))
          .fontWeight(FontWeight.Medium)

        Text() {
          Span($r('app.string.symbol_yuan')).fontSize(12)
          Span(this.totalPrice.toString())
            .fontSize(16)
        }
        .fontColor($r('app.color.color_brand_secondary'))
        .fontWeight(FontWeight.Medium)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .backgroundColor($r('app.color.color_bg_card'))
  }

  @Builder
  PopupContentItem(label: string | Resource, value: number) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor($r('app.color.color_text_tertiary'))
        .fontWeight(FontWeight.Regular)

      Text() {
        Span($r('app.string.symbol_yuan'))
        Span(value.toString())
      }
      .fontSize(14)
      .fontColor($r('app.color.color_text_primary'))
      .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
  }
}