const MOMENT = new Intl.DateTimeFormat("en-GB", {
  day: "numeric",
  month: "short",
  hour: "2-digit",
  minute: "2-digit",
  timeZone: "Africa/Bamako",
});

export function formatMoment(iso: string | null): string {
  return iso === null ? "-" : MOMENT.format(new Date(iso));
}
