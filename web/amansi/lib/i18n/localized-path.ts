import type { Locale } from "./locale";

export function localizedPath(lang: Locale, path = ""): string {
  return `/${lang}${path}`;
}
