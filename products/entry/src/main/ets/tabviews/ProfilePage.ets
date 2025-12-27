import {
  iData,
  routerStack,
  RouterMap,
  Style,
  BreakpointSystem,
  BreakpointTypeEnum,
} from 'lib_foundation';
import { promptLogin } from 'module_login';
import { AddressManage } from 'module_address_manage';
import { ContainerColumn, NavTitleBar } from 'lib_widget';
import { MainMenuItem, SubMenuItem } from '../commons/Types';
import { ProfileUtil } from '../utils/ProfileUtil';
import { MainMenuOption } from '../commons/Enums';

interface SimpleMenuItemConfig {
  icon: ResourceStr;
  label: string;
  type: MainMenuOption;
}

interface SimpleOrderStatusConfig {
  icon: ResourceStr;
  label: string;
  type: number;
}

@Builder
export function buildProfilePage() {
  ProfilePage();
}

@ComponentV2
export struct ProfilePage {
  build() {
    Column() {
      NavTitleBar({
        title: $r('app.string.page_profile_title'),
      })

      Scroll() {
        Column({ space: 8 }) {
          if (BreakpointSystem.currentBreakpoint.value === BreakpointTypeEnum.LG) {
            Column({ space: 16 }) {
              Row() {
                buildUserInfoArea()
              }
              .tabletContainerStyle(iData.global.isLogin)

              Row() {
                buildMainMenuArea()
              }
              .tabletContainerStyle(iData.global.isLogin)
            }
          } else {
            buildUserInfoArea()
            buildMainMenuArea()
          }

          buildOrderInfoArea()
          buildSubMenuArea()
        }
        .padding({ bottom: 20 })
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .edgeEffect(EdgeEffect.Spring)
      .scrollBar(BarState.Off)
      .padding({ left: $r('app.string.space_l'), right: $r('app.string.space_l'), top: 8 })
    }
    .height('100%')
    .width('100%')
    .linearGradient({
      angle: 180,
      colors: [[$r('app.color.color_profile_page_gradient_0'), 0], [$r('app.color.color_profile_page_gradient_1'), 0.6], [$r('app.color.color_profile_page_gradient_2'), 1]]
    })
    .alignItems(HorizontalAlign.Start)
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP]);
  }
}

@Builder
function buildUserInfoArea() {
  if (iData.global.isLogin) {
    Column() {
      // 彩色渐变背景卡片
      Row({ space: 16 }) {
        Stack() {
          // VIP徽章背景圆形
          Column()
            .width(72)
            .height(72)
            .linearGradient({
              angle: 135,
              colors: [[$r('app.color.color_profile_vip_gradient_0'), 0], [$r('app.color.color_profile_vip_gradient_1'), 1]]
            })
            .borderRadius(36)
            .opacity(0.15);

          // 头像
          Image(iData.global.userInfo.avatar ? iData.global.userInfo.avatar : $r('app.media.default_avatar'))
            .width(64)
            .height(64)
            .borderRadius(64)
            .draggable(false)
            .border({ width: 2, color: $r('app.color.color_on_brand_primary') });

          // VIP标签
          Column() {
            Text($r('app.string.label_vip'))
              .fontSize(8)
              .fontWeight(FontWeight.Bold)
              .fontColor($r('app.color.color_on_brand_primary'))
              .textAlign(TextAlign.Center);
          }
          .width(26)
          .height(26)
          .linearGradient({
            angle: 135,
            colors: [[$r('app.color.color_profile_vip_gradient_0'), 0], [$r('app.color.color_profile_vip_gradient_1'), 1]]
          })
          .borderRadius(13)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .position({ bottom: -2, right: -2 })
          .border({ width: 2, color: $r('app.color.color_on_brand_primary') });
        }
        .width(72)
        .height(72)
        .alignContent(Alignment.Center);

        Column({ space: 8 }) {
          Text(iData.global.userInfo.nickname ? iData.global.userInfo.nickname : '华为用户')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_on_brand_primary'));

          // 会员等级显示
          Row({ space: 6 }) {
            Circle()
              .width(6)
              .height(6)
              .backgroundColor($r('app.color.color_profile_vip_gradient_0'));
            Text($r('app.string.label_member_level_gold'))
              .fontSize(12)
              .fontColor($r('app.color.color_on_brand_primary'));
          }

          Text(iData.global.userInfo.anonymousPhone)
            .fontSize(12)
            .fontColor($r('app.color.color_on_brand_primary'));
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 20, bottom: 20 })
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .linearGradient({
      angle: 135,
      colors: [[$r('app.color.color_profile_user_card_gradient_0'), 0], [$r('app.color.color_profile_user_card_gradient_1'), 1]]
    })
    .borderRadius(18)
    .shadow({
      radius: 8,
      color: $r('app.color.color_profile_user_card_shadow'),
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => {
      routerStack.pushPath({ name: RouterMap.USER_PROFILE_EDIT });
    })
  } else {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Image($r('app.media.default_avatar'))
          .width(56)
          .height(56)
          .borderRadius(56)
          .draggable(false)
          .opacity(0.3);

        Column({ space: 4 }) {
            Text($r('app.string.title_login_account'))
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_on_brand_primary'));
            Text($r('app.string.desc_login_benefits'))
            .fontSize(12)
            .fontColor($r('app.color.color_on_brand_primary'));
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Button($r('app.string.action_login_now'))
        .width('100%')
        .height(44)
        .backgroundColor($r('app.color.color_on_brand_primary'))
        .fontColor($r('app.color.color_profile_user_card_gradient_0'))
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .borderRadius(10)
        .onClick(() => {
          promptLogin();
        })
    }
    .width('100%')
    .linearGradient({
      angle: 135,
      colors: [[$r('app.color.color_profile_user_card_gradient_0'), 0], [$r('app.color.color_profile_user_card_gradient_1'), 1]]
    })
    .borderRadius(18)
    .padding(16)
    .shadow({
      radius: 8,
      color: $r('app.color.color_profile_user_card_shadow'),
      offsetX: 0,
      offsetY: 4
    })
  }
}

@Builder
function buildMainMenuArea() {
  Grid() {
    GridItem() {
      Column({ space: 12 }) {
        Image($r('app.media.ic_mine_coupon'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.color_profile_menu_coupon'));

        Text($r('app.string.menu_coupon'))
          .fontSize(13)
          .fontColor($r('app.color.color_text_primary'))
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center);
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        ProfileUtil.handleMainMenuClick(MainMenuOption.COUPON)
      })
    }

    GridItem() {
      Column({ space: 12 }) {
        Image($r('app.media.ic_mine_collection'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.color_profile_menu_collection'));

        Text($r('app.string.menu_collection'))
          .fontSize(13)
          .fontColor($r('app.color.color_text_primary'))
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center);
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        ProfileUtil.handleMainMenuClick(MainMenuOption.COLLECTION)
      })
    }

    GridItem() {
      Column({ space: 12 }) {
        Image($r('app.media.ic_mine_message'))
          .width(24)
          .height(24)
          .fillColor($r('app.color.color_profile_menu_message'));

        Text($r('app.string.menu_message'))
          .fontSize(13)
          .fontColor($r('app.color.color_text_primary'))
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center);
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        ProfileUtil.handleMainMenuClick(MainMenuOption.MESSAGE)
      })
    }

    GridItem() {
      AddressManage({
        navPathStack: routerStack,
        onBeforeNavigate: () => {
          if (! iData.global.isLogin) {
            promptLogin();
            return false;
          }
          return true;
        },
      }) {
        Column({ space: 12 }) {
          Image($r('app.media.ic_mine_address'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.color_profile_menu_address'));

          Text($r('app.string.menu_address_manage'))
            .fontSize(13)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium)
            .textAlign(TextAlign.Center);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center);
      }
    }
  }
  .columnsTemplate('1fr 1fr 1fr 1fr')
  .rowsGap(16)
  .columnsGap(12)
  .width('100%')
  .backgroundColor($r('app.color.color_bg_card'))
  .borderRadius(18)
  .padding(16)
  .shadow({
    radius: 8,
    color: $r('app.color.color_shadow_soft'),
    offsetX: 0,
    offsetY: 2
  })
}

@Builder
function buildOrderInfoArea() {
  Column() {
    Row({ space: 8 }) {
      Text($r('app.string.section_my_orders'))
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor($r('app.color.color_text_primary'));
      Blank();
      Row({ space: 4 }) {
        Text($r('app.string.action_all_orders'))
          .fontSize(13)
          .fontColor($r('app.color.color_brand_primary'))
          .fontWeight(FontWeight.Medium);
        Image($r('app.media.ic_arrow_right'))
          .width(14)
          .height(14)
          .fillColor($r('app.color.color_brand_primary'));
      }
    }
    .onClick(() => {
      if (! iData.global.isLogin) {
        promptLogin();
        return;
      }
      routerStack.pushPathByName(RouterMap.ORDER_LIST, 0);
    })
    .width('100%')
    .margin({ bottom: 14 })
    .padding({ bottom: 14 })
  .border({ width: { bottom: 1 }, color: $r('app.color.color_divider') })
    .alignItems(VerticalAlign.Center);

    Grid() {
      GridItem() {
        Column({ space: 8 }) {
          Image($r('app.media.ic_order_pending_payment'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.color_profile_menu_coupon'));

          Text($r('app.string.order_status_pending_payment'))
            .fontSize(12)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (!iData.global.isLogin) {
            promptLogin();
          } else {
            routerStack.pushPathByName(RouterMap.ORDER_LIST, 1);
          }
        })
      }

      GridItem() {
        Column({ space: 8 }) {
          Image($r('app.media.ic_order_pending_shipment'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.color_profile_menu_message'));

          Text($r('app.string.order_status_pending_shipment'))
            .fontSize(12)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (!iData.global.isLogin) {
            promptLogin();
          } else {
            routerStack.pushPathByName(RouterMap.ORDER_LIST, 2);
          }
        })
      }

      GridItem() {
        Column({ space: 8 }) {
          Image($r('app.media.ic_order_pending_receipt'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.color_profile_menu_collection'));

          Text($r('app.string.order_status_pending_receipt'))
            .fontSize(12)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (!iData.global.isLogin) {
            promptLogin();
          } else {
            routerStack.pushPathByName(RouterMap.ORDER_LIST, 3);
          }
        })
      }

      GridItem() {
        Column({ space: 8 }) {
          Image($r('app.media.ic_order_pending_review'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.color_profile_menu_review'));

          Text($r('app.string.order_status_pending_review'))
            .fontSize(12)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (!iData.global.isLogin) {
            promptLogin();
          } else {
            routerStack.pushPathByName(RouterMap.ORDER_LIST, 4);
          }
        })
      }

      GridItem() {
        Column({ space: 8 }) {
          Image($r('app.media.ic_order_refund_after_sale'))
            .width(24)
            .height(24)
            .fillColor($r('app.color.color_profile_menu_after_sale'));

          Text($r('app.string.order_status_after_sale'))
            .fontSize(12)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium);
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          if (!iData.global.isLogin) {
            promptLogin();
          } else {
            routerStack.pushPathByName(RouterMap.ORDER_LIST, 5);
          }
        })
      }
    }
    .columnsTemplate('1fr 1fr 1fr 1fr 1fr')
    .rowsGap(12)
    .columnsGap(8)
    .width('100%')
  }
  .width('100%')
  .backgroundColor($r('app.color.color_bg_card'))
  .borderRadius(18)
  .padding(16)
  .shadow({
    radius: 8,
    color: $r('app.color.color_shadow_soft'),
    offsetX: 0,
    offsetY: 2
  })
}

@Builder
function buildSubMenuArea() {
  Column() {
    ForEach(ProfileUtil.SUB_MENU_LIST, (item: SubMenuItem, index: number) => {
      Column() {
        Row({ space: 12 }) {
          SymbolGlyph(item.icon)
            .fontSize(20)
            .width(20)
            .height(20)
            .fontColor([index % 5 === 0 ? $r('app.color.color_profile_menu_sub_icon_0') : (index % 5 === 1 ? $r('app.color.color_profile_menu_sub_icon_1') : (index % 5 === 2 ? $r('app.color.color_profile_menu_sub_icon_2') : (index % 5 === 3 ? $r('app.color.color_profile_menu_sub_icon_3') : $r('app.color.color_profile_menu_sub_icon_4'))))]);

          Text(item.label)
            .fontSize(15)
            .fontColor($r('app.color.color_text_primary'))
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1);

          Image($r('app.media.ic_arrow_right'))
            .width(16)
            .height(16)
            .fillColor($r('app.color.color_profile_icon_muted'));
        }
        .width('100%')
        .height(56)
        .padding({ left: 12, right: 12 })
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          ProfileUtil.handleSubMenuClick(item.type)
        });

        if (index < ProfileUtil.SUB_MENU_LIST.length - 1) {
          Divider()
            .strokeWidth(1)
            .color($r('app.color.color_divider'))
            .margin({ left: 64 });
        }
      }
      .width('100%')
    }, (item: SubMenuItem, index: number) => index + '_submenu')
  }
  .width('100%')
  .backgroundColor($r('app.color.color_bg_card'))
  .borderRadius(18)
  .clip(true)
  .shadow({
    radius: 8,
    color: $r('app.color.color_shadow_soft'),
    offsetX: 0,
    offsetY: 2
  })
}

@Styles
function containerStyle() {
  .width('100%')
  .backgroundColor(Style.BACKGROUND_COLOR)
  .borderRadius(16)
  .padding(8);
}

@Extend(Text)
function commonLabelStyle() {
  .fontSize(12)
  .maxLines(1)
  .textOverflow({ overflow: TextOverflow. Ellipsis })
  .fontColor(Style.FONT_COLOR_LEVEL1);
}

@Extend(Text)
function formLabelStyle() {
  .fontWeight(FontWeight.Medium)
  .fontColor($r('app.color.color_text_primary'))
}

@Extend(Image)
function commonIconStyle() {
  .draggable(false)
  .height(16)
  .width(16)
  .fillColor(Style.FONT_COLOR_LEVEL2);
}

@Extend(Row)
function tabletContainerStyle(isLogin: boolean) {
  .backgroundColor($r('app.color.color_bg_card'))
  .borderRadius(16)
  .height(isLogin ? 128 : 78)
  .alignItems(VerticalAlign.Center)
}