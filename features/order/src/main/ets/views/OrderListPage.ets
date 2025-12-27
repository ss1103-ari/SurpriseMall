import { BreakpointStorage, BreakpointSystem, BreakpointTypeEnum, RouterMap, routerStack } from 'lib_foundation'
import { ContainerColumn, NavTitleBar } from 'lib_widget';
import { OrderItem } from 'lib_network';
import { ORDER_TAB_LIST } from '../common/Constants';
import { OrderTabsMap } from '../common/Enums';
import { OrderType } from '../common/Types';
import { buildNoOrderCard } from '../components/NoOrderCard';
import { buildButtonList, buildOrderInfoCard } from '../components/OrderInfoCard';
import { OrderListPageVM } from '../viewModels/OrderListPageVM';

@Builder
export function buildOrderListPage() {
  OrderListPageNew()
}

@ComponentV2
export struct OrderListPageNew {
  @Local
  curBreakpoint: BreakpointStorage = BreakpointSystem.currentBreakpoint
  vm: OrderListPageVM = new OrderListPageVM();

  build() {
    NavDestination() {
      NavTitleBar({
        title: $r('app.string.page_my_orders_title'),
        showSearchIcon: true,
        bgColor: $r('app.color.background_color_white'),
        onSearchClick: () => {
          routerStack.pushPath({ name: RouterMap.ORDER_SEARCH })
        },
      })
      this.buildSearchBar()
      this.buildOrderTab()
    }
    .hideTitleBar(true)
    .onReady((context) => {
      const index = context.pathInfo.param as number | undefined
      this.vm.initOrderTab(index ?? 0)
    })
  }

  @Builder
  buildSearchBar() {
    Row() {
      Row() {
        Image($r('app.media.ic_search'))
          .width(18)
          .fillColor($r('app.color.color_text_secondary'))
          .margin({ right: 8 })
        Text($r('app.string.placeholder_search_order'))
          .fontSize(14)
          .fontColor($r('app.color.color_text_secondary'))
      }
      .width($r('app.string.size_percent_full'))
      .backgroundColor($r('app.color.color_bg_grey_light'))
      .borderRadius(20)
      .padding({
        top: 10,
        bottom: 10,
        left: 16,
        right: 16,
      })
    }
    .padding({
      left: 16,
      right: 16,
      bottom: 12,
      top: 12,
    })
    .backgroundColor($r('app.color.background_color_white'))
    .onClick(() => {
      routerStack.pushPath({ name: RouterMap.ORDER_SEARCH })
    })
  }

  @Builder
  buildOrderTab() {
    Tabs({ barPosition: BarPosition.Start, index: this.vm.currentIndex, controller: this.vm.tabController }) {
      ForEach(ORDER_TAB_LIST, (tab: OrderType, index: number) => {
        TabContent() {
          Column() {
            if (this.vm.isLoading) {
              LoadingProgress().width(32)
            } else if (this.vm.currentIndex === index && !this.vm.isLoading) {
              if (index === OrderTabsMap.REVIEW) {
                this.buildReviewOrderList()
              } else {
                this.buildCommonOrderList(index)
              }
            }
          }
          .layoutWeight(1)
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .tabBar(this.buildTabBarItem(tab.label, index))
        .layoutWeight(1)
        .align(Alignment.Top)
        .width($r('app.string.size_percent_full'))
        .backgroundColor($r('app.color.color_bg_surface_secondary'))
        .padding({
          left: 12,
          right: 12,
          top: 12,
        })
      }, (_tab: OrderType, index: number) => index.toString())
    }
    .width($r('app.string.size_percent_full'))
    .layoutWeight(1)
    .vertical(false)
    .barHeight(48)
    .animationDuration(0)
    .barMode(BarMode.Scrollable)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .onChange((index) => {
      this.vm.changeTab(index)
    })
  }

  @Builder
  buildCommonOrderList(tabIndex: number) {
    Refresh({ refreshing: this.vm.isRefreshing }) {
      Column() {
        if (!this.vm.orderList.totalCount() && !this.vm.isRefreshing) {
          buildNoOrderCard(tabIndex === 0)
        } else {
          List() {
            LazyForEach(this.vm.orderList, (order: OrderItem) => {
              ListItem() {
                ContainerColumn() {
                  buildOrderInfoCard(order)
                  buildButtonList(order.orderInfo, ControlSize.SMALL, (actionType) => {
                    this.vm.handleOrderItem(order, actionType)
                  })
                }
              }
            }, (item: OrderItem, index: number) => index + '__' + JSON.stringify(item.orderInfo))
          }
          .lanes(this.curBreakpoint.value === BreakpointTypeEnum.LG ? 2 : 1, 12)
          .layoutWeight(1)
          .edgeEffect(EdgeEffect.Spring)
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          .scrollBar(BarState.Off)
          .onReachEnd(() => {
            this.vm.getOrderList()
          })
        }
      }
    }
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
    .onRefreshing(() => {
      this.vm.refreshOrderList()
    })
  }

  @Builder
  buildReviewOrderList() {
    Column() {
      Row() {
        Text($r('app.string.tab_pending_review'))
          .reviewTabStyle(this.vm.reviewTabIndex === 0)
          .onClick(() => {
            this.vm.switchReviewTab(0)
          })
        Text($r('app.string.tab_reviewed'))
          .reviewTabStyle(this.vm.reviewTabIndex === 1)
          .onClick(() => {
            this.vm.switchReviewTab(1)
          })
      }
      .width($r('app.string.size_percent_full'))
      .margin({ bottom: $r('app.float.space_m') })
      .justifyContent(FlexAlign.End)

      this.buildCommonOrderList(OrderTabsMap.REVIEW)
    }
  }

  @Builder
  buildTabBarItem(name: ResourceStr, index: number) {
    Column() {
      Text(name)
        .fontColor(this.vm.currentIndex === index ? $r('app.color.color_success') : $r('app.color.color_text_tertiary'))
        .fontSize(15)
        .fontWeight(this.vm.currentIndex === index ? FontWeight.Bold : FontWeight.Normal)
        .lineHeight(22)
        .margin({ top: 8, bottom: 6 });
      Row()
        .height(3)
        .width(this.curBreakpoint.value === BreakpointTypeEnum.SM ? 24 : 44)
        .backgroundColor($r('app.color.color_success'))
        .borderRadius(2)
        .opacity(this.vm.currentIndex === index ? 1 : 0);
    }
    .backgroundColor($r('app.color.background_color_white'))
    .padding({
      left: 12,
      right: 12,
    })
  }
}

@Extend(Text)
function reviewTabStyle(isSelected: boolean) {
  .fontSize(15)
  .fontWeight(isSelected ? FontWeight.Bold : FontWeight.Normal)
  .margin({ left: 16 })
  .fontColor(isSelected ? $r('app.color.color_success') : $r('app.color.color_text_tertiary'))
}