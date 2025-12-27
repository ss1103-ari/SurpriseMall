import { promptAction } from '@kit.ArkUI';
import { iData, routerStack, RouterMap, WindowUtil, BreakpointSystem, resolveResourceToString } from 'lib_foundation';
import { CommonConfirmDialog, CommonSymbol, NavTitleBar } from 'lib_widget';
import { ProductDetail } from 'module_product_detail';
import { CartApi } from 'module_shopping_cart';
import { PreOrderInfoReq, ProductApis } from 'lib_network';

@ComponentV2
export struct ProductInfoNewPage {
  @Local
  productId: string = 'product_10001';
  @Local
  isLogin: boolean = iData.global.isLogin;
  @Local
  cartNum: number = iData.global.cartTotal;
  @Local
  collectedStatus: boolean = false

  build() {
    NavDestination() {
      NavTitleBar({
        title: $r('app.string.product_detail_title'),
      }) {
        Row({ space: 16 }) {

          CommonSymbol({
            src: this.collectedStatus ? $r('sys.symbol.star_fill') : $r('sys.symbol.star'),
            color: this.collectedStatus ? $r('app.color.color_route_primary') : $r('app.color.color_text_primary'),
          })
            .onClick(() => {
              this.changeCollectStatus()
            })
        }
        .justifyContent(FlexAlign.End)
        .layoutWeight(1)
      };

      if (this.productId) {
        ProductDetail({
          stack: routerStack,
          isLogin: this.isLogin,
          productId: this.productId,
          cartProdNum: this.cartNum,
          clickCart: () => {
            routerStack.pushPath({ name: RouterMap.PRODUCT_CART });
          },
          handleAddCart: (skuCode, count) => {
            CartApi.addSkuToCart(skuCode, count).then(async () => {
              const newCartData = await CartApi.getCartData()
              iData.global.cartVersion = newCartData.version;
              iData.global.cartTotal = newCartData.total;
              promptAction.showToast({ message: $r('app.string.cart_add_success') });
              this.getCartNum();
            });
          },
          handlePayNow: (skuCode, count) => {
            const preOrderRequest: PreOrderInfoReq = {
              items: [{
                skuCode,
                count,
              }],
            };
            routerStack.pushPathByName(RouterMap.ORDER_SUBMIT, preOrderRequest);
          },
          handleNotLogin: () => {
            routerStack.pushPathByName(RouterMap.USER_LOGIN, () => {
              this.isLogin = iData.global.isLogin;
            });
          },
        })
          .layoutWeight(1);
      }
    }
    .hideTitleBar(true)
    .backgroundColor(BreakpointSystem.isTablet ?
      $r('app.color.color_bg_page') :
      $r('app.color.color_bg_card'))
    .onReady((context) => {
      const params = context.pathInfo.param as string | undefined;
      if (params) {
        this.productId = params;
        this.getCollectedStatus(params)
        ProductApis.addProductViewHistory(params)
      }
    })
    .onShown(() => {
      this.getCartNum();
    })
  }

  async getCartNum() {
    const cartData = await CartApi.getCartData();
    this.cartNum = cartData.total;
  }

  async getCollectedStatus(id: string) {
    const res = await ProductApis.getProductCollectStatus(id)
    if (res.code === 0 && res.status) {
      this.collectedStatus = true
    }
  }

  async changeCollectStatus() {
    if (!this.collectedStatus) {
      const res = await ProductApis.collectProduct(this.productId)
      if (res.code === 0) {
        WindowUtil.toast(resolveResourceToString($r('app.string.product_collect_success')))
        this.collectedStatus = true
      }
    } else {
      CommonConfirmDialog.show({
        content: $r('app.string.product_cancel_collect_confirm'),
        confirm: async () => {
          const res = await ProductApis.cancelCollectProduct([this.productId])
          if (res.code === 0) {
            WindowUtil.toast(resolveResourceToString($r('app.string.product_cancel_collect_success')))
            this.collectedStatus = false;
          }
        },
      })
    }
  }
}

@Builder
export function buildProductInfoNewPage() {
  ProductInfoNewPage();
}

