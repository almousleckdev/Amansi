import type { ArrivalProof } from "@/lib/deliveries/arrival-proof";
import { fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { DeliveryListPage } from "./delivery-list-page";
import { LiveDeliveriesPage } from "./live-deliveries-page";
import { clientFetch } from "@/lib/api/client";
import type { AdminDelivery } from "@/lib/deliveries/admin-delivery";
import type { DeliveryPage } from "@/lib/deliveries/delivery-page";

vi.mock("@/lib/api/client", () => ({ clientFetch: vi.fn() }));
vi.mock("@/components/deliveries/live-map", () => ({
  LiveMap: ({ deliveries }: { deliveries: unknown[] }) => <div data-testid="live-map">{deliveries.length} pins</div>,
}));
const navigation = vi.hoisted(() => ({ delivery: null as string | null }));
vi.mock("next/navigation", () => ({ useSearchParams: () => ({ get: () => navigation.delivery }) }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["DELIVERY_READ", "DELIVERY_MANAGE"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const fetchMock = vi.mocked(clientFetch);

const drivers = [
  { id: "d1", phoneNumber: "+22370000001", fullName: "Ibrahim Diarra", status: "APPROVED" },
  { id: "d2", phoneNumber: "+22370000002", fullName: "Oumar Keita", status: "SUSPENDED" },
];

function delivery(overrides: Partial<AdminDelivery>): AdminDelivery {
  return {
    id: "t1",
    orderId: "o1",
    businessId: "b1",
    customerId: "c1",
    orderReference: "AMS-AAAA0001",
    status: "UNASSIGNED",
    driverId: null,
    offersMade: 3,
    deliveryCodeFailures: 0,
    codeLocked: false,
    pickup: { name: "Chez Awa", address: "Hamdallaye", phoneNumber: "+22370000100", latitude: 12.6, longitude: -8 },
    dropoff: { landmark: "Blue gate", address: "ACI 2000", note: null, recipientName: "Moussa", recipientPhone: "+22370000200", latitude: 12.6, longitude: -8 },
    deliveryFee: { amountMinorUnits: 1000, currency: "XOF" },
    driverEarning: { amountMinorUnits: 1000, currency: "XOF" },
    createdAt: new Date().toISOString(),
    reachedAt: {},
    ...overrides,
  };
}

function page(items: AdminDelivery[]): DeliveryPage {
  return { items, page: 0, size: 20, total: items.length };
}

function mockApi(items: AdminDelivery[], proof: ArrivalProof | null = null) {
  fetchMock.mockImplementation(async (path: string) => {
    const url = String(path);
    if (url.startsWith("/api/drivers")) return drivers;
    if (url.startsWith("/api/deliveries?")) return page(items);
    if (url.endsWith("/arrival-proof")) return proof;
    return delivery({});
  });
}

function renderWith(node: React.ReactNode) {
  const client = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  render(<QueryClientProvider client={client}>{node}</QueryClientProvider>);
}

beforeAll(() => {
  Element.prototype.hasPointerCapture ??= () => false;
  Element.prototype.setPointerCapture ??= () => {};
  Element.prototype.releasePointerCapture ??= () => {};
  Element.prototype.scrollIntoView ??= () => {};
});

beforeEach(() => {
  navigation.delivery = null;
  fetchMock.mockReset();
  permissions.clear();
  permissions.add("DELIVERY_READ");
  permissions.add("DELIVERY_MANAGE");
});

describe("DeliveryListPage", () => {
  it("opens the delivery named in the link, with its recovery actions", async () => {
    navigation.delivery = "t9";
    permissions.add("DELIVERY_MANAGE");
    fetchMock.mockImplementation(async (path: string) => {
      const url = String(path);
      if (url.startsWith("/api/drivers")) return drivers;
      if (url === "/api/deliveries/t9") return delivery({ id: "t9", orderReference: "AMS-LOCKED01", status: "ARRIVED_AT_CUSTOMER", driverId: "d1", deliveryCodeFailures: 3, codeLocked: true });
      return page([]);
    });

    renderWith(<DeliveryListPage />);

    expect(await screen.findByText("AMS-LOCKED01")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Unlock code" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Complete without code" })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/deliveries/t9");
  });

  it("lists the deliveries with the rider's name", async () => {
    mockApi([delivery({}), delivery({ id: "t2", orderReference: "AMS-BBBB0002", status: "PICKED_UP", driverId: "d1" })]);
    renderWith(<DeliveryListPage />);

    expect(await screen.findByText("AMS-AAAA0001")).toBeInTheDocument();
    expect(screen.getByText("Looking for a rider")).toBeInTheDocument();
    expect(await screen.findByText("Ibrahim Diarra")).toBeInTheDocument();
    expect(screen.getByText("2 deliveries")).toBeInTheDocument();
  });

  it("asks only for the statuses of the chosen group", async () => {
    mockApi([delivery({})]);
    renderWith(<DeliveryListPage />);
    await screen.findByText("AMS-AAAA0001");

    fireEvent.click(screen.getByRole("combobox", { name: "Show" }));
    fireEvent.click(await screen.findByRole("option", { name: "Needs a rider" }));

    await waitFor(() => {
      const path = String(fetchMock.mock.calls.filter(([p]) => String(p).startsWith("/api/deliveries?")).at(-1)?.[0]);
      expect(path).toContain("status=UNASSIGNED&status=DISPATCH_FAILED");
    });
  });

  it("sends the offers again for a delivery without a rider", async () => {
    mockApi([delivery({})]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    fireEvent.click(await screen.findByRole("button", { name: "Send offers again" }));

    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/deliveries/t1/redispatch", { method: "POST" }));
  });

  it("assigns an approved rider and does not offer a suspended one", async () => {
    mockApi([delivery({ status: "DISPATCH_FAILED" })]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    fireEvent.click(await screen.findByRole("button", { name: "Assign a rider" }));
    const dialog = await screen.findByRole("dialog", { name: "Assign a rider" });
    fireEvent.click(within(dialog).getByRole("combobox"));
    expect(screen.queryByRole("option", { name: /Oumar Keita/ })).not.toBeInTheDocument();
    fireEvent.click(await screen.findByRole("option", { name: /Ibrahim Diarra/ }));
    fireEvent.click(within(dialog).getByRole("button", { name: "Assign rider" }));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/deliveries/t1/assign", { method: "POST", body: { driverId: "d1" } }),
    );
  });

  it("offers no action once a rider is on the way, or without the manage permission", async () => {
    mockApi([delivery({ status: "PICKED_UP", driverId: "d1" })]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    await screen.findByText("Delivery details");
    expect(screen.queryByRole("button", { name: "Assign a rider" })).not.toBeInTheDocument();
  });

  it("warns about a locked delivery code and unlocks it with a reason", async () => {
    mockApi([delivery({ status: "ARRIVED_AT_CUSTOMER", driverId: "d1", codeLocked: true, deliveryCodeFailures: 3 })]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    expect(await screen.findByText(/wrong delivery code 3 times/)).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Unlock code" }));
    const dialog = await screen.findByRole("dialog", { name: "Unlock the delivery code" });
    const confirm = within(dialog).getByRole("button", { name: "Unlock code" });
    expect(confirm).toBeDisabled();
    fireEvent.change(within(dialog).getByLabelText(/Reason/), { target: { value: "Customer confirmed the code" } });
    fireEvent.click(confirm);

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/deliveries/t1/unlock-code", {
        method: "POST",
        body: { reason: "Customer confirmed the code" },
      }),
    );
  });

  it("completes a locked delivery without the code once a reason is given", async () => {
    mockApi([delivery({ status: "ARRIVED_AT_CUSTOMER", driverId: "d1", codeLocked: true, deliveryCodeFailures: 3 })]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    fireEvent.click(await screen.findByRole("button", { name: "Complete without code" }));
    const dialog = await screen.findByRole("dialog", { name: "Complete the delivery without the code" });
    fireEvent.change(within(dialog).getByLabelText(/Reason/), { target: { value: "Customer confirmed receipt" } });
    fireEvent.click(within(dialog).getByRole("button", { name: "Complete delivery" }));

    await waitFor(() =>
      expect(fetchMock).toHaveBeenCalledWith("/api/deliveries/t1/force-complete", {
        method: "POST",
        body: { reason: "Customer confirmed receipt" },
      }),
    );
  });

  it("shows the photo and the distance of an arrival confirmed with proof", async () => {
    mockApi([delivery({ status: "DELIVERED", driverId: "d1" })], {
      photoUrl: "https://files.test/door.jpg",
      distanceMeters: 640,
      recordedAt: "2026-12-29T10:00:00Z",
    });
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));

    expect(await screen.findByText("Arrival with proof")).toBeInTheDocument();
    expect(screen.getByText("640 m")).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/deliveries/t1/arrival-proof");
  });

  it("shows no proof section for a normal arrival and asks for none before delivery", async () => {
    mockApi([delivery({ status: "ARRIVED_AT_CUSTOMER", driverId: "d1" })]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    await screen.findByText("Delivery details");

    expect(screen.queryByText("Arrival with proof")).not.toBeInTheDocument();
    expect(fetchMock).not.toHaveBeenCalledWith("/api/deliveries/t1/arrival-proof");
  });

  it("does not show the recovery actions when the code is not locked", async () => {
    mockApi([delivery({ status: "ARRIVED_AT_CUSTOMER", driverId: "d1" })]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    await screen.findByText("Delivery details");
    expect(screen.queryByRole("button", { name: "Unlock code" })).not.toBeInTheDocument();
  });

  it("hides the actions from an admin who can only read", async () => {
    permissions.delete("DELIVERY_MANAGE");
    mockApi([delivery({})]);
    renderWith(<DeliveryListPage />);

    fireEvent.click(await screen.findByText("AMS-AAAA0001"));
    await screen.findByText("Delivery details");
    expect(screen.queryByRole("button", { name: "Send offers again" })).not.toBeInTheDocument();
  });
});

describe("LiveDeliveriesPage", () => {
  it("puts each delivery in the column of its stage", async () => {
    mockApi([
      delivery({}),
      delivery({ id: "t2", orderReference: "AMS-BBBB0002", status: "EN_ROUTE_TO_VENDOR", driverId: "d1" }),
      delivery({ id: "t3", orderReference: "AMS-CCCC0003", status: "EN_ROUTE_TO_CUSTOMER", driverId: "d1" }),
    ]);
    renderWith(<LiveDeliveriesPage />);

    await screen.findByText("AMS-AAAA0001");
    expect(within(screen.getByRole("region", { name: "Needs a rider" })).getByText("AMS-AAAA0001")).toBeInTheDocument();
    expect(within(screen.getByRole("region", { name: "Going to the restaurant" })).getByText("AMS-BBBB0002")).toBeInTheDocument();
    expect(within(screen.getByRole("region", { name: "Delivering" })).getByText("AMS-CCCC0003")).toBeInTheDocument();
  });

  it("shows the deliveries on the map too", async () => {
    mockApi([delivery({}), delivery({ id: "t2", orderReference: "AMS-BBBB0002", status: "PICKED_UP" })]);
    renderWith(<LiveDeliveriesPage />);

    expect(await screen.findByTestId("live-map")).toHaveTextContent("2 pins");
  });

  it("narrows the board with the search", async () => {
    mockApi([delivery({}), delivery({ id: "t2", orderReference: "AMS-BBBB0002", status: "PICKED_UP", driverId: "d1" })]);
    renderWith(<LiveDeliveriesPage />);
    await screen.findByText("AMS-AAAA0001");

    fireEvent.change(screen.getByLabelText("Search live deliveries"), { target: { value: "ibrahim" } });

    await waitFor(() => expect(screen.queryByText("AMS-AAAA0001")).not.toBeInTheDocument());
    expect(screen.getByText("AMS-BBBB0002")).toBeInTheDocument();
  });

  it("says each column is empty when nothing is on the road", async () => {
    mockApi([]);
    renderWith(<LiveDeliveriesPage />);

    expect(await screen.findByText("Every delivery has a rider.")).toBeInTheDocument();
    expect(screen.getByText("Nothing on the road.")).toBeInTheDocument();
  });
});
