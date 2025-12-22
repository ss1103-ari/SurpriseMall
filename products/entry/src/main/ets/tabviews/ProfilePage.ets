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
        title: '我的',
      })

      Scroll() {
        Column({ space: 8 }) {
          if (BreakpointSystem.currentBreakpoint.value === BreakpointTypeEnum.LG) {
            Column({ space: 16 }) {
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
        .padding({ bottom: 20 })
      }
      .layoutWeight(1)
      .align(Alignment.Top)
      .edgeEffect(EdgeEffect.Spring)
      .scrollBar(BarState.Off)
      .padding({ left: $r('app.string.space_l'), right: $r('app.string.space_l'), top: 8 })
      .padding({ left: $r('app.string.space_l'), right: $r('app.string.space_l'), top: 8 })
    }
    .height('100%')
    .width('100%')
    .linearGradient({
      angle: 180,
      colors: [['#FFFFFF', 0], ['#F5F7FA', 0.6], ['#F0F3F8', 1]]
      angle: 180,
      colors: [['#FFFFFF', 0], ['#F5F7FA', 0.6], ['#F0F3F8', 1]]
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
              colors: [['#FFD700', 0], ['#FFA500', 1]]
            })
            .borderRadius(36)
            .opacity(0.15);

          // 头像
          Image(iData.global.userInfo.avatar ? iData.global.userInfo.avatar : $r('app.media.default_avatar'))
            .width(64)
            .height(64)
            .borderRadius(64)
            .draggable(false)
            .border({ width: 2, color: '#FFFFFF' });

          // VIP标签
          Column() {
            Text('VIP')
              .fontSize(8)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .textAlign(TextAlign.Center);
          }
          .width(26)
          .height(26)
          .linearGradient({
            angle: 135,
            colors: [['#FFD700', 0], ['#FFA500', 1]]
          })
          .borderRadius(13)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .position({ bottom: -2, right: -2 })
          .border({ width: 2, color: '#FFFFFF' });
        }
        .width(72)
        .height(72)
        .alignContent(Alignment.Center);

        Column({ space: 8 }) {
          Text(iData.global.userInfo.nickname ? iData.global.userInfo.nickname : '华为用户')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF');

          // 会员等级显示
          Row({ space: 6 }) {
            Circle()
              .width(6)
              .height(6)
              .backgroundColor('#FFD700');
            Text('会员等级：黄金会员')
              .fontSize(12)
              .fontColor('#FFE4B5');
          }

          Text(iData.global.userInfo.anonymousPhone)
            .fontSize(12)
            .fontColor('#FFFFFF');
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
      colors: [['#FF69B4', 0], ['#87CEEB', 1]]
    })
    .borderRadius(18)
    .shadow({
      radius: 8,
      color: 'rgba(255, 105, 180, 0.3)',
      offsetX: 0,
      offsetY: 4
    })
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
              colors: [['#FFD700', 0], ['#FFA500', 1]]
            })
            .borderRadius(36)
            .opacity(0.15);

          // 头像
          Image(iData.global.userInfo.avatar ? iData.global.userInfo.avatar : $r('app.media.default_avatar'))
            .width(64)
            .height(64)
            .borderRadius(64)
            .draggable(false)
            .border({ width: 2, color: '#FFFFFF' });

          // VIP标签
          Column() {
            Text('VIP')
              .fontSize(8)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .textAlign(TextAlign.Center);
          }
          .width(26)
          .height(26)
          .linearGradient({
            angle: 135,
            colors: [['#FFD700', 0], ['#FFA500', 1]]
          })
          .borderRadius(13)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .position({ bottom: -2, right: -2 })
          .border({ width: 2, color: '#FFFFFF' });
        }
        .width(72)
        .height(72)
        .alignContent(Alignment.Center);

        Column({ space: 8 }) {
          Text(iData.global.userInfo.nickname ? iData.global.userInfo.nickname : '华为用户')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF');

          // 会员等级显示
          Row({ space: 6 }) {
            Circle()
              .width(6)
              .height(6)
              .backgroundColor('#FFD700');
            Text('会员等级：黄金会员')
              .fontSize(12)
              .fontColor('#FFE4B5');
          }

          Text(iData.global.userInfo.anonymousPhone)
            .fontSize(12)
            .fontColor('#FFFFFF');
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
      colors: [['#FF69B4', 0], ['#87CEEB', 1]]
    })
    .borderRadius(18)
    .shadow({
      radius: 8,
      color: 'rgba(255, 105, 180, 0.3)',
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
          Text('登录账户')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF');
          Text('享受专属优惠和福利')
            .fontSize(12)
            .fontColor('#F0F0F0');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Button('立即登录')
        .width('100%')
        .height(44)
        .backgroundColor('#FFFFFF')
        .fontColor('#FF69B4')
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
      colors: [['#FF69B4', 0], ['#87CEEB', 1]]
    })
    .borderRadius(18)
    .padding(16)
    .shadow({
      radius: 8,
      color: 'rgba(255, 105, 180, 0.3)',
      offsetX: 0,
      offsetY: 4
    })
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
          Text('登录账户')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF');
          Text('享受专属优惠和福利')
            .fontSize(12)
            .fontColor('#F0F0F0');
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Button('立即登录')
        .width('100%')
        .height(44)
        .backgroundColor('#FFFFFF')
        .fontColor('#FF69B4')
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
      colors: [['#FF69B4', 0], ['#87CEEB', 1]]
    })
    .borderRadius(18)
    .padding(16)
    .shadow({
      radius: 8,
      color: 'rgba(255, 105, 180, 0.3)',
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
          .fillColor('#1E90FF');

        Text('优惠券')
          .fontSize(13)
          .fontColor('#333333')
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
          .fillColor('#9C27B0');

        Text('我的收藏')
          .fontSize(13)
          .fontColor('#333333')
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
          .fillColor('#FF9800');

        Text('我的消息')
          .fontSize(13)
          .fontColor('#333333')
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
      Column({ space: 12 }) {
        Image($r('app.media.ic_mine_address'))
          .width(24)
          .height(24)
          .fillColor('#00D96F');

        Text('地址管理')
          .fontSize(13)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center);
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        AddressManage({
          navPathStack: routerStack,
          onBeforeNavigate: () => {
            if (! iData.global.isLogin) {
              promptLogin();
              return false;
            }
            return true;
          },
        });
      })
    }
  }
  .columnsTemplate('1fr 1fr 1fr 1fr')
  .rowsGap(16)
  .columnsGap(12)
  .width('100%')
  .backgroundColor('#FFFFFF')
  .borderRadius(18)
  .padding(16)
  .shadow({
    radius: 8,
    color: 'rgba(0, 0, 0, 0.08)',
    offsetX: 0,
    offsetY: 2
  })
}

@Builder
function buildOrderInfoArea() {
  Column() {
    Row({ space: 8 }) {
      Text('我的订单')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1A1A1A');
      Blank();
      Row({ space: 4 }) {
        Text('全部订单')
          .fontSize(13)
          .fontColor('#1E90FF')
          .fontWeight(FontWeight.Medium);
        Image($r('app.media.ic_arrow_right'))
          .width(14)
          .height(14)
          .fillColor('#1E90FF');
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
    .border({ width: { bottom: 1 }, color: '#F0F0F0' })
    .alignItems(VerticalAlign.Center);

    Grid() {
      GridItem() {
        Column({ space: 8 }) {
          Image($r('app.media.ic_order_pending_payment'))
            .width(24)
            .height(24)
            .fillColor('#1E90FF');

          Text('待付款')
            .fontSize(12)
            .fontColor('#333333')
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
            .fillColor('#FF9800');

          Text('待发货')
            .fontSize(12)
            .fontColor('#333333')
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
            .fillColor('#9C27B0');

          Text('待收货')
            .fontSize(12)
            .fontColor('#333333')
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
            .fillColor('#E91E63');

          Text('待评价')
            .fontSize(12)
            .fontColor('#333333')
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
            .fillColor('#00D96F');

          Text('售后')
            .fontSize(12)
            .fontColor('#333333')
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
  .backgroundColor('#FFFFFF')
  .borderRadius(18)
  .padding(16)
  .shadow({
    radius: 8,
    color: 'rgba(0, 0, 0, 0.08)',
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
            .fontColor([index % 5 === 0 ? '#1E90FF' : (index % 5 === 1 ? '#00D96F' : (index % 5 === 2 ? '#FF6B6B' : (index % 5 === 3 ? '#FF9800' : '#9C27B0')))]);

          Text(item.label)
            .fontSize(15)
            .fontColor('#1A1A1A')
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1);

          Image($r('app.media.ic_arrow_right'))
            .width(16)
            .height(16)
            .fillColor('#E0E0E0');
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
            .color('#F5F5F5')
            .margin({ left: 64 });
        }
      }
      .width('100%')
    }, (item: SubMenuItem) => item.label)
  }
  .width('100%')
  .backgroundColor('#FFFFFF')
  .borderRadius(18)
  .clip(true)
  .shadow({
    radius: 8,
    color: 'rgba(0, 0, 0, 0.08)',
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
  .fontColor($r('app.color.font_color_level1'))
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
  .backgroundColor($r('app.color.background_color_white'))
  .borderRadius(16)
  .height(isLogin ? 128 : 78)
  .alignItems(VerticalAlign.Center)
}