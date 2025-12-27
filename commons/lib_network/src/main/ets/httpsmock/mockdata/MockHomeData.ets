import {
  CategoryItem,
  ProductSummaryItem,
  SubCategoryItem,
} from '../../types/responses/HomeConfigResponse';

import { resolveResourceToString, type ResourceStr } from 'lib_foundation'

const MOCK_SUB_CATEGORY_WOMEN_CLASSIC: ResourceStr = $r('app.string.mock_category_women_classic');
const MOCK_SUB_CATEGORY_MEN_CLASSIC: ResourceStr = $r('app.string.mock_category_men_classic');
const MOCK_SUB_CATEGORY_KIDS: ResourceStr = $r('app.string.mock_category_children');

const MOCK_CATEGORY_FEATURED: ResourceStr = $r('app.string.mock_category_featured');
const MOCK_CATEGORY_CLEANING: ResourceStr = $r('app.string.mock_category_cleaning');
const MOCK_CATEGORY_COTTON: ResourceStr = $r('app.string.mock_category_cotton');
const MOCK_CATEGORY_SPORTS_LEISURE: ResourceStr = $r('app.string.mock_category_sports_leisure');
const MOCK_CATEGORY_ADULT_CLOTHING: ResourceStr = $r('app.string.mock_category_adult_clothing');
const MOCK_CATEGORY_BEAUTY_MAKEUP: ResourceStr = $r('app.string.mock_category_beauty_makeup');
const MOCK_CATEGORY_ACCESSORIES_JEWELRY: ResourceStr = $r('app.string.mock_category_accessories_jewelry');
const MOCK_CATEGORY_ELECTRONICS_DIGITAL: ResourceStr = $r('app.string.mock_category_electronics');

const MOCK_HOME_PRODUCT_TITLE_CLASSIC_CASUAL_TSHIRT: ResourceStr = $r('app.string.mock_home_title_casual_tshirt_classic');
const MOCK_HOME_PRODUCT_TITLE_CLASSIC_COMFORT_TSHIRT: ResourceStr = $r('app.string.mock_home_title_comfort_tshirt_classic');
const MOCK_HOME_PRODUCT_TITLE_CLASSIC_CASUAL_SHIRT: ResourceStr = $r('app.string.mock_home_title_casual_shirt_classic');
const MOCK_HOME_PRODUCT_TITLE_CLASSIC_BUSINESS_SHIRT: ResourceStr = $r('app.string.mock_home_title_business_shirt_classic');
const MOCK_HOME_PRODUCT_TITLE_CLASSIC_KNIT_BASE: ResourceStr = $r('app.string.mock_home_title_knit_base_classic');
const MOCK_HOME_PRODUCT_TITLE_FASHION_KNIT_BASE: ResourceStr = $r('app.string.mock_home_title_knit_base_fashion');
const MOCK_HOME_PRODUCT_TITLE_PURE_WOOL_INNER: ResourceStr = $r('app.string.mock_home_title_wool_inner');
const MOCK_HOME_PRODUCT_TITLE_LIGHT_BUSINESS_SERIES: ResourceStr = $r('app.string.mock_home_title_light_business');

// 搜索关键字改为ResourceStr,在实际使用时再转换
const MOCK_SEARCH_KEYWORD_FASHION_LIGHT_BUSINESS_SERIES: ResourceStr = $r('app.string.mock_search_keyword_light_business');
const MOCK_SEARCH_KEYWORD_AUTUMN_OUTFIT: ResourceStr = $r('app.string.mock_search_keyword_fall_outfit');
const MOCK_SEARCH_KEYWORD_KNIT: ResourceStr = $r('app.string.mock_search_keyword_knit');
const MOCK_SEARCH_KEYWORD_SHIRT: ResourceStr = $r('app.string.mock_search_keyword_shirt');

const subCategoryMock: SubCategoryItem[] = [
  {
    id: '1001',
    label: MOCK_SUB_CATEGORY_WOMEN_CLASSIC,
  },
  {
    id: '1002',
    label: MOCK_SUB_CATEGORY_MEN_CLASSIC,
  },
  {
    id: '1003',
    label: MOCK_SUB_CATEGORY_KIDS,
  },
];

export class MockHomeConfig {
  // 分类入口 mock 数据
  static readonly categoryBarList: CategoryItem[] = [
    {
      id: '1',
      label: MOCK_CATEGORY_FEATURED,
      iconUrl: 'app://dev/media/category/icon1.png',
      subCategory: subCategoryMock,
    },
    {
      id: '2',
      label: MOCK_CATEGORY_CLEANING,
      iconUrl: 'app://dev/media/category/icon2.png',
      subCategory: subCategoryMock,
    },
    {
      id: '3',
      label: MOCK_CATEGORY_COTTON,
      iconUrl: 'app://dev/media/category/icon3.png',
      subCategory: subCategoryMock,
    },
    {
      id: '6',
      label: MOCK_CATEGORY_SPORTS_LEISURE,
      iconUrl: 'app://dev/media/category/icon6.png',
    },
    {
      id: '7',
      label: MOCK_CATEGORY_ADULT_CLOTHING,
      iconUrl: 'app://dev/media/category/icon7.png',
    },
    {
      id: '9',
      label: MOCK_CATEGORY_BEAUTY_MAKEUP,
      iconUrl: 'app://dev/media/category/icon9.png',
    },
    {
      id: '10',
      label: MOCK_CATEGORY_ACCESSORIES_JEWELRY,
      iconUrl: 'app://dev/media/category/icon10.png',
    },
    {
      id: '11',
      label: MOCK_CATEGORY_ELECTRONICS_DIGITAL,
      iconUrl: 'app://dev/media/category/icon4.png',
    },
  ];
  static readonly categoryDataList: ProductSummaryItem[] = [
    {
      banner: $r('app.media.mock2_white'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_CASUAL_TSHIRT,
      id: '1002_001',
      subCategoryId: '1002',
    },
    {
      banner: $r('app.media.mock2_black'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_COMFORT_TSHIRT,
      id: '1002_002',
      subCategoryId: '1002',
    },
    {
      banner: $r('app.media.mock2_shirt'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_CASUAL_SHIRT,
      subCategoryId: '1002',
      id: '1002_003',
    },
    {
      banner: $r('app.media.mock2_blue'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_BUSINESS_SHIRT,
      subCategoryId: '1002',
      id: '1002_004',
    },
    {
      banner: $r('app.media.mock2_white'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_CASUAL_TSHIRT,
      subCategoryId: '1002',
      id: '1002_005',
    },
    {
      banner: $r('app.media.mock2_black'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_COMFORT_TSHIRT,
      subCategoryId: '1002',
      id: '1002_006',
    },
    {
      banner: $r('app.media.mock_white'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_KNIT_BASE,
      id: '1001_001',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_pink'),
      title: MOCK_HOME_PRODUCT_TITLE_FASHION_KNIT_BASE,
      id: '1001_002',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_green'),
      title: MOCK_HOME_PRODUCT_TITLE_PURE_WOOL_INNER,
      subCategoryId: '1001',
      id: '1001_003',
    },
    {
      banner: $r('app.media.mock_yellow'),
      title: MOCK_HOME_PRODUCT_TITLE_LIGHT_BUSINESS_SERIES,
      subCategoryId: '1001',
      id: '1001_004',
    },
    {
      banner: $r('app.media.mock_white'),
      title: MOCK_HOME_PRODUCT_TITLE_CLASSIC_KNIT_BASE,
      id: '1001_001',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_pink'),
      title: MOCK_HOME_PRODUCT_TITLE_FASHION_KNIT_BASE,
      id: '1001_002',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_green'),
      title: MOCK_HOME_PRODUCT_TITLE_PURE_WOOL_INNER,
      subCategoryId: '1001',
      id: '1001_003',
    },
    {
      banner: $r('app.media.mock_yellow'),
      title: MOCK_HOME_PRODUCT_TITLE_LIGHT_BUSINESS_SERIES,
      subCategoryId: '1001',
      id: '1001_004',
    },
  ];
  static readonly searchList: ResourceStr[] = [
    MOCK_SEARCH_KEYWORD_FASHION_LIGHT_BUSINESS_SERIES,
    MOCK_SEARCH_KEYWORD_AUTUMN_OUTFIT,
    MOCK_SEARCH_KEYWORD_KNIT,
    MOCK_SEARCH_KEYWORD_SHIRT,
  ];
}
