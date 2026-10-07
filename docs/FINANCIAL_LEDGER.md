# Financial Ledger, Order Allocation and Settlement — Design

Status: **design for Project Owner review. Nothing in this document is implemented.**
Source of the rules: the Project Owner's written answer of 2026-10-06, read together with the
governing documents (`DOMAIN_MODEL.md` §10, `PRODUCT_REQUIREMENTS.md` decisions 24, 33, 34, 44–46).
Defaults the Owner did not state are marked **[DEFAULT]** and listed in §12.

Goal: calculate and record, **per order and auditably**, what the customer paid, what the vendor,
Amansi and the driver are each owed, and when it becomes payable — in a way that lets a real payment
provider be plugged in later **without redesigning the financial domain**.

---

## 1. What exists today (facts from the code, 2026-10-06)

| Area | Today |
|---|---|
| Order snapshot | `cartordering.orders` holds `subtotal`, `delivery_fee`, `commission_minor_units` (the flat service fee), `driver_fee_minor_units`, `total`. The percentage commission column was dropped by `V53` |
| Payment | `paymentscommission.payment`: one per order, Stripe **test mode**, status `PENDING … CAPTURED … REFUNDED` |
| Driver money | `driver_earning` (one row per completed delivery, written when the delivery completes), `driver_payout_account`, `driver_withdrawal` (request → paid/rejected by an admin) |
| Vendor money | **No vendor earning or payout record.** The vendor/admin payout pages compute a *balance* on read: sum of subtotals of paid, not-cancelled orders, minus refunded. `PRODUCT_REQUIREMENTS` Q34: no payout rule exists |
| Platform money | Revenue is *derived at read time* from order columns (service fee + driver fee) |

There is no ledger. Balances are recomputed from order rows, which is exactly what
`DOMAIN_MODEL.md` §10 says not to do ("money owed to each party is recorded as its own concept and
never derived from another party's record at read time").

---

## 2. The fee model (resolved 2026-10-06)

> **Resolved.** The Project Owner confirmed the 15% commission model on 2026-10-06 (`DOMAIN_MODEL.md`
> §10): the restaurant keeps 100% of the food, Amansi earns 15% of the food charged to the customer on
> top, and the driver earns the whole delivery fee after `DELIVERED` (driver fee 0). Q1, Q3 and Q10
> below are answered accordingly; the versioned `FeePolicy` is kept so a future change is a new version,
> not a redesign. The subscription (10,000 XOF a month) is a separate platform revenue stream recorded in
> `vendormanagement.subscription_payment` and must be posted to the ledger as `SUBSCRIPTION_REVENUE`
> when the ledger is built. The text of this section below is the original analysis, kept as history.

### The conflict as it stood before the decision

The Owner's example (2026-10-06): food 10,000; **Amansi commission 15% = 1,500**; vendor earns 8,500;
delivery fee 500; **driver earns 500** after `DELIVERED`.

The documents currently record the opposite model, confirmed 2026-10-05 and implemented:

| | Owner example 2026-10-06 | Documents / code (2026-10-05) |
|---|---|---|
| Amansi earns | 15% of the food subtotal | a **flat 750 XOF service fee** (charged to the customer on top) **plus** a flat **150 XOF driver fee** |
| Vendor earns | food − 15% (8,500 of 10,000) | **100% of the food subtotal** (10,000) |
| Driver earns | the whole delivery fee (500) | delivery fee − 150 XOF driver fee |
| Customer pays | 10,500 (food + delivery) | 10,000 + delivery + 750 |

`DOMAIN_MODEL.md` says explicitly: *"The earlier 15% percentage of the menu subtotal and the
per-vendor CommissionRule are retired."* A rule that affects money must not be assumed, so this design
does **not** choose. Instead it makes the model a **versioned `FeePolicy`** that is *snapshotted onto
every order's allocation*. Whichever the Owner confirms (or a later change of mind) is a new policy
version with an effective date; historical orders keep the policy they were priced under. See Q1.

---

## 3. Principles

1. **Append-only double-entry ledger.** Money is never "updated"; it is moved by balanced entries. A
   mistake is corrected by a compensating transaction, never an edit.
2. **Per-order allocation snapshot, immutable.** At placement the engine computes who gets what and
   stores it. Everything else (ledger postings, reports, payouts) derives from the snapshot and the
   order's events, not from re-running pricing later.
3. **Integer minor units (XOF).** Every posting balances to the unit; rounding happens once, in the
   allocation, with a defined rule (half up), and the remainder always goes to a named account so
   nothing leaks.
4. **Idempotent postings.** Each business event has a deterministic idempotency key
   (`CAPTURE:<orderId>`, `DELIVER:<orderId>`, `REFUND:<paymentId>:<n>`); posting twice is a no-op.
5. **Provider-agnostic.** The ledger talks to money movement through one port (§8). Stripe, a mobile
   money provider or a manual bank transfer are implementations of that port.
6. **Nothing is paid out because an event happened; it becomes *payable*.** A payout is a separate,
   recorded, approved action (§7).
7. **Auditable.** Every ledger transaction has an actor (user, system job or provider event), a reason
   and the source order/payment; admins can trace any balance to its entries.

---

## 4. Order allocation (the snapshot)

`cartordering` (or a dedicated `paymentscommission.order_allocation`) stores one immutable row per
order, computed inside the placement transaction by `AllocationService` from the priced order (which
already contains discounts and their funding, see `PROMOTIONS_REFERRALS.md` §6):

| Field | Meaning |
|---|---|
| `foodSubtotal`, `deliveryFee`, `serviceFee` | gross amounts before discounts |
| `foodDiscount`, `deliveryDiscount`, `serviceDiscount` | applied discounts |
| `platformFundedDiscount`, `vendorFundedDiscount` | funding split of all discounts |
| `customerTotal` | what the customer pays |
| `feePolicyVersion`, `commissionModel` | `FLAT_SERVICE_FEE` or `PERCENTAGE_OF_FOOD`, plus its parameters copied in |
| `platformCommission` | Amansi's food-related revenue under the policy (0 under flat fee, 15% under percentage) |
| `platformServiceFee` | Amansi's service-fee revenue (750 flat today, 0 under the Owner's example) |
| `driverFee` | amount Amansi keeps from the delivery fee (150 today, 0 under the Owner's example) |
| `vendorEarning` | `foodSubtotal − vendorFundedDiscount − platformCommission` (Q10: commission base) |
| `driverEarning` | `deliveryFee − driverFee` (**based on the undiscounted delivery fee**; a free-delivery discount never reduces it) |
| `platformRevenue` | `platformCommission + platformServiceFee + driverFee − (platform-funded discounts as an expense, tracked separately)` |
| `computedAt` | |

**Invariant (checked in the domain and by a database check):**
`customerTotal + platformFundedDiscount = vendorEarning + driverEarning + platformCommission + platformServiceFee + driverFee`.
Both examples satisfy it:

| | Food | Delivery | Service | Platform disc. | Customer pays | Vendor | Driver | Amansi |
|---|---|---|---|---|---|---|---|---|
| Owner's example (15%) | 10,000 | 500 | 0 | 0 | 10,500 | 8,500 | 500 | 1,500 |
| Current flat model | 10,000 | 1,140 | 750 | 0 | 11,890 | 10,000 | 990 | 750 + 150 |
| Current model + 1,000 platform coupon | 10,000 | 1,140 | 750 | 1,000 | 10,890 | 10,000 | 990 | 900 − 1,000 expense |

---

## 5. Ledger

### 5.1 Chart of accounts

| Account | Type | Owner | Meaning |
|---|---|---|---|
| `PROVIDER_RECEIVABLE` | asset | provider | Money captured by the payment provider and owed to Amansi's settlement account |
| `VENDOR_PENDING` | liability | business | Vendor earnings recognised but **not yet payable** (order not delivered) |
| `VENDOR_PAYABLE` | liability | business | Vendor earnings payable now |
| `DRIVER_PENDING` | liability | driver | Driver earnings recognised, not yet payable |
| `DRIVER_PAYABLE` | liability | driver | Payable after `DELIVERED` — the Owner's rule |
| `PLATFORM_REVENUE` | revenue | platform | Commission, service fee and driver fee |
| `PLATFORM_PROMOTION_EXPENSE` | expense | platform | Discounts funded by Amansi |
| `SETTLEMENT_CLEARING` | asset/clearing | platform | Money sent out and awaiting provider confirmation |

(One `ledger_account` row per `(type, owner)`; vendor/driver accounts are created lazily.)

### 5.2 Transactions per event

*Capture* (customer paid `T`; `V` = vendor-funded discounts, `P` = platform-funded discounts):

```
Dr PROVIDER_RECEIVABLE            T
Dr PLATFORM_PROMOTION_EXPENSE     P
   Cr VENDOR_PENDING[business]    vendorEarning
   Cr DRIVER_PENDING[driver*]     driverEarning          (*driver unknown yet: held in DRIVER_PENDING[order])
   Cr PLATFORM_REVENUE            commission + serviceFee + driverFee
                                  → debits (T + P) always equal credits (invariant of §4)
```
*Delivered* (`DELIVER:<orderId>`): `Dr DRIVER_PENDING / Cr DRIVER_PAYABLE[driver]` for `driverEarning`, and
`Dr VENDOR_PENDING / Cr VENDOR_PAYABLE` for `vendorEarning` **[DEFAULT: vendor earning also becomes
payable at `DELIVERED`, Q2]**. The existing `driver_earning` row becomes a **projection** of this
posting (same amount, same moment), so the driver app keeps working unchanged.

*Refund before delivery* (refund of what the customer actually paid): the exact reverse of Capture
(`Cr PROVIDER_RECEIVABLE T`, reverse every credit, `Cr PLATFORM_PROMOTION_EXPENSE P`). An order is
refunded in full today; partial refunds are out of scope (PRQ-6). A refund after `DELIVERED` is an
**adjustment** (§5.4), never automatic.

*Settlement* — see §7.

### 5.3 Tables (schema `paymentscommission`, new migrations)

```
ledger_account (id, type, owner_type ('PLATFORM'|'BUSINESS'|'DRIVER'|'PROVIDER'|'ORDER'), owner_id,
                currency, created_at, unique (type, owner_type, owner_id))

ledger_transaction (id, kind, order_id, payment_id, settlement_line_id, idempotency_key unique,
                    reason, actor_type ('USER'|'SYSTEM'|'PROVIDER'), actor_id, occurred_at, created_at)

ledger_entry (id, transaction_id, account_id, direction ('DEBIT'|'CREDIT'), amount_minor_units > 0,
              business_id  -- set on vendor-account entries, drives RLS for vendor reads
              )

order_allocation (order_id primary key, ... all fields of §4 ..., check (invariant))
```
Database guarantees: a **deferred constraint trigger** rejects a transaction whose debits ≠ credits;
`ledger_*` tables have `INSERT` and `SELECT` grants only (no `UPDATE`/`DELETE`) for the app role and
a trigger that raises on any update/delete as defence in depth. Vendor reads of their own accounts go
through a view filtered by RLS on `business_id` (explicit `business_id`, per `MULTI_TENANCY.md`);
platform reads use the admin pool.

### 5.4 Adjustments

A manual correction (a dispute, a mistaken fee, a post-delivery refund) is an `ADJUSTMENT` transaction
with a mandatory reason, created by an admin with `ADJUSTMENT_CREATE`, shown in the audit log, and
**[DEFAULT: needs a second admin's approval above a configurable amount]** (Q11).

---

## 6. Services

| Service | Responsibility |
|---|---|
| `FeePolicyService` | Versioned policy (commission model + parameters), effective dates, admin-editable under a new `FEE_POLICY_MANAGE` permission; the only source of fee parameters |
| `AllocationService` | Pure calculation of §4 from a priced order; unit-tested exhaustively |
| `LedgerService` | The only writer of ledger rows; `post(transaction)` validates balance and idempotency |
| `OrderFinanceListener` | Reacts to `PaymentCaptured`, `OrderDelivered`, `PaymentRefunded` and posts §5.2 |
| `SettlementService` | Builds batches, approves them, records payment (§7) |
| `PayoutProvider` (port) | `transfer(payee, amount, idempotencyKey) → ProviderTransferResult`; adapters: `ManualPayoutProvider` (now), `StripeConnectPayoutProvider` / mobile-money adapters (later) |
| `ReconciliationJob` | Daily: for each order check allocation invariant, ledger balance and payment state; flag mismatches to Platform Admin |
| `FinanceQueryService` | Read models for vendor earnings/payout pages, admin payout drill-down, platform revenue and promotion-expense reports |

Module boundaries: ledger and settlement live in `paymentscommission`; `cartordering` publishes order
events and stores the order snapshot; `promotions` is read through `PricedOrder`. Nothing reaches
into another module's tables.

---

## 7. Settlement (payouts) — record first, automate later

The Owner asked **not** to assume a payment provider or implement automatic transfers yet, and
not to hold vendor money as a manual balance by default. This design therefore separates:

- **Obligation** — the ledger (§5): what each payee is owed and what is already payable.
- **Settlement** — a recorded decision to pay: `SettlementBatch (id, payeeType, periodFrom, periodTo, status DRAFT → APPROVED → PAID | FAILED | CANCELLED, createdBy, approvedBy)` with
  `SettlementLine (id, batchId, payeeId, amount, orderIds snapshot, providerTransferId, status, externalReference, paidAt, failureReason)`.
- **Transfer** — executing a line through `PayoutProvider`. With `ManualPayoutProvider`, an admin
  sends the money outside Amansi (mobile money, bank) and records the **reference**; the line becomes
  `PAID`. With a future provider the same call runs automatically with the line id as the idempotency key.

Posting: line `APPROVED` → `Dr VENDOR_PAYABLE / Cr SETTLEMENT_CLEARING`; line `PAID` →
`Dr SETTLEMENT_CLEARING / Cr PROVIDER_RECEIVABLE` (cash left); line `FAILED` → reversal. A payee's
balance can never go negative from a payout (checked under a row lock, so two batches cannot spend the
same money).

The existing driver withdrawals (`driver_withdrawal`) stay as the **payee-initiated request** and become
a settlement line of type `WITHDRAWAL` when approved, so driver and vendor payouts share one mechanism.

Vendor pages: *Earnings* and *Payouts* read `VENDOR_PENDING`, `VENDOR_PAYABLE` and settlement lines
(replacing today's "balance computed from orders"). The message "Payouts are not active yet" disappears
only when settlement is enabled by configuration; until then vendors see pending/payable amounts and
the history of recorded payments.

Admin: `/finance/payouts` keeps its drill-down; it reads the ledger. A new settlement screen creates
batches by period, approves them (permission `SETTLEMENT_APPROVE`, separate from creating) and records
payment references. Cadence, minimums and holdback are configuration (Q6).

---

## 8. Provider integration later (what stays stable)

Stable (never changes when a provider is chosen): `order_allocation`, the chart of accounts, event
postings, settlement tables, vendor/admin read models, reconciliation.
Changes: a `PayoutProvider` adapter, provider webhooks mapped to the existing events
(`PaymentCaptured`, `PaymentRefunded`, `TransferPaid`, `TransferFailed`), and — if the provider does
split-payment/marketplace routing — the Capture posting can credit `VENDOR_PAYABLE` directly while
still using the same accounts. `payment.provider` already stores the provider identifier opaquely.

---

## 9. Authorization

New admin permissions: `LEDGER_READ`, `FEE_POLICY_MANAGE`, `SETTLEMENT_CREATE`, `SETTLEMENT_APPROVE`,
`SETTLEMENT_RECORD_PAYMENT`, `ADJUSTMENT_CREATE`, `ADJUSTMENT_APPROVE`, plus the existing `FINANCE_READ`,
`PAYOUT_READ`, `PAYOUT_MANAGE`. Vendors read only their own earnings and settlements (`FINANCE_READ`
for Owner/Manager, as today). Drivers read only their own earnings. Creation and approval of a
settlement are different permissions (four-eyes). Every write is audited.

---

## 10. Migration from today's data

1. Add the new tables and the `order_allocation` writer (new orders only).
2. **Backfill**: for every historical paid order build its allocation from the order columns (flat
   model, `feePolicyVersion = 1`) and replay Capture/Delivered/Refund postings in time order, with
   the real idempotency keys.
3. Reconcile: ledger totals equal today's computed balances (vendor `grossFoodSales − refunded`,
   `driver_earning` sums); the reconciliation job reports any difference; only then switch the read
   models to the ledger. Old endpoints keep their shape.
4. Never edit applied migrations; backfill is an application job with a dry-run mode.

---

## 11. Delivery plan and tests

1. `FeePolicy`, `AllocationService` (pure), exhaustive table-driven tests including both fee models,
   all funding types, free delivery, rounding and the invariant (property tests).
2. Ledger tables, `LedgerService`, balance trigger, append-only grants; concurrency/idempotency tests.
3. Event postings; the driver earning becomes a projection; regression tests on the driver app endpoints.
4. Backfill job and reconciliation; vendor/admin read models switched.
5. Settlement (manual provider), admin screens, vendor earnings/payout pages.
6. Provider adapter when the provider is chosen.

Highest test rigor applies (CLAUDE.md): money, order-state transitions, tenant isolation.

---

## 12. Open questions for the Project Owner

| # | Question | Default used in this design |
|---|---|---|
| Q1 | Fee model: **flat 750 XOF service fee + 150 XOF driver fee** (documented, implemented) or **15% commission** (your 2026-10-06 example)? Or both? | Not chosen; the policy is versioned and snapshotted. Current code stays on the flat model until you decide |
| Q2 | When does the vendor's earning become **payable**: at payment capture, or at `DELIVERED` like the driver? | `DELIVERED` |
| Q3 | Driver pay: the full delivery fee (your example) or delivery fee − 150 XOF (documented)? | Follows the fee policy chosen in Q1 |
| Q4 | Provider and custody (marketplace split payments, who is merchant of record) | Not assumed; `ManualPayoutProvider` only |
| Q5 | Refund **after** `DELIVERED` (dispute/quality): who can issue it, and does it come from the vendor's payable? | Adjustment with admin approval; vendor side only if an admin chooses |
| Q6 | Settlement cadence (weekly? on request?), minimum payout, holdback period, who pays provider fees | Configuration, none set |
| Q7 | Currency and rounding rule for percentages | XOF, half up once per amount |
| Q8 | Can a vendor see Amansi's commission/service-fee line per order? | Yes, vendor sees their own breakdown only |
| Q9 | Negative balances (vendor-funded discounts or adjustments exceeding what is owed) | Never allowed by payout; carried as a debt that reduces the next settlement |
| Q10 | Commission base under a percentage model: food **before** discounts, or after vendor-funded discounts? | After vendor-funded discounts |
| Q11 | Second-admin approval threshold for adjustments | Configurable, none set |
