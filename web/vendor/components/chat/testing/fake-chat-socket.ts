import type { ChatEvent } from "@/lib/chat/chat-event";
import type { ChatSocket } from "@/lib/chat/chat-socket";

export class FakeChatSocket {
  readonly typed: string[] = [];
  starts = 0;
  stops = 0;
  private connected = false;
  private readonly listeners = new Set<(event: ChatEvent) => void>();
  private readonly connectionListeners = new Set<(connected: boolean) => void>();

  asChatSocket(): ChatSocket {
    return this as unknown as ChatSocket;
  }

  isConnected(): boolean {
    return this.connected;
  }

  onEvent(listener: (event: ChatEvent) => void): () => void {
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

  typing(conversationId: string): void {
    this.typed.push(conversationId);
  }

  emit(event: ChatEvent): void {
    this.listeners.forEach((listener) => listener(event));
  }

  setConnected(connected: boolean): void {
    this.connected = connected;
    this.connectionListeners.forEach((listener) => listener(connected));
  }
}
