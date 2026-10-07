"use client";

import { useState } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { DetailField, DetailSection, RejectionReasonField, RejectionReasonNotice } from "@/components/detail/detail-parts";
import { ErrorState } from "@/components/feedback/error-state";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import {
  CUSTOMER_ACTIONS_BY_STATUS,
  CUSTOMER_ACTIONS_REQUIRING_REASON,
  CUSTOMER_ACTION_COPY,
  CUSTOMER_ACTION_PERMISSIONS,
  CUSTOMER_STATUS_LABELS,
  SIGN_IN_METHOD_LABELS,
} from "@/lib/customers/presentation";
import type { CustomerAction } from "@/lib/customers/customer-action";
import type { CustomerSummary } from "@/lib/customers/customer-summary";
import { ApiError } from "@/types/api-error";

const REASON_NOTICE_TITLES = { BLOCKED: "Reason for blocking", DELETED: "Reason for deletion" } as const;

export function CustomerDetailSheet({ customerId, onClose }: { customerId: string | null; onClose: () => void }) {
  const { can } = useAuth();
  const queryClient = useQueryClient();
  const [pendingAction, setPendingAction] = useState<CustomerAction | null>(null);
  const [reason, setReason] = useState("");

  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["customer", customerId],
    queryFn: () => clientFetch<CustomerSummary>(`/api/customers/${customerId}`),
    enabled: customerId !== null,
  });

  function closeConfirmation() {
    setPendingAction(null);
    setReason("");
  }

  const mutation = useMutation({
    mutationFn: (action: CustomerAction) =>
      clientFetch(
        `/api/customers/${customerId}/${action}`,
        CUSTOMER_ACTIONS_REQUIRING_REASON.has(action)
          ? { method: "POST", body: { reason: reason.trim() } }
          : { method: "POST" },
      ),
    onSuccess: async () => {
      toast.success("Customer updated.");
      closeConfirmation();
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["customers"] }),
        queryClient.invalidateQueries({ queryKey: ["customer", customerId] }),
      ]);
    },
    onError: (mutationError) => {
      toast.error(mutationError instanceof ApiError ? mutationError.message : "Could not update the customer.");
      closeConfirmation();
    },
  });

  const availableActions = data
    ? CUSTOMER_ACTIONS_BY_STATUS[data.status].filter((action) => can(CUSTOMER_ACTION_PERMISSIONS[action]))
    : [];
  const needsReason = pendingAction !== null && CUSTOMER_ACTIONS_REQUIRING_REASON.has(pendingAction);

  return (
    <>
      <Sheet open={customerId !== null} onOpenChange={(open) => !open && onClose()}>
        <SheetContent className="w-full overflow-y-auto sm:max-w-lg">
          <SheetHeader>
            <SheetTitle>{data?.phoneNumber ?? "Customer"}</SheetTitle>
            <SheetDescription>Customer account details</SheetDescription>
          </SheetHeader>

          <div className="flex flex-col gap-4 px-4 pb-6">
            {isLoading ? <Skeleton className="h-40 w-full" /> : null}

            {isError ? (
              <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
            ) : null}

            {data ? (
              <>
                <div className="flex items-center justify-between gap-3">
                  <Badge variant={data.status === "ACTIVE" ? "default" : "secondary"}>
                    {CUSTOMER_STATUS_LABELS[data.status]}
                  </Badge>
                  <div className="flex flex-wrap justify-end gap-2">
                    {availableActions.map((action) => (
                      <Button
                        key={action}
                        size="sm"
                        variant={CUSTOMER_ACTION_COPY[action].destructive ? "outline" : "default"}
                        onClick={() => setPendingAction(action)}
                      >
                        {CUSTOMER_ACTION_COPY[action].label}
                      </Button>
                    ))}
                  </div>
                </div>

                {data.status !== "ACTIVE" && data.statusReason ? (
                  <RejectionReasonNotice reason={data.statusReason} title={REASON_NOTICE_TITLES[data.status]} />
                ) : null}

                <DetailSection title="Account">
                  <DetailField label="Phone" value={data.phoneNumber} />
                  <DetailField label="Phone verified" value={data.phoneVerified ? "Yes" : "No"} />
                  <DetailField label="Password set" value={data.hasPassword ? "Yes" : "No"} />
                  <DetailField label="Registered" value={new Date(data.registeredAt).toLocaleString()} />
                  <DetailField
                    label="Status changed"
                    value={data.statusChangedAt ? new Date(data.statusChangedAt).toLocaleString() : null}
                  />
                </DetailSection>

                <DetailSection title="Sign-in methods">
                  <div className="flex flex-wrap gap-2">
                    {data.signInMethods.length === 0 ? (
                      <span className="text-sm text-muted-foreground">None linked</span>
                    ) : (
                      data.signInMethods.map((method) => (
                        <Badge key={method} variant="secondary">
                          {SIGN_IN_METHOD_LABELS[method]}
                        </Badge>
                      ))
                    )}
                  </div>
                </DetailSection>
              </>
            ) : null}
          </div>
        </SheetContent>
      </Sheet>

      <AlertDialog open={pendingAction !== null} onOpenChange={(open) => !open && closeConfirmation()}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>{pendingAction ? CUSTOMER_ACTION_COPY[pendingAction].title : ""}</AlertDialogTitle>
            <AlertDialogDescription>{pendingAction ? CUSTOMER_ACTION_COPY[pendingAction].description : ""}</AlertDialogDescription>
          </AlertDialogHeader>
          {needsReason ? (
            <RejectionReasonField
              id="customer-status-reason"
              label="Reason (visible to admins only)"
              value={reason}
              placeholder="e.g. Repeated fake orders reported by several vendors."
              onChange={setReason}
            />
          ) : null}
          <AlertDialogFooter>
            <AlertDialogCancel disabled={mutation.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={mutation.isPending || (needsReason && reason.trim().length === 0)}
              onClick={(event) => {
                event.preventDefault();
                if (pendingAction) mutation.mutate(pendingAction);
              }}
            >
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Confirm
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </>
  );
}
