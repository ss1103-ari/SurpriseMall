/**
 * 支持多选的商品卡片组件
 * 支持长按选择和点击显示详情
 */

import { ProductSummaryItem } from 'lib_network';
import { CompareProductItem } from '../commons/Types';

@ComponentV2
export struct SelectableProductCard {
  @Param
  product: ProductSummaryItem | undefined = undefined;
  @Param
  isSelected: boolean = false;
  @Param
  isSelectMode: boolean = false; // 是否进入多选模式
  @Event
  onLongPress: () => void = () => {};
  @Event
  onToggleSelect: () => void = () => {};
  @Event
  onClick: () => void = () => {};
  @Local
  showCheckmark: boolean = false;

  aboutToAppear() {
    this.showCheckmark = this.isSelectMode && this.isSelected;
  }

  @Monitor('isSelectMode')
  onSelectModeChange() {
    this.showCheckmark = this.isSelectMode && this.isSelected;
  }

  @Monitor('isSelected')
  onSelectedChange() {
    this.showCheckmark = this.isSelectMode && this.isSelected;
  }

  build() {
    if (!this.product) {
      return;
    }

    Stack() {
      Column({ space: 8 }) {
        Image(this.product.banner)
          .width('100%')
          .aspectRatio(1)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
          .opacity(this.isSelectMode && !this.isSelected ? 0.5 : 1);

        Text(this.product.title)
          .fontSize(14)
          .fontColor($r('app.color.font_color_level1'))
          .margin({ top: 4 })
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%');
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .onClick(() => {
        if (this.isSelectMode) {
          this.onToggleSelect();
        } else {
          this.onClick();
        }
      })
      .onLongPress(() => {
        this.onLongPress();
      });

      // 多选勾选框
      if (this.showCheckmark) {
        Column() {
          Row() {
            Blank();
            Stack() {
              Circle({ width: 24, height: 24 })
                .fill($r('app.color.theme_color'));

              Text('✓')
                .fontSize(16)
                .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
                .fontWeight(FontWeight.Bold);
            }
            .alignContent(Alignment.Center);
          }
          .width('100%')
          .padding(4);

          Blank();
        }
        .height('100%')
        .width('100%')
        .backgroundColor('rgba(0,0,0,0.1)')
        .borderRadius(8);
      }
    }
    .alignContent(Alignment.TopEnd);
  }
}
