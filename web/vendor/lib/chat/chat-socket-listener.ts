import type { ChatEvent } from "./chat-event";

export type ChatSocketListener = (event: ChatEvent) => void;
