import type { LedgerTotals } from "./ledger-totals";
import type { AdminTransaction } from "./admin-transaction";

export type AdminLedger = {
  currency: string;
  totals: LedgerTotals;
  items: AdminTransaction[];
  page: number;
  size: number;
  total: number;
};
