"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { ChevronDown, Search, SlidersHorizontal } from "lucide-react";
import { cn } from "cn";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { OptionGroupsEditor } from "@/components/menu/option-groups-editor";
import { OptionsGuide } from "@/components/menu/options-guide";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import { formatMoney } from "@/lib/menu/format";
import { PRODUCTS_KEY, fetchProducts } from "@/lib/menu/queries";
import type { Product } from "@/lib/menu/types";
import { ApiError } from "@/types/api";

type Filter = "ALL" | "WITH" | "WITHOUT";

const FILTERS: { id: Filter; label: string }[] = [
  { id: "ALL", label: "All products" },
  { id: "WITH", label: "With choices" },
  { id: "WITHOUT", label: "Without choices" },
];

function ProductOptionsCard({ product, defaultOpen }: { product: Product; defaultOpen: boolean }) {
  const [open, setOpen] = useState(defaultOpen);
  const count = product.optionGroups.length;
  return (
    <section className="rounded-lg border">
      <button
        type="button"
        aria-expanded={open}
        onClick={() => setOpen((value) => !value)}
        className="flex w-full items-center gap-3 p-3 text-left"
      >
        <ProductThumbnail url={product.images[0]?.url} className="size-12" />
        <div className="min-w-0 flex-1">
          <p className="truncate font-medium">{product.name}</p>
          <p className="text-xs text-muted-foreground">{formatMoney(product.basePrice)}</p>
        </div>
        <Badge variant={count > 0 ? "default" : "secondary"}>
          {count === 0 ? "No choices" : count === 1 ? "1 choice" : `${count} choices`}
        </Badge>
        <ChevronDown className={cn("size-4 shrink-0 text-muted-foreground transition-transform", open && "rotate-180")} />
      </button>
      {open ? (
        <div className="border-t p-3">
          <OptionGroupsEditor productId={product.id} groups={product.optionGroups} />
        </div>
      ) : null}
    </section>
  );
}

export function MenuOptionsPage() {
  const [search, setSearch] = useState("");
  const [filter, setFilter] = useState<Filter>("ALL");
  const products = useQuery({ queryKey: PRODUCTS_KEY, queryFn: fetchProducts });

  const visible = useMemo(() => {
    const term = search.trim().toLowerCase();
    return (products.data ?? []).filter((product) => {
      if (term !== "" && !product.name.toLowerCase().includes(term)) return false;
      if (filter === "WITH") return product.optionGroups.length > 0;
      if (filter === "WITHOUT") return product.optionGroups.length === 0;
      return true;
    });
  }, [products.data, search, filter]);

  return (
    <div className="flex flex-1 flex-col gap-4">
      <div>
        <h1 className="text-xl font-semibold tracking-tight">Options &amp; add-ons</h1>
        <p className="text-sm text-muted-foreground">
          Let customers customise a product: a size, extras, a side or a spice level. Each product has its own choices.
        </p>
      </div>

      <OptionsGuide />

      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="relative w-full sm:w-72">
          <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search products" className="pl-8" />
        </div>
        <div className="flex gap-1 rounded-lg border p-1" role="group" aria-label="Filter products">
          {FILTERS.map((item) => (
            <button
              key={item.id}
              type="button"
              aria-pressed={filter === item.id}
              onClick={() => setFilter(item.id)}
              className={cn(
                "rounded-md px-3 py-1 text-sm transition-colors",
                filter === item.id ? "bg-primary text-primary-foreground" : "text-muted-foreground hover:bg-muted",
              )}
            >
              {item.label}
            </button>
          ))}
        </div>
      </div>

      {products.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-16 w-full" />
          <Skeleton className="h-16 w-full" />
        </div>
      ) : null}

      {products.isError ? (
        <ErrorState
          message={products.error instanceof ApiError ? products.error.message : undefined}
          onRetry={() => void products.refetch()}
        />
      ) : null}

      {products.data && products.data.length === 0 ? (
        <EmptyState icon={SlidersHorizontal} title="No products yet" description="Create a product first, then add choices to it." />
      ) : null}

      {products.data && products.data.length > 0 && visible.length === 0 ? (
        <EmptyState icon={Search} title="No products found" description="Nothing matches your search or filter." />
      ) : null}

      <div className="flex flex-col gap-3">
        {visible.map((product) => (
          <ProductOptionsCard key={product.id} product={product} defaultOpen={visible.length === 1} />
        ))}
      </div>
    </div>
  );
}
