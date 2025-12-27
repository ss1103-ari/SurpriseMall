import { BaseTitle } from './basic/BaseTitle';

@ComponentV2
export struct CartPageHeader {
  // 购物车页面是否是作为子路由页面
  @Param isChildRoute: boolean = false;
  // 是否展示管理按钮
  @Param showEdit: boolean = false;
  // 是否编辑态
  @Param isEdit: boolean = false;
  // 切换编辑的回调
  @Event changeEdit: () => void = () => {};
  // 作为子页面时，返回事件回调
  @Event onBack: () => void = () => {};

  @Builder
  titleContentView() {
    Row() {
      Text($r('app.string.page_cart_title'))
        .fontSize(this.isChildRoute ? $r('sys.float.Title_S') : $r('sys.float.Title_M'))
        .fontColor($r('app.color.color_text_primary'))
        .fontWeight(FontWeight.Bold)

      if (this.showEdit) {
        Column() {
          Text(this.isEdit ? $r('app.string.action_exit_manage') : $r('app.string.action_manage'))
            .fontColor($r('app.color.color_text_secondary'))
            .fontSize(14)
        }
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.changeEdit();
        })
      }
    }
    .width('100%')
    .height('100%')
    .padding({left: this.isChildRoute ? 0 : 12, right: 12})
    .justifyContent(FlexAlign.SpaceBetween)
  }
  build() {
    BaseTitle({
      showBackBtn: this.isChildRoute,
      onBack: () => {
        this.onBack && this.onBack();
      },
      titleContentBuilder: () => {
        this.titleContentView();
      },
    })
  }
}