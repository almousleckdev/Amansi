import type { LedgerTotals } from "./ledger-totals";
import type { VendorTransaction } from "./vendor-transaction";

export type VendorLedger = {
  currency: string;
  totals: LedgerTotals;
  items: VendorTransaction[];
  page: number;
  size: number;
  total: number;
};
