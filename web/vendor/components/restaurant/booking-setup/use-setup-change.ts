import { useMutation, useQueryClient, type QueryKey } from "@tanstack/react-query";
import { toast } from "sonner";
import { ApiError } from "@/types/api-error";

type SetupChange<T> = {
  send: (input: T) => Promise<unknown>;
  queryKey: QueryKey;
  saved: string;
  onSaved?: () => void;
};

export function useSetupChange<T>({ send, queryKey, saved, onSaved }: SetupChange<T>) {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: send,
    onSuccess: () => {
      toast.success(saved);
      onSaved?.();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save. Try again."),
    onSettled: () => queryClient.invalidateQueries({ queryKey }),
  });
}
