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
      Text('选择价格区间')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .width('100%')

      // 快速选择区域
      Column({ space: 12 }) {
        Text('快速选择')
          .fontSize(14)
          .fontColor($r('app.color.font_color_level2'))
          .alignSelf(ItemAlign.Start)

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          this.quickSelectButton('0-100', 0, 100)
          this.quickSelectButton('100-300', 100, 300)
          this.quickSelectButton('300-500', 300, 500)
          this.quickSelectButton('500-1000', 500, 1000)
          this.quickSelectButton('1000以上', 1000, 999999)
        }
      }
      .width('100%')

      // 自定义输入区域
      Column({ space: 12 }) {
        Text('自定义区间')
          .fontSize(14)
          .fontColor($r('app.color.font_color_level2'))
          .alignSelf(ItemAlign.Start)

        Row({ space: 8 }) {
          TextInput({ placeholder: '最低价', text: this.customMinInput })
            .layoutWeight(1)
            .type(InputType.Number)
            .onChange((value: string) => {
              this.customMinInput = value;
              this.tempMin = value ? parseInt(value) : 0;
            })

          Text('—')
            .fontSize(16)
            .fontColor($r('app.color.font_color_level2'))

          TextInput({ placeholder: '最高价', text: this.customMaxInput })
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
        Button('重置')
          .layoutWeight(1)
          .backgroundColor($r('app.color.background_color_grey'))
          .fontColor($r('app.color.font_color_level1'))
          .onClick(() => {
            this.resetFilter();
          })

        Button('确定')
          .layoutWeight(1)
          .backgroundColor($r('app.color.theme_color'))
          .fontColor($r('sys.color.ohos_id_color_text_primary_contrary'))
          .onClick(() => {
            this.applyFilter();
          })
      }
      .width('100%')
    }
    .padding(16)
    .width('100%')
    .backgroundColor($r('app.color.background_color_white'))
  }

  @Builder
  quickSelectButton(label: string, min: number, max: number) {
    Button(label)
      .fontSize(14)
      .height(36)
      .backgroundColor(
        (this.tempMin === min && this.tempMax === max) ?
        $r('app.color.theme_color') :
        $r('app.color.background_color_grey')
      )
      .fontColor(
        (this.tempMin === min && this.tempMax === max) ?
        $r('sys.color.ohos_id_color_text_primary_contrary') :
        $r('app.color.font_color_level1')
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
