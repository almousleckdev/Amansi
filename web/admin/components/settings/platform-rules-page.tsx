"use client";

import { useQuery } from "@tanstack/react-query";
import { Skeleton } from "@/components/ui/skeleton";
import { Table, TableBody, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { DetailField, DetailSection } from "@/components/detail/detail-parts";
import { ErrorState } from "@/components/feedback/error-state";
import { PageHeader } from "@/components/layout/page-header";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { deliveryFeeBands, formatFcfa, formatPercent } from "@/lib/settings/presentation";
import type { PricingRules } from "@/lib/settings/pricing-rules";
import type { SubscriptionPolicy } from "@/lib/settings/subscription-policy";
import { ApiError } from "@/types/api-error";

export function PlatformRulesPage() {
  const { can } = useAuth();
  const rules = useQuery({ queryKey: ["pricing-rules"], queryFn: () => clientFetch<PricingRules>("/api/settings/pricing") });
  const policy = useQuery({
    queryKey: ["subscription-policy"],
    queryFn: () => clientFetch<SubscriptionPolicy>("/api/subscriptions/policy"),
    enabled: can("SUBSCRIPTION_READ"),
  });

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader
        title="Platform rules"
        description="The rules the platform applies to every order and every restaurant. They are set by the Naddina team in the platform configuration, and every app and panel reads them from there."
      />

      {rules.isLoading ? <Skeleton className="h-48 w-full rounded-2xl" /> : null}

      {rules.isError ? (
        <ErrorState message={rules.error instanceof ApiError ? rules.error.message : undefined} onRetry={() => void rules.refetch()} />
      ) : null}

      {rules.data ? (
        <div className="grid max-w-4xl gap-4">
          <DetailSection title="Orders">
            <DetailField label="Minimum order" value={formatFcfa(rules.data.minimumOrder)} />
            <DetailField label="Naddina commission, added on top of the food" value={formatPercent(rules.data.commissionBasisPoints)} />
            <DetailField label="Restaurant receives" value="100 % of the food" />
            <DetailField label="Rider earns" value={rules.data.driverFee === 0 ? "The whole delivery fee" : formatFcfa(rules.data.driverFee)} />
          </DetailSection>

          <DetailSection title="Delivery fee by road distance">
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead>Distance</TableHead>
                  <TableHead>Fee</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {deliveryFeeBands(rules.data).map((band) => (
                  <TableRow key={band.range}>
                    <TableCell>{band.range}</TableCell>
                    <TableCell>{band.fee}</TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </DetailSection>

          {policy.data ? (
            <DetailSection title="Restaurant subscription">
              <DetailField label="Monthly fee" value={formatFcfa(policy.data.monthlyFee)} />
              <DetailField label="Grace period after the due date" value={`${policy.data.graceDays} days`} />
              <DetailField label="After the grace period" value="The restaurant is suspended automatically" />
            </DetailSection>
          ) : null}
        </div>
      ) : null}
    </div>
  );
}
