import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { AppWaitlistSection } from "@/components/sections/app-waitlist-section";
import { Container } from "@/components/ui/container";
import { NumberedSteps } from "@/components/ui/numbered-steps";
import { PageHero } from "@/components/ui/page-hero";
import { resolvePage } from "@/lib/i18n/resolve-page";
import { isInvitationToken } from "@/lib/referral/is-invitation-token";

export const instant = false;

export async function generateMetadata({ params }: PageProps<"/[lang]/r/[token]">): Promise<Metadata> {
  const { dict } = await resolvePage(params);
  return {
    title: dict.invite.meta.title,
    description: dict.invite.meta.description,
    robots: { index: false, follow: false },
  };
}

async function InvitationContent({ params }: Pick<PageProps<"/[lang]/r/[token]">, "params">) {
  const { token } = await params;
  if (!isInvitationToken(token)) notFound();
  const { dict } = await resolvePage(params);
  const { invite, common } = dict;
  return (
    <>
      <PageHero eyebrow={invite.hero.eyebrow} title={invite.hero.title} body={invite.hero.body} />
      <Container className="max-w-3xl py-14 sm:py-20">
        <NumberedSteps title={invite.stepsTitle} steps={invite.steps} />
        <div className="mt-10 rounded-3xl bg-mist p-6 sm:p-8">
          <p className="text-sm font-semibold uppercase tracking-wide text-forest-900/70">{invite.codeLabel}</p>
          <p className="mt-3 break-all rounded-2xl bg-white p-4 font-mono text-base text-forest-950 select-all">{token}</p>
        </div>
      </Container>
      <AppWaitlistSection title={invite.waitlist.title} body={invite.waitlist.body} common={common} />
    </>
  );
}

export default function InvitationPage({ params }: PageProps<"/[lang]/r/[token]">) {
  return <InvitationContent params={params} />;
}
