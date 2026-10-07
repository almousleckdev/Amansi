import { render, screen } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { RequirePermission } from "./require-permission";

const granted = new Set<string>();
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => granted.has(permission) }),
}));

describe("RequirePermission", () => {
  it("shows the page to staff with the permission", () => {
    granted.add("FINANCE_READ");
    render(
      <RequirePermission permission="FINANCE_READ">
        <p>Secret figures</p>
      </RequirePermission>,
    );

    expect(screen.getByText("Secret figures")).toBeInTheDocument();
    granted.clear();
  });

  it("tells staff without it, and hides the page", () => {
    render(
      <RequirePermission permission="FINANCE_READ">
        <p>Secret figures</p>
      </RequirePermission>,
    );

    expect(screen.queryByText("Secret figures")).not.toBeInTheDocument();
    expect(screen.getByText("You do not have access to this page")).toBeInTheDocument();
  });
});
