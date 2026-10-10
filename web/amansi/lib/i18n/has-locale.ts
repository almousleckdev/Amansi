import { LOCALES } from "./locales";
import type { Locale } from "./locale";

export function hasLocale(value: string): value is Locale {
  return (LOCALES as readonly string[]).includes(value);
}
