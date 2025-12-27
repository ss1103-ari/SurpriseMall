import { PopViewUtil, RouterMap, routerStack } from 'lib_foundation'
import type { ResourceStr } from 'lib_foundation'
import { CommonSymbol } from './CommonSymbol'
import { ContainerColumn } from './ContainerColumn'
import { call } from '@kit.TelephonyKit'
import { CommonButton } from './CommonButton'

@Builder
function buildCustomServiceSheet() {
  Column() {
    ContainerColumn() {
      buildCustomServiceItem($r('sys.symbol.phone'), $r('app.string.custom_service_phone'), () => {
        PopViewUtil.openSheet(
          wrapBuilder(buildMakeCallComponent),
          {
            title: { title: $r('app.string.custom_service_contact_title') },
            dragBar: true,
            preferType: SheetType.CENTER,
            height: 260,
          },
        )
      })

      Divider()

      buildCustomServiceItem($r('sys.symbol.service'), $r('app.string.custom_service_online'), () => {
        routerStack.pushPath({
          name: RouterMap.USER_CUSTOM_SERVICE,
        })
        PopViewUtil.closeAllSheet()
      })
    }
  }
  .padding($r('app.float.space_l'))
}

@Builder
function buildCustomServiceItem(icon: Resource, label: ResourceStr, callback?: () => void) {
  Row() {
    CommonSymbol({
      src: icon,
    })
      .margin({ right: $r('app.float.space_m') })
    Text(label)
      .layoutWeight(1)
      .fontWeight(FontWeight.Medium)
    Image($r('app.media.ic_arrow_right')).width(24)
  }
  .onClick(() => {
    callback?.()
  })
  .width($r('app.string.size_percent_full'))
  .margin({
    top: $r('app.float.space_m'),
    bottom: $r('app.float.space_m'),
  })
}

@Builder
export function buildMakeCallComponent() {
  Column() {
    ContainerColumn() {
      Text($r('app.string.custom_service_phone_masked'))
        .fontSize(18)
        .fontColor($r('app.color.color_text_primary'))
        .lineHeight(30)
        .halfLeading(true)

      CommonButton({
        icon: $r('app.media.ic_phone'),
        title: $r('app.string.custom_service_call_now'),
        handleClick: () => {
          if (canIUse('SystemCapability.Applications.Contacts')) {
            call.makeCall('01234567890');
          }
          PopViewUtil.closeAllSheet()
        },
      })

      Blank().height($r('app.float.space_m'))

      CommonButton({
        title: $r('app.string.action_cancel'),
        bgColor: $r('app.color.color_bg_page'),
        fontColor: $r('app.color.color_text_primary'),
        handleClick: () => {
          PopViewUtil.closeSheet()
        },
      })
    }
  }
  .width('100%')
  .alignItems(HorizontalAlign.Center)
  .justifyContent(FlexAlign.Start)
  .padding($r('app.float.space_l'))
}

export class CustomServiceSheet {
  public static show() {
    PopViewUtil.openSheet(
      wrapBuilder(buildCustomServiceSheet),
      {
        title: { title: $r('app.string.custom_service_contact_title') },
        preferType: SheetType.CENTER,
        dragBar: true,
        height: 260,
        backgroundColor: $r('app.color.color_bg_page'),
      },
    )
  }
}