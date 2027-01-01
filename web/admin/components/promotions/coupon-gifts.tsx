"use client";

import { useQuery } from "@tanstack/react-query";
import { ErrorState } from "@/components/feedback/error-state";
import { AmountSetting } from "@/components/promotions/amount-setting";
import { GiftRuleCard } from "@/components/promotions/gift-rule-card";
import { StatTiles } from "@/components/promotions/stat-tiles";
import { COUPON_GIFTS_KEY, fetchCouponGifts, saveCouponBudget } from "@/lib/promotions/queries";
import { formatFcfa } from "@/lib/settings/presentation";

export function CouponGifts({ canManage }: { canManage: boolean }) {
  const { data, isError, refetch } = useQuery({ queryKey: COUPON_GIFTS_KEY, queryFn: fetchCouponGifts });
  if (isError) return <ErrorState onRetry={() => void refetch()} />;
  if (!data) return null;
  return (
    <section aria-label="Coupons given by Naddina" className="flex flex-col gap-3">
      <StatTiles
        tiles={[
          { label: "Left this month", value: formatFcfa(data.left) },
          { label: "Given this month", value: formatFcfa(data.committed) },
          { label: "Coupons given", value: String(data.couponsGiven) },
          { label: "Coupons used", value: `${data.couponsUsed} (${formatFcfa(data.amountUsed)})` },
        ]}
      />
      <div className="grid items-start gap-3 xl:grid-cols-3">
        <AmountSetting
          id="coupon-budget"
          title="Monthly coupon budget"
          description="What Naddina may give in coupons each month, campaigns included. When it is used up nobody receives a new one; coupons already given still work. An unused coupon returns to the budget when it expires."
          label="Budget per month (FCFA)"
          saved={data.monthlyBudget}
          refused={(amount) => amount === null}
          save={(amount) => saveCouponBudget(amount ?? 0)}
          queryKey={COUPON_GIFTS_KEY}
          canManage={canManage}
        />
        {data.rules.map((rule) => (
          <GiftRuleCard key={rule.reason} rule={rule} canManage={canManage} />
        ))}
      </div>
    </section>
  );
}
