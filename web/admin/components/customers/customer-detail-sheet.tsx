"use client";

import { useQuery } from "@tanstack/react-query";
import { Badge } from "@/components/ui/badge";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { DetailField, DetailSection } from "@/components/detail/detail-parts";
import { ErrorState } from "@/components/feedback/error-state";
import { clientFetch } from "@/lib/api/client";
import { SIGN_IN_METHOD_LABELS } from "@/lib/customers/presentation";
import type { CustomerSummary } from "@/lib/customers/types";
import { ApiError } from "@/types/api";

export function CustomerDetailSheet({ customerId, onClose }: { customerId: string | null; onClose: () => void }) {
  const { data, isLoading, isError, error, refetch } = useQuery({
    queryKey: ["customer", customerId],
    queryFn: () => clientFetch<CustomerSummary>(`/api/customers/${customerId}`),
    enabled: customerId !== null,
  });

  return (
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
              <DetailSection title="Account">
                <DetailField label="Phone" value={data.phoneNumber} />
                <DetailField label="Phone verified" value={data.phoneVerified ? "Yes" : "No"} />
                <DetailField label="Password set" value={data.hasPassword ? "Yes" : "No"} />
                <DetailField label="Registered" value={new Date(data.registeredAt).toLocaleString()} />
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
  );
}
