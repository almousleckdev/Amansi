import { Check } from "lucide-react";
import { Container } from "@/components/ui/container";
import { SectionHeading } from "@/components/ui/section-heading";

type RequirementsSectionProps = {
  title: string;
  items: string[];
  note: string;
};

export function RequirementsSection({ title, items, note }: RequirementsSectionProps) {
  return (
    <section className="bg-mist py-20 sm:py-28">
      <Container className="grid items-start gap-12 lg:grid-cols-2">
        <SectionHeading title={title} body={note} />
        <ul className="space-y-4">
          {items.map((item) => (
            <li key={item} className="flex items-start gap-4 rounded-2xl bg-white p-5 text-lg font-medium text-forest-950">
              <span className="mt-0.5 grid size-7 shrink-0 place-items-center rounded-full bg-forest-900 text-white">
                <Check aria-hidden className="size-4" strokeWidth={3} />
              </span>
              {item}
            </li>
          ))}
        </ul>
      </Container>
    </section>
  );
}
