import { routerStack } from 'lib_foundation';
import { ContainerColumn, NavTitleBar } from 'lib_widget'
import { RedemptionSubmitVM } from '../viewmodels/RedemptionSubmitVM'
import { AddressManage } from 'module_address_manage';
import { UserPointRedemptionSku } from 'lib_network';

@Builder
export function buildRedemptionSubmitPage() {
  RedemptionSubmitPage()
}

@Entry
@ComponentV2
struct RedemptionSubmitPage {
  vm: RedemptionSubmitVM = new RedemptionSubmitVM()

  build() {
    NavDestination() {
      NavTitleBar({
        title: $r('app.string.page_redemption_submit_title'),
        titleColor: $r('app.color.color_text_on_primary'),
      })
      Scroll() {
        Column() {
          this.buildShippingInfo()
          if (this.vm.product) {
            this.buildProductInfo(this.vm.product)
          }
        }
      }
      .align(Alignment.Top)
      .edgeEffect(EdgeEffect.Spring)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .padding(16);

      this.buildBottomBar()
    }
    .hideTitleBar(true)
    .linearGradient({
      colors: [[$r('app.color.color_member_gradient_0'), 0.1], [$r('app.color.color_member_gradient_1'), 0.5]],
    })
    .onReady((context) => {
      this.vm.product = context.pathInfo.param as UserPointRedemptionSku | undefined;
      this.vm.init()
    })
  }

  @Builder
  buildShippingInfo() {
    ContainerColumn() {
      AddressManage({
        navPathStack: routerStack,
        isSelectMode: true,
        onSelect: (data) => {
          this.vm.customerAddress = data.province + data.city + data.district + data.street + data.detail;
          this.vm.customerName = data.name;
          this.vm.customerPhone = data.phone;
        },
      }) {
        Row() {
          Image($r('app.media.ic_address'))
            .width(24)
            .margin({ right: 16 });
          Row() {
            Column() {
              Text(this.vm.displayAddress)
                .fontColor($r('app.color.color_text_primary'))
                .fontWeight(FontWeight.Medium)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .margin({ bottom: 2 });
              Text(this.vm.displayCustomerInfo)
                .fontColor($r('app.color.color_text_tertiary'))
                .fontSize($r('app.float.font_size_14'))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis });
            }
            .layoutWeight(1)
            .margin({ right: 16 })
            .alignItems(HorizontalAlign.Start);

            Image($r('sys.media.ohos_ic_public_arrow_right'))
              .arrowStyle()
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.SpaceBetween);
        };
      }
    }
  }

  @Builder
  buildProductInfo(product: UserPointRedemptionSku) {
    ContainerColumn() {
      Row({ space: 12 }) {
        Image(product.banner)
          .width(96)
          .aspectRatio(1)
          .borderRadius($r('app.float.border_radius_s'))
        Column({ space: 8 }) {
          Text(product.title)
            .fontColor($r('app.color.color_text_primary'))
            .fontSize(14)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text($r('app.string.label_quantity_fixed'))
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)

        Text() {
          Span($r('app.string.label_points')).fontSize(12)
          Span(product.price.toString()).fontSize(18).fontWeight(FontWeight.Medium)
        }
        .fontColor($r('app.color.color_brand_primary'))
      }
      .alignItems(VerticalAlign.Top)

      this.buildInfoItem($r('app.string.label_delivery_service'), $r('app.string.label_shipping_method_express'))
      this.buildInfoItem($r('app.string.label_order_amount'), $r('app.string.label_points_with_value', product.price))
    }
  }

  @Builder
  buildBottomBar() {
    Row() {
      Column() {
        Text() {
          Span($r('app.string.label_total_prefix')).fontSize(12)
          Span($r('app.string.label_yuan_0_plus')).fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_brand_primary'))
          Span($r('app.string.label_points_with_value', (this.vm.product?.price ?? 0)))
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_brand_primary'))
        }
        .fontColor($r('app.color.color_text_primary'))
      }
      .margin({ right: 16 })
      .alignItems(HorizontalAlign.End);

      Button($r('app.string.action_submit_order'))
        .backgroundColor($r('app.color.color_brand_primary'))
        .onClick(() => {
          this.vm.onSubmit();
        });
    }
    .width('100%')
    .justifyContent(FlexAlign.End)
    .backgroundColor($r('app.color.color_bg_card'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .padding({
      top: 12,
      bottom: 12,
      left: 16,
      right: 16,
    });
  }

  @Builder
  buildInfoItem(label: ResourceStr, content: ResourceStr) {
    Row() {
      Text(label)
        .fontColor($r('app.color.color_text_secondary'))
        .fontSize(14)

      Blank().constraintSize({ minWidth: 48 })

      Text(content)
        .fontColor($r('app.color.color_text_primary'))
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .lineHeight(20)
    }
    .alignItems(VerticalAlign.Top)
    .width('100%')
    .margin({ top: 16 });
  }
}

@Extend(Image)
function arrowStyle() {
  .height(20)
  .width(20)
  .fillColor($r('app.color.color_text_secondary'));
}