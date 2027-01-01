"use client";

import { useQuery } from "@tanstack/react-query";
import { AmountSetting } from "@/components/promotions/amount-setting";
import { PROMOTION_SETTINGS_KEY, fetchPromotionSettings, savePromotionSettings } from "@/lib/promotions/queries";

export function LowPriceSetting({ canManage }: { canManage: boolean }) {
  const { data } = useQuery({ queryKey: PROMOTION_SETTINGS_KEY, queryFn: fetchPromotionSettings });
  if (!data) return null;
  return (
    <AmountSetting
      id="low-price"
      title="Low prices"
      description="Customers see a “Low prices” block with the dishes on offer at this price or less. Leave it empty to hide the block."
      label="Highest price (FCFA)"
      saved={data.lowPriceLimit}
      refused={(amount) => amount === 0}
      save={(lowPriceLimit) => savePromotionSettings({ lowPriceLimit })}
      queryKey={PROMOTION_SETTINGS_KEY}
      canManage={canManage}
    />
  );
}
