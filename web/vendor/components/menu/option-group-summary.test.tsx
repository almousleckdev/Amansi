import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { OptionGroupSummary } from "./option-group-summary";
import { buildOptionGroup } from "./menu-fixtures";

describe("OptionGroupSummary", () => {
  it("shows a placeholder for an unnamed group or option while the form is being filled", () => {
    render(
      <OptionGroupSummary
        group={{
          name: "",
          required: false,
          minSelections: 0,
          maxSelections: 1,
          options: [{ name: "", priceDelta: { amountMinorUnits: 0, currency: "XOF" } }],
        }}
      />,
    );

    expect(screen.getByText("Untitled group")).toBeInTheDocument();
    expect(screen.getByText("Untitled option")).toBeInTheDocument();
  });

  it("shows a round mark for a single choice and a square mark for several choices", () => {
    const { container, rerender } = render(<OptionGroupSummary group={buildOptionGroup()} />);
    expect(container.querySelectorAll("svg.lucide-circle")).toHaveLength(2);
    expect(container.querySelectorAll("svg.lucide-square")).toHaveLength(0);

    rerender(<OptionGroupSummary group={buildOptionGroup({ maxSelections: 3, minSelections: 0, required: false })} />);
    expect(container.querySelectorAll("svg.lucide-square")).toHaveLength(2);
    expect(container.querySelectorAll("svg.lucide-circle")).toHaveLength(0);
  });
});
