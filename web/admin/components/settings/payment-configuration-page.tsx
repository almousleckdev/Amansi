"use client";

import { useQuery } from "@tanstack/react-query";
import { CircleCheck, CircleX } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Skeleton } from "@/components/ui/skeleton";
import { DetailField, DetailSection } from "@/components/detail/detail-parts";
import { ErrorState } from "@/components/feedback/error-state";
import { PageHeader } from "@/components/layout/page-header";
import { clientFetch } from "@/lib/api/client";
import { PAYMENT_MODE_LABELS, paymentChecks } from "@/lib/settings/presentation";
import type { PaymentConfiguration } from "@/lib/settings/payment-configuration";
import { ApiError } from "@/types/api-error";

export function PaymentConfigurationPage() {
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["payment-configuration"],
    queryFn: () => clientFetch<PaymentConfiguration>("/api/settings/payment"),
  });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Payment configuration"
        description="Customers pay by card through Stripe. The keys live in the backend environment and are never shown here, only whether they are set."
      />

      {isLoading ? <Skeleton className="h-48 w-full rounded-2xl" /> : null}

      {isError ? (
        <ErrorState message={error instanceof ApiError ? error.message : undefined} onRetry={() => void refetch()} />
      ) : null}

      {data ? (
        <div className="grid max-w-3xl gap-4">
          <DetailSection title="Provider">
            <DetailField label="Provider" value={data.provider === "STRIPE" ? "Stripe" : data.provider} />
            <DetailField label="Currency" value={data.currency === "XOF" ? "FCFA (XOF)" : data.currency} />
            <div className="flex items-start justify-between gap-4 py-2 text-sm">
              <span className="text-muted-foreground">Mode</span>
              <Badge variant={data.mode === "LIVE" ? "destructive" : "secondary"}>{PAYMENT_MODE_LABELS[data.mode]}</Badge>
            </div>
          </DetailSection>

          <DetailSection title="Keys">
            <ul className="flex flex-col gap-2">
              {paymentChecks(data).map((check) => (
                <li key={check.label} className="flex items-start gap-2 text-sm">
                  {check.ok ? (
                    <CircleCheck className="mt-0.5 size-4 shrink-0 text-primary" aria-label="Set" />
                  ) : (
                    <CircleX className="mt-0.5 size-4 shrink-0 text-destructive" aria-label="Missing" />
                  )}
                  <span>
                    <span className="font-medium">{check.label}</span>
                    {check.ok ? null : <span className="block text-muted-foreground">{check.help}</span>}
                  </span>
                </li>
              ))}
            </ul>
          </DetailSection>

          <DetailSection title="Webhook">
            <DetailField label="Address Stripe calls" value={data.webhookPath} />
            <p className="mt-2 text-xs text-muted-foreground">
              In the Stripe dashboard, add this path on your public backend address as a webhook endpoint, and copy its signing secret to
              STRIPE_WEBHOOK_SECRET.
            </p>
          </DetailSection>
        </div>
      ) : null}
    </div>
  );
}
