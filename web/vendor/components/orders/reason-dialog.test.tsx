import { render, screen, fireEvent } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ReasonDialog } from "./reason-dialog";

function setup(overrides: Partial<React.ComponentProps<typeof ReasonDialog>> = {}) {
  const onConfirm = vi.fn();
  const onCancel = vi.fn();
  render(
    <ReasonDialog
      open
      title="Reject this order"
      confirmLabel="Reject order"
      onConfirm={onConfirm}
      onCancel={onCancel}
      pending={false}
      {...overrides}
    />,
  );
  return { onConfirm, onCancel };
}

function typeReason(text: string) {
  fireEvent.change(screen.getByRole("textbox"), { target: { value: text } });
}

describe("ReasonDialog", () => {
  it("disables confirm for empty text", () => {
    setup();
    expect(screen.getByRole("button", { name: "Reject order" })).toBeDisabled();
  });

  it("disables confirm for whitespace-only text", () => {
    setup();
    typeReason("    ");
    expect(screen.getByRole("button", { name: "Reject order" })).toBeDisabled();
  });

  it("disables confirm for 201 characters", () => {
    setup();
    typeReason("a".repeat(201));
    expect(screen.getByRole("button", { name: "Reject order" })).toBeDisabled();
  });

  it("enables confirm for 1 character", () => {
    setup();
    typeReason("a");
    expect(screen.getByRole("button", { name: "Reject order" })).toBeEnabled();
  });

  it("enables confirm for 200 characters", () => {
    setup();
    typeReason("a".repeat(200));
    expect(screen.getByRole("button", { name: "Reject order" })).toBeEnabled();
  });

  it("disables confirm while pending", () => {
    setup({ pending: true });
    typeReason("closed early");
    expect(screen.getByRole("button", { name: "Reject order" })).toBeDisabled();
  });

  it("shows a live counter of the reason length", () => {
    setup();
    typeReason("abc");
    expect(screen.getByText("3/200")).toBeInTheDocument();
  });

  it("passes the trimmed reason to onConfirm", () => {
    const { onConfirm } = setup();
    typeReason("  closed early  ");
    fireEvent.click(screen.getByRole("button", { name: "Reject order" }));
    expect(onConfirm).toHaveBeenCalledWith("closed early");
  });

  it("calls onCancel when cancel is clicked", () => {
    const { onCancel } = setup();
    fireEvent.click(screen.getByRole("button", { name: "Cancel" }));
    expect(onCancel).toHaveBeenCalled();
  });
});
