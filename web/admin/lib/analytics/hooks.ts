"use client";

import { useQuery } from "@tanstack/react-query";
import { previousPeriod } from "./period-dates";
import { type Period } from "./period";
import {
  REPORT_REFETCH_INTERVAL_MS,
  fetchCommissions,
  fetchOverview,
  fetchPlatformSales,
} from "./queries";

export const REPORTS_KEY = ["reports"] as const;

export function useOverview(period: Period, enabled = true) {
  return useQuery({
    queryKey: [...REPORTS_KEY, "overview", period.from, period.to],
    queryFn: () => fetchOverview(period),
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
    enabled,
  });
}

export function useOverviewWithPrevious(period: Period, enabled = true) {
  return { current: useOverview(period, enabled), previous: useOverview(previousPeriod(period), enabled) };
}

export function usePlatformSales(period: Period, enabled = true) {
  return useQuery({
    queryKey: [...REPORTS_KEY, "sales", period.from, period.to],
    queryFn: () => fetchPlatformSales(period),
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
    enabled,
  });
}

export function usePlatformSalesWithPrevious(period: Period, enabled = true) {
  return { current: usePlatformSales(period, enabled), previous: usePlatformSales(previousPeriod(period), enabled) };
}

export function useCommissions(period: Period, enabled = true) {
  return useQuery({
    queryKey: [...REPORTS_KEY, "commissions", period.from, period.to],
    queryFn: () => fetchCommissions(period),
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
    enabled,
  });
}
