# Vendor Order Handling — Design

Status: **Draft for review, on branch `feat/vendor-orders` (stacked on `chore/shared-test-containers` -> `feat/payments` -> `feat/order-placement`, PRs #7, #6, #5).**

This is sub-project 6 of 7 in the Cart & Ordering slice (see
`docs/superpowers/specs/2026-09-25-storefront-reads-design.md`, "Context", for the decomposition).
It gives a restaurant's staff the orders paid for at their business and the actions to move them
forward. It is the first slice that ships backend and panel UI together. Notifications, Delivery &
Dispatch and the customer app build on it.

## Goal

A vendor staff member sees the orders that customers have **paid** at their business, and can accept
or reject a new order, start preparing an accepted one, mark a prepared one ready for pickup, and
cancel an accepted one before preparation starts. A rejected or vendor-cancelled paid order is
refunded in full. The customer sees the new status and the reason.

Success criteria:
- A vendor sees and acts only on orders of their own business; another business's orders are
  unreachable through every operation (404 identical to missing).
- A vendor never sees, lists or acts on an order that is still `PENDING_PAYMENT`.
- A vendor never sees anything personal about the customer: no name, phone, address or account id.
- Two staff members acting on the same order, or a vendor and the customer acting at the same time
  (accept against customer cancel), end with exactly one winner and a clear 409 for the other.
- Rejecting or cancelling a paid order results in a full refund with no manual step.
- Staff without `ORDER_UPDATE` can read but cannot change an order; staff without `ORDER_READ`
  cannot read.

## Decisions (confirmed by the Project Owner, 2026-09-26)

| # | Decision |
|---|---|
| 1 | Full vendor flow in this slice: list and read orders, accept, reject (required reason), start preparing, mark ready for pickup, and cancel an accepted order (required reason) before preparation starts. |
| 2 | The vendor sees **nothing personal** about the customer: the order reference, the items with their options and quantities, the subtotal the restaurant earns, the status and timestamps. No name, phone, address, delivery fee, commission, total or customer id. Drivers and chat handle contact. |
| 3 | A paid order refused or cancelled by the vendor is **refunded in full** (food, delivery fee and commission), as decided for payments. |
| 4 | Authority follows the confirmed tiered model: the customer cancels only before acceptance (`PENDING_PAYMENT` or `PLACED`); the vendor rejects or cancels only before `PREPARING` begins; Platform Admin powers arrive in a later slice. |
| 5 | Vendors find new orders by refreshing (the panel polls). There are no notifications yet. |

Decisions taken by the design (the Owner has seen and approved the design that contains them):
- `REJECTED` is its own status (as in `DOMAIN_MODEL.md` §9) and is refunded through the existing
  payment reconciler, which is widened to cover it.
- Order status changes are compare-and-set in SQL, exactly as in the payments slice.
- Access is business-level: the existing `ORDER_READ` and `ORDER_UPDATE` vendor permissions gate
  reads and changes. Staff scoped to specific Locations are not modelled yet (see Risks).
- The vendor list defaults to the paid statuses and can filter by status; a small counts call feeds
  the panel's badges.

## Non-goals

Notifications and live push, Delivery & Dispatch (`READY_FOR_PICKUP` is the hand-off point; nothing
picks the order up yet), the driver's `OUT_FOR_DELIVERY`/`DELIVERED` states, Platform Admin order
views and cancel/refund powers, earnings records and dashboards, preparation-time estimates, an
automatic response timeout for a vendor who never answers (open question, see Risks), Location-scoped
staff, order chat, printing, and every customer or driver screen.

## Model

### Order status after this slice (`cartordering`)

```
PENDING_PAYMENT
  -> PLACED            (payment confirmed; system)
  -> CANCELLED         (customer, or PAYMENT_EXPIRED)
PLACED
  -> ACCEPTED          (vendor)
  -> REJECTED          (vendor, reason required)
  -> CANCELLED         (customer)
ACCEPTED
  -> PREPARING         (vendor)
  -> CANCELLED         (vendor, reason required)
PREPARING
  -> READY_FOR_PICKUP  (vendor)
READY_FOR_PICKUP       (hand-off to Delivery & Dispatch, a later slice)
```
`REJECTED`, `CANCELLED` are terminal. Any other move is a domain error (409 through the API).

### Order aggregate changes

- `OrderStatus` gains `ACCEPTED`, `REJECTED`, `PREPARING`, `READY_FOR_PICKUP`.
- `CancelReason` gains `VENDOR_CANCELLED`.
- New nullable fields: `acceptedAt`, `preparingAt`, `readyAt`, `rejectedAt`, and `statusReason`
  (text, 1 to 200 characters, the vendor's reason for a rejection or vendor cancellation; shown to
  the customer).
- New transitions: `accept(now)`, `reject(now, reason)`, `startPreparing(now)`, `markReady(now)`,
  `cancelByVendor(now, reason)`. Each is allowed only from the source status in the diagram and
  throws `ConflictException` otherwise, leaving the aggregate unchanged. The existing customer
  `cancel(now, reason)` stays limited to `PENDING_PAYMENT` and `PLACED`.
- Reasons are trimmed, required (not blank) and at most 200 characters.

### Refund integration (`paymentscommission`)

The published `OrderPaymentQuery.cancelledAmong` (and the system repository query behind it) is
widened from `CANCELLED` to `CANCELLED` and `REJECTED`, so the existing reconciler refunds a
rejected order exactly as it refunds a cancelled one (full amount, idempotency key, retries). The
method is renamed to reflect its meaning (`closedWithoutFulfilmentAmong`). No other payments change.

## Persistence

Migration **`V42__vendor_order_handling.sql`** (`V41` is the refund-attempt migration; use the next
free number if it moved):

- `cartordering.orders`: add `accepted_at`, `preparing_at`, `ready_at`, `rejected_at` (timestamptz,
  nullable) and `status_reason text` (nullable).
- Index for the vendor list: `orders (business_id, status, paid_at desc)`.
- No RLS or grant change is needed: the existing tenant policy on `orders` already exposes a
  business's own rows to its tenant scope, and `amansi_app` already has `update`. The
  `PENDING_PAYMENT` exclusion is enforced in the vendor queries and in every transition's
  compare-and-set (`where status = <expected>`), not by RLS.

## Isolation

- The caller's business comes only from the tenant context of the vendor token
  (`TenantContext`), never from a path, query or body value.
- Vendor operations run in `@TenantScoped` transactions, so the tenant policy limits every read and
  write to the caller's business; a foreign order behaves exactly like a missing one (404).
- The vendor repository takes the order id **and** relies on the tenant scope; there is no
  cross-tenant path. Every status change is `update ... where id = ? and status = ?`.
- The vendor queries add `status <> 'PENDING_PAYMENT'` explicitly; requesting that status in a filter
  is a 400.
- The vendor response type has no customer, delivery, fee, commission or total fields, so they cannot
  leak; a test asserts the exact set of response fields.

## Concurrency

Each transition is a compare-and-set, so two staff accepting the same order, or a vendor accepting
while the customer cancels, have exactly one winner; the loser gets a 409 (`CONFLICT`) that says the
order changed. Tests race accept against accept, accept against customer cancel, and reject against
customer cancel.

## API

Base path `/api/v1/vendor/orders`. Vendor access token required (the `/api/v1/vendor/` prefix makes
`ActorTypeAuthenticationFilter` demand it). Reads need `ORDER_READ`, changes need `ORDER_UPDATE`,
enforced with `@RequiresVendorPermission` on the service like the menu services.

| Call | Behavior |
|---|---|
| `GET /` | Paged list of the business's paid orders. Query: `status` (comma-separated, any of `PLACED`, `ACCEPTED`, `PREPARING`, `READY_FOR_PICKUP`, `REJECTED`, `CANCELLED`; default all of them), `sort` (`newest` default, or `oldest`, by `paidAt`), `page`, `size` (default 20, max 50). `PENDING_PAYMENT` in the filter is 400. |
| `GET /counts` | `{ "PLACED": n, "ACCEPTED": n, ... }` for the business (paid statuses only). |
| `GET /{orderId}` | One order. |
| `POST /{orderId}/accept` | `PLACED -> ACCEPTED`. |
| `POST /{orderId}/reject` | Body `{ "reason": "..." }`. `PLACED -> REJECTED`. |
| `POST /{orderId}/prepare` | `ACCEPTED -> PREPARING`. |
| `POST /{orderId}/ready` | `PREPARING -> READY_FOR_PICKUP`. |
| `POST /{orderId}/cancel` | Body `{ "reason": "..." }`. `ACCEPTED -> CANCELLED` (vendor). |

Response fields for an order: `id`, `reference`, `status`, `statusReason`, `location {id, name}`,
`lines [{ productName, options [{name}], quantity, unitPrice, lineTotal }]`, `subtotal`
(`{amountMinorUnits, currency}`), and the timestamps `placedAt`, `paidAt`, `acceptedAt`,
`preparingAt`, `readyAt`, `rejectedAt`, `cancelledAt` (each nullable). No `customerId`, address,
delivery, commission or total. The list returns the same fields per order.

The **customer** order responses (`/api/v1/customer/orders`) gain the new status values, a nullable
`statusReason`, and the new timestamps; nothing else about them changes.

Errors use the existing normalized shape: 401 no or wrong token; 403 missing permission; 404 missing
or foreign order (identical); 400 blank/too long reason, unknown status filter or `PENDING_PAYMENT`
in the filter; 409 invalid transition or lost race.

## Vendor panel (`web/vendor`)

The three existing placeholder routes under `app/(dashboard)/orders/` become real, sharing one order
list component:

- **Active** (`/orders/active`): statuses `PLACED`, `ACCEPTED`, `PREPARING`, `READY_FOR_PICKUP`, with
  sub-tabs New (`PLACED`, oldest first), Preparing (`ACCEPTED`, `PREPARING`) and Ready
  (`READY_FOR_PICKUP`), each with a count badge from `/counts`.
- **History** (`/orders/history`): `REJECTED`, `CANCELLED`, newest first.
- **All** (`/orders/all`): every paid status with a status filter.
- The list refreshes about every 20 seconds and on window focus; there is a manual refresh button and
  an empty state ("Your new orders will appear here").
- An order opens in a side sheet (like the product form sheet): reference, timestamps, items with
  options and quantities, subtotal, and the action buttons valid for its status.
- Reject and cancel open a dialog with a required reason (1 to 200 characters); the others confirm
  inline. Buttons for actions are hidden or disabled for staff without `ORDER_UPDATE`, and a 409 is
  shown as "This order was just changed, refreshed" with an automatic refresh.
- The panel follows the existing conventions: httpOnly cookies, the server-side `apiFetch` and browser
  `clientFetch` layers, a `app/api/orders/[...path]` BFF route like the menu one, API errors
  normalized to `{status, detail, code, traceId}`, no comments in source, and the Next.js 16 docs in
  `web/vendor/node_modules/next/dist/docs/` read before writing framework code (see the app's
  `AGENTS.md`).
- The notifications bell keeps its empty state (no backend yet).

## Architecture

- `cartordering` gets: the domain changes above; `VendorOrderRepository` (port, tenant path,
  application pool) and its JDBC implementation with `findByIdForBusiness`, `list`, `counts` and
  `transition`; `VendorOrderTransactions` (`@Transactional @TenantScoped`) and `VendorOrderService`
  (`@RequiresVendorPermission`); `VendorOrderController` and vendor response records in
  `interfaces`. `RequiresVendorPermission` and `VendorPermission` come from the published
  `vendormanagement.application`/`domain` types already used by `catalog`.
- `paymentscommission` changes only in `OrderPaymentQuery.cancelledAmong` (renamed) and the system
  repository query behind it.
- Modulith verification must pass; `cartordering` gains no dependency on `paymentscommission`.

## Testing

In order of importance:

1. **State machine (no framework).** Every status x operation on `Order` (allowed/refused per the
   diagram, unchanged state after a refusal), reasons validated (blank, 200 and 201 characters,
   trimming).
2. **Isolation.** Vendor B cannot list, read or act on business A's orders (404 identical to
   missing); `PENDING_PAYMENT` orders are never listed, counted or actionable and a filter asking for
   them is 400; the response has exactly the allowed fields (no customer, delivery, fee, commission or
   total data).
3. **Concurrency.** Accept against accept, accept against customer cancel, reject against customer
   cancel: exactly one winner, the loser gets 409, the final state is consistent.
4. **Refunds.** Rejecting a paid order and cancelling an accepted one are refunded in full by the
   reconciler exactly once; a vendor transition never refunds an order that is still active.
5. **Permissions.** Staff with only `ORDER_READ` can read but not act (403); staff without
   `ORDER_READ` cannot read; the Owner, Manager and Staff role matrix from `VendorStaffRole`.
6. **Controller.** 401/403/404/409/400 shapes, list filters, paging, sorting, counts.
7. **Customer view.** The customer sees the new status and the reason, and still cannot cancel after
   acceptance (409).
8. **Panel.** Component tests (the existing Vitest setup) for the list, tabs and badges, the action
   buttons per status, the reason dialog validation, permission gating and the 409 handling; no test
   calls the real backend.
9. **Migration and modules.** V42 applies to a database with existing orders; `ModularityTests` passes.

## Documentation updates that ship with this work

- `DOMAIN_MODEL.md` §9: the vendor transitions, who may perform each, and that the vendor sees no
  personal customer data.
- `MULTI_TENANCY.md` §7: the Order row gains vendor-scoped access (visible rows limited to paid
  statuses in queries, response fields limited).
- `PRODUCT_REQUIREMENTS.md` §7: a decision row for vendor order handling; §8: the open question below.
- `VendorDashboard.md`: a pointer that the Orders section is implemented as described here.

## Risks and assumptions

- **Open question (not built): a vendor who never answers.** A paid order can stay `PLACED`
  indefinitely; the customer may cancel it (and is refunded) but nothing forces a response. A
  response timeout with automatic rejection and refund is not decided and is not built. It should be
  decided before production. Recorded as a new open question in `PRODUCT_REQUIREMENTS.md`.
- **Refund latency:** a refund starts within about one reconcile interval (default 10 seconds) of a
  rejection or cancellation, as for payments.
- **Polling, not push:** a new order can take up to the refresh interval (about 20 seconds) to appear
  until notifications exist.
- **Business-level access only:** staff scoped to specific Locations (`PRODUCT_REQUIREMENTS.md` §3)
  see all of the business's orders in this slice.
- **Assumption:** the vendor never needs the customer's name, phone or address; if operations show
  otherwise, that is a new decision and a new field, never a default.
- **Risk:** `READY_FOR_PICKUP` orders accumulate until dispatch exists; they are visible in the Ready
  tab but nothing moves them on.
