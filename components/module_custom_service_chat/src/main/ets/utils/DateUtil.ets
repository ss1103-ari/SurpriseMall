import { LanguageManager, resolveResourceToString } from 'lib_foundation';

const TEN_MINUTES_MS = 10 * 60 * 1000;
const ONE_DAY_MS = 24 * 60 * 60 * 1000;

export class DateUtil {
  // 格式化时间为聊天显示格式（本地化）
  formatTimeForChat(timestamp: number): string {
    const date = new Date(timestamp);
    const now = Date.now();
    const diff = now - timestamp;
  const locale: string | null | undefined = LanguageManager.getInstance().getLocaleTag();

    // 10 分钟内显示“刚刚”
    if (diff < TEN_MINUTES_MS) {
      return resolveResourceToString($r('app.string.time_just_now'));
    }

    const today = new Date(now);
    const yesterday = new Date(now - ONE_DAY_MS);

    const isToday =
      date.getFullYear() === today.getFullYear() &&
      date.getMonth() === today.getMonth() &&
      date.getDate() === today.getDate();

    if (isToday) {
      return new Intl.DateTimeFormat(locale ?? undefined, {
        hour: '2-digit',
        minute: '2-digit',
      }).format(date);
    }

    const isYesterday =
      date.getFullYear() === yesterday.getFullYear() &&
      date.getMonth() === yesterday.getMonth() &&
      date.getDate() === yesterday.getDate();

    if (isYesterday) {
      return `${resolveResourceToString($r('app.string.time_yesterday'))} ${this.formatTime(date, locale)}`;
    }

    // 一周内显示星期几（本地化短格式）
    if (diff < 7 * ONE_DAY_MS) {
      return new Intl.DateTimeFormat(locale ?? undefined, {
        weekday: 'short',
      }).format(date);
    }

    // 更早的日期显示本地化日期
    return new Intl.DateTimeFormat(locale ?? undefined, {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
    }).format(date);
  }

  private formatTime(date: Date, locale?: string | null): string {
    return new Intl.DateTimeFormat(locale ?? undefined, {
      hour: '2-digit',
      minute: '2-digit',
    }).format(date);
  }
}

export default new DateUtil();
