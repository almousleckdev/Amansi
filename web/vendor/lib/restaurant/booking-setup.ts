import { clientFetch } from "@/lib/api/client";
import type { BookingSettings } from "./booking-settings";
import type { DiningTable } from "./dining-table";
import type { DiningTableDetails } from "./dining-table-details";
import type { FirstTables } from "./first-tables";

const settingsPath = (locationId: string) => `/api/restaurant/locations/${locationId}/booking-settings`;
const tablesPath = (locationId: string) => `/api/restaurant/locations/${locationId}/tables`;

export const bookingSettingsKey = (locationId: string) => ["restaurant", "booking-settings", locationId] as const;
export const diningTablesKey = (locationId: string) => ["restaurant", "tables", locationId] as const;

export const fetchBookingSettings = (locationId: string) => clientFetch<BookingSettings>(settingsPath(locationId));
export const fetchDiningTables = (locationId: string) => clientFetch<DiningTable[]>(tablesPath(locationId));

export const saveBookingSettings = (locationId: string, settings: BookingSettings) =>
  clientFetch<BookingSettings>(settingsPath(locationId), { method: "PUT", body: settings });

export const startTables = (locationId: string, tables: FirstTables) =>
  clientFetch<DiningTable[]>(`${tablesPath(locationId)}/start`, { method: "POST", body: tables });

export const saveTable = (locationId: string, tableId: string | null, details: DiningTableDetails) =>
  tableId === null
    ? clientFetch<DiningTable>(tablesPath(locationId), { method: "POST", body: details })
    : clientFetch<DiningTable>(`${tablesPath(locationId)}/${tableId}`, { method: "PUT", body: details });

export const bringTableBack = (locationId: string, tableId: string) =>
  clientFetch<DiningTable>(`${tablesPath(locationId)}/${tableId}/switch-on`, { method: "POST" });

export const stopUsingTable = (locationId: string, tableId: string) =>
  clientFetch<DiningTable>(`${tablesPath(locationId)}/${tableId}/switch-off`, { method: "POST" });
