import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { LegalDocument } from "@/components/sections/legal-document";
import { LOCALES } from "@/lib/i18n/locales";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { LEGAL_DOCUMENTS } from "@/lib/legal/legal-documents";
import { isLegalDocument } from "@/lib/legal/is-legal-document";
import { pageMetadata } from "@/lib/seo/page-metadata";

export function generateStaticParams() {
  return LOCALES.flatMap((lang) => LEGAL_DOCUMENTS.map((document) => ({ lang, document })));
}

export async function generateMetadata({ params }: PageProps<"/[lang]/legal/[document]">): Promise<Metadata> {
  const { document } = await params;
  if (!isLegalDocument(document)) notFound();
  const { lang, dict } = await resolvePage(params);
  return pageMetadata(lang, `/legal/${document}`, dict.legal[document].title, dict.legal[document].description);
}

export default async function LegalPage({ params }: PageProps<"/[lang]/legal/[document]">) {
  const { document } = await params;
  if (!isLegalDocument(document)) notFound();
  const { dict } = await resolvePage(params);
  const content = dict.legal[document];
  return <LegalDocument title={content.title} updated={dict.legal.updated} note={dict.legal.draftNote} sections={content.sections} />;
}
