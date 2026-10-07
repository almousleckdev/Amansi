"use client";

import { useQuery } from "@tanstack/react-query";
import { fetchCustomers, fetchEarnings, fetchSales, REPORT_REFETCH_INTERVAL_MS } from "./queries";
import { previousPeriod } from "./period-dates";
import { type Period } from "./period";

export const REPORTS_KEY = ["reports"] as const;

export function useSales(period: Period, enabled = true) {
  return useQuery({
    queryKey: [...REPORTS_KEY, "sales", period.from, period.to],
    queryFn: () => fetchSales(period),
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
    enabled,
  });
}

export function useSalesWithPrevious(period: Period, enabled = true) {
  return { current: useSales(period, enabled), previous: useSales(previousPeriod(period), enabled) };
}

export function useCustomers(period: Period, enabled = true) {
  return useQuery({
    queryKey: [...REPORTS_KEY, "customers", period.from, period.to],
    queryFn: () => fetchCustomers(period),
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
    enabled,
  });
}

export function useEarnings(period: Period) {
  return useQuery({
    queryKey: [...REPORTS_KEY, "earnings", period.from, period.to],
    queryFn: () => fetchEarnings(period),
    refetchInterval: REPORT_REFETCH_INTERVAL_MS,
  });
}
