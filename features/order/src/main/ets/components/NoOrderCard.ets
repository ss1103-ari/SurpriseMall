import { RouterMap, routerStack } from 'lib_foundation';
import { ContainerColumn } from 'lib_widget';

@Builder
export function buildNoOrderCard(canJump: boolean = false) {
  ContainerColumn() {
    Image($r('app.media.empty_status_pic'))
      .width(160)
      .height(160)
      .draggable(false)
      .objectFit(ImageFit.Cover)
      .margin({ bottom: $r('app.float.space_l') })
    Text($r('app.string.order_empty_title'))
      .fontSize($r('app.float.font_size_14'))
      .fontColor($r('app.color.color_text_secondary'))
    if (canJump) {
      Text($r('app.string.order_empty_desc'))
        .fontSize($r('app.float.font_size_14'))
        .fontColor($r('app.color.color_text_secondary'))
        .margin({ bottom: $r('app.float.space_xl') })
      Button($r('app.string.action_go_to_mall'))
        .backgroundColor($r('app.color.theme_color'))
        .width($r('app.string.size_percent_half'))
        .onClick(() => {
          routerStack.pushPath({ name: RouterMap.PRODUCT_CATEGORY })
        })
    }
    Blank().height($r('app.float.space_l'))
  }
}