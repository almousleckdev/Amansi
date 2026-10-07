export type BookingStub = { weekday: string; day: string; month: string; time: string };

const TIME_ZONE = "Africa/Bamako";

function part(iso: string, options: Intl.DateTimeFormatOptions): string {
  return new Date(iso).toLocaleString("en-GB", { ...options, timeZone: TIME_ZONE });
}

export function bookingStub(iso: string): BookingStub {
  return {
    weekday: part(iso, { weekday: "short" }),
    day: part(iso, { day: "numeric" }),
    month: part(iso, { month: "short" }),
    time: part(iso, { hour: "2-digit", minute: "2-digit" }),
  };
}
