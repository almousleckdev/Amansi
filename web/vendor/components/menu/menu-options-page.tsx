"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { Search, SlidersHorizontal } from "lucide-react";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { OptionGroupsEditor } from "@/components/menu/option-groups-editor";
import { PRODUCTS_KEY, fetchProducts } from "@/lib/menu/queries";
import { ApiError } from "@/types/api";

export function MenuOptionsPage() {
  const [search, setSearch] = useState("");
  const products = useQuery({ queryKey: PRODUCTS_KEY, queryFn: fetchProducts });

  const visible = useMemo(() => {
    const term = search.trim().toLowerCase();
    return (products.data ?? []).filter((product) => term === "" || product.name.toLowerCase().includes(term));
  }, [products.data, search]);

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Options &amp; add-ons</h1>
        <p className="text-sm text-muted-foreground">
          Let customers customise a product: sizes, extras, sides or spice level. Options belong to a product, so choose the
          product below and add, edit or remove its option groups.
        </p>
      </div>

      <div className="relative w-full sm:w-72">
        <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
        <Input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search products" className="pl-8" />
      </div>

      {products.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-24 w-full" />
          <Skeleton className="h-24 w-full" />
        </div>
      ) : null}

      {products.isError ? (
        <ErrorState
          message={products.error instanceof ApiError ? products.error.message : undefined}
          onRetry={() => void products.refetch()}
        />
      ) : null}

      {products.data && products.data.length === 0 ? (
        <EmptyState icon={SlidersHorizontal} title="No products yet" description="Create a product first, then add options to it." />
      ) : null}

      {products.data && products.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={Search} title="No products found" description="Nothing matches your search." />
      ) : null}

      <div className="flex flex-col gap-4">
        {visible.map((product) => (
          <section key={product.id} className="rounded-lg border p-4">
            <h2 className="mb-3 font-medium">{product.name}</h2>
            <OptionGroupsEditor productId={product.id} groups={product.optionGroups} />
          </section>
        ))}
      </div>
    </div>
  );
}
