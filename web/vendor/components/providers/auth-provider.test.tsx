import { act, fireEvent, render, screen } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import type { VendorProfile } from "@/lib/auth/vendor-profile";

const calls: string[] = [];
const replace = vi.fn();
const refresh = vi.fn();
const disablePush = vi.fn();
const clientFetch = vi.fn();

vi.mock("next/navigation", () => ({ useRouter: () => ({ push: replace, refresh }) }));
vi.mock("@/lib/api/client", () => ({ clientFetch: (...args: unknown[]) => clientFetch(...args) }));
vi.mock("@/lib/push/web-push", () => ({ disablePush: () => disablePush() }));

import { AuthProvider, useAuth } from "./auth-provider";

const PROFILE = { role: "OWNER", permissions: [] } as unknown as VendorProfile;

function LogoutButton() {
  const { logout } = useAuth();
  return <button onClick={() => void logout()}>Log out</button>;
}

describe("AuthProvider logout", () => {
  beforeEach(() => {
    calls.length = 0;
    replace.mockReset();
    refresh.mockReset();
    disablePush.mockReset().mockImplementation(async () => {
      calls.push("disablePush");
    });
    clientFetch.mockReset().mockImplementation(async (path: string) => {
      calls.push(path);
    });
  });

  it("stops the push alerts for this browser before ending the session", async () => {
    render(
      <AuthProvider profile={PROFILE}>
        <LogoutButton />
      </AuthProvider>,
    );

    await act(async () => {
      fireEvent.click(screen.getByText("Log out"));
    });

    expect(calls).toEqual(["disablePush", "/api/auth/logout"]);
  });

  it("still logs out when stopping the alerts fails", async () => {
    disablePush.mockRejectedValue(new Error("offline"));
    render(
      <AuthProvider profile={PROFILE}>
        <LogoutButton />
      </AuthProvider>,
    );

    await act(async () => {
      fireEvent.click(screen.getByText("Log out"));
    });

    expect(clientFetch).toHaveBeenCalledWith("/api/auth/logout", { method: "POST" });
    expect(replace).toHaveBeenCalled();
  });
});
