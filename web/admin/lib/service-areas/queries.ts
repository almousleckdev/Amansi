import { clientFetch } from "@/lib/api/client";
import { SERVICE_AREAS_PAGE_SIZE } from "./presentation";
import type { LocationStatus } from "./location-status";
import type { ServiceAreaPage } from "./service-area-page";

export type ServiceAreaQuery = {
  status: LocationStatus | "ALL";
  minRadius: string;
  search: string;
  page: number;
};

export function serviceAreasPath({ status, minRadius, search, page }: ServiceAreaQuery): string {
  const params = new URLSearchParams({ page: String(page), size: String(SERVICE_AREAS_PAGE_SIZE) });
  if (status !== "ALL") params.set("status", status);
  if (minRadius !== "ALL") params.set("minRadiusMeters", minRadius);
  if (search.trim()) params.set("search", search.trim());
  return `/api/service-areas?${params.toString()}`;
}

export const fetchServiceAreas = (query: ServiceAreaQuery) => clientFetch<ServiceAreaPage>(serviceAreasPath(query));
