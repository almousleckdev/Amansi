import { BogolanBand } from "@/components/ui/bogolan-band";
import { ButtonLink } from "@/components/ui/button-link";
import { Container } from "@/components/ui/container";
import { Eyebrow } from "@/components/ui/eyebrow";
import { Bike, ShieldCheck } from "lucide-react";
import { ScreenPicture } from "@/components/ui/screen-picture";
import { SCREENS } from "@/lib/config/screens";
import { HeroChip } from "./hero-chip";
import { StoreBadges } from "@/components/ui/store-badges";
import type { LocalizedPage } from "@/lib/i18n/localized-page";
import { localizedPath } from "@/lib/i18n/localized-path";

export function HomeHero({ lang, dict }: LocalizedPage) {
  const { hero } = dict.home;
  return (
    <section className="relative flex min-h-[calc(100svh-72px)] flex-col overflow-hidden bg-forest-900 text-white">
      <BogolanBand className="absolute inset-x-0 bottom-0 text-white/[0.08]" height={40} />
      <div aria-hidden className="absolute -right-40 -top-40 size-[640px] animate-drift-slow rounded-full bg-forest-700/40 blur-3xl" />
      <Container className="relative grid flex-1 items-center gap-10 pb-28 pt-14 lg:grid-cols-[1.1fr_0.9fr] lg:pb-32 lg:pt-16">
        <div>
          <div className="animate-rise">
            <Eyebrow tone="light">{hero.eyebrow}</Eyebrow>
          </div>
          <h1 className="animate-rise text-[2.6rem] font-extrabold leading-[1.02] [animation-delay:120ms] sm:text-7xl">{hero.title}</h1>
          <p className="mt-7 max-w-xl animate-rise text-lg leading-relaxed text-forest-100 [animation-delay:240ms] sm:text-xl">{hero.body}</p>
          <div className="mt-9 flex animate-rise flex-wrap gap-3 [animation-delay:360ms]">
            <ButtonLink href={localizedPath(lang, "/apply/vendor")} variant="ochre">
              {hero.primaryCta}
            </ButtonLink>
            <ButtonLink href={localizedPath(lang, "/apply/rider")} variant="outlineLight">
              {hero.secondaryCta}
            </ButtonLink>
          </div>
          <div className="mt-10 animate-rise [animation-delay:480ms]">
            <p className="mb-3 text-sm font-semibold text-forest-200">{hero.appLabel}</p>
            <StoreBadges common={dict.common} />
          </div>
        </div>
        <div className="relative -mb-28 flex animate-rise-zoom justify-center self-end [animation-delay:300ms] lg:-mb-32 lg:justify-end">
          <div className="relative w-[88%] max-w-[600px]">
            <ScreenPicture screen={SCREENS.customerHome} alt={hero.imageAlt} sizes="(min-width: 1024px) 600px, 88vw" priority className="drop-shadow-[0_30px_60px_rgba(0,0,0,0.45)]" />
            <HeroChip icon={Bike} text={hero.chips.rider} className="-left-2 top-[17%] animate-drift sm:-left-10" />
            <HeroChip icon={ShieldCheck} text={hero.chips.code} detail="4 8 2 1" className="-right-2 top-[62%] animate-drift-slow sm:-right-6" />
          </div>
        </div>
      </Container>
    </section>
  );
}
