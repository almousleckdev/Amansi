"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { formatFranc } from "@/lib/analytics/format";
import { SUBSCRIPTIONS_KEY, recordSubscriptionPayment } from "@/lib/subscriptions/queries";
import type { Subscription } from "@/lib/subscriptions/subscription";
import { ApiError } from "@/types/api-error";

const MONTH_CHOICES = Array.from({ length: 12 }, (_, index) => index + 1);

type RecordPaymentDialogProps = {
  subscription: Subscription;
  onClose: () => void;
};

export function RecordPaymentDialog({ subscription, onClose }: RecordPaymentDialogProps) {
  const queryClient = useQueryClient();
  const [months, setMonths] = useState("1");
  const [reference, setReference] = useState("");
  const [requestId] = useState(() => crypto.randomUUID());
  const total = subscription.monthlyFee * Number(months);
  const willReactivate = subscription.suspendedForNonPayment;

  const mutation = useMutation({
    mutationFn: () => recordSubscriptionPayment(subscription.businessId, Number(months), reference.trim(), requestId),
    onSuccess: async () => {
      toast.success(willReactivate ? "Payment recorded. The restaurant is active again." : "Payment recorded.");
      await queryClient.invalidateQueries({ queryKey: SUBSCRIPTIONS_KEY });
      onClose();
    },
    onError: async (error) => {
      toast.error(error instanceof ApiError ? error.message : "Could not record the payment.");
      await queryClient.invalidateQueries({ queryKey: SUBSCRIPTIONS_KEY });
      if (error instanceof ApiError && error.code === "REQUEST_ALREADY_USED") onClose();
    },
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form
          onSubmit={(event) => {
            event.preventDefault();
            mutation.mutate();
          }}
          className="flex flex-col gap-4"
        >
          <DialogHeader>
            <DialogTitle>Record a payment</DialogTitle>
            <DialogDescription>
              {subscription.businessName} pays {formatFranc(subscription.monthlyFee)} a month. Record the money you received outside
              Naddina, for example by mobile money or bank transfer.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="payment-months">Months paid</Label>
            <Select value={months} onValueChange={setMonths}>
              <SelectTrigger id="payment-months" className="w-full">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                {MONTH_CHOICES.map((choice) => (
                  <SelectItem key={choice} value={String(choice)}>
                    {choice === 1 ? "1 month" : `${choice} months`}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
            <p className="text-sm font-medium">Amount received: {formatFranc(total)}</p>
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="payment-reference">Payment reference</Label>
            <Input
              id="payment-reference"
              value={reference}
              maxLength={120}
              onChange={(event) => setReference(event.target.value)}
              placeholder="Transaction number or receipt"
            />
          </div>

          {willReactivate ? (
            <p className="rounded-lg border border-attention/40 bg-attention-soft/50 p-3 text-sm">
              This restaurant was suspended for an unpaid subscription. Recording the payment makes it active again straight away.
            </p>
          ) : null}

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending || reference.trim() === ""}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Record payment
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
