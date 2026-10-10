import type { MetadataRoute } from "next";
import { SITE_URL } from "@/lib/config/site";
import { LOCALES } from "@/lib/i18n/locales";
import { localizedPath } from "@/lib/i18n/localized-path";
import { PUBLIC_ROUTES } from "@/lib/seo/page-route";

export default function sitemap(): MetadataRoute.Sitemap {
  return PUBLIC_ROUTES.flatMap((route) =>
    LOCALES.map((locale) => ({
      url: `${SITE_URL}${localizedPath(locale, route)}`,
      changeFrequency: "monthly" as const,
      priority: route === "" ? 1 : 0.7,
      alternates: {
        languages: Object.fromEntries(
          LOCALES.map((alt) => [alt, `${SITE_URL}${localizedPath(alt, route)}`]),
        ),
      },
    })),
  );
}
