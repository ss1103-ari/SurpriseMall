import type { ResourceStr } from 'lib_foundation'

export interface PriceRange {
  min: number;
  max: number;
}

@ComponentV2
export struct PriceFilter {
  @Param onFilterApply: (range: PriceRange) => void = () => {};
  @Local private tempMin: number = 0;
  @Local private tempMax: number = 0;
  @Local private customMinInput: string = '';
  @Local private customMaxInput: string = '';

  build() {
    Column({ space: 16 }) {
      // 标题
      Text($r('app.string.price_filter_title'))
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .width('100%')

      // 快速选择区域
      Column({ space: 12 }) {
        Text($r('app.string.price_filter_quick_select'))
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
          .alignSelf(ItemAlign.Start)

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          this.quickSelectButton($r('app.string.price_filter_range_0_100'), 0, 100)
          this.quickSelectButton($r('app.string.price_filter_range_100_300'), 100, 300)
          this.quickSelectButton($r('app.string.price_filter_range_300_500'), 300, 500)
          this.quickSelectButton($r('app.string.price_filter_range_500_1000'), 500, 1000)
          this.quickSelectButton($r('app.string.price_filter_range_1000_plus'), 1000, 999999)
        }
      }
      .width('100%')

      // 自定义输入区域
      Column({ space: 12 }) {
        Text($r('app.string.price_filter_custom_range'))
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
          .alignSelf(ItemAlign.Start)

        Row({ space: 8 }) {
          TextInput({ placeholder: $r('app.string.price_filter_min_price_placeholder'), text: this.customMinInput })
            .layoutWeight(1)
            .type(InputType.Number)
            .onChange((value: string) => {
              this.customMinInput = value;
              this.tempMin = value ? parseInt(value) : 0;
            })

          Text($r('app.string.symbol_minus'))
            .fontSize(16)
            .fontColor($r('app.color.color_text_secondary'))

          TextInput({ placeholder: $r('app.string.price_filter_max_price_placeholder'), text: this.customMaxInput })
            .layoutWeight(1)
            .type(InputType.Number)
            .onChange((value: string) => {
              this.customMaxInput = value;
              this.tempMax = value ? parseInt(value) : 999999;
            })
        }
        .width('100%')
      }
      .width('100%')

      // 操作按钮
      Row({ space: 12 }) {
        Button($r('app.string.action_reset'))
          .layoutWeight(1)
          .backgroundColor($r('app.color.color_bg_page'))
          .fontColor($r('app.color.color_text_primary'))
          .onClick(() => {
            this.resetFilter();
          })

        Button($r('app.string.action_confirm'))
          .layoutWeight(1)
          .backgroundColor($r('app.color.color_route_primary'))
          .fontColor($r('app.color.color_on_brand_primary'))
          .onClick(() => {
            this.applyFilter();
          })
      }
      .width('100%')
    }
    .padding(16)
    .width('100%')
    .backgroundColor($r('app.color.color_bg_card'))
  }

  @Builder
  quickSelectButton(label: ResourceStr, min: number, max: number) {
    Button(label)
      .fontSize(14)
      .height(36)
      .backgroundColor(
        (this.tempMin === min && this.tempMax === max) ?
        $r('app.color.color_route_primary') :
        $r('app.color.color_bg_page')
      )
      .fontColor(
        (this.tempMin === min && this.tempMax === max) ?
        $r('app.color.color_on_brand_primary') :
        $r('app.color.color_text_primary')
      )
      .onClick(() => {
        this.tempMin = min;
        this.tempMax = max;
        this.customMinInput = min.toString();
        this.customMaxInput = max === 999999 ? '' : max.toString();
      })
  }

  private resetFilter(): void {
    this.tempMin = 0;
    this.tempMax = 0;
    this.customMinInput = '';
    this.customMaxInput = '';
    this.onFilterApply({ min: 0, max: 0 });
  }

  private applyFilter(): void {
    const min = this.tempMin || 0;
    const max = this.tempMax || 999999;
    
    if (min > max && max !== 999999) {
      // 可以添加提示：最低价不能大于最高价
      return;
    }
    
    this.onFilterApply({ min, max });
  }
}
