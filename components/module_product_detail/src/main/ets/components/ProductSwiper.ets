import { BreakpointStorage, BreakpointSystem, BreakpointTypeEnum } from 'module_ui_base';
import { Constants } from '../commons/Constants';

@ComponentV2
export struct ProductSwiper {
  @Param
  imgList: ResourceStr[] = [];
  @Local
  curIndex: number = 0;
  @Local
  curBreakpoint: BreakpointStorage = BreakpointSystem.currentBreakpoint

  @Computed
  get outImageDisplayWidth() {
    return this.curBreakpoint.value === BreakpointTypeEnum.MD ? 120 : 0;
  }

  @Computed
  get swiperPadding() {
    return BreakpointSystem.isTablet ? 0 : $r('app.string.space_l')
  }

  @Computed
  get imagePadding() {
    return this.curBreakpoint.value === BreakpointTypeEnum.MD ?
      {
        left: 6,
        right: 6,
        top: 8,
        bottom: 8,
      } as Padding : 0
  }

  build() {
    Column() {
      // 主图轮播卡片化
      Swiper() {
      ForEach(this.imgList, (item: ResourceStr) => {
        Image(item)
          .height('100%')
          .constraintSize({
            maxHeight: this.curBreakpoint.value === BreakpointTypeEnum.LG ? '100%' : 360,
          })
          .aspectRatio(this.curBreakpoint.value === BreakpointTypeEnum.LG ? undefined : 1.0)
          .objectFit(ImageFit.Cover)
          .padding(this.imagePadding)
      }, (item: ResourceStr) => JSON.stringify(item));
      }
      .index(this.curIndex)
      .width('100%')
      .padding({ left: this.swiperPadding, right: this.swiperPadding })
      .prevMargin(this.outImageDisplayWidth, true)
      .nextMargin(this.outImageDisplayWidth, true)
      .indicatorInteractive(true)
      .backgroundColor($r('app.color.background_color_white'))
      .borderRadius($r('sys.float.corner_radius_level11'))
      .shadow({ radius: 10, color: $r('app.color.color_shadow_soft'), offsetX: 0, offsetY: 4 })
      .indicator(
        new DotIndicator()
          .selectedItemWidth(10)
          .selectedItemHeight(4)
          .selectedColor(Constants.THEME_COLOR)
          .itemWidth(4)
          .itemHeight(4)
          .color($r('app.color.color_bg_surface_secondary')),
      );

      // 底部缩略图条（非平板显示）
      if (!BreakpointSystem.isTablet && this.imgList.length > 1) {
        Row({ space: 8 }) {
          ForEach(this.imgList, (item: ResourceStr, idx: number) => {
            Image(item)
              .width(54)
              .height(54)
              .objectFit(ImageFit.Cover)
              .borderRadius($r('sys.float.corner_radius_level10'))
              .borderWidth(this.curIndex === idx ? 2 : 0)
              .borderColor(this.curIndex === idx ? Constants.THEME_COLOR : Constants.BACKGROUND_COLOR)
              .onClick(() => { this.curIndex = idx })
          }, (item: ResourceStr, idx: number) => idx + JSON.stringify(item))
        }
        .margin({ top: 12 })
        .padding({ left: this.swiperPadding, right: this.swiperPadding })
        .justifyContent(FlexAlign.Center)
      }
    }
  }
}