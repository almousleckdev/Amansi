"use client";

import { useQuery } from "@tanstack/react-query";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Skeleton } from "@/components/ui/skeleton";
import { ReportError } from "@/components/analytics/report-state";
import { PayoutFigure } from "@/components/finance/payout-figure";
import { PayoutLocations } from "@/components/finance/payout-locations";
import { PayoutOrdersList } from "@/components/finance/payout-orders-list";
import { formatNumber } from "@/lib/analytics/format";
import { fetchPayoutDetail } from "@/lib/analytics/queries";

type PayoutDetailSheetProps = {
  businessId: string | null;
  onClose: () => void;
};

export function PayoutDetailSheet({ businessId, onClose }: PayoutDetailSheetProps) {
  const query = useQuery({
    queryKey: ["reports", "payout-detail", businessId],
    queryFn: () => fetchPayoutDetail(businessId as string),
    enabled: businessId !== null,
  });

  if (businessId === null) return null;
  const detail = query.data;

  return (
    <Sheet open onOpenChange={(open) => !open && onClose()}>
      <SheetContent className="w-full overflow-y-auto sm:max-w-2xl">
        <SheetHeader>
          <SheetTitle>{detail ? detail.balance.name : "Restaurant payout"}</SheetTitle>
          <SheetDescription>
            {detail
              ? `${formatNumber(detail.balance.orders)} orders kept. Delivery fees and Naddina's commission are not part of this balance.`
              : "Loading the balance."}
          </SheetDescription>
        </SheetHeader>

        <div className="flex flex-col gap-6 px-4 pb-6">
          {query.isLoading ? <Skeleton className="h-24 w-full rounded-xl" /> : null}
          {query.isError ? <ReportError error={query.error} onRetry={() => void query.refetch()} /> : null}

          {detail ? (
            <>
              <dl className="grid grid-cols-3 gap-3">
                <PayoutFigure label="Gross food sales" amount={detail.balance.grossFoodSales} />
                <PayoutFigure label="Refunded" amount={detail.balance.refundedFoodSales} />
                <PayoutFigure label="Awaiting payout" amount={detail.balance.awaitingPayout} emphasis />
              </dl>

              {detail.locations.length > 1 ? (
                <section className="flex flex-col gap-2">
                  <h3 className="text-sm font-medium">By location</h3>
                  <PayoutLocations locations={detail.locations} />
                </section>
              ) : null}

              <section className="flex flex-col gap-2">
                <h3 className="text-sm font-medium">Orders behind this balance</h3>
                <PayoutOrdersList businessId={businessId} />
              </section>
            </>
          ) : null}
        </div>
      </SheetContent>
    </Sheet>
  );
}
