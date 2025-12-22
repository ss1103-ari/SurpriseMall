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
  // 首页/分类入口全部清空，避免直接沿用开源模板的“精选”“全棉用品”等文案
  static readonly categoryBarList: CategoryItem[] = [];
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
