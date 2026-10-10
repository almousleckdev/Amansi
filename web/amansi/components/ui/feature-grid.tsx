import type { FeatureItem } from "./feature-item";
import { Reveal } from "./reveal";

type FeatureGridProps = {
  items: FeatureItem[];
  columns?: 2 | 3;
};

export function FeatureGrid({ items, columns = 3 }: FeatureGridProps) {
  const grid = columns === 3 ? "lg:grid-cols-3" : "lg:grid-cols-2";
  return (
    <ul className={`mt-12 grid gap-px overflow-hidden rounded-3xl border border-line bg-line sm:grid-cols-2 ${grid}`}>
      {items.map((item, index) => (
        <li key={item.title} className="bg-paper">
          <Reveal delay={(index % 3) * 70} className="h-full p-7 sm:p-9">
            <span aria-hidden className="mb-5 block h-2 w-10 rounded-full bg-ochre-500" />
            <h3 className="text-xl font-bold text-forest-950">{item.title}</h3>
            <p className="mt-3 leading-relaxed text-muted">{item.body}</p>
          </Reveal>
        </li>
      ))}
    </ul>
  );
}
