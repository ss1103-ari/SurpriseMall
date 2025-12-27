import { LanguageManager, resolveResourceToString } from 'lib_foundation';

export function formatTimestamp(timestamp: number): string {
  const now = Date.now();
  const diff = now - timestamp;
  const locale = LanguageManager.getInstance().getLocaleTag();

  // Within 10 minutes -> "just now"
  if (diff < 10 * 60 * 1000) {
    return resolveResourceToString($r('app.string.time_just_now'));
  }

  const inputDate = new Date(timestamp);
  const today = new Date(now);
  const yesterday = new Date(now - 24 * 60 * 60 * 1000);

  const isSameDay =
    inputDate.getFullYear() === today.getFullYear() &&
    inputDate.getMonth() === today.getMonth() &&
    inputDate.getDate() === today.getDate();

  if (isSameDay) {
    // Locale-aware time, 2-digit hour/minute
    return new Intl.DateTimeFormat(locale ?? undefined, {
      hour: '2-digit',
      minute: '2-digit',
    }).format(inputDate);
  }

  const isYesterday =
    inputDate.getFullYear() === yesterday.getFullYear() &&
    inputDate.getMonth() === yesterday.getMonth() &&
    inputDate.getDate() === yesterday.getDate();

  if (isYesterday) {
    return resolveResourceToString($r('app.string.time_yesterday'));
  }

  // Older dates -> locale-aware short date
  return new Intl.DateTimeFormat(locale ?? undefined, {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(inputDate);
}
