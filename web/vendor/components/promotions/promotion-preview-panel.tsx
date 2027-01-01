"use client";

import { useQuery } from "@tanstack/react-query";
import { useDebouncedValue } from "@/hooks/use-debounced-value";
import { promotionBody } from "@/lib/promotions/form";
import { formatFcfa } from "@/lib/promotions/presentation";
import type { PromotionForm } from "@/lib/promotions/promotion-form";
import { PROMOTION_PREVIEW_KEY, previewPromotion } from "@/lib/promotions/queries";
import { ApiError } from "@/types/api-error";

export function PromotionPreviewPanel({ form }: { form: PromotionForm }) {
  const asked = useDebouncedValue(form);
  const body = promotionBody(asked);
  const preview = useQuery({
    queryKey: [...PROMOTION_PREVIEW_KEY, body.kind, body.value, body.selection, body.itemIds],
    queryFn: () => previewPromotion(body),
    retry: false,
  });
  const example = preview.data?.example;
  const raised = preview.data?.recentlyRaisedDishes ?? [];

  if (preview.error instanceof ApiError) return <p className="text-sm text-destructive">{preview.error.message}</p>;
  if (!example && raised.length === 0) return null;
  return (
    <div className="flex flex-col gap-2 rounded-xl border bg-muted/40 p-3 text-sm">
      {example ? (
        <p>
          {asked.kind === "ONE_FREE" ? `2 × ${example.dishName}` : example.dishName} at {formatFcfa(example.price)}: the customer pays{" "}
          {formatFcfa(example.customerPays)}, you receive {formatFcfa(example.restaurantReceives)}.
        </p>
      ) : null}
      {raised.length > 0 ? (
        <p className="text-destructive">
          The price of these dishes was raised less than 7 days ago, so the promotion cannot be published yet: {raised.join(", ")}.
        </p>
      ) : null}
    </div>
  );
}
