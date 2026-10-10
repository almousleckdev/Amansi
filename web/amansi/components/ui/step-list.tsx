import type { FeatureItem } from "./feature-item";
import { Reveal } from "./reveal";

type StepListProps = {
  items: FeatureItem[];
  tone?: "light" | "dark";
};

export function StepList({ items, tone = "dark" }: StepListProps) {
  const title = tone === "dark" ? "text-forest-950" : "text-white";
  const body = tone === "dark" ? "text-muted" : "text-forest-100";
  const rail = tone === "dark" ? "bg-forest-200" : "bg-white/20";
  return (
    <ol className="mt-12 grid gap-10 md:grid-cols-[repeat(auto-fit,minmax(220px,1fr))] md:gap-6">
      {items.map((item, index) => (
        <li key={item.title}>
          <Reveal delay={index * 90} className="relative">
            <div className="mb-5 flex items-center gap-4">
              <span className="grid size-12 shrink-0 place-items-center rounded-full bg-ochre-500 font-display text-lg font-extrabold text-forest-950">
                {index + 1}
              </span>
              <span aria-hidden className={`hidden h-0.5 flex-1 md:block ${rail} ${index === items.length - 1 ? "md:hidden" : ""}`} />
            </div>
            <h3 className={`text-xl font-bold ${title}`}>{item.title}</h3>
            <p className={`mt-2 leading-relaxed ${body}`}>{item.body}</p>
          </Reveal>
        </li>
      ))}
    </ol>
  );
}
