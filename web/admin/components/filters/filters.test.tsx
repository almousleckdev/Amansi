import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { DateRangeFilter } from "./date-range-filter";
import { FilterBar } from "./filter-bar";
import { SearchField } from "./search-field";
import { FilterSelect } from "./filter-select";

describe("SearchField", () => {
  it("reports typing and clears with one click", () => {
    const onChange = vi.fn();
    render(<SearchField value="awa" onChange={onChange} placeholder="Search vendors" />);

    fireEvent.change(screen.getByPlaceholderText("Search vendors"), { target: { value: "awa k" } });
    fireEvent.click(screen.getByRole("button", { name: "Clear search" }));

    expect(onChange).toHaveBeenNthCalledWith(1, "awa k");
    expect(onChange).toHaveBeenNthCalledWith(2, "");
  });

  it("offers no clear button while it is empty", () => {
    render(<SearchField value="" onChange={() => {}} placeholder="Search vendors" />);

    expect(screen.queryByRole("button", { name: "Clear search" })).not.toBeInTheDocument();
  });
});

describe("FilterBar", () => {
  it("offers to clear only when a filter is active and says how many", () => {
    const onClear = vi.fn();
    const { rerender } = render(<FilterBar search={null} activeCount={0} onClear={onClear} />);
    expect(screen.queryByRole("button", { name: /Clear/ })).not.toBeInTheDocument();

    rerender(<FilterBar search={null} activeCount={3} onClear={onClear} summary="12 vendors" />);
    fireEvent.click(screen.getByRole("button", { name: "Clear 3 filters" }));

    expect(onClear).toHaveBeenCalledTimes(1);
    expect(screen.getByText("12 vendors")).toBeInTheDocument();
  });

  it("uses the singular for one active filter", () => {
    render(<FilterBar search={null} activeCount={1} onClear={() => {}} />);

    expect(screen.getByRole("button", { name: "Clear filter" })).toBeInTheDocument();
  });
});

describe("DateRangeFilter", () => {
  it("updates one bound at a time", () => {
    const onChange = vi.fn();
    render(<DateRangeFilter label="Placed" value={{ from: "2026-09-01", to: "" }} onChange={onChange} />);

    fireEvent.change(screen.getByLabelText("Placed to"), { target: { value: "2026-09-10" } });

    expect(onChange).toHaveBeenCalledWith({ from: "2026-09-01", to: "2026-09-10" });
  });

  it("warns when the end is before the start", () => {
    render(<DateRangeFilter label="Placed" value={{ from: "2026-09-10", to: "2026-09-01" }} onChange={() => {}} />);

    expect(screen.getByText("The end date is before the start date.")).toBeInTheDocument();
  });
});

describe("FilterSelect", () => {
  const options = [
    { value: "ACTIVE" as const, label: "Active", count: 4 },
    { value: "BLOCKED" as const, label: "Blocked", count: 0 },
  ];

  it("shows the chosen option, with its count, in one dropdown", () => {
    render(<FilterSelect label="Status" allLabel="All statuses" allCount={4} value="ACTIVE" options={options} onChange={() => {}} />);

    expect(screen.getByRole("combobox", { name: "Status" })).toHaveTextContent("Active");
    expect(screen.getByRole("combobox", { name: "Status" })).toHaveTextContent("4");
  });

  it("does not render a row of tabs", () => {
    render(<FilterSelect label="Status" allLabel="All statuses" value="ALL" options={options} onChange={() => {}} />);

    expect(screen.queryByRole("tab")).not.toBeInTheDocument();
    expect(screen.queryByRole("tablist")).not.toBeInTheDocument();
  });
});
