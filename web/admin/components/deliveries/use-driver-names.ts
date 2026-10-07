"use client";

import { useQuery } from "@tanstack/react-query";
import { clientFetch } from "@/lib/api/client";
import type { DriverApplicationSummary } from "@/lib/drivers/driver-application-summary";

export function useDrivers() {
  const query = useQuery({
    queryKey: ["driver-applications"],
    queryFn: () => clientFetch<DriverApplicationSummary[]>("/api/drivers"),
    staleTime: 60_000,
  });
  const drivers = query.data ?? [];
  const names = new Map(drivers.map((driver) => [driver.id, driver.fullName ?? driver.phoneNumber]));
  return { drivers, nameOf: (id: string | null) => (id ? (names.get(id) ?? "Unknown rider") : null) };
}
