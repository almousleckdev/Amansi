import { Circle, Square } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { formatMoney } from "@/lib/menu/format";
import { choiceKindOf, describeRequirement, describeRule } from "@/lib/menu/option-rules";
import type { OptionGroup } from "@/lib/menu/option-group";

type SummaryGroup = Pick<OptionGroup, "name" | "required" | "minSelections" | "maxSelections"> & {
  options: { name: string; priceDelta: { amountMinorUnits: number; currency: string } }[];
};

export function OptionGroupSummary({ group, className }: { group: SummaryGroup; className?: string }) {
  const many = choiceKindOf(group) === "MANY";
  const Mark = many ? Square : Circle;
  return (
    <div className={className}>
      <div className="flex flex-wrap items-center gap-2">
        <p className="font-medium">{group.name || "Untitled group"}</p>
        <Badge variant={group.required ? "default" : "secondary"}>{describeRequirement(group)}</Badge>
        <span className="text-xs text-muted-foreground">{describeRule(group)}</span>
      </div>
      <ul className="mt-2 divide-y rounded-lg border bg-background">
        {group.options.map((option, index) => (
          <li key={`${option.name}-${index}`} className="flex items-center gap-3 px-3 py-2 text-sm">
            <Mark className="size-4 shrink-0 text-muted-foreground" aria-hidden />
            <span className="flex-1">{option.name || "Untitled option"}</span>
            <span className="text-muted-foreground">
              {option.priceDelta.amountMinorUnits > 0 ? `+ ${formatMoney(option.priceDelta)}` : "Included"}
            </span>
          </li>
        ))}
      </ul>
    </div>
  );
}

