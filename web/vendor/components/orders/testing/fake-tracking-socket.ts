import type { TrackingEvent } from "@/lib/tracking/tracking-event";
import type { TrackingSocketLike } from "@/lib/tracking/tracking-socket-like";

export class FakeTrackingSocket implements TrackingSocketLike {
  starts = 0;
  stops = 0;
  private readonly listeners = new Set<(event: TrackingEvent) => void>();
  private readonly connectionListeners = new Set<(connected: boolean) => void>();

  onEvent(listener: (event: TrackingEvent) => void): () => void {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  }

  onConnection(listener: (connected: boolean) => void): () => void {
    this.connectionListeners.add(listener);
    return () => this.connectionListeners.delete(listener);
  }

  start(): void {
    this.starts++;
  }

  async stop(): Promise<void> {
    this.stops++;
  }

  emit(event: TrackingEvent): void {
    this.listeners.forEach((listener) => listener(event));
  }

  setConnected(connected: boolean): void {
    this.connectionListeners.forEach((listener) => listener(connected));
  }
}
