import { Check } from "lucide-react";
import { Container } from "@/components/ui/container";
import { SectionHeading } from "@/components/ui/section-heading";
import { Reveal } from "@/components/ui/reveal";

type RequirementsSectionProps = {
  title: string;
  items: string[];
  note: string;
};

export function RequirementsSection({ title, items, note }: RequirementsSectionProps) {
  return (
    <section className="bg-mist py-20 sm:py-28">
      <Container className="grid items-start gap-12 lg:grid-cols-2">
        <Reveal from="left">
          <SectionHeading title={title} body={note} />
        </Reveal>
        <ul className="space-y-4">
          {items.map((item, index) => (
            <li key={item}>
              <Reveal from="right" delay={index * 80} className="flex items-start gap-4 rounded-2xl bg-white p-5 text-lg font-medium text-forest-950">
                <span className="mt-0.5 grid size-7 shrink-0 place-items-center rounded-full bg-forest-900 text-white">
                  <Check aria-hidden className="size-4" strokeWidth={3} />
                </span>
                {item}
              </Reveal>
            </li>
          ))}
        </ul>
      </Container>
    </section>
  );
}
