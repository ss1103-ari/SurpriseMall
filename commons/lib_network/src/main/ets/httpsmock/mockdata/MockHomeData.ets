import {
  CategoryItem,
  ProductSummaryItem,
  SubCategoryItem,
} from '../../types/responses/HomeConfigResponse';

const subCategoryMock: SubCategoryItem[] = [
  {
    id: '1001',
    label: '女士经典',
  },
  {
    id: '1002',
    label: '男士经典',
  },
  {
    id: '1003',
    label: '儿童',
  },
];

export class MockHomeConfig {
<<<<<<< HEAD
  static readonly categoryBarList: CategoryItem[] = [
    {
      id: '1',
      label: '精选',
      iconUrl: 'app://dev/media/category/icon1.png',
      subCategory: subCategoryMock,
    },
    {
      id: '2',
      label: '清洁用品',
      iconUrl: 'app://dev/media/category/icon2.png',
      subCategory: subCategoryMock,
    },
    {
      id: '3',
      label: '全棉用品',
      iconUrl: 'app://dev/media/category/icon3.png',
      subCategory: subCategoryMock,
    },
    {
      id: '6',
      label: '运动休闲',
      iconUrl: 'app://dev/media/category/icon6.png',
    },
    {
      id: '7',
      label: '成人服装',
      iconUrl: 'app://dev/media/category/icon7.png',
    },
    {
      id: '9',
      label: '美妆彩妆',
      iconUrl: 'app://dev/media/category/icon9.png',
    },
    {
      id: '10',
      label: '饰品首饰',
      iconUrl: 'app://dev/media/category/icon10.png',
    },
    {
      id: '11',
      label: '电子数码',
      iconUrl: 'app://dev/media/category/icon4.png',
    },
  ];
=======
  // 首页/分类入口全部清空，避免直接沿用开源模板的“精选”“全棉用品”等文案
  static readonly categoryBarList: CategoryItem[] = [];
>>>>>>> feature/weiyingle-homepage
  static readonly categoryDataList: ProductSummaryItem[] = [
    {
      banner: $r('app.media.mock2_white'),
      title: '经典休闲短袖',
      id: '1002_001',
      subCategoryId: '1002',
    },
    {
      banner: $r('app.media.mock2_black'),
      title: '经典舒适短袖',
      id: '1002_002',
      subCategoryId: '1002',
    },
    {
      banner: $r('app.media.mock2_shirt'),
      title: '经典休闲衬衫',
      subCategoryId: '1002',
      id: '1002_003',
    },
    {
      banner: $r('app.media.mock2_blue'),
      title: '经典商务衬衫',
      subCategoryId: '1002',
      id: '1002_004',
    },
    {
      banner: $r('app.media.mock2_white'),
      title: '经典休闲短袖',
      subCategoryId: '1002',
      id: '1002_005',
    },
    {
      banner: $r('app.media.mock2_black'),
      title: '经典舒适短袖',
      subCategoryId: '1002',
      id: '1002_006',
    },
    {
      banner: $r('app.media.mock_white'),
      title: '经典针织打底',
      id: '1001_001',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_pink'),
      title: '时尚针织打底',
      id: '1001_002',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_green'),
      title: '纯羊毛内搭',
      subCategoryId: '1001',
      id: '1001_003',
    },
    {
      banner: $r('app.media.mock_yellow'),
      title: '轻商务系列',
      subCategoryId: '1001',
      id: '1001_004',
    },
    {
      banner: $r('app.media.mock_white'),
      title: '经典针织打底',
      id: '1001_001',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_pink'),
      title: '时尚针织打底',
      id: '1001_002',
      subCategoryId: '1001',
    },
    {
      banner: $r('app.media.mock_green'),
      title: '纯羊毛内搭',
      subCategoryId: '1001',
      id: '1001_003',
    },
    {
      banner: $r('app.media.mock_yellow'),
      title: '轻商务系列',
      subCategoryId: '1001',
      id: '1001_004',
    },
  ];
  static readonly searchList: string[] = [
    '时尚轻商务系列',
    '秋季穿搭',
    '针织',
    '衬衫',
  ];
}
