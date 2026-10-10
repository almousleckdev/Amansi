import type { Dictionary } from "./dictionary";
import type { Locale } from "./locale";

export type LocalizedPage = {
  lang: Locale;
  dict: Dictionary;
};
