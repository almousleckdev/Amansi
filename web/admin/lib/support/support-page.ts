import type { SupportRequest } from "./support-request";

export type SupportPage = { items: SupportRequest[]; page: number; size: number; total: number };
