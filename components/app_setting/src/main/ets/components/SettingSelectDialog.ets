import { AppStorageV2 } from '@kit.ArkUI';
import { CommonConstants } from '../constants/CommonConstants';
import { ISelectOption, SettingItem } from '../types/SettingItem';
import { CustomTouchItem } from '../common/CustomModifier';
import { FontModel } from '../models/FontModel';

@ComponentV2
export struct SettingSelectPop {
  @Require @Param item: SettingItem;
  @Local touchItem: CustomTouchItem = new CustomTouchItem();
  @Local fontModel: FontModel = AppStorageV2.connect(FontModel, () => new FontModel())!;

  build() {
    Column() {
      Column() {
        List() {
          ForEach((this.item.selectOptions ?? []), (option: ISelectOption, index: number) => {
            ListItem() {
              Row() {
                Text(option.label)
                  .fontSize(this.fontModel.getFg(16, 1.3))
                  .fontColor($r('app.color.color_text_primary'))
                  .fontWeight(FontWeight.Medium)
                  .maxFontScale(1.45)
                  .layoutWeight(1)
                  .textAlign(TextAlign.Start)
                SymbolGlyph($r('sys.symbol.checkmark'))
                  .fontSize($r('app.float.normal_img_size'))
                  .fontColor([$r('app.color.color_text_primary')])
                  .margin({
                    left: CommonConstants.PADDING_XS,
                  })
                  .visibility(this.item.selectIndex === index ? Visibility.Visible : Visibility.Hidden)
              }
              .width(CommonConstants.FULL_PERCENT)
              .borderRadius($r('app.float.large_radius'))
              .padding(CommonConstants.PADDING_M)
              .attributeModifier(this.touchItem)
              .onClick(() => {
                this.item.setSelectIndex(index);
                if (this.item.onSelect) {
                  this.item.onSelect(index);
                }
                if (this.item.autoClose) {
                  this.item.setShowPop(false);
                }
              })
            }
          }, (option: ISelectOption) => option.id + option.label)
        }
        .width(CommonConstants.FULL_PERCENT)
        .padding(CommonConstants.PADDING_XS)
        .scrollBar(BarState.Off)
        .divider({
          strokeWidth: '1px',
          color: $r('app.color.color_divider'),
          startMargin: CommonConstants.PADDING_S,
          endMargin: CommonConstants.PADDING_S,
        })
      }
      .width(280)
      .borderRadius($r('app.float.xl_radius'))
      .backgroundColor(Color.White)
      .shadow({
        radius: 16,
        color: 'rgba(0, 0, 0, 0.1)',
        offsetX: 0,
        offsetY: 4
      })
    }
    .width(CommonConstants.FULL_PERCENT)
    .height(CommonConstants.FULL_PERCENT)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    // 简化交互：不提供“点击外部区域关闭”（避免遮罩点击穿透/误触导致弹窗一闪而过）
    // 关闭时机统一由选项点击（autoClose）或上层显式控制。
  }
}
