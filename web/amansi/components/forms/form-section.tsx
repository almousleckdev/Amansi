import type { ReactNode } from "react";

type FormSectionProps = {
  title: string;
  children: ReactNode;
};

export function FormSection({ title, children }: FormSectionProps) {
  return (
    <div>
      <h2 className="mb-6 text-2xl font-extrabold text-forest-950">{title}</h2>
      {children}
    </div>
  );
}
