"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { ReasonDialog } from "@/components/orders/reason-dialog";
import { useAuth } from "@/components/providers/auth-provider";
import { runOrderAction } from "@/lib/orders/actions";
import { ORDERS_KEY } from "@/lib/orders/queries";
import { ORDER_ACTION_LABELS, actionRequiresReason, availableActions } from "@/lib/orders/status";
import type { OrderAction, VendorOrder } from "@/lib/orders/types";
import { ApiError } from "@/types/api";

type ReasonAction = "reject" | "cancel";

const SUCCESS_MESSAGES: Record<OrderAction, string> = {
  accept: "Order accepted.",
  reject: "Order rejected.",
  prepare: "Order marked as preparing.",
  ready: "Order marked as ready.",
  cancel: "Order cancelled.",
};

const REASON_DIALOG_CONFIG: Record<ReasonAction, { title: string; confirmLabel: string }> = {
  reject: { title: "Reject this order", confirmLabel: "Reject order" },
  cancel: { title: "Cancel this order", confirmLabel: "Confirm cancellation" },
};

type OrderActionsProps = {
  order: VendorOrder;
  onDone: () => void;
};

export function OrderActions({ order, onDone }: OrderActionsProps) {
  const canUpdate = useAuth().can("ORDER_UPDATE");
  const queryClient = useQueryClient();
  const [reasonAction, setReasonAction] = useState<ReasonAction | null>(null);

  const mutation = useMutation({
    mutationFn: ({ action, reason }: { action: OrderAction; reason?: string }) => runOrderAction(order.id, action, reason),
    onSuccess: async (_, variables) => {
      toast.success(SUCCESS_MESSAGES[variables.action]);
      await queryClient.invalidateQueries({ queryKey: ORDERS_KEY });
      setReasonAction(null);
      onDone();
    },
    onError: async (error) => {
      if (error instanceof ApiError && error.status === 409) {
        toast.error("This order was just changed, refreshed.");
        setReasonAction(null);
        await queryClient.invalidateQueries({ queryKey: ORDERS_KEY });
        return;
      }
      toast.error(error instanceof ApiError ? error.message : "Could not update the order.");
    },
  });

  if (!canUpdate) {
    return <p className="text-sm text-muted-foreground">You can view orders but not change them.</p>;
  }

  const actions = availableActions(order.status);
  if (actions.length === 0) {
    return null;
  }

  const activeAction = mutation.isPending ? mutation.variables?.action : undefined;

  function handleClick(action: OrderAction) {
    if (actionRequiresReason(action)) {
      setReasonAction(action as ReasonAction);
      return;
    }
    mutation.mutate({ action });
  }

  async function handleReasonConfirm(reason: string) {
    if (!reasonAction) return;
    try {
      await mutation.mutateAsync({ action: reasonAction, reason });
    } catch {
      return;
    }
  }

  return (
    <>
      <div className="flex flex-wrap gap-2">
        {actions.map((action) => (
          <Button
            key={action}
            type="button"
            variant={action === "reject" || action === "cancel" ? "destructive" : "default"}
            disabled={mutation.isPending}
            onClick={() => handleClick(action)}
          >
            {activeAction === action ? <Loader2 className="animate-spin" /> : null}
            {ORDER_ACTION_LABELS[action]}
          </Button>
        ))}
      </div>

      {reasonAction ? (
        <ReasonDialog
          open={reasonAction !== null}
          title={REASON_DIALOG_CONFIG[reasonAction].title}
          confirmLabel={REASON_DIALOG_CONFIG[reasonAction].confirmLabel}
          pending={mutation.isPending}
          onConfirm={handleReasonConfirm}
          onCancel={() => setReasonAction(null)}
        />
      ) : null}
    </>
  );
}
