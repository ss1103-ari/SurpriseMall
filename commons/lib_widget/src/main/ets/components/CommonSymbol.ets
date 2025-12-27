@ComponentV2
export struct CommonSymbol{
  @Param @Require
  src:Resource
  @Param
  color:ResourceColor = $r('app.color.color_text_primary')

  build() {
    Row(){
      SymbolGlyph(this.src)
        .fontSize(24)
        .fontColor([this.color])
    }
    .width(40)
    .height(40)
    .borderRadius(20)
    .backgroundColor($r('app.color.color_bg_page'))
    .justifyContent(FlexAlign.Center)
  }
}