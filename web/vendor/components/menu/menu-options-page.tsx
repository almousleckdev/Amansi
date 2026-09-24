"use client";

import { useQuery } from "@tanstack/react-query";
import { SlidersHorizontal } from "lucide-react";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { formatMoney } from "@/lib/menu/format";
import { PRODUCTS_KEY, fetchProducts } from "@/lib/menu/queries";
import { ApiError } from "@/types/api";

export function MenuOptionsPage() {
  const products = useQuery({ queryKey: PRODUCTS_KEY, queryFn: fetchProducts });
  const withOptions = (products.data ?? []).filter((product) => product.optionGroups.length > 0);

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Options &amp; add-ons</h1>
        <p className="text-sm text-muted-foreground">
          An overview of the options attached to your products. To add or remove options, edit the product.
        </p>
      </div>

      {products.isLoading ? <Skeleton className="h-40 w-full" /> : null}

      {products.isError ? (
        <ErrorState
          message={products.error instanceof ApiError ? products.error.message : undefined}
          onRetry={() => void products.refetch()}
        />
      ) : null}

      {products.data && withOptions.length === 0 ? (
        <EmptyState icon={SlidersHorizontal} title="No options yet" description="Add option groups from a product's edit panel." />
      ) : null}

      <div className="flex flex-col gap-3">
        {withOptions.map((product) => (
          <section key={product.id} className="rounded-lg border p-4">
            <h2 className="font-medium">{product.name}</h2>
            <div className="mt-3 flex flex-col gap-3">
              {product.optionGroups.map((group) => (
                <div key={group.id}>
                  <p className="text-sm font-medium">
                    {group.name}{" "}
                    <span className="text-xs font-normal text-muted-foreground">
                      {group.required ? "Required" : "Optional"} · choose {group.minSelections}–{group.maxSelections}
                    </span>
                  </p>
                  <ul className="mt-1 text-sm text-muted-foreground">
                    {group.options.map((option) => (
                      <li key={option.id}>
                        {option.name}
                        {option.priceDelta.amountMinorUnits > 0 ? ` · + ${formatMoney(option.priceDelta)}` : ""}
                      </li>
                    ))}
                  </ul>
                </div>
              ))}
            </div>
          </section>
        ))}
      </div>
    </div>
  );
}
