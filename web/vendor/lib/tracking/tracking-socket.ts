import { Client, ReconnectionTimeMode } from "@stomp/stompjs";
import { realtimeSocketUrl } from "@/lib/realtime/realtime-socket-url";
import { SOCKET_FIRST_RETRY_MS, SOCKET_HEARTBEAT_MS, SOCKET_LONGEST_RETRY_MS } from "@/lib/realtime/reconnect-timing";
import { ApiError } from "@/types/api-error";
import { parseTrackingEvent } from "./parse-tracking-event";
import { fetchTrackingTicket } from "./tracking-api";
import type { TrackingEvent } from "./tracking-event";
import type { TrackingSocketLike } from "./tracking-socket-like";
import { trackingTopic } from "./tracking-topic";

export class TrackingSocket implements TrackingSocketLike {
  private client: Client | null = null;
  private readonly listeners = new Set<(event: TrackingEvent) => void>();
  private readonly connectionListeners = new Set<(connected: boolean) => void>();
  private connected = false;

  constructor(
    private readonly apiBaseUrl: string,
    private readonly deliveryId: string,
  ) {}

  isConnected(): boolean {
    return this.connected;
  }

  onEvent(listener: (event: TrackingEvent) => void): () => void {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  }

  onConnection(listener: (connected: boolean) => void): () => void {
    this.connectionListeners.add(listener);
    return () => this.connectionListeners.delete(listener);
  }

  start(): void {
    if (this.client) return;
    const client = new Client({
      reconnectDelay: SOCKET_FIRST_RETRY_MS,
      maxReconnectDelay: SOCKET_LONGEST_RETRY_MS,
      reconnectTimeMode: ReconnectionTimeMode.EXPONENTIAL,
      heartbeatIncoming: SOCKET_HEARTBEAT_MS,
      heartbeatOutgoing: SOCKET_HEARTBEAT_MS,
      beforeConnect: async () => {
        try {
          const ticket = await fetchTrackingTicket();
          client.brokerURL = realtimeSocketUrl(this.apiBaseUrl, ticket.endpoint);
          client.connectHeaders = { ticket: ticket.ticket };
        } catch (failure) {
          if (failure instanceof ApiError && (failure.status === 401 || failure.status === 403)) {
            await client.deactivate();
          }
          throw failure;
        }
      },
      onConnect: () => {
        client.subscribe(trackingTopic(this.deliveryId), (frame) => {
          const event = parseTrackingEvent(frame.body);
          if (event && event.deliveryId === this.deliveryId) this.listeners.forEach((listener) => listener(event));
        });
        this.setConnected(true);
      },
      onWebSocketClose: () => this.setConnected(false),
      onStompError: () => this.setConnected(false),
    });
    this.client = client;
    client.activate();
  }

  async stop(): Promise<void> {
    const client = this.client;
    this.client = null;
    this.setConnected(false);
    if (client) await client.deactivate();
  }

  private setConnected(connected: boolean): void {
    if (this.connected === connected) return;
    this.connected = connected;
    this.connectionListeners.forEach((listener) => listener(connected));
  }
}
