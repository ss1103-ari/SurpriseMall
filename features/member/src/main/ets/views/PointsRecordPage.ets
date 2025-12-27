import { Formatter } from 'lib_foundation'
import { UserPointsRecordItem } from 'lib_network'
import { UserPointsUsedType } from '../commons/Enums'
import { MonthPicker } from '../components/MonthPicker'
import { PointsRecordVM } from '../viewmodels/PointsRecordVM'

@Builder
export function buildPointsRecordPage() {
  PointsRecordPage()
}

@Entry
@ComponentV2
struct PointsRecordPage {
  vm: PointsRecordVM = new PointsRecordVM()

  build() {
    NavDestination() {
      Column() {
        Text($r('app.string.label_points_balance'))
          .fontColor($r('app.color.color_text_primary'))
          .fontSize($r('app.float.font_size_14'))
        Text((this.vm.totalPoints ?? 0).toString()).fontWeight(FontWeight.Bold)
        Column() {
          this.buildRecordHeader()
          this.buildRecordList()
        }
        .backgroundColor($r('app.color.color_bg_card'))
        .width($r('app.string.size_percent_full'))
        .borderRadius($r('app.float.border_radius_l'))
        .padding($r('app.float.space_m'))
        .margin({ top: $r('app.float.space_m') })
      }
      .alignItems(HorizontalAlign.Center)
      .width($r('app.string.size_percent_full'))
      .padding($r('app.float.space_l'))
    }
    .title($r('app.string.page_points_record_title'))
    .linearGradient({
      colors: [[$r('app.color.color_member_gradient_0'), 0], [$r('app.color.color_member_gradient_1'), 0.3]],
    })
    .onReady(() => {
      this.vm.getPointRecord()
    })
  }

  @Builder
  buildRecordHeader() {
    Row() {
      Row({ space: 12 }) {
        ForEach([0, 1], (type: number) => {
          Column() {
            Text(type === UserPointsUsedType.INCOME ? $r('app.string.label_income') : $r('app.string.label_expense'))
              .fontColor(this.vm.selectedType === type ? $r('app.color.color_brand_primary') :
                $r('app.color.color_text_secondary'))
              .fontSize($r('app.float.font_size_14'))
            Divider()
              .color($r('app.color.color_brand_primary'))
              .strokeWidth(2)
              .width(20)
              .margin({ top: $r('app.float.space_xs') })
              .visibility(this.vm.selectedType === type ? Visibility.Visible : Visibility.Hidden)
          }
          .onClick(() => {
            this.vm.getPointRecord(type)
          })
        }, (type: number) => type.toString())
      }

      Row() {
        Text(this.vm.month)
          .fontSize($r('app.float.font_size_14'))
          .fontColor($r('app.color.color_text_primary'))
        SymbolGlyph($r('sys.symbol.chevron_down'))
      }
      .onClick(() => {
        this.vm.showMonthPicker = true
      })
    }
    .width($r('app.string.size_percent_full'))
    .justifyContent(FlexAlign.SpaceBetween)
    .margin({ bottom: $r('app.float.space_l') })
    .bindSheet($$this.vm.showMonthPicker, this.buildMonthPicker(), {
      height: 360,
      preferType: SheetType.CENTER,
      title: { title: $r('app.string.member_select_month_sheet_title') },
    });
  }

  @Builder
  buildRecordList() {
    List({ space: 32 }) {
      ForEach(this.vm.recordList, (record: UserPointsRecordItem) => {
        ListItem() {
          Column({ space: 12 }) {
            Text(record.label)
              .fontSize($r('app.float.font_size_14'))
              .fontColor($r('app.color.color_text_primary'))
            Row() {
              Text(Formatter.formatFullDate(new Date(record.time)))
                .fontSize($r('app.float.font_size_12'))
                .fontColor($r('app.color.color_text_secondary'))
              Text() {
                Span(record.points > 0 ? '+' : '')
                Span(record.points.toString())
              }
              .fontSize($r('app.float.font_size_14'))
              .fontColor($r('app.color.color_brand_primary'))
            }
            .width($r('app.string.size_percent_full'))
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .width($r('app.string.size_percent_full'))
          .alignItems(HorizontalAlign.Start)

        }
      }, (record: UserPointsRecordItem) => record.type + '_' + record.label)
    }
    .divider({ strokeWidth: 1 })

    Divider()
      .margin({ top: $r('app.float.space_l'), bottom: $r('app.float.space_l') })
    Text($r('app.string.points_record_disclaimer'))
      .fontSize($r('app.float.font_size_10'))
      .fontColor($r('app.color.color_text_tertiary'))
  }

  @Builder
  buildMonthPicker() {
    MonthPicker({
      initMonth: this.vm.month,
      handleConfirm: (dateStr: string) => {
        this.vm.handleMonthChange(dateStr)
      },
      handleCancel: () => {
        this.vm.showMonthPicker = false;
      },
    })
      .constraintSize({ maxWidth: 360 })
  }
}