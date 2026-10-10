import { Container } from "@/components/ui/container";
import type { LegalSection } from "@/components/ui/legal-section";

type LegalDocumentProps = {
  title: string;
  updated: string;
  note: string;
  sections: LegalSection[];
};

export function LegalDocument({ title, updated, note, sections }: LegalDocumentProps) {
  return (
    <>
      <section className="bg-forest-900 text-white">
        <Container className="py-16 sm:py-24">
          <h1 className="text-4xl font-extrabold sm:text-6xl">{title}</h1>
          <p className="mt-5 text-forest-200">{updated}</p>
        </Container>
      </section>
      <Container className="max-w-3xl py-16 sm:py-24">
        <p className="mb-12 rounded-2xl bg-ochre-100 px-5 py-4 text-forest-950">{note}</p>
        <div className="space-y-12">
          {sections.map((section, index) => (
            <section key={`${index}-${section.heading}`} className={section.heading ? "" : "-mt-6"}>
              {section.heading ? <h2 className="text-2xl font-extrabold text-forest-950">{section.heading}</h2> : null}
              <div className="mt-4 space-y-4 text-[17px] leading-relaxed text-muted">
                {section.body.map((paragraph) => (
                  <p key={paragraph}>{paragraph}</p>
                ))}
                {section.list ? (
                  <ul className="list-disc space-y-2 pl-6 marker:text-forest-700">
                    {section.list.map((item) => (
                      <li key={item}>{item}</li>
                    ))}
                  </ul>
                ) : null}
              </div>
            </section>
          ))}
        </div>
      </Container>
    </>
  );
}
