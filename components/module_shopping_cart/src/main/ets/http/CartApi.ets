import { util } from '@kit.ArkTS';
import { PersistenceV2 } from '@kit.ArkUI';
import {
  CartCardDto,
  Product,
  CartDto,
  MockCart,
  UpdateCartReq,
  AddProductInfo,
} from '../commons/Model';
import { MockProductData } from './MockProductData';
import { resolveResourceToString, type ResourceStr } from 'lib_foundation';

function handleBannerIcon(banner: ResourceStr): ResourceStr {
  if (typeof banner === 'string' && banner.startsWith('app://')) {
    const imgPath: string = banner.split('/spec/')[1];
    const imgUrl = imgPath.split('.')[0];
    const path: string = 'app.media.' + imgUrl;
    return $r(path);
  }
  return banner;
}

export class CartApi {
  public static getCartData(): Promise<CartDto> {
    let data = CartApi._normalizeCartData(CartApi._getCartData());
    return Promise.resolve(data);
  }

  // 获取购物车列表数据
  public static getCartList(): Promise<Product[]> {
    let mockCart: MockCart = CartApi._getMockCart();
    let resList: Product[] = [];
    if (mockCart.data) {
      const resData = CartApi._normalizeCartData(JSON.parse(mockCart.data) as CartDto);
      resList = resData.cards.map((item: CartCardDto) => {
        let itemData: Product = new Product();
        itemData.productId = item.productId;
        itemData.skuCode = item.skuCode;
        itemData.skuDesc = CartApi._normalizeText(item.skuDesc);
        itemData.stock = 10;
        itemData.count = item.count;
        itemData.banner = handleBannerIcon(item.banner);
        itemData.title = CartApi._normalizeText(item.title);
        itemData.serviceDesc = CartApi._normalizeText(item.serviceDesc);
        itemData.price = item.price;
        itemData.dashPrice = item.dashPrice;
        itemData.isSelected = item.isSelected;
        return itemData;
      });
    }
    return Promise.resolve(resList);
  }

  // 删除购物车商品
  public static deleteCartProduct(
    data: string[],
    isRemain: boolean = true,
  ): Promise<string> {
    let mockCart: MockCart = CartApi._getMockCart();
    const mockCartData = CartApi._getCartData();
    let remainList: CartCardDto[] = mockCartData.cards.filter(
      (item: CartCardDto) =>
        isRemain ? data.includes(item.skuCode) : !data.includes(item.skuCode),
    );
    let cacheData = {
      version: util.generateRandomUUID(false),
      total: remainList.length,
      cards: remainList,
    } as CartDto;
    mockCart.data = JSON.stringify(cacheData);

    return Promise.resolve('0');
  }

  // 更新购物车商品的数量
  public static updateProductCount(data: UpdateCartReq): Promise<string> {
    let mockCart: MockCart = CartApi._getMockCart();
    const mockCartData = JSON.parse(mockCart.data) as CartDto;
    for (let i = 0; i < mockCartData.cards.length; i++) {
      if (mockCartData.cards[i].skuCode === data.skuCode) {
        mockCartData.cards[i].count = Number(data.count);
        break;
      }
    }
    mockCartData.version = util.generateRandomUUID(false);
    mockCart.data = JSON.stringify(mockCartData);
    return Promise.resolve('0');
  }

  public static addSkuToCart(skuCode: string, count: number): Promise<string> {
    const cartData = CartApi._getCartData();
    const card = cartData.cards.find((item) => item.skuCode === skuCode);
    if (card) {
      card.count = Math.min(card.stock, card.count + count);
    } else {
      const skuItem = MockProductData.PRODUCT_SKU_TABLE.find(
        (sku) => sku.skuCode === skuCode,
      );
      if (skuItem) {
        const cartItem: CartCardDto = {
          productId: skuItem.productId,
          skuCode: skuItem.skuCode,
          skuDesc: skuItem.skuDesc,
          stock: skuItem.stock,
          count: count,
          banner: skuItem.banner,
          title: skuItem.title,
          serviceDesc: skuItem.serviceDesc,
          price: skuItem.price,
          dashPrice: skuItem.dashPrice,
          isSelected: false,
        };
        cartData.cards.unshift(cartItem);
        cartData.version = util.generateRandomUUID(false);
        cartData.total = cartData.cards.length;
      } else {
        // 如果找不到SKU，使用skuCode创建一个默认商品项
        console.warn(`SKU not found: ${skuCode}, creating default cart item`);
        const productId = skuCode.replace('sku_', 'product_');
        const cartItem: CartCardDto = {
          productId: productId,
          skuCode: skuCode,
          skuDesc: $r('app.string.product_selector_title'),
          stock: 10,
          count: count,
          banner: 'app://dev/media/spec/mock_pink.jpg',
          title: $r('app.string.mock_product_title_1'),
          serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
          price: 188,
          dashPrice: 200,
          isSelected: false,
        };
        cartData.cards.unshift(cartItem);
        cartData.version = util.generateRandomUUID(false);
        cartData.total = cartData.cards.length;
      }
    }
    CartApi._setCartData(cartData);
    return Promise.resolve('0');
  }

  // 添加自定义商品信息到购物车
  public static addProductToCart(productInfo: AddProductInfo): Promise<string> {
    const cartData = CartApi._getCartData();
    const skuCode = productInfo.productId.replace('product_', 'sku_') + '1';

    // 检查是否已存在
    const card = cartData.cards.find((item) => item.productId === productInfo.productId);
    if (card) {
      card.count = Math.min(card.stock, card.count + (productInfo.count || 1));
    } else {
      const cartItem: CartCardDto = {
        productId: productInfo.productId,
        skuCode: skuCode,
        skuDesc: $r('app.string.product_selector_title'),
        stock: 10,
        count: productInfo.count || 1,
        banner: productInfo.banner,
        title: productInfo.title,
        serviceDesc: $r('app.string.mock_service_desc_free_return_7days'),
        price: productInfo.price,
        dashPrice: productInfo.dashPrice || 0,
        isSelected: false,
      };
      cartData.cards.unshift(cartItem);
      cartData.version = util.generateRandomUUID(false);
      cartData.total = cartData.cards.length;
    }
    CartApi._setCartData(cartData);
    return Promise.resolve('0');
  }

  private static _getCartData() {
     let mockCart: MockCart = CartApi._getMockCart();
    if (!mockCart.data) {
      return {
        version: 'mock_cart_version_empty',
        total: 0,
        cards: [],
      } as CartDto;
    } else {
      return JSON.parse(mockCart.data) as CartDto;
    }
  }

  private static _setCartData(data: CartDto) {
    let mockCart: MockCart = CartApi._getMockCart();
    mockCart.data = JSON.stringify(data);
  }

  private static _normalizeText(value: ResourceStr): ResourceStr {
    if (typeof value !== 'string') {
      return value;
    }
    const legacyTitleMap: Record<string, ResourceStr> = {
      '时尚轻商务系列针织打底纯羊毛内搭': $r('app.string.mock_product_title_1'),
      '休闲简约经典商务衬衫T恤日系风高级感': $r('app.string.mock_product_title_2'),
      '時尚輕商務系列針織打底純羊毛內搭': $r('app.string.mock_product_title_1'),
      '休閒簡約經典商務襯衫T恤日系風高階感': $r('app.string.mock_product_title_2'),
      'Fashion light business knit wool inner': $r('app.string.mock_product_title_1'),
      'Casual minimalist classic business shirt': $r('app.string.mock_product_title_2'),
      'ファッション軽ビジネスシリーズニット下着純ウールインナー': $r('app.string.mock_product_title_1'),
      'カジュアルシンプル定番ビジネスシャツTシャツ日系風高級感': $r('app.string.mock_product_title_2'),
    };
    if (legacyTitleMap[value]) {
      return legacyTitleMap[value];
    }
    const legacyServiceMap: Record<string, ResourceStr> = {
      '运费险｜7天无理由': $r('app.string.mock_service_desc_free_return_7days'),
      '运费险|7天无理由': $r('app.string.mock_service_desc_free_return_7days'),
      '運費險｜7天無理由': $r('app.string.mock_service_desc_free_return_7days'),
      'Shipping insurance | 7-day free return': $r('app.string.mock_service_desc_free_return_7days'),
      '送料保険｜7日間無条件返品': $r('app.string.mock_service_desc_free_return_7days'),
    };
    if (legacyServiceMap[value]) {
      return legacyServiceMap[value];
    }
    const normalizedSkuDesc = value.replace('；', ';');
    if (normalizedSkuDesc.includes(';')) {
      const parts = normalizedSkuDesc.split(';');
      if (parts.length >= 2) {
        const color = parts[0].trim();
        const size = parts.slice(1).join(';').trim();

        const colorIdMap: Record<string, string> = {
          '粉色': 'pink',
          '白色': 'white',
          '黑色': 'black',
          '浅蓝色长袖': 'light_blue_long_sleeve',
          '淺藍色長袖': 'light_blue_long_sleeve',
          'Pink': 'pink',
          'White': 'white',
          'Black': 'black',
          'Light blue (long sleeve)': 'light_blue_long_sleeve',
          'ピンク': 'pink',
          'ホワイト': 'white',
          'ブラック': 'black',
          'ライトブルー長袖': 'light_blue_long_sleeve',
        };
        const skuDescMap: Record<string, ResourceStr> = {
          'pink_160_80a': $r('app.string.mock_sku_desc_pink_160_80a'),
          'pink_165_84a': $r('app.string.mock_sku_desc_pink_165_84a'),
          'pink_170_88a': $r('app.string.mock_sku_desc_pink_170_88a'),
          'white_160_80a': $r('app.string.mock_sku_desc_white_160_80a'),
          'black_s': $r('app.string.mock_sku_desc_black_s'),
          'black_m': $r('app.string.mock_sku_desc_black_m'),
          'black_l': $r('app.string.mock_sku_desc_black_l'),
          'white_s': $r('app.string.mock_sku_desc_white_s'),
          'light_blue_long_sleeve_s': $r('app.string.mock_sku_desc_light_blue_long_sleeve_s'),
        };

        const colorId = colorIdMap[color];
        const sizeKey = (size.includes('/')
          ? size.replace(/\s+/g, '').replace('/', '_').toLowerCase()
          : size.toLowerCase());
        const skuRes = skuDescMap[`${colorId}_${sizeKey}`];
        if (skuRes) {
          return skuRes;
        }

        // Fallback for unexpected SKU combinations: still translate color when possible.
        const colorResMap: Record<string, ResourceStr> = {
          '粉色': $r('app.string.mock_product_color_pink'),
          '白色': $r('app.string.mock_product_color_white'),
          '黑色': $r('app.string.mock_product_color_black'),
          '浅蓝色长袖': $r('app.string.mock_product_color_light_blue_long_sleeve'),
          '淺藍色長袖': $r('app.string.mock_product_color_light_blue_long_sleeve'),
          'Pink': $r('app.string.mock_product_color_pink'),
          'White': $r('app.string.mock_product_color_white'),
          'Black': $r('app.string.mock_product_color_black'),
          'Light blue (long sleeve)': $r('app.string.mock_product_color_light_blue_long_sleeve'),
          'ピンク': $r('app.string.mock_product_color_pink'),
          'ホワイト': $r('app.string.mock_product_color_white'),
          'ブラック': $r('app.string.mock_product_color_black'),
          'ライトブルー長袖': $r('app.string.mock_product_color_light_blue_long_sleeve'),
        };
        const colorRes = colorResMap[color];
        if (colorRes) {
          const sep = resolveResourceToString($r('app.string.symbol_semicolon'));
          return resolveResourceToString(colorRes) + sep + size;
        }
      }
    }
    return value;
  }

  private static _normalizeCartData(data: CartDto): CartDto {
    if (!data || !data.cards?.length) {
      return data;
    }
    const cards: CartCardDto[] = data.cards.map((card: CartCardDto) => {
      const normalized: CartCardDto = {
        productId: card.productId,
        skuCode: card.skuCode,
        skuDesc: CartApi._normalizeText(card.skuDesc),
        stock: card.stock,
        count: card.count,
        banner: card.banner,
        title: CartApi._normalizeText(card.title),
        serviceDesc: CartApi._normalizeText(card.serviceDesc),
        price: card.price,
        dashPrice: card.dashPrice,
        isSelected: card.isSelected,
      };
      return normalized;
    });
    const normalizedData: CartDto = {
      version: data.version,
      total: data.total,
      cards: cards,
    };
    return normalizedData;
  }

  private static _getMockCart(){
    return PersistenceV2.connect(
      MockCart,
      'MockCart',
      () => new MockCart(),
    )!
  }
}
