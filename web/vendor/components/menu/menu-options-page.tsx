"use client";

import { useMemo, useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { ChevronDown, Search, SlidersHorizontal } from "lucide-react";
import { cn } from "cn";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { PageHeader } from "@/components/layout/page-header";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { EmptyState } from "@/components/feedback/empty-state";
import { ErrorState } from "@/components/feedback/error-state";
import { OptionGroupsEditor } from "@/components/menu/option-groups-editor";
import { OptionsGuide } from "@/components/menu/options-guide";
import { ProductThumbnail } from "@/components/menu/product-thumbnail";
import { formatMoney } from "@/lib/menu/format";
import { PRODUCTS_KEY, fetchProducts } from "@/lib/menu/queries";
import type { Product } from "@/lib/menu/product";
import { ApiError } from "@/types/api-error";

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

  const counts = useMemo(() => {
    const all = products.data ?? [];
    const withChoices = all.filter((product) => product.optionGroups.length > 0).length;
    return { ALL: all.length, WITH: withChoices, WITHOUT: all.length - withChoices } as Record<Filter, number>;
  }, [products.data]);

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
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Options & add-ons" description="Let customers customise a product: a size, extras, a side or a spice level. Each product has its own choices." />

      <OptionsGuide />

      <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
        <div className="relative w-full sm:w-72">
          <Search className="pointer-events-none absolute top-1/2 left-2.5 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="Search products"
            aria-label="Search products"
            className="bg-card pl-8"
          />
        </div>
        <Select value={filter} onValueChange={(value) => setFilter(value as Filter)}>
          <SelectTrigger aria-label="Show products" className="w-full bg-card sm:w-60">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            {FILTERS.map((item) => (
              <SelectItem key={item.id} value={item.id}>
                <span className="flex w-full items-center justify-between gap-4">
                  <span>{item.label}</span>
                  <span className="text-xs text-muted-foreground tabular-nums">{counts[item.id]}</span>
                </span>
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>

      {products.isLoading ? (
        <div className="flex flex-col gap-2">
          <Skeleton className="h-16 w-full rounded-2xl" />
          <Skeleton className="h-16 w-full rounded-2xl" />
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
