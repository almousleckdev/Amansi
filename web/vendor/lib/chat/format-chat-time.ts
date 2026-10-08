const CLOCK = new Intl.DateTimeFormat("en-GB", { hour: "2-digit", minute: "2-digit" });
const SHORT_DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short" });
const LONG_DATE = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "long", year: "numeric" });

function sameDay(a: Date, b: Date): boolean {
  return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
}

export function formatClock(iso: string): string {
  return CLOCK.format(new Date(iso));
}

export function formatListStamp(iso: string, now: Date): string {
  const moment = new Date(iso);
  return sameDay(moment, now) ? CLOCK.format(moment) : SHORT_DATE.format(moment);
}

export function formatDayLabel(iso: string, now: Date): string {
  const moment = new Date(iso);
  if (sameDay(moment, now)) return "Today";
  const yesterday = new Date(now);
  yesterday.setDate(now.getDate() - 1);
  return sameDay(moment, yesterday) ? "Yesterday" : LONG_DATE.format(moment);
}

export function isSameDay(a: string, b: string): boolean {
  return sameDay(new Date(a), new Date(b));
}
