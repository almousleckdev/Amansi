import type { AuditLogEntry } from "./audit-log-entry";

export type AuditLogPage = {
  entries: AuditLogEntry[];
  total: number;
  page: number;
  size: number;
};
