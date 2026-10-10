import type { ReactNode } from "react";

type ReviewSectionProps = {
  title: string;
  children: ReactNode;
};

export function ReviewSection({ title, children }: ReviewSectionProps) {
  return (
    <section className="rounded-2xl border border-line bg-white p-5">
      <h3 className="mb-1 text-[13px] font-bold uppercase tracking-[0.14em] text-forest-700">{title}</h3>
      <dl>{children}</dl>
    </section>
  );
}
