import { ArrowUpRight, Bike, Store, UtensilsCrossed } from "lucide-react";
import Link from "next/link";
import { Container } from "@/components/ui/container";
import { Reveal } from "@/components/ui/reveal";
import { SectionHeading } from "@/components/ui/section-heading";
import type { LocalizedPage } from "@/lib/i18n/localized-page";
import { localizedPath } from "@/lib/i18n/localized-path";

const ICONS = { customers: UtensilsCrossed, business: Store, partners: Bike } as const;

type PathKey = keyof typeof ICONS;

export function AudiencePaths({ lang, dict }: LocalizedPage) {
  const { paths } = dict.home;
  return (
    <section className="py-24 sm:py-32">
      <Container>
        <SectionHeading eyebrow={paths.eyebrow} title={paths.title} />
        <ul className="mt-14 grid gap-5 lg:grid-cols-3">
          {paths.items.map((item, index) => {
            const key = item.key as PathKey;
            const Icon = ICONS[key];
            return (
              <li key={key}>
                <Reveal delay={index * 100} className="h-full">
                  <Link
                    href={localizedPath(lang, `/${key}`)}
                    className="group flex h-full min-h-[320px] flex-col justify-between rounded-[28px] border border-line bg-white p-8 transition duration-300 hover:-translate-y-1 hover:border-forest-700 hover:shadow-[0_30px_50px_-30px_rgba(10,42,34,0.45)]"
                  >
                    <div>
                      <span className="grid size-14 place-items-center rounded-2xl bg-forest-900 text-white transition group-hover:bg-ochre-500 group-hover:text-forest-950">
                        <Icon aria-hidden className="size-7" strokeWidth={1.7} />
                      </span>
                      <h3 className="mt-8 text-3xl font-extrabold leading-tight text-forest-950">{item.title}</h3>
                      <p className="mt-4 text-[17px] leading-relaxed text-muted">{item.body}</p>
                    </div>
                    <span className="mt-8 inline-flex items-center gap-2 font-bold text-forest-900">
                      {item.cta}
                      <ArrowUpRight aria-hidden className="size-5 transition group-hover:-translate-y-1 group-hover:translate-x-1" />
                    </span>
                  </Link>
                </Reveal>
              </li>
            );
          })}
        </ul>
      </Container>
    </section>
  );
}
