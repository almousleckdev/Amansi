import { Lightbulb } from "lucide-react";
import { OptionGroupSummary } from "@/components/menu/option-group-summary";

const money = (amountMinorUnits: number) => ({ amountMinorUnits, currency: "XOF" });

const EXAMPLES = [
  {
    title: "Only one, required",
    caption: "The customer must pick a size.",
    group: {
      name: "Size",
      required: true,
      minSelections: 1,
      maxSelections: 1,
      options: [
        { name: "Small", priceDelta: money(0) },
        { name: "Large", priceDelta: money(1000) },
      ],
    },
  },
  {
    title: "Several, optional",
    caption: "The customer may add up to 3 extras, or none.",
    group: {
      name: "Extras",
      required: false,
      minSelections: 0,
      maxSelections: 3,
      options: [
        { name: "Extra cheese", priceDelta: money(300) },
        { name: "Fried egg", priceDelta: money(250) },
        { name: "Extra sauce", priceDelta: money(0) },
      ],
    },
  },
];

export function OptionsGuide() {
  return (
    <details className="group rounded-2xl border border-attention/40 bg-attention-soft/50 p-4" open>
      <summary className="flex cursor-pointer list-none items-center gap-2 text-sm font-medium">
        <Lightbulb className="size-4 text-attention-foreground" />
        How options work
        <span className="ml-auto text-xs font-normal text-muted-foreground group-open:hidden">Show</span>
        <span className="ml-auto hidden text-xs font-normal text-muted-foreground group-open:inline">Hide</span>
      </summary>
      <div className="mt-3 flex flex-col gap-4">
        <ol className="list-decimal space-y-1 pl-5 text-sm text-muted-foreground">
          <li>Open a product below and press <span className="font-medium text-foreground">Add a choice</span>.</li>
          <li>Name it (for example <span className="font-medium text-foreground">Size</span>) and say how many the customer can pick.</li>
          <li>List the options. Add an extra price only when an option costs more.</li>
        </ol>
        <div className="grid gap-4 md:grid-cols-2">
          {EXAMPLES.map((example) => (
            <div key={example.title} className="flex flex-col gap-2 rounded-xl border bg-card p-3">
              <div>
                <p className="text-sm font-semibold">{example.title}</p>
                <p className="text-xs text-muted-foreground">{example.caption}</p>
              </div>
              <OptionGroupSummary group={example.group} />
            </div>
          ))}
        </div>
      </div>
    </details>
  );
}
