import { Plus } from "lucide-react";
import type { FaqItem } from "./faq-item";
import { Reveal } from "./reveal";

type FaqGroupProps = {
  title: string;
  items: FaqItem[];
};

export function FaqGroup({ title, items }: FaqGroupProps) {
  return (
    <section className="py-10">
      <Reveal>
        <h2 className="mb-5 text-2xl font-extrabold text-forest-950">{title}</h2>
        <div className="divide-y divide-line rounded-2xl border border-line bg-white">
          {items.map((item) => (
            <details key={item.q} className="group px-6 py-5">
              <summary className="flex cursor-pointer list-none items-center justify-between gap-4 text-lg font-semibold text-forest-950 [&::-webkit-details-marker]:hidden">
                {item.q}
                <Plus aria-hidden className="size-5 shrink-0 text-forest-700 transition group-open:rotate-45" />
              </summary>
              <p className="mt-3 max-w-3xl leading-relaxed text-muted">{item.a}</p>
            </details>
          ))}
        </div>
      </Reveal>
    </section>
  );
}
