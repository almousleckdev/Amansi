"use client";

import { useQuery } from "@tanstack/react-query";
import { CATEGORIES_QUERY_KEY } from "@/components/categories/category-query-key";
import { PRODUCT_CATEGORIES_QUERY_KEY } from "@/components/product-categories/product-category-dialog";
import { clientFetch } from "@/lib/api/client";
import type { ManagedCategory } from "@/lib/categories/managed-category";
import type { ProductCategory } from "@/lib/product-categories/product-category";

export function useBusinessCategories(enabled: boolean) {
  return useQuery({
    queryKey: CATEGORIES_QUERY_KEY,
    queryFn: () => clientFetch<ManagedCategory[]>("/api/admin-categories"),
    enabled,
  });
}

export function useProductCategories(enabled: boolean) {
  return useQuery({
    queryKey: PRODUCT_CATEGORIES_QUERY_KEY,
    queryFn: () => clientFetch<ProductCategory[]>("/api/admin-product-categories"),
    enabled,
  });
}
