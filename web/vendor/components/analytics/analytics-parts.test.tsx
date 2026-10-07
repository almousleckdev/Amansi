import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { BarList } from "./bar-list";
import { CompositionBar } from "./composition-bar";
import { DeltaBadge } from "./delta-badge";
import { HourHeatmap, describeSlot, intensityLevel } from "./hour-heatmap";
import { KpiTile } from "./kpi-tile";
import { PaymentStatusChip } from "./payment-status-chip";
import { PeriodPicker } from "./period-picker";

describe("DeltaBadge", () => {
  it("shows nothing without a comparison", () => {
    const { container } = render(<DeltaBadge delta={null} />);
    expect(container).toBeEmptyDOMElement();
  });

  it("shows growth as good", () => {
    render(<DeltaBadge delta={{ kind: "up", percent: 12 }} />);
    expect(screen.getByText("12%")).toHaveClass("text-success");
  });

  it("shows a decline as bad", () => {
    render(<DeltaBadge delta={{ kind: "down", percent: 12 }} />);
    expect(screen.getByText("12%")).toHaveClass("text-destructive");
  });

  it("treats a decline as good when lower is better", () => {
    render(<DeltaBadge delta={{ kind: "down", percent: 12 }} lowerIsBetter />);
    expect(screen.getByText("12%")).toHaveClass("text-success");
  });

  it("uses words and no tone for new and unchanged", () => {
    render(<DeltaBadge delta={{ kind: "new", percent: 0 }} />);
    expect(screen.getByText("New")).toHaveClass("text-muted-foreground");
  });
});

describe("KpiTile", () => {
  it("shows the label, the value, the caption and the change", () => {
    render(<KpiTile label="Orders" value="42" delta={{ kind: "up", percent: 5 }} caption="38 in the period before" />);

    expect(screen.getByText("Orders")).toBeInTheDocument();
    expect(screen.getByText("42")).toBeInTheDocument();
    expect(screen.getByText("38 in the period before")).toBeInTheDocument();
    expect(screen.getByText("5,0%")).toBeInTheDocument();
  });

  it("draws a trend only when there are at least two points", () => {
    const { rerender } = render(<KpiTile label="Orders" value="1" trend={[3]} />);
    expect(screen.queryByRole("img", { name: "Orders trend" })).not.toBeInTheDocument();

    rerender(<KpiTile label="Orders" value="1" trend={[3, 4]} />);
    expect(screen.getByRole("img", { name: "Orders trend" })).toBeInTheDocument();
  });
});

describe("BarList", () => {
  it("says so when there is nothing to rank", () => {
    render(<BarList items={[]} emptyMessage="Nothing sold." />);
    expect(screen.getByText("Nothing sold.")).toBeInTheDocument();
  });

  it("lists every item with its value and detail", () => {
    render(
      <BarList
        emptyMessage="-"
        items={[
          { key: "a", label: "Riz gras", value: 100, valueLabel: "100 FCFA", detail: "4 sold" },
          { key: "b", label: "Tô", value: 50, valueLabel: "50 FCFA" },
        ]}
      />,
    );

    expect(screen.getAllByRole("listitem")).toHaveLength(2);
    expect(screen.getByText("Riz gras")).toBeInTheDocument();
    expect(screen.getByText("4 sold")).toBeInTheDocument();
  });

  it("sizes each bar against the largest value", () => {
    const { container } = render(
      <BarList
        emptyMessage="-"
        items={[
          { key: "a", label: "A", value: 200, valueLabel: "200" },
          { key: "b", label: "B", value: 50, valueLabel: "50" },
        ]}
      />,
    );

    const bars = container.querySelectorAll<HTMLElement>('[role="presentation"] > div');
    expect(bars[0].style.width).toBe("100%");
    expect(bars[1].style.width).toBe("25%");
  });
});

describe("CompositionBar", () => {
  it("says so when every segment is empty", () => {
    render(<CompositionBar emptyMessage="No orders." segments={[{ key: "a", label: "A", value: 0, valueLabel: "0", color: "red" }]} />);
    expect(screen.getByText("No orders.")).toBeInTheDocument();
  });

  it("writes each segment with its share of the total", () => {
    render(
      <CompositionBar
        emptyMessage="-"
        segments={[
          { key: "kept", label: "Kept", value: 75, valueLabel: "75 FCFA", color: "green" },
          { key: "refunded", label: "Refunded", value: 25, valueLabel: "25 FCFA", color: "red" },
        ]}
      />,
    );

    expect(screen.getByText("75% of the total")).toBeInTheDocument();
    expect(screen.getByText("25% of the total")).toBeInTheDocument();
    expect(screen.getByRole("img", { name: "Kept 75 FCFA, Refunded 25 FCFA" })).toBeInTheDocument();
  });
});

describe("HourHeatmap", () => {
  it("scales a cell against the peak", () => {
    expect(intensityLevel(0, 10)).toBe(0);
    expect(intensityLevel(1, 10)).toBe(1);
    expect(intensityLevel(10, 10)).toBe(4);
    expect(intensityLevel(5, 0)).toBe(0);
  });

  it("describes a slot in words", () => {
    expect(describeSlot({ weekday: 5, hour: 19, orders: 12 })).toBe("Friday 19:00: 12 orders");
  });

  it("draws one square per hour of the week", () => {
    render(<HourHeatmap cells={[{ weekday: 5, hour: 19, orders: 12 }]} />);

    expect(screen.getAllByRole("img")).toHaveLength(7 * 24);
    expect(screen.getByRole("img", { name: "Friday 19:00: 12 orders" })).toHaveAttribute("data-level", "4");
    expect(screen.getByRole("img", { name: "Monday 00:00: 0 orders" })).toHaveAttribute("data-level", "0");
  });

  it("names the hour under the pointer", () => {
    render(<HourHeatmap cells={[{ weekday: 5, hour: 19, orders: 12 }]} />);

    fireEvent.mouseEnter(screen.getByRole("img", { name: "Friday 19:00: 12 orders" }));

    expect(screen.getAllByText("Friday 19:00: 12 orders").length).toBeGreaterThan(0);
  });
});

describe("PaymentStatusChip", () => {
  it("writes the status in words", () => {
    render(
      <>
        <PaymentStatusChip status="CAPTURED" />
        <PaymentStatusChip status="REFUNDED" />
        <PaymentStatusChip status="REFUND_FAILED" />
      </>,
    );

    expect(screen.getByText("Paid")).toBeInTheDocument();
    expect(screen.getByText("Refunded")).toBeInTheDocument();
    expect(screen.getByText("Refund in progress")).toBeInTheDocument();
  });
});

describe("PeriodPicker", () => {
  const period = { from: "2026-08-28", to: "2026-09-26" };

  it("offers the presets and a custom range", () => {
    render(<PeriodPicker period={period} onChange={() => {}} />);

    for (const label of ["7 days", "30 days", "90 days", "This month", "Custom"]) {
      expect(screen.getByRole("button", { name: label })).toBeInTheDocument();
    }
  });

  it("changes the period when a preset is chosen", () => {
    const onChange = vi.fn();
    render(<PeriodPicker period={period} onChange={onChange} />);

    fireEvent.click(screen.getByRole("button", { name: "7 days" }));

    expect(onChange).toHaveBeenCalledTimes(1);
    const next = onChange.mock.calls[0][0];
    expect(next.to >= next.from).toBe(true);
  });

  it("applies a custom range only when it is valid", () => {
    const onChange = vi.fn();
    render(<PeriodPicker period={period} onChange={onChange} />);

    fireEvent.click(screen.getByRole("button", { name: "Custom" }));
    fireEvent.change(screen.getByLabelText("From"), { target: { value: "2026-09-26" } });
    fireEvent.change(screen.getByLabelText("To"), { target: { value: "2026-09-20" } });

    expect(screen.getByRole("button", { name: "Apply" })).toBeDisabled();
    expect(screen.getByText(/Pick a start before the end/)).toBeInTheDocument();

    fireEvent.change(screen.getByLabelText("To"), { target: { value: "2026-09-26" } });
    fireEvent.click(screen.getByRole("button", { name: "Apply" }));

    expect(onChange).toHaveBeenCalledWith({ from: "2026-09-26", to: "2026-09-26" });
  });
});
