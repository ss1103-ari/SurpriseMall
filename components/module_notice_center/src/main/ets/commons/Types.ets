import type { ResourceStr } from 'lib_foundation';

export interface MessageGroup {
  type: number; // 1：系统消息； 2：物流消息； 3：活动推送； 4：客服消息
  title: ResourceStr;
  icon: ResourceStr;
  latestContent: ResourceStr;
  latestTime: number;
  unreadCount: number;
}

export interface MessageItem {
  id: string;
  type: number;
  title: ResourceStr; // 消息标题
  content: ResourceStr; // 消息内容
  timestamp: number; // 时间戳
  isRead: boolean; // 阅读状态
}
