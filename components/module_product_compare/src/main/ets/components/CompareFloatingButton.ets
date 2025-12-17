/**
 * 对比功能底部悬浮按钮
 */

import { ProductCompareManager } from '../utils/ProductCompareManager';

@ComponentV2
export struct CompareFloatingButton {
  @Param
  compareManager: ProductCompareManager = ProductCompareManager.getInstance();
  @Event
  onShowCompareSheet: () => void = () => {};
  @Local
  selectedCount: number = 0;

  aboutToAppear() {
    this.updateCount();
  }

  private updateCount() {
    this.selectedCount = this.compareManager.getSelectedCount();
  }

  @Monitor('compareManager')
  onManagerChange() {
    this.updateCount();
  }

  build() {
    if (this.selectedCount === 0) {
      return;
    }

    Column() {
      Blank();

      Button() {
        Row({ space: 8 }) {
          Stack() {
            Circle({ width: 24, height: 24 })
              .fill($r('app.color.background_color_white'));

            Text(this.selectedCount.toString())
              .fontSize(12)
              .fontColor($r('app.color.theme_color'))
              .fontWeight(FontWeight.Bold);
          }
          .alignContent(Alignment.Center);

          Text(`对比(${this.selectedCount})`)
            .fontSize(14)
            .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
            .fontWeight(FontWeight.Medium);
        }
        .width('auto')
        .padding({ left: 12, right: 16, top: 10, bottom: 10 })
        .justifyContent(FlexAlign.Center)
        .alignItems(VerticalAlign.Center);
      }
      .type(ButtonType.Capsule)
      .width('auto')
      .height(44)
      .backgroundColor($r('app.color.theme_color'))
      .onClick(() => {
        this.onShowCompareSheet();
      })
      .margin({ bottom: 16, right: 16 })
      .shadow({
        radius: 8,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 4
      });
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.End)
    .justifyContent(FlexAlign.End)
    .pointerEvents(PointerEventType.ENTER_OR_LEAVE);
  }
}
