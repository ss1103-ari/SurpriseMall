import { RouterMap, routerStack } from 'lib_foundation'
import { UserPointRedemptionSku } from 'lib_network'
import { NavTitleBar } from 'lib_widget'
import { MemberCheckIn } from '../components/MemberCheckIn'
import { MemberBenefitsVM } from '../viewmodels/MemberBenefitsVM'

@Builder
export function buildMemberBenefitsPage() {
  MemberBenefitsPage()
}

@Entry
@ComponentV2
struct MemberBenefitsPage {
  vm: MemberBenefitsVM = new MemberBenefitsVM()

  build() {
    NavDestination() {
      NavTitleBar({
        title: $r('app.string.page_member_benefits_title'),
      })
      Scroll() {
        Column({ space: 12 }) {
          this.buildMemberHeader()

          MemberCheckIn({
            isCheckedToday: this.vm.isCheckedToday,
            checkedDays: this.vm.userPoints?.checkedDays ?? 0,
            handleCheckIn: () => {
              this.vm.handleCheckIn()
            },
          })

          this.buildProductList()
        }
      }
      .padding({
        left: $r('app.float.space_l'),
        right: $r('app.float.space_l'),
      })
      .edgeEffect(EdgeEffect.Spring)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    }
    .hideTitleBar(true)
    .linearGradient({
      colors: [[$r('app.color.color_member_gradient_0'), 0], [$r('app.color.color_member_gradient_1'), 0.3]],
    })
    .onReady(() => {
      this.vm.getUserPoints()
      this.vm.getProductList()
    })
  }

  @Builder
  buildMemberHeader() {
    Column({ space: 8 }) {
      Row() {
        Image($r('app.media.ic_member_point'))
          .width(16)
          .height(16)
          .margin({ right: $r('app.float.space_xs') })

        Text() {
          Span($r('app.string.label_points_balance'))
          Span($r('app.string.symbol_space'))
          Span(`${this.vm.userPoints?.totalPoints ?? 0}`).fontSize($r('app.float.font_size_24'))
        }
        .fontWeight(FontWeight.Medium)
        .margin({ right: $r('app.float.space_s') })
      }
      // 移除路由跳转：USER_POINTS_RECORD 已被删除

      Text(this.vm.isCheckedToday
        ? $r('app.string.member_benefits_checked_tip')
        : $r('app.string.member_benefits_unchecked_tip'))
        .fontSize($r('app.float.font_size_12'))
        .fontColor($r('app.color.color_text_primary'))

    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }

  @Builder
  buildProductList() {
    WaterFlow() {
      ForEach(this.vm.productList, (product: UserPointRedemptionSku) => {
        FlowItem() {
          Column() {
            Image(product.banner)
              .width($r('app.string.size_percent_full'))
              .aspectRatio(1)
            Column({ space: 8 }) {
              Text(product.title)
                .fontSize(14)
                .fontColor($r('app.color.color_text_primary'))
                .fontWeight(FontWeight.Medium)
                .width('100%')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .height(40)
              Row() {
                Text() {
                  Span(product.price.toString())
                  Span($r('app.string.label_points')).fontSize($r('app.float.font_size_12'))
                }
                .fontColor($r('app.color.color_brand_primary'))
                .fontWeight(FontWeight.Medium)

                Button(this.vm.isProductValid(product.price) ? $r('app.string.action_redeem_now') : $r('app.string.member_points_not_enough'))
                  .controlSize(ControlSize.SMALL)
                  .backgroundColor($r('app.color.color_brand_primary'))
                  .enabled(this.vm.isProductValid(product.price))
                  // 移除路由跳转：USER_REDEMPTION_SUBMIT 已被删除
                  .onClick(() => {
                    // TODO: 实现兑换逻辑
                  })
              }
              .width($r('app.string.size_percent_full'))
              .justifyContent(FlexAlign.SpaceBetween)
            }
            .padding($r('app.float.space_m'))
          }
          .backgroundColor($r('app.color.color_bg_card'))
          .borderRadius($r('app.float.border_radius_l'))
        }
      }, (product: UserPointRedemptionSku) => product.skuCode)
    }
    .columnsTemplate(this.vm.columnTemplate)
    .columnsGap(12)
    .rowsGap(12)
    .margin({ bottom: $r('app.float.space_xl') })
    .constraintSize({ maxWidth: 720 })
  }
}