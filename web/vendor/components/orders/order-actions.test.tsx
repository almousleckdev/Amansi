import { render, screen, fireEvent, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { toast } from "sonner";
import { OrderActions } from "./order-actions";
import { runOrderAction } from "@/lib/orders/actions";
import type { OrderStatus } from "@/lib/orders/order-status";
import type { VendorOrder } from "@/lib/orders/vendor-order";
import { ApiError } from "@/types/api-error";

vi.mock("@/lib/orders/actions", () => ({ runOrderAction: vi.fn() }));
vi.mock("sonner", () => ({ toast: { success: vi.fn(), error: vi.fn() } }));

const permissions = new Set<string>(["ORDER_UPDATE"]);
vi.mock("@/components/providers/auth-provider", () => ({
  useAuth: () => ({ can: (permission: string) => permissions.has(permission) }),
}));

const mockedRunOrderAction = vi.mocked(runOrderAction);

function buildOrder(overrides: Partial<VendorOrder> = {}): VendorOrder {
  return {
    id: "order-1",
    reference: "ORD-1001",
    status: "PLACED",
    statusReason: null,
    location: { id: "loc-1", name: "Bamako Center" },
    customer: null,
    delivery: {
      label: null,
      recipientName: "Awa Traore",
      recipientPhone: "+22370000000",
      landmark: "blue gate near Total",
      street: null,
      neighborhood: null,
      city: null,
      buildingDetails: null,
      note: null,
    },
    lines: [],
    subtotal: { amountMinorUnits: 5000, currency: "XOF" },
    placedAt: "2026-09-26T12:00:00Z",
    paidAt: null,
    acceptedAt: null,
    preparingAt: null,
    readyAt: null,
    deliveredAt: null,
    rejectedAt: null,
    cancelledAt: null,
    respondBy: null,
    preparationMinutes: null,
    expediteRequestedAt: null,
    ...overrides,
  };
}

function renderWithClient(ui: React.ReactElement) {
  const queryClient = new QueryClient({ defaultOptions: { queries: { retry: false }, mutations: { retry: false } } });
  return render(<QueryClientProvider client={queryClient}>{ui}</QueryClientProvider>);
}

describe("OrderActions", () => {
  beforeEach(() => {
    mockedRunOrderAction.mockReset();
    vi.mocked(toast.success).mockReset();
    vi.mocked(toast.error).mockReset();
    permissions.clear();
    permissions.add("ORDER_UPDATE");
  });

  it("shows Accept and Reject for a PLACED order", () => {
    renderWithClient(<OrderActions order={buildOrder()} onDone={() => {}} />);
    expect(screen.getByRole("button", { name: "Accept" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Reject" })).toBeInTheDocument();
  });

  it("shows Start preparing and Cancel order for an ACCEPTED order", () => {
    renderWithClient(<OrderActions order={buildOrder({ status: "ACCEPTED" })} onDone={() => {}} />);
    expect(screen.getByRole("button", { name: "Start preparing" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Cancel order" })).toBeInTheDocument();
  });

  it("shows Mark ready for a PREPARING order", () => {
    renderWithClient(<OrderActions order={buildOrder({ status: "PREPARING" })} onDone={() => {}} />);
    expect(screen.getByRole("button", { name: "Mark ready" })).toBeInTheDocument();
  });

  it.each(["READY_FOR_PICKUP", "REJECTED", "CANCELLED"] satisfies OrderStatus[])(
    "shows no buttons for a %s order",
    (status) => {
      renderWithClient(<OrderActions order={buildOrder({ status })} onDone={() => {}} />);
      expect(screen.queryByRole("button")).not.toBeInTheDocument();
    },
  );

  it("shows a read-only note and no buttons without ORDER_UPDATE", () => {
    permissions.clear();
    renderWithClient(<OrderActions order={buildOrder()} onDone={() => {}} />);
    expect(screen.queryByRole("button")).not.toBeInTheDocument();
    expect(screen.getByText("You can view orders but not change them.")).toBeInTheDocument();
  });

  it("asks for the preparation time on Accept and sends the default once confirmed", async () => {
    mockedRunOrderAction.mockResolvedValue(buildOrder({ status: "ACCEPTED" }));
    const onDone = vi.fn();
    renderWithClient(<OrderActions order={buildOrder()} onDone={onDone} />);

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));
    expect(mockedRunOrderAction).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Accept order" }));

    await waitFor(() => expect(mockedRunOrderAction).toHaveBeenCalledWith("order-1", "accept", undefined, 15));
    await waitFor(() => expect(toast.success).toHaveBeenCalled());
    await waitFor(() => expect(onDone).toHaveBeenCalled());
  });

  it("sends the preparation time the restaurant picked", async () => {
    mockedRunOrderAction.mockResolvedValue(buildOrder({ status: "ACCEPTED" }));
    renderWithClient(<OrderActions order={buildOrder()} onDone={() => {}} />);

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));
    fireEvent.click(screen.getByRole("radio", { name: "30 min" }));
    fireEvent.click(screen.getByRole("button", { name: "Accept order" }));

    await waitFor(() => expect(mockedRunOrderAction).toHaveBeenCalledWith("order-1", "accept", undefined, 30));
  });

  it("opens the reason dialog for Reject and calls runOrderAction only after a valid reason", async () => {
    mockedRunOrderAction.mockResolvedValue(buildOrder({ status: "REJECTED" }));
    renderWithClient(<OrderActions order={buildOrder()} onDone={() => {}} />);

    fireEvent.click(screen.getByRole("button", { name: "Reject" }));
    expect(mockedRunOrderAction).not.toHaveBeenCalled();

    fireEvent.change(screen.getByRole("textbox"), { target: { value: "closed early" } });
    fireEvent.click(screen.getByRole("button", { name: "Reject order" }));

    await waitFor(() => expect(mockedRunOrderAction).toHaveBeenCalledWith("order-1", "reject", "closed early", undefined));
  });

  it("shows a friendly toast and does not throw on a 409 conflict", async () => {
    mockedRunOrderAction.mockRejectedValue(new ApiError({ status: 409, detail: "stale" }));
    renderWithClient(<OrderActions order={buildOrder()} onDone={() => {}} />);

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));
    fireEvent.click(screen.getByRole("button", { name: "Accept order" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("This order was just changed, refreshed."));
  });

  it.each([
    { status: "PLACED", button: "Reject", confirm: "Reject order" },
    { status: "ACCEPTED", button: "Cancel order", confirm: "Confirm cancellation" },
  ] satisfies { status: OrderStatus; button: string; confirm: string }[])(
    "closes the reason dialog when $button gets a 409 conflict",
    async ({ status, button, confirm }) => {
      mockedRunOrderAction.mockRejectedValue(new ApiError({ status: 409, detail: "stale" }));
      renderWithClient(<OrderActions order={buildOrder({ status })} onDone={() => {}} />);

      fireEvent.click(screen.getByRole("button", { name: button }));
      fireEvent.change(screen.getByRole("textbox"), { target: { value: "closed early" } });
      fireEvent.click(screen.getByRole("button", { name: confirm }));

      await waitFor(() => expect(toast.error).toHaveBeenCalledWith("This order was just changed, refreshed."));
      await waitFor(() => expect(screen.queryByRole("textbox")).not.toBeInTheDocument());
      expect(screen.queryByRole("button", { name: confirm })).not.toBeInTheDocument();
    },
  );

  it("shows the error message for another ApiError", async () => {
    mockedRunOrderAction.mockRejectedValue(new ApiError({ status: 422, detail: "Cannot accept" }));
    renderWithClient(<OrderActions order={buildOrder()} onDone={() => {}} />);

    fireEvent.click(screen.getByRole("button", { name: "Accept" }));
    fireEvent.click(screen.getByRole("button", { name: "Accept order" }));

    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("Cannot accept"));
  });
});
