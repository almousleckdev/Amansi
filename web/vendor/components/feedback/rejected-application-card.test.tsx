import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { RejectedApplicationCard } from "./rejected-application-card";

vi.mock("next/image", () => ({
  // eslint-disable-next-line @next/next/no-img-element
  default: (props: { alt: string }) => <img alt={props.alt} />,
}));
vi.mock("@/components/layout/logout-dialog", () => ({ LogoutDialog: () => null }));

describe("RejectedApplicationCard", () => {
  it("shows the reason and a way to fix and resubmit when the decision is not final", () => {
    render(<RejectedApplicationCard businessDisplayName="Amansi Grill" rejectionReason="Certificate unreadable" canResubmit />);

    expect(screen.getByText("Certificate unreadable")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Fix and resubmit/ })).toHaveAttribute("href", "/rejected/resubmit");
  });

  it("explains a final decision and offers no resubmission", () => {
    render(<RejectedApplicationCard businessDisplayName="Amansi Grill" rejectionReason="Fraud" canResubmit={false} />);

    expect(screen.queryByRole("link", { name: /Fix and resubmit/ })).not.toBeInTheDocument();
    expect(screen.getByText(/This decision is final/)).toBeInTheDocument();
  });
});
