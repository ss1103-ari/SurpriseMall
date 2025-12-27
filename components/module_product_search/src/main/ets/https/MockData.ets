import { HistorySearchItem, HotSearchItem } from '../commons/Types';
import type { ResourceStr } from 'lib_foundation';

export const HISTORY_SEARCH_MOCK: HistorySearchItem[] = [
  {
    label: $r('app.string.search_keyword_shirt'),
    latestSearch: 1751887063146,
  },
  {
    label: $r('app.string.search_keyword_base_layer'),
    latestSearch: 1751887063100,
  },
  {
    label: $r('app.string.search_keyword_summer_cardigan'),
    latestSearch: 175188706000,
  },
];

export const GUESS_LIKE_LIST1: ResourceStr[] = [
  $r('app.string.search_keyword_summer_plus_size'),
  $r('app.string.search_keyword_xinjiang_cotton'),
  $r('app.string.search_keyword_cotton_linen_shirt'),
  $r('app.string.search_keyword_office_commute'),
];

export const GUESS_LIKE_LIST2: ResourceStr[] = [
  $r('app.string.search_keyword_business'),
  $r('app.string.search_keyword_trending_item'),
  $r('app.string.search_keyword_inner_tshirt'),
  $r('app.string.search_keyword_knit_base'),
];

export const HOT_SEARCH_MOCK: HotSearchItem[] = [
  {
    label: $r('app.string.search_hot_business_series'),
    hotRate: 9999,
  },
  {
    label: $r('app.string.search_hot_pure_wool'),
    hotRate: 9998,
  },
  {
    label: $r('app.string.search_hot_summer_trending'),
    hotRate: 9997,
  },
  {
    label: $r('app.string.search_hot_travel_outfit'),
    hotRate: 9996,
  },
  {
    label: $r('app.string.search_hot_huawei_laptop'),
    hotRate: 9995,
  },
  {
    label: $r('app.string.search_hot_cosmetics'),
    hotRate: 9994,
  },
  {
    label: $r('app.string.search_hot_fashion_item'),
    hotRate: 9993,
  },
  {
    label: $r('app.string.search_hot_knit_base'),
    hotRate: 9992,
  },
  {
    label: $r('app.string.search_hot_air_conditioner'),
    hotRate: 9991,
  },
  {
    label: $r('app.string.search_hot_summer_slimming'),
    hotRate: 9990,
  },
];
