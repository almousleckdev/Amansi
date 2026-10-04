"use client";

import { RespondActions, type ActionSpec } from "@/components/actions/respond-actions";
import { useAuth } from "@/components/providers/auth-provider";
import { runOrderAction } from "@/lib/orders/actions";
import { ORDERS_KEY } from "@/lib/orders/queries";
import { ORDER_ACTION_LABELS, actionRequiresReason, availableActions } from "@/lib/orders/status";
import type { OrderAction, VendorOrder } from "@/lib/orders/types";

const SUCCESS_MESSAGES: Record<OrderAction, string> = {
  accept: "Order accepted.",
  reject: "Order rejected.",
  prepare: "Order marked as preparing.",
  ready: "Order marked as ready.",
  cancel: "Order cancelled.",
};

const REASON_DIALOGS: Partial<Record<OrderAction, { title: string; confirmLabel: string }>> = {
  reject: { title: "Reject this order", confirmLabel: "Reject order" },
  cancel: { title: "Cancel this order", confirmLabel: "Confirm cancellation" },
};

function specOf(action: OrderAction): ActionSpec<OrderAction> {
  return {
    action,
    label: ORDER_ACTION_LABELS[action],
    destructive: actionRequiresReason(action),
    reasonDialog: REASON_DIALOGS[action],
  };
}

type OrderActionsProps = {
  order: VendorOrder;
  onDone: () => void;
};

export function OrderActions({ order, onDone }: OrderActionsProps) {
  return (
    <RespondActions
      specs={availableActions(order.status).map(specOf)}
      run={(action, reason) => runOrderAction(order.id, action, reason)}
      successMessages={SUCCESS_MESSAGES}
      queryKey={ORDERS_KEY}
      canUpdate={useAuth().can("ORDER_UPDATE")}
      readOnlyMessage="You can view orders but not change them."
      changedMessage="This order was just changed, refreshed."
      failureMessage="Could not update the order."
      onDone={onDone}
    />
  );
}
