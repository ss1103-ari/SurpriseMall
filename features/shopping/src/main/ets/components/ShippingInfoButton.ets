import { ItemRestriction, SegmentButton, SegmentButtonOptions, SegmentButtonTextItem } from '@kit.ArkUI';
import { Style } from 'lib_foundation';
import { ShippingOption } from '../commons/Enums';

@Component
export struct ShippingInfoButton {
  @State
  shippingOptions: SegmentButtonOptions = SegmentButtonOptions.tab({
    buttons: [{ text: $r('app.string.shipping_express') }, { text: $r('app.string.shipping_self_pickup') }] as ItemRestriction<SegmentButtonTextItem>,
    backgroundBlurStyle: BlurStyle.BACKGROUND_THICK,
    backgroundColor: $r('app.color.color_bg_page'),
    textPadding: 8,
  });
  @State
  shippingIndex: ShippingOption[] = [ShippingOption.EXPRESS];
  onShippingIndexChange: (index: number) => void = (index: number) => {

  };

  build() {
    Column() {
      SegmentButton({
        options: this.shippingOptions,
        selectedIndexes: $shippingIndex,
        onItemClicked: (index: number) => {
          const shippingIndex = index === 0 ? ShippingOption.EXPRESS : ShippingOption.SELF_PICK_UP;
          this.onShippingIndexChange?.(shippingIndex);
        },
      });

    };
  }
}