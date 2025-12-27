import type { ResourceStr } from 'lib_foundation';

export interface HistorySearchItem {
  label: ResourceStr | string; // 支持资源字符串和普通字符串
  latestSearch: number; // 时间戳
}

export interface HotSearchItem {
  label: ResourceStr;
  hotRate: number;
}
