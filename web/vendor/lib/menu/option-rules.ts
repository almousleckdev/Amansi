import type { OptionGroup } from "./option-group";
import type { ChoiceKind } from "./choice-kind";
import type { SelectionLimits } from "./selection-limits";

export function choiceKindOf(group: Pick<OptionGroup, "maxSelections">): ChoiceKind {
  return group.maxSelections > 1 ? "MANY" : "ONE";
}

export function selectionLimits(kind: ChoiceKind, required: boolean, minChoices: number, maxChoices: number): SelectionLimits {
  if (kind === "ONE") {
    return { min: required ? 1 : 0, max: 1 };
  }
  return { min: required ? Math.max(1, minChoices) : 0, max: maxChoices };
}

export function describeRule(group: Pick<OptionGroup, "required" | "minSelections" | "maxSelections">): string {
  if (group.maxSelections <= 1) {
    return "Choose 1";
  }
  if (group.minSelections === group.maxSelections) {
    return `Choose ${group.maxSelections}`;
  }
  if (group.minSelections > 0) {
    return `Choose ${group.minSelections} to ${group.maxSelections}`;
  }
  return `Choose up to ${group.maxSelections}`;
}

export function describeRequirement(group: Pick<OptionGroup, "required">): string {
  return group.required ? "Required" : "Optional";
}
