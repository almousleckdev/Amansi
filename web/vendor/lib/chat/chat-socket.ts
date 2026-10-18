import { Client, ReconnectionTimeMode } from "@stomp/stompjs";
import { ApiError } from "@/types/api-error";
import { realtimeSocketUrl } from "@/lib/realtime/realtime-socket-url";
import { SOCKET_FIRST_RETRY_MS, SOCKET_HEARTBEAT_MS, SOCKET_LONGEST_RETRY_MS } from "@/lib/realtime/reconnect-timing";
import { fetchChatTicket } from "./chat-api";
import type { ChatRole } from "./chat-role";
import { parseChatEvent } from "./parse-chat-event";
import type { ChatSocketListener } from "./chat-socket-listener";

export class ChatSocket {
  private client: Client | null = null;
  private readonly listeners = new Set<ChatSocketListener>();
  private readonly connectionListeners = new Set<(connected: boolean) => void>();
  private connected = false;
  private partyTopic: string | null = null;

  constructor(
    private readonly apiBaseUrl: string,
    private readonly selfRole: ChatRole,
  ) {}

  isConnected(): boolean {
    return this.connected;
  }

  onEvent(listener: ChatSocketListener): () => void {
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
          const ticket = await fetchChatTicket();
          client.brokerURL = realtimeSocketUrl(this.apiBaseUrl, ticket.endpoint);
          client.connectHeaders = { ticket: ticket.ticket };
          this.partyTopic = ticket.partyTopic;
        } catch (failure) {
          if (failure instanceof ApiError && (failure.status === 401 || failure.status === 403)) {
            await client.deactivate();
          }
          throw failure;
        }
      },
      onConnect: () => {
        client.subscribe(this.partyTopic!, (frame) => {
          const event = parseChatEvent(frame.body, this.selfRole);
          if (event) this.listeners.forEach((listener) => listener(event));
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

  typing(conversationId: string): void {
    if (this.connected && this.client) {
      this.client.publish({ destination: `/app/chat/conversations/${conversationId}/typing`, body: "" });
    }
  }

  private setConnected(connected: boolean): void {
    if (this.connected === connected) return;
    this.connected = connected;
    this.connectionListeners.forEach((listener) => listener(connected));
  }
}
