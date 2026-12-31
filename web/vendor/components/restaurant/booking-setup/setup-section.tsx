import type { ReactNode } from "react";

type SetupSectionProps = { title: string; description?: string; children: ReactNode };

export function SetupSection({ title, description, children }: SetupSectionProps) {
  return (
    <section aria-label={title} className="flex flex-col gap-4 rounded-2xl border bg-card p-4">
      <div>
        <h3 className="font-display text-base font-semibold">{title}</h3>
        {description ? <p className="text-sm text-muted-foreground">{description}</p> : null}
      </div>
      {children}
    </section>
  );
}
