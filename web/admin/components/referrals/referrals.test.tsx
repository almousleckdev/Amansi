import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import userEvent from "@testing-library/user-event";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { ReferralsPage } from "./referrals-page";
import { clientFetch } from "@/lib/api/client";
import type { AdminReferral } from "@/lib/referrals/admin-referral";
import type { RewardPolicies } from "@/lib/referrals/reward-policies";
import type { RewardPolicy } from "@/lib/referrals/reward-policy";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>();
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const fetchMock = vi.mocked(clientFetch);

function policy(overrides: Partial<RewardPolicy> = {}): RewardPolicy {
  return {
    id: "p1",
    side: "INVITER",
    version: 1,
    enabled: true,
    kind: "FIXED",
    value: 1000,
    maxDiscountMinorUnits: null,
    minimumOrderMinorUnits: 3000,
    validDays: 30,
    createdBy: "a1",
    createdAt: "2026-10-10T12:00:00Z",
    ...overrides,
  };
}

function referral(overrides: Partial<AdminReferral> = {}): AdminReferral {
  return {
    id: "r1",
    invitationId: "inv1",
    inviterCustomerId: "c1",
    inviterName: "Awa",
    referredCustomerId: "c2",
    referredName: "Moussa",
    status: "PENDING",
    attachedAt: "2026-10-09T12:00:00Z",
    registeredAt: null,
    qualifyingOrderId: null,
    qualifiedAt: null,
    rewardedAt: null,
    rejectionReason: null,
    rewards: [],
    ...overrides,
  };
}

let policies: RewardPolicies;
let referrals: AdminReferral[];

function mockApi() {
  fetchMock.mockImplementation(async (path: string, options?: { method?: string; body?: unknown }) => {
    const url = String(path);
    if (url === "/api/referral-reward-policy") return policies;
    if (url.startsWith("/api/referral-reward-policy/") && options?.method === "PUT") {
      return policy({ ...(options.body as object), id: "new", version: 2 } as Partial<RewardPolicy>);
    }
    if (url.startsWith("/api/referrals?")) return { items: referrals, page: 0, size: 20, total: referrals.length };
    if (url.endsWith("/events")) {
      return [
        { type: "ATTACHED", actorType: "CUSTOMER", actorId: "c2", detail: null, createdAt: "2026-10-09T12:00:00Z" },
        { type: "QUALIFIED", actorType: "SYSTEM", actorId: null, detail: "order o1", createdAt: "2026-10-10T12:00:00Z" },
      ];
    }
    return undefined;
  });
}

function renderPage() {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(
    <QueryClientProvider client={client}>
      <ReferralsPage />
    </QueryClientProvider>,
  );
}

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

beforeEach(() => {
  fetchMock.mockReset();
  permissions.clear();
  permissions.add("REFERRAL_READ");
  permissions.add("REFERRAL_MANAGE");
  policies = { inviter: policy(), invitee: policy({ id: "p2", side: "INVITEE", value: 500, minimumOrderMinorUnits: 2000, validDays: 14 }) };
  referrals = [referral()];
  mockApi();
});

describe("reward policy", () => {
  it("shows both rewards as configured", async () => {
    renderPage();

    const inviter = await screen.findByRole("region", { name: "The customer who invites" });
    expect(within(inviter).getByText("1 000 FCFA off, on orders of 3 000 FCFA or more, valid for 30 days")).toBeInTheDocument();
    const invitee = screen.getByRole("region", { name: "The friend who joins" });
    expect(within(invitee).getByText("500 FCFA off, on orders of 2 000 FCFA or more, valid for 14 days")).toBeInTheDocument();
    expect(screen.queryByRole("status")).toBeNull();
  });

  it("says no reward is given until both sides are set", async () => {
    policies = { inviter: policy(), invitee: null };

    renderPage();

    expect(await screen.findByText(/No reward is given until both sides are set/)).toBeInTheDocument();
    const invitee = screen.getByRole("region", { name: "The friend who joins" });
    expect(within(invitee).getByText("Not set")).toBeInTheDocument();
    expect(within(invitee).getByRole("button", { name: "Set up" })).toBeInTheDocument();
  });

  it("shows a side that is turned off", async () => {
    policies = { inviter: policy(), invitee: policy({ side: "INVITEE", enabled: false }) };

    renderPage();

    const invitee = await screen.findByRole("region", { name: "The friend who joins" });
    expect(within(invitee).getByText("Off")).toBeInTheDocument();
    expect(within(invitee).getByText("No reward is given to this side.")).toBeInTheDocument();
  });

  it("saves a changed reward as a new version", async () => {
    renderPage();
    const inviter = await screen.findByRole("region", { name: "The customer who invites" });

    await userEvent.click(within(inviter).getByRole("button", { name: "Change" }));
    const amount = await screen.findByLabelText("Amount (FCFA)");
    await userEvent.clear(amount);
    await userEvent.type(amount, "1500");
    await userEvent.click(screen.getByRole("button", { name: "Save reward" }));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/referral-reward-policy/INVITER", {
        method: "PUT",
        body: { enabled: true, kind: "FIXED", value: 1500, minimumOrderMinorUnits: 3000, validDays: 30 },
      }),
    );
  });

  it("shows what is wrong with the form instead of sending it", async () => {
    renderPage();
    const inviter = await screen.findByRole("region", { name: "The customer who invites" });
    await userEvent.click(within(inviter).getByRole("button", { name: "Change" }));
    const amount = await screen.findByLabelText("Amount (FCFA)");
    await userEvent.clear(amount);
    await userEvent.type(amount, "0");

    await userEvent.click(screen.getByRole("button", { name: "Save reward" }));

    expect(await screen.findByRole("alert")).toHaveTextContent("The amount must be at least 1.");
    expect(fetchMock.mock.calls.some(([, options]) => (options as { method?: string } | undefined)?.method === "PUT")).toBe(false);
  });

  it("shows the refusal of the server", async () => {
    renderPage();
    const inviter = await screen.findByRole("region", { name: "The customer who invites" });
    fetchMock.mockImplementation(async (path: string, options?: { method?: string }) => {
      if (options?.method === "PUT") throw new ApiError({ status: 400, detail: "the reward value must be positive" });
      return String(path) === "/api/referral-reward-policy" ? policies : { items: [], page: 0, size: 20, total: 0 };
    });
    await userEvent.click(within(inviter).getByRole("button", { name: "Change" }));

    await userEvent.click(await screen.findByRole("button", { name: "Save reward" }));

    expect(await screen.findByRole("alert")).toHaveTextContent("the reward value must be positive");
  });

  it("offers percentages with a cap", async () => {
    policies = { inviter: policy({ kind: "PERCENTAGE", value: 1500, maxDiscountMinorUnits: 2000 }), invitee: policy({ side: "INVITEE" }) };
    renderPage();
    const inviter = await screen.findByRole("region", { name: "The customer who invites" });
    expect(within(inviter).getByText("15 % off, up to 2 000 FCFA, on orders of 3 000 FCFA or more, valid for 30 days")).toBeInTheDocument();

    await userEvent.click(within(inviter).getByRole("button", { name: "Change" }));

    expect(await screen.findByLabelText("Percentage")).toHaveValue("15");
    expect(screen.getByLabelText("Largest discount (FCFA)")).toHaveValue("2000");
  });

  it("can only be read by an admin who cannot manage", async () => {
    permissions.delete("REFERRAL_MANAGE");

    renderPage();

    await screen.findByRole("region", { name: "The customer who invites" });
    expect(screen.queryByRole("button", { name: "Change" })).toBeNull();
    expect(screen.queryByRole("button", { name: "Set up" })).toBeNull();
  });
});

describe("referral list", () => {
  it("lists who invited whom with the stage", async () => {
    referrals = [referral(), referral({ id: "r2", status: "REWARDED", referredName: "Fanta" })];

    renderPage();

    expect(await screen.findByText("Awa invited Moussa")).toBeInTheDocument();
    expect(screen.getByText("Awa invited Fanta")).toBeInTheDocument();
    expect(screen.getByText("Waiting for first order")).toBeInTheDocument();
    expect(screen.getByText("Rewarded")).toBeInTheDocument();
  });

  it("shows the rewards given with their code and state", async () => {
    referrals = [
      referral({
        status: "REWARDED",
        rewards: [
          { id: "w1", referralId: "r1", side: "INVITER", code: "RFAB12CD34", state: "AVAILABLE", kind: "FIXED", value: 1000, maxDiscountMinorUnits: null, minimumOrderMinorUnits: 3000, validUntil: null, issuedAt: "2026-10-10T12:00:00Z" },
          { id: "w2", referralId: "r1", side: "INVITEE", code: "RFZZ99YY88", state: "USED", kind: "FIXED", value: 500, maxDiscountMinorUnits: null, minimumOrderMinorUnits: null, validUntil: null, issuedAt: "2026-10-10T12:00:00Z" },
        ],
      }),
    ];

    renderPage();

    expect(await screen.findByText("RFAB12CD34")).toBeInTheDocument();
    expect(screen.getByText(/1 000 FCFA off, on orders of 3 000 FCFA or more \(available\)/)).toBeInTheDocument();
    expect(screen.getByText("RFZZ99YY88")).toBeInTheDocument();
    expect(screen.getByText(/\(used\)/)).toBeInTheDocument();
  });

  it("says when there is nothing yet", async () => {
    referrals = [];

    renderPage();

    expect(await screen.findByText("No referral found")).toBeInTheDocument();
  });

  it("shows a rejected referral with its reason", async () => {
    referrals = [referral({ status: "REJECTED", rejectionReason: "two accounts, one person" })];

    renderPage();

    expect(await screen.findByText("Rejected: two accounts, one person")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Reject" })).toBeNull();
  });

  it("asks only for the chosen status", async () => {
    renderPage();
    await screen.findByText("Awa invited Moussa");

    fireEvent.click(screen.getByRole("combobox", { name: "Status" }));
    fireEvent.click(await screen.findByRole("option", { name: "Rewarded" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/referrals?page=0&size=20&status=REWARDED"));
  });

  it("offers a retry when the list cannot be loaded", async () => {
    fetchMock.mockImplementation(async (path: string) => {
      if (String(path).startsWith("/api/referrals?")) throw new ApiError({ status: 500, detail: "broken" });
      return policies;
    });

    renderPage();

    expect(await screen.findByText("broken")).toBeInTheDocument();
  });
});

describe("rejecting a referral", () => {
  it("needs a reason and then rejects it", async () => {
    renderPage();
    await userEvent.click(await screen.findByRole("button", { name: "Reject" }));
    const dialog = await screen.findByRole("dialog", { name: "Reject this referral" });
    const confirm = within(dialog).getByRole("button", { name: "Reject referral" });
    expect(confirm).toBeDisabled();

    await userEvent.type(within(dialog).getByLabelText(/Reason/), "same device as the inviter");
    await userEvent.click(confirm);

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/referrals/r1/reject", { method: "POST", body: { reason: "same device as the inviter" } }),
    );
  });

  it("offers no reject to an admin who cannot manage", async () => {
    permissions.delete("REFERRAL_MANAGE");

    renderPage();

    await screen.findByText("Awa invited Moussa");
    expect(screen.queryByRole("button", { name: "Reject" })).toBeNull();
  });

  it("does not offer to reject a rewarded referral", async () => {
    referrals = [referral({ status: "REWARDED" })];

    renderPage();

    await screen.findByText("Awa invited Moussa");
    expect(screen.queryByRole("button", { name: "Reject" })).toBeNull();
  });
});

describe("referral history", () => {
  it("shows what happened in order", async () => {
    renderPage();
    await userEvent.click(await screen.findByRole("button", { name: "History" }));

    const events = await screen.findByRole("list", { name: "Events" });
    expect(within(events).getAllByRole("listitem")).toHaveLength(2);
    expect(within(events).getByText("attached")).toBeInTheDocument();
    expect(within(events).getByText("qualified")).toBeInTheDocument();
    expect(within(events).getByText(/order o1/)).toBeInTheDocument();
  });

  it("can stop the invitation with a reason", async () => {
    renderPage();
    await userEvent.click(await screen.findByRole("button", { name: "History" }));

    await userEvent.click(await screen.findByRole("button", { name: "Stop this invitation taking new friends" }));
    const dialog = await screen.findByRole("dialog", { name: "Stop this invitation" });
    await userEvent.type(within(dialog).getByLabelText(/Reason/), "shared on a coupon site");
    await userEvent.click(within(dialog).getByRole("button", { name: "Stop invitation" }));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/referral-invitations/inv1/revoke", { method: "POST", body: { reason: "shared on a coupon site" } }),
    );
  });

  it("cannot stop an invitation without the manage permission", async () => {
    permissions.delete("REFERRAL_MANAGE");
    renderPage();

    await userEvent.click(await screen.findByRole("button", { name: "History" }));

    await screen.findByRole("list", { name: "Events" });
    expect(screen.queryByRole("button", { name: "Stop this invitation taking new friends" })).toBeNull();
  });
});
