import { act, render, screen, waitFor } from "@testing-library/react";
import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { ApiError } from "@/types/api-error";
import type { VendorTracking } from "@/lib/tracking/vendor-tracking";
import { fetchVendorTracking } from "@/lib/tracking/tracking-api";
import { LiveTrackingPanel } from "./live-tracking-panel";
import { FakeTrackingSocket } from "./testing/fake-tracking-socket";

vi.mock("@/lib/tracking/tracking-api", () => ({ fetchVendorTracking: vi.fn(), fetchTrackingTicket: vi.fn() }));

const mapProps = vi.fn();
vi.mock("@/components/orders/live-rider-map", () => ({
  LiveRiderMap: (props: unknown) => {
    mapProps(props);
    return <div data-testid="live-map" />;
  },
}));

const mockedFetch = vi.mocked(fetchVendorTracking);

const tracking: VendorTracking = {
  deliveryId: "d-1",
  status: "EN_ROUTE_TO_VENDOR",
  driverFirstName: "Moussa",
  restaurant: { name: "Le Jardin", latitude: 12.64, longitude: -8.0 },
  riderPosition: { latitude: 12.65, longitude: -8.01, reportedAt: "2026-10-18T10:00:04Z" },
};

let socket: FakeTrackingSocket;
let queryClient: QueryClient;

function renderPanel(createSocket = vi.fn(() => socket)) {
  queryClient = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  const view = render(
    <QueryClientProvider client={queryClient}>
      <LiveTrackingPanel orderId="order-1" createSocket={createSocket} />
    </QueryClientProvider>,
  );
  return { ...view, createSocket };
}

const lastRider = () => mapProps.mock.lastCall?.[0].rider;

describe("LiveTrackingPanel", () => {
  beforeEach(() => {
    socket = new FakeTrackingSocket();
    mockedFetch.mockReset();
    mapProps.mockReset();
  });

  it("shows nothing while there is no delivery to follow", async () => {
    mockedFetch.mockRejectedValue(new ApiError({ status: 404, detail: "delivery not found" }));

    const { container } = renderPanel();

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    expect(container).toBeEmptyDOMElement();
  });

  it("opens no connection while there is no delivery to follow", async () => {
    mockedFetch.mockRejectedValue(new ApiError({ status: 404, detail: "delivery not found" }));

    const { createSocket } = renderPanel();

    await waitFor(() => expect(mockedFetch).toHaveBeenCalled());
    expect(createSocket).not.toHaveBeenCalled();
  });

  it("shows the rider, the step and the map once a rider is on the way", async () => {
    mockedFetch.mockResolvedValue(tracking);

    renderPanel();

    expect(await screen.findByText("Moussa")).toBeInTheDocument();
    expect(screen.getByText("Rider on the way to you")).toBeInTheDocument();
    expect(screen.getByTestId("live-map")).toBeInTheDocument();
    expect(mapProps.mock.lastCall?.[0].restaurant).toEqual({ lat: 12.64, lng: -8.0 });
    expect(lastRider()).toEqual({ lat: 12.65, lng: -8.01 });
  });

  it("names the rider generically when the server gave no name", async () => {
    mockedFetch.mockResolvedValue({ ...tracking, driverFirstName: null });

    renderPanel();

    expect(await screen.findByText("Your rider")).toBeInTheDocument();
  });

  it("shows no rider on the map before the first position", async () => {
    mockedFetch.mockResolvedValue({ ...tracking, riderPosition: null });

    renderPanel();

    await screen.findByTestId("live-map");
    expect(lastRider()).toBeNull();
  });

  it("opens the connection for the delivery and closes it when the panel goes away", async () => {
    mockedFetch.mockResolvedValue(tracking);
    const { createSocket, unmount } = renderPanel();
    await screen.findByTestId("live-map");

    expect(createSocket).toHaveBeenCalledWith("d-1");
    expect(socket.starts).toBe(1);

    unmount();

    expect(socket.stops).toBe(1);
  });

  it("says whether the live connection is up", async () => {
    mockedFetch.mockResolvedValue(tracking);
    renderPanel();
    await screen.findByTestId("live-map");
    expect(screen.getByRole("status")).toHaveTextContent("Reconnecting…");

    act(() => socket.setConnected(true));
    expect(screen.getByRole("status")).toHaveTextContent("Live");

    act(() => socket.setConnected(false));
    expect(screen.getByRole("status")).toHaveTextContent("Reconnecting…");
  });

  it("moves the rider on the map each time a position arrives", async () => {
    mockedFetch.mockResolvedValue(tracking);
    renderPanel();
    await screen.findByTestId("live-map");

    act(() =>
      socket.emit({
        type: "POSITION",
        deliveryId: "d-1",
        latitude: 12.66,
        longitude: -8.02,
        accuracyMeters: 5,
        recordedAt: "2026-10-18T10:00:08Z",
      }),
    );

    expect(lastRider()).toEqual({ lat: 12.66, lng: -8.02 });
  });

  it("does not move the rider back for a late position", async () => {
    mockedFetch.mockResolvedValue(tracking);
    renderPanel();
    await screen.findByTestId("live-map");

    act(() =>
      socket.emit({
        type: "POSITION",
        deliveryId: "d-1",
        latitude: 12.6,
        longitude: -8.0,
        accuracyMeters: 5,
        recordedAt: "2026-10-18T10:00:01Z",
      }),
    );

    expect(lastRider()).toEqual({ lat: 12.65, lng: -8.01 });
  });

  it("follows the steps of the delivery", async () => {
    mockedFetch.mockResolvedValue(tracking);
    renderPanel();
    await screen.findByText("Rider on the way to you");

    act(() => socket.emit({ type: "STATUS", deliveryId: "d-1", status: "ARRIVED_AT_VENDOR" }));

    expect(screen.getByText("Rider at your restaurant")).toBeInTheDocument();
  });

  it("closes by itself once the order is delivered", async () => {
    mockedFetch.mockResolvedValue(tracking);
    const { container } = renderPanel();
    await screen.findByTestId("live-map");

    act(() => socket.emit({ type: "ENDED", deliveryId: "d-1", reason: "DELIVERED" }));

    expect(container).toBeEmptyDOMElement();
  });

  it("closes by itself when the delivery is cancelled", async () => {
    mockedFetch.mockResolvedValue(tracking);
    const { container } = renderPanel();
    await screen.findByTestId("live-map");

    act(() => socket.emit({ type: "ENDED", deliveryId: "d-1", reason: "CANCELLED" }));

    expect(container).toBeEmptyDOMElement();
  });

  it("refreshes the orders when the delivery ends so the list shows the final state", async () => {
    mockedFetch.mockResolvedValue(tracking);
    renderPanel();
    await screen.findByTestId("live-map");
    const invalidate = vi.spyOn(queryClient, "invalidateQueries");

    act(() => socket.emit({ type: "ENDED", deliveryId: "d-1", reason: "DELIVERED" }));

    expect(invalidate).toHaveBeenCalledWith({ queryKey: ["orders"] });
  });

  it("does not open the panel again after the delivery ended, even if the server still answers", async () => {
    mockedFetch.mockResolvedValue(tracking);
    const { container } = renderPanel();
    await screen.findByTestId("live-map");
    act(() => socket.emit({ type: "ENDED", deliveryId: "d-1", reason: "DELIVERED" }));
    expect(container).toBeEmptyDOMElement();
  });

  it("closes when the server says there is nothing to follow any more", async () => {
    mockedFetch.mockResolvedValue(tracking);
    const { container } = renderPanel();
    await screen.findByTestId("live-map");
    mockedFetch.mockRejectedValue(new ApiError({ status: 404, detail: "delivery not found" }));

    await act(async () => {
      await queryClient.invalidateQueries({ queryKey: ["delivery-tracking"] });
    });

    await waitFor(() => expect(container).toBeEmptyDOMElement());
  });

  it("falls back to what the server says when the live connection never comes up", async () => {
    mockedFetch.mockResolvedValue(tracking);
    renderPanel();
    await screen.findByTestId("live-map");
    expect(lastRider()).toEqual({ lat: 12.65, lng: -8.01 });
    mockedFetch.mockResolvedValue({
      ...tracking,
      status: "ARRIVED_AT_VENDOR",
      riderPosition: { latitude: 12.64, longitude: -8.0, reportedAt: "2026-10-18T10:00:30Z" },
    });

    await act(async () => {
      await queryClient.invalidateQueries({ queryKey: ["delivery-tracking"] });
    });

    expect(await screen.findByText("Rider at your restaurant")).toBeInTheDocument();
    expect(lastRider()).toEqual({ lat: 12.64, lng: -8.0 });
  });

  describe("when the position stops arriving", () => {
    const hint = "The rider's position is not updating at the moment.";

    const position = (latitude: number, seconds: number) =>
      ({
        type: "POSITION",
        deliveryId: "d-1",
        latitude,
        longitude: -8.02,
        accuracyMeters: 5,
        recordedAt: `2026-10-18T10:00:${String(seconds).padStart(2, "0")}Z`,
      }) as const;

    it("says nothing before any live position arrived", async () => {
      vi.useFakeTimers({ toFake: ["setInterval", "clearInterval", "Date"] });
      mockedFetch.mockResolvedValue(tracking);
      renderPanel();
      await screen.findByTestId("live-map");

      await act(async () => {
        await vi.advanceTimersByTimeAsync(120_000);
      });

      expect(screen.queryByText(hint)).not.toBeInTheDocument();
      vi.useRealTimers();
    });

    it("warns after 20 seconds without a position and clears when one arrives", async () => {
      vi.useFakeTimers({ toFake: ["setInterval", "clearInterval", "Date"] });
      mockedFetch.mockResolvedValue(tracking);
      renderPanel();
      await screen.findByTestId("live-map");
      act(() => socket.emit(position(12.66, 8)));

      await act(async () => {
        await vi.advanceTimersByTimeAsync(15_000);
      });
      expect(screen.queryByText(hint)).not.toBeInTheDocument();

      await act(async () => {
        await vi.advanceTimersByTimeAsync(10_000);
      });
      expect(screen.getByText(hint)).toBeInTheDocument();

      act(() => socket.emit(position(12.67, 40)));
      await act(async () => {
        await vi.advanceTimersByTimeAsync(5_000);
      });
      expect(screen.queryByText(hint)).not.toBeInTheDocument();
      vi.useRealTimers();
    });
  });
});
