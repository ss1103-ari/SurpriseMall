import { BreakpointSystem } from 'module_ui_base';
import { Constants } from '../commons/Constants';
import { ProductOperationType } from '../commons/Enums';
import { ProductInfo, ProductReviewItem } from '../commons/Types';
import { ProductInfoCard } from '../components/ProductInfoCard';
import { ProductReviewCard } from '../components/ProductReviewCard';
import { ProductDetailApis } from '../https/Apis';
import { ProductSaleUtil } from '../utils/ProductSaleUtil';

@ComponentV2
export struct ProductDetail {
  @Param
  stack: NavPathStack = new NavPathStack()
  @Param
  productId: string = '';
  @Param
  isLogin: boolean = false;
  @Param
  cartProdNum: number = 0;
  @Event
  clickCustomService: () => void
  @Event
  clickCart: () => void;
  @Event
  handleAddCart: (skuCode: string, count: number) => void;
  @Event
  handlePayNow: (skuCode: string, count: number) => void;
  @Event
  handleNotLogin: () => void;
  @Event
  getProductInfo: (data: ProductInfo) => void;
  @Local
  isLoading: boolean = false;
  @Local
  reviewList: ProductReviewItem[] = []
  @Local
  reviewNum: number = 0
  util: ProductSaleUtil = new ProductSaleUtil()

  @Monitor('isLogin')
  changeLoginStatus() {
    this.util.options.isLogin = this.isLogin;
  }

  async aboutToAppear() {
    this.isLoading = true;
    await this.util.init({
      productId: this.productId,
      isLogin: this.isLogin,
      cartProdNum: this.cartProdNum,
      clickCart: this.clickCart,
      handleAddCart: this.handleAddCart,
      handlePayNow: this.handlePayNow,
      handleNotLogin: this.handleNotLogin,
      getProductInfo: this.getProductInfo,
    })
    this.getReviewList()
    this.isLoading = false;
  }

  build() {
    Column() {
      if (this.isLoading) {
        Column() {
          LoadingProgress().width(32);
        }
        .layoutWeight(1)
      } else if (!this.util.options.productInfo) {
        Column() {
          Image($r('app.media.ic_search_empty'))
            .width(120)
            .height(120);
          Text($r('app.string.search_empty_result'))
            .fontSize(14)
            .fontColor($r('app.color.font_color_level2'));
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        if (BreakpointSystem.isTablet) {
          GridRow({
            columns: {
              lg: 2,
            },
            gutter: 12,
          }) {
            GridCol({ span: 1 }) {
              Column() {
                // 商品主图
                Image(this.util.options.productInfo?.banners?.[0] ?? '')
                  .width('100%')
                  .aspectRatio(1.0)
                  .objectFit(ImageFit.Cover)
                  .borderRadius($r('sys.float.corner_radius_level11'))
                  .backgroundColor($r('app.color.background_color_white'))
                  .shadow({ radius: 10, color: $r('app.color.color_shadow_soft'), offsetX: 0, offsetY: 4 });
              }
              .layoutWeight(1)
              .padding(12)
            }

            GridCol({ span: 1 }) {
              Scroll() {
                Column() {
                  // 顶部信息卡（仅价格 / 标题；隐藏两行小字）
                  ProductInfoCard({
                    productInfo: this.util.options.productInfo,
                    showServices: false,
                  }).margin({ bottom: 8 });
                  // 中部卡片（仅展示额外标签 + 48小时发货/运费险）
                    ProductInfoCard({
                      productInfo: this.util.options.productInfo,
                      showExtraOnly: true,
                    }).margin({ bottom: 8 });
                  // 用户评价
                  this.productReviewBuilder()
                  // 详情介绍
                  this.productDescBuilder();
                };
              }
              .edgeEffect(EdgeEffect.Spring)
              .scrollBar(BarState.Off)
              .layoutWeight(1);
            }
          }
          .backgroundColor($r('app.color.color_bg_page'))
          .layoutWeight(1);
        } else {
          Scroll() {
            Column() {
              // 商品主图
              Image(this.util.options.productInfo?.banners?.[0] ?? '')
                .width('100%')
                .aspectRatio(1.0)
                .objectFit(ImageFit.Cover)
                .borderRadius($r('sys.float.corner_radius_level11'))
                .backgroundColor($r('app.color.background_color_white'))
                .shadow({ radius: 10, color: $r('app.color.color_shadow_soft'), offsetX: 0, offsetY: 4 })
                .margin({ left: 16, right: 16, top: 16, bottom: 8 });
              
              // 顶部信息卡（仅价格 / 标题；隐藏两行小字）
              ProductInfoCard({
                productInfo: this.util.options.productInfo,
                showServices: false,
              }).margin({ bottom: 8 });
              // 中部卡片（仅展示额外标签 + 48小时发货/运费险）
                  ProductInfoCard({
                    productInfo: this.util.options.productInfo,
                    showExtraOnly: true,
                  }).margin({ bottom: 8 });
              // 用户评价
              this.productReviewBuilder()
              // 详情介绍
              this.productDescBuilder();
            };
          }
          .edgeEffect(EdgeEffect.Spring)
          .scrollBar(BarState.Off)
          .layoutWeight(1);
        }
        Blank();
        // 底部操作栏
        this.bottomOperationBarBuilder();
      }
    }
    .layoutWeight(1)
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.color_bg_page'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM]);
  }

  @Builder
  productDescBuilder() {
    Column() {
      Text($r('app.string.product_detail_section_title')).chapterTitleStyle();
      if (this.util.options.productInfo?.pictures) {
        ForEach(this.util.options.productInfo.pictures, (item: ResourceStr) => {
          Image(item)
            .width('100%')
            .objectFit(ImageFit.Contain)
            .draggable(false);
        }, (item: ResourceStr) => JSON.stringify(item));
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .backgroundColor(Constants.BACKGROUND_COLOR)
    .padding({ top: 12, bottom: 12, left: 12, right: 12 })
    .borderRadius($r('sys.float.corner_radius_level10'))
    .shadow({
      radius: 8,
      color: $r('app.color.color_shadow_soft'),
      offsetX: 0,
      offsetY: 2,
    });
  }

  @Builder
  productReviewBuilder() {
    Column({ space: 16 }) {
      Row() {
        Text() {
          Span($r('app.string.product_review_title'))
          Span(' · ')
          Span(this.reviewNum.toString())
        }
        .fontWeight(FontWeight.Bold)
        .layoutWeight(1)

        Text($r('app.string.action_more'))
          .fontSize($r('app.string.font_size_12'))
          .fontColor(Constants.FONT_COLOR_LEVEL3)
          .margin({ right: $r('app.string.space_xs') })
        Image($r('app.media.ic_arrow_right'))
          .height(16)
          .fillColor(Constants.FONT_COLOR_LEVEL3)
      }
      .width($r('app.string.size_percent_full'))
      .justifyContent(FlexAlign.SpaceBetween)

      if (this.reviewList.length) {
        Column({ space: 16 }) {
          ForEach(this.reviewList, (reviewItem: ProductReviewItem) => {
            ProductReviewCard({ reviewItem })
          }, (item: ProductReviewItem, index: number) => index + '_' + item.date)
        }
      } else {
        Text($r('app.string.product_review_empty'))
          .fontSize($r('app.string.font_size_14'))
          .fontColor(Constants.FONT_COLOR_LEVEL2)
          .height(36)
      }
    }
    .padding($r('app.string.space_l'))
    .margin({ bottom: 12, left: 12, right: 12 })
    .backgroundColor(Constants.BACKGROUND_COLOR)
    .borderRadius($r('sys.float.corner_radius_level10'))
    .shadow({
      radius: 8,
      color: $r('app.color.color_shadow_soft'),
      offsetX: 0,
      offsetY: 2,
    })
    .onClick(() => {
      if (this.reviewList.length) {
        this.stack.pushPath({ name: Constants.REVIEW_ROUTER, param: this.productId })
      }
    })
    .hitTestBehavior(HitTestMode.Default)
  }

  @Builder
  bottomOperationBarBuilder() {
    Row() {
      // 购物车按钮
      Badge({
        count: this.isLogin ? this.cartProdNum : 0,
        style: {
          badgeSize: 16,
          badgeColor: Constants.THEME_COLOR,
          fontWeight: FontWeight.Medium,
          fontSize: 10,
        },
        position: BadgePosition.RightTop,
      }) {
        Column() {
          SymbolGlyph($r('sys.symbol.cart'))
            .fontSize(24)
            .fontColor([$r('app.color.color_icon_primary')])
            .margin({ bottom: 2 });
          Text($r('app.string.cart_title'))
            .fontSize(12)
            .fontColor(Constants.FONT_COLOR_LEVEL1);
        }
        .padding(4);
      }
      .onClick(() => {
        this.clickCart?.();
      });

      Blank();

      Button($r('app.string.action_add_to_cart'))
        .bottomButtonStyle(BreakpointSystem.isTablet)
        .borderColor(Constants.BACKGROUND_COLOR_GREY_2)
        .fontColor(Constants.THEME_COLOR)
        .backgroundColor(Constants.BACKGROUND_COLOR_GREY_2)
        .borderRadius({
          topLeft: $r('sys.float.corner_radius_level11'),
          bottomLeft: $r('sys.float.corner_radius_level11'),
          topRight: 0,
          bottomRight: 0,
        })
        .onClick(() => {
          this.util.handleButtonClick(ProductOperationType.ADD_TO_CART);
        });

      Button($r('app.string.action_buy_now'))
        .bottomButtonStyle(BreakpointSystem.isTablet)
        .borderColor(Constants.THEME_COLOR)
        .backgroundColor(Constants.THEME_COLOR)
        .borderRadius({
          topLeft: 0,
          bottomLeft: 0,
          topRight: $r('sys.float.corner_radius_level11'),
          bottomRight: $r('sys.float.corner_radius_level11'),
        })
        .onClick(() => {
          this.util.handleButtonClick(ProductOperationType.PAY_NOW);
        });
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 16 })
    .backgroundColor(Constants.BACKGROUND_COLOR)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
  }

  async getReviewList() {
    const res = await ProductDetailApis.getProductReviewList(this.productId, 1)
    this.reviewList = res.reviewList.slice(0, 2);
    this.reviewNum = res.total;
  }
}

@Extend(Text)
function chapterTitleStyle() {
  .textIndent(16)
  .fontColor(Constants.FONT_COLOR_LEVEL1)
  .fontWeight(FontWeight.Bold)
  .margin({ bottom: 16 });
}

@Extend(Button)
function bottomButtonStyle(isTablet: boolean = false) {
  .fontSize($r('sys.float.Body_M'))
  .borderWidth(1)
  .width(isTablet ? 200 : 'auto')
  .height(40)
  .type(ButtonType.Normal);
}