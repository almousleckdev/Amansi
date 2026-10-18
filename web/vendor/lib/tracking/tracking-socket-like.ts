import type { TrackingEvent } from "./tracking-event";

export interface TrackingSocketLike {
  onEvent(listener: (event: TrackingEvent) => void): () => void;
  onConnection(listener: (connected: boolean) => void): () => void;
  start(): void;
  stop(): Promise<void>;
}
