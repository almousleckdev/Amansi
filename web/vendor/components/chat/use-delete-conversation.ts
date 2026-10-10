import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { deleteConversation } from "@/lib/chat/chat-api";
import { CHAT_CONVERSATIONS_KEY, CHAT_UNREAD_KEY } from "@/lib/chat/chat-queries";

export function useDeleteConversation(onDeleted: (conversationId: string) => void) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: (conversationId: string) => deleteConversation(conversationId),
    onSuccess: async (_, conversationId) => {
      onDeleted(conversationId);
      await queryClient.invalidateQueries({ queryKey: CHAT_CONVERSATIONS_KEY });
      await queryClient.invalidateQueries({ queryKey: CHAT_UNREAD_KEY });
    },
    onError: () => toast.error("The conversation could not be deleted. Try again."),
  });
}
