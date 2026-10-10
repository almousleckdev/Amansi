import { useContext } from "react";
import { ChatContext, type ChatContextValue } from "./chat-context";

export function useChat(): ChatContextValue {
  const value = useContext(ChatContext);
  if (!value) throw new Error("useChat must be used within a ChatProvider");
  return value;
}
