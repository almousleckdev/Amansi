import { fireEvent, render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { RejectedApplicationCard } from "./rejected-application-card";

vi.mock("next/image", () => ({
  // eslint-disable-next-line @next/next/no-img-element
  default: (props: { alt: string }) => <img alt={props.alt} />,
}));
vi.mock("@/components/layout/logout-dialog", () => ({ LogoutDialog: () => null }));
vi.mock("@/components/account/delete-account-dialog", () => ({
  DeleteAccountDialog: ({ open }: { open: boolean }) => (open ? <p>Delete account confirmation</p> : null),
}));

describe("RejectedApplicationCard", () => {
  it("shows the reason and a way to fix and resubmit when the decision is not final", () => {
    render(<RejectedApplicationCard businessDisplayName="Naddina Grill" rejectionReason="Certificate unreadable" canResubmit />);

    expect(screen.getByText("Certificate unreadable")).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Fix and resubmit/ })).toHaveAttribute("href", "/rejected/resubmit");
  });

  it("explains a final decision and offers no resubmission", () => {
    render(<RejectedApplicationCard businessDisplayName="Naddina Grill" rejectionReason="Fraud" canResubmit={false} />);

    expect(screen.queryByRole("link", { name: /Fix and resubmit/ })).not.toBeInTheDocument();
    expect(screen.getByText(/This decision is final/)).toBeInTheDocument();
  });

  it("lets the applicant delete their account", () => {
    render(<RejectedApplicationCard businessDisplayName="Naddina Grill" rejectionReason="Fraud" canResubmit={false} />);

    fireEvent.click(screen.getByRole("button", { name: "Delete account" }));

    expect(screen.getByText("Delete account confirmation")).toBeInTheDocument();
  });
});
