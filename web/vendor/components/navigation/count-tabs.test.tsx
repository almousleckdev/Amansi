import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { CountTabs } from "./count-tabs";

const TABS = [
  { label: "Requests", count: 3 },
  { label: "Upcoming", count: 0 },
];

describe("CountTabs", () => {
  it("shows every tab with its count", () => {
    render(<CountTabs tabs={TABS} activeIndex={0} onChange={() => {}} />);

    expect(screen.getByRole("button", { name: /Requests/ })).toHaveTextContent("3");
    expect(screen.getByRole("button", { name: /Upcoming/ })).toHaveTextContent("0");
  });

  it("reports the tab that was chosen", () => {
    const onChange = vi.fn();
    render(<CountTabs tabs={TABS} activeIndex={0} onChange={onChange} />);

    fireEvent.click(screen.getByRole("button", { name: /Upcoming/ }));

    expect(onChange).toHaveBeenCalledWith(1);
  });
});
