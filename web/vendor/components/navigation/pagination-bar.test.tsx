import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { PaginationBar } from "./pagination-bar";

describe("PaginationBar", () => {
  it("shows the range of the current page", () => {
    render(<PaginationBar page={1} size={20} total={45} onPageChange={() => {}} />);
    expect(screen.getByText("Showing 21-40 of 45")).toBeInTheDocument();
  });

  it("shows zero when there is nothing", () => {
    render(<PaginationBar page={0} size={20} total={0} onPageChange={() => {}} />);
    expect(screen.getByText("Showing 0-0 of 0")).toBeInTheDocument();
  });

  it("disables previous on the first page and next on the last", () => {
    const { rerender } = render(<PaginationBar page={0} size={20} total={45} onPageChange={() => {}} />);
    expect(screen.getByRole("button", { name: "Previous" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Next" })).toBeEnabled();

    rerender(<PaginationBar page={2} size={20} total={45} onPageChange={() => {}} />);
    expect(screen.getByRole("button", { name: "Next" })).toBeDisabled();
  });

  it("asks for the neighbouring pages", () => {
    const onPageChange = vi.fn();
    render(<PaginationBar page={1} size={20} total={100} onPageChange={onPageChange} />);

    fireEvent.click(screen.getByRole("button", { name: "Next" }));
    fireEvent.click(screen.getByRole("button", { name: "Previous" }));

    expect(onPageChange).toHaveBeenNthCalledWith(1, 2);
    expect(onPageChange).toHaveBeenNthCalledWith(2, 0);
  });
});
