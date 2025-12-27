import { LengthMetrics } from '@kit.ArkUI'

@ComponentV2
export struct MemberCheckIn {
  @Param
  checkedDays: number = 0
  @Param
  pointsList: number[] = [5, 10, 15, 20, 25, 30, 40]
  @Param
  isCheckedToday: boolean = false
  @Event
  handleCheckIn: () => void = () => {
  }

  build() {
    Column({ space: 16 }) {
      Row() {
        Text($r('app.string.member_checkin_title'))
          .fontColor($r('app.color.color_text_primary'))
          .fontWeight(FontWeight.Bold)
        Text() {
          Span($r('app.string.member_checked_prefix'))
          Span(this.checkedDays.toString()).fontColor($r('app.color.warning_color'))
          Span($r('app.string.member_checked_suffix'))
        }
        .fontSize($r('app.float.font_size_12'))
        .fontColor($r('app.color.color_text_secondary'))
      }
      .width($r('app.string.size_percent_full'))
      .justifyContent(FlexAlign.SpaceBetween)

      Flex({ space: { main: LengthMetrics.vp(12) } }) {
        ForEach(this.pointsList, (points: number, index: number) => {
          Column({ space: 8 }) {
            Stack({ alignContent: Alignment.Bottom }) {
              Image(index < this.checkedDays ? $r('app.media.ic_checked_bg') : $r('app.media.ic_check_bg'))
                .width('100%')
                .opacity(index < this.checkedDays ? 0.4 : 1)
              Text(points.toString())
                .fontSize($r('app.float.font_size_12'))
                .fontColor($r('app.color.color_text_on_primary'))
                .margin({ bottom: $r('app.float.space_xs') })
            }

            Text($r('app.string.member_day_with_index', index + 1))
              .fontColor($r('app.color.color_text_primary'))
              .fontSize($r('app.float.font_size_10'))
          }
        }, (point: number, index: number) => index + '__' + point)
      }

      Button(this.isCheckedToday ? $r('app.string.status_checked_in') : $r('app.string.action_check_in'))
        .backgroundColor($r('app.color.color_brand_primary'))
        .width($r('app.string.size_percent_full'))
        .constraintSize({ maxWidth: 280 })
        .enabled(!this.isCheckedToday)
        .onClick(() => {
          this.handleCheckIn?.()
        })
    }
    .width($r('app.string.size_percent_full'))
    .constraintSize({ maxWidth: 720 })
    .borderRadius($r('app.float.border_radius_l'))
    .padding($r('app.float.space_m'))
    .linearGradient({
      colors: [[$r('app.color.color_member_checkin_gradient_0'), 0], [$r('app.color.color_member_checkin_gradient_1'), 0.4]],
    })
  }
}