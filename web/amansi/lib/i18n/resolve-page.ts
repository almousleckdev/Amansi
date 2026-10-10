import { notFound } from "next/navigation";
import { getDictionary } from "./get-dictionary";
import { hasLocale } from "./has-locale";
import type { LocalizedPage } from "./localized-page";

export async function resolvePage(params: Promise<{ lang: string }>): Promise<LocalizedPage> {
  const { lang } = await params;
  if (!hasLocale(lang)) notFound();
  return { lang, dict: await getDictionary(lang) };
}
