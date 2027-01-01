import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { AppWaitlistSection } from "@/components/sections/app-waitlist-section";
import { Container } from "@/components/ui/container";
import { NumberedSteps } from "@/components/ui/numbered-steps";
import { PageHero } from "@/components/ui/page-hero";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { isTableCode } from "@/lib/table/is-table-code";

export const instant = false;

export async function generateMetadata({ params }: PageProps<"/[lang]/t/[code]">): Promise<Metadata> {
  const { dict } = await resolvePage(params);
  return {
    title: dict.table.meta.title,
    description: dict.table.meta.description,
    robots: { index: false, follow: false },
  };
}

async function TableContent({ params }: Pick<PageProps<"/[lang]/t/[code]">, "params">) {
  const { code } = await params;
  if (!isTableCode(code)) notFound();
  const { dict } = await resolvePage(params);
  const { table, invite, common } = dict;
  return (
    <>
      <PageHero eyebrow={table.hero.eyebrow} title={table.hero.title} body={table.hero.body} />
      <Container className="max-w-3xl py-14 sm:py-20">
        <NumberedSteps title={table.stepsTitle} steps={table.steps} />
      </Container>
      <AppWaitlistSection title={invite.waitlist.title} body={invite.waitlist.body} common={common} />
    </>
  );
}

export default function TablePage({ params }: PageProps<"/[lang]/t/[code]">) {
  return <TableContent params={params} />;
}
