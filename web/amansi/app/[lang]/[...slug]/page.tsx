import { notFound } from "next/navigation";
import { LOCALES } from "@/lib/i18n/locales";

export function generateStaticParams() {
  return LOCALES.map((lang) => ({ lang, slug: ["not-found"] }));
}

export default function CatchAllPage() {
  notFound();
}
