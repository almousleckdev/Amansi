# Payments (Stripe Test Mode) — Design

Status: **Draft for review, on branch `feat/payments` (stacked on `feat/order-placement`, PR #5).**

This is sub-project 5 of 7 in the Cart & Ordering slice (see
`docs/superpowers/specs/2026-09-25-storefront-reads-design.md`, "Context", for the decomposition).
It adds paying for an order. Vendor order handling (sub-project 6) and Delivery & Dispatch build on
it: a vendor only ever sees a **paid** order, and a driver is only ever offered a paid order.

## Goal

A customer pays for a placed order through Stripe (Test Mode). Only a paid order becomes visible to
the vendor. If a paid order is later cancelled, the customer is refunded in full. The money logic
sits behind a provider-neutral port so Orange Money and Moov Money can be added later as new
adapters without changing the domain.

Success criteria:
- An order is never treated as paid because a client said so. Only a verified Stripe webhook marks a
  payment as captured.
- A payment is captured at most once per order, and a refund is issued at most once per payment,
  even with duplicate or out-of-order webhooks and concurrent requests.
- A customer cannot read or pay for another customer's order or payment.
- An order that is not paid within the window is cancelled and can no longer be paid; a payment that
  arrives after that is refunded automatically, never silently kept.
- The Stripe secret key, the webhook secret and card details never appear in logs, errors or
  responses. Amansi never sees or stores card data.

## Decisions (confirmed by the Project Owner, 2026-09-26)

| # | Decision |
|---|---|
| 1 | The customer pays with a **Stripe PaymentIntent**. The backend creates it and returns its client secret; Stripe's signed **webhook** confirms payment. No hosted checkout page. Works for any future client (Flutter payment sheet or web). |
| 2 | Money is **charged immediately** when the customer pays (no authorise-then-capture hold). If a paid order is rejected or cancelled, a real **refund** is issued. This matches how Orange Money and Moov Money are expected to behave (immediate debit, no hold). |
| 3 | A vendor never sees an unpaid order and no driver is ever offered one (Owner, in discussion). |
| 4 | A refund after a vendor rejection or cancellation is for the **full amount**: food, delivery fee and commission (recommendation accepted by the Owner). Partial refunds and time windows stay open (`PRQ-6`). |

Decisions taken by the design (the Owner has seen and approved the design that contains them):
- A new order status `PENDING_PAYMENT` sits before `PLACED`. From now on `PLACED` means **paid and
  waiting for the vendor**.
- Unpaid orders expire after a configurable window (default 15 minutes) and are cancelled with the
  reason `PAYMENT_EXPIRED`.
- One `Payment` per order (one Stripe PaymentIntent per order). A failed card attempt keeps the same
  PaymentIntent open for the customer to retry until the order expires.
- Modules never depend on each other in both directions: `paymentscommission` depends on
  `cartordering`, never the reverse.

## Non-goals

Payouts, vendor earnings records and dashboards, driver earnings, `CommissionRule` per vendor (the
rate stays the single platform setting from order placement), promotions, partial refunds and
refund percentages (`PRQ-6`), Orange Money and Moov Money adapters, production custody (`PRQ-1`),
saved cards, wallets, disputes and chargebacks, receipts and notifications, vendor order actions
(sub-project 6, which will emit the same cancel event this slice defines), and every client screen
(Flutter payment sheet included).

## Assumptions to verify before the plan starts

- **Stripe supports `XOF`** (zero-decimal, so the order total in whole XOF is the Stripe `amount`
  unchanged). This was **not confirmed**: Stripe's currency page could not be read in full. The
  Owner (or the first plan task) must confirm it with one Stripe CLI call in test mode, for example
  `stripe payment_intents create --amount=1000 --currency=xof`. If Stripe rejects `XOF`, this spec
  must be revisited before any code is written, because every amount in the system is XOF.
- `backend/pom.xml` currently carries an uncommitted `com.stripe:stripe-java:33.5.0-beta.1`
  dependency (added by the Owner). A **beta** SDK is not appropriate for money code: the plan's
  first task replaces it with the latest stable release and commits the dependency.
- The secrets `STRIPE_SECRET_KEY` and `STRIPE_WEBHOOK_SECRET` already exist in `backend/.env`
  (values not read by this design). The application loads them through `spring.config.import`
  like the other settings.

## Model

### Order changes (`cartordering`)

- New status `PENDING_PAYMENT`. State machine after this slice:
  `PENDING_PAYMENT → PLACED` (paid), `PENDING_PAYMENT → CANCELLED`, `PLACED → CANCELLED`
  (customer, before vendor acceptance). The vendor states (`ACCEPTED` and later) arrive in
  sub-project 6.
- `Order.place` now creates the order as `PENDING_PAYMENT` (the cart is still converted at that
  moment, exactly as built). A customer whose payment expires or who cancels starts a new cart;
  the cart is not restored (accepted consequence, see Risks).
- New method `markPaid(now)`: only from `PENDING_PAYMENT`, sets `PLACED`, records `paidAt`.
- `cancel(now, reason)`: allowed from `PENDING_PAYMENT` and `PLACED`. New column `cancel_reason`
  (`CUSTOMER_REQUEST`, `PAYMENT_EXPIRED`; the vendor slice adds its own).
- The customer's existing cancel endpoint keeps working for both states.
- **Status changes are compare-and-set in the database** (`update … where id = ? and status = ?`),
  so a payment landing while the customer cancels, or two webhooks racing, has exactly one winner.
  The loser is told which state the order is now in.

### Published from `cartordering` (used by `paymentscommission`)

- `OrderPaymentQuery.findPayable(customerId, orderId): Optional<PayableOrder>` — the order's id,
  business id, customer id, total and status; empty for a missing or foreign order (identical).
- `OrderPaymentService.markPaid(orderId): MarkPaidResult` — `PLACED` (done), `ALREADY_PLACED`
  (idempotent repeat) or `NOT_PAYABLE` (order is cancelled or expired). Compare-and-set, no lock on
  the payment side.
- Event `OrderCancelled(orderId, reason, occurredAt)`, published in the same transaction as every
  cancellation (customer cancel, expiry; the vendor slice later). Carries no amounts and no address.

### `Payment` (new, `paymentscommission`)

| Field | Rule |
|---|---|
| `id` | UUID |
| `orderId` | UUID, unique: one payment per order |
| `customerId`, `businessId` | copied from the order at creation (`business_id` makes it tenant-owned) |
| `amount` | `Money` in XOF, copied from the order total; never taken from a client |
| `status` | `PENDING`, `CAPTURED`, `FAILED`, `REFUND_PENDING`, `REFUNDED`, `REFUND_FAILED` |
| `provider` | `STRIPE` (opaque to the domain) |
| `providerReference` | the PaymentIntent id |
| `refundReference` | the provider's refund id, once a refund exists |
| `capturedAt`, `refundedAt`, `createdAt`, `updatedAt` | from the injected `Clock` |

Transitions: `PENDING → CAPTURED`, `PENDING → FAILED` (PaymentIntent cancelled), `CAPTURED →
REFUND_PENDING → REFUNDED | REFUND_FAILED`, and `REFUND_FAILED → REFUND_PENDING` (retry). Any other
transition is a domain error. `DOMAIN_MODEL.md` §10 lists four statuses; this adds the two refund
statuses (updated with this slice).

### Provider port

`PaymentProvider` (in the `paymentscommission` domain): `createPayment(amount, orderReference,
idempotencyKey): ProviderPayment` (reference and client secret), `cancelPayment(reference)`,
`refund(reference, amount, idempotencyKey): ProviderRefund`, and webhook verification that returns
a provider-neutral `PaymentEvent` (`PAYMENT_SUCCEEDED`, `PAYMENT_FAILED`, `PAYMENT_CANCELLED`,
`REFUND_SUCCEEDED`, `REFUND_FAILED`, carrying provider event id, payment reference, amount,
currency). The Stripe adapter (`infrastructure`) is the only class that imports the Stripe SDK. A
fake provider is used by every domain and application test.

## Flow

1. **Place order** (existing endpoint): the order is created `PENDING_PAYMENT`.
2. **Start payment:** `POST /api/v1/customer/orders/{orderId}/payment`. The caller comes only from
   the token. `OrderPaymentQuery` must return a payable order (`PENDING_PAYMENT`, the caller's);
   otherwise 404 (missing or foreign, identical) or 409 (not payable). The service creates the
   `Payment` and the PaymentIntent for the **order's total** with the idempotency key
   `payment-<orderId>`, and returns `{paymentId, status, amount, currency, clientSecret}`. Calling it
   again returns the same payment and client secret (no second PaymentIntent).
3. The client confirms the payment with Stripe (a later slice builds the screens; until then test
   with a Stripe test card or the Stripe CLI).
4. **Webhook** `POST /api/v1/payments/webhooks/stripe`: see below. On `payment_intent.succeeded`
   the payment becomes `CAPTURED` and `OrderPaymentService.markPaid` runs **in the same
   transaction**; the order becomes `PLACED` (visible to the vendor in the next slice).
5. **Expiry:** a scheduled job cancels orders still `PENDING_PAYMENT` after the window with reason
   `PAYMENT_EXPIRED` (compare-and-set per order, each in its own transaction). The
   `OrderCancelled` event makes payments cancel the open PaymentIntent (`PENDING → FAILED`).
6. **Cancel:** the customer cancels a `PENDING_PAYMENT` order (payments cancels the PaymentIntent) or
   a `PLACED` order (payments **refunds in full**), both through the same `OrderCancelled` event.
7. **Late payment:** if `payment_intent.succeeded` arrives for an order that is already `CANCELLED`
   (`markPaid` returns `NOT_PAYABLE`), the payment is recorded as `CAPTURED` and refunded
   immediately. Money is never kept for an order that cannot be fulfilled.

## Webhook

- Public path (no bearer token) but **every** request is verified with the Stripe signature header
  and the webhook secret, using the SDK's verification and its timestamp tolerance. A missing or
  invalid signature is 400 with a fixed message and nothing is processed. The raw request body is
  used for verification (not a re-serialised copy).
- Each provider event id is stored once (`payment_webhook_event`, unique on the id); a repeat is
  acknowledged with 200 and ignored. Events for an unknown payment reference are acknowledged and
  ignored.
- The captured amount and currency **must equal** the payment's amount and currency. A mismatch does
  not change the order; it is recorded as a rejected event for follow-up and answered 200 (so
  Stripe does not retry forever).
- Handled: `payment_intent.succeeded`, `payment_intent.payment_failed` (recorded, the payment stays
  `PENDING`), `payment_intent.canceled`, `refund.updated` and `refund.failed` (the endpoint must be
  subscribed to exactly these five; `charge.refunded` is not used). Everything else is acknowledged
  and ignored.
- Response 200 only after the change is committed; on an internal error the response is 500 so
  Stripe retries. Handlers are idempotent, so a retry is safe.

## Refunds

- Triggered by `OrderCancelled` for a `CAPTURED` payment, or by a late payment. The refund is for
  the full captured amount, created with the idempotency key `refund-<paymentId>` (so a retried
  listener or a duplicate event cannot refund twice), and the payment goes to `REFUND_PENDING`.
- A verified `refund.updated` (succeeded) moves it to `REFUNDED`; `refund.updated` (failed or
  canceled) or `refund.failed` moves it to `REFUND_FAILED`. A verified refund event is the truth and
  overrides the state recorded from the refund call (`REFUNDED → REFUND_FAILED`,
  `REFUND_FAILED → REFUNDED`); an event for a different refund id than the recorded one is ignored.
  A retry after a provider-confirmed failure is a new refund with the key
  `refund-<paymentId>-<n>`; a retry after a timeout reuses the same key.
- The listener runs after the cancelling transaction commits and is retried through the Spring
  Modulith event publication registry (`spring-modulith-starter-jpa` is already a dependency).
- **Refund failures are visible.** `GET /api/v1/admin/payments?status=REFUND_FAILED` lists them and
  `POST /api/v1/admin/payments/{id}/refund` retries one. Both need a new permission
  `PAYMENT_REFUND` (an admin role change through the existing roles and permissions model). Every
  retry is written to the audit log.

## Persistence

Migration **`V39__payments.sql`** (`V38` is order placement; use the next free number if it moved):

- `cartordering.orders`: add `cancel_reason text` and `paid_at timestamptz` (nullable). No data
  migration: the status column is text, and no order can exist in `PENDING_PAYMENT` beforehand.
- `paymentscommission.payment`: `id uuid primary key`, `order_id uuid not null`, `customer_id uuid
  not null`, `business_id uuid not null`, `amount_minor_units bigint not null`, `currency text not
  null`, `status text not null`, `provider text not null`, `provider_reference text not null`,
  `refund_reference text`, `captured_at`, `refunded_at`, `created_at`, `updated_at` (timestamptz).
  Unique index on `order_id`, unique index on `provider_reference`.
- `paymentscommission.payment_webhook_event`: `provider_event_id text primary key`, `payment_id
  uuid` (nullable), `event_type text not null`, `outcome text not null` (`APPLIED`, `IGNORED`,
  `REJECTED`), `received_at timestamptz not null`. No payload is stored (no personal or card data).
- RLS: `payment` is tenant-owned and customer-owned exactly like `cartordering.orders` (enabled and
  forced; a tenant policy on `business_id`, a customer policy on `customer_id`; the webhook and the
  expiry job use the admin datasource path, never a missing filter). The webhook event table is
  system data with no customer or tenant column and is reachable only by the admin datasource role.
- Grants to `amansi_app` on the customer-facing table; the admin role gets what the webhook and
  expiry job need. `paymentscommission` schema and its usage grant are created here if not present.

## Isolation

- Every payment load by a customer takes the customer id (`findByOrderIdAndCustomerId`); there is no
  lookup by payment id alone on the customer path.
- The caller comes only from the access token. A customer id, amount, status or currency in a
  request body is ignored (the start-payment call has no body).
- Missing and foreign orders and payments return the same 404.
- The webhook and the expiry job act as the system, on the admin datasource, and only touch the
  payment or order named by a verified event or by the expiry query. They never accept a customer or
  tenant id from outside.

## Concurrency

- The order status change is a compare-and-set, so `markPaid`, expiry and cancel cannot both win.
- `payment.order_id` and `provider_reference` are unique; creating a payment for an order uses the
  same per-customer lock as the cart and orders, and the idempotency key protects the Stripe side.
- Duplicate webhooks are stopped by the primary key on the event id.
- Tests: parallel start-payment calls create one payment and one PaymentIntent; parallel duplicate
  webhooks capture once; a webhook racing a cancel ends either `PLACED` paid or `CANCELLED` refunded,
  never both; a retried refund listener refunds once.

## API

| Call | Behavior |
|---|---|
| `POST /api/v1/customer/orders/{orderId}/payment` | Start or resume payment. 200 with `{paymentId, status, amount, currency, clientSecret}` |
| `GET /api/v1/customer/orders/{orderId}/payment` | The caller's payment status for the order (no client secret) |
| `POST /api/v1/payments/webhooks/stripe` | Stripe webhook, signature-verified, 200 or 400 |
| `GET /api/v1/admin/payments?status=` | Payments needing attention (`REFUND_FAILED`), page/size, `PAYMENT_REFUND` |
| `POST /api/v1/admin/payments/{id}/refund` | Retry a failed refund, `PAYMENT_REFUND`, audited |

The order responses gain `status` values `PENDING_PAYMENT` and `paidAt`. Money is
`{amountMinorUnits, currency}` as everywhere. The client secret is returned only to the owning
customer and is never logged.

Errors use the existing normalized shape: 401 no or wrong token; 404 missing or foreign order or
payment (identical); 409 order not payable (already paid, cancelled or expired), code `CONFLICT`;
400 malformed webhook or bad signature (fixed message); 422 domain rule violations (invalid payment
or refund transition); a provider outage while creating a payment is 502 with a fixed message.

## Architecture

- `cartordering` gains the order changes above, the published `OrderPaymentQuery` and
  `OrderPaymentService`, the `OrderCancelled` event, and `OrderExpiryJob` (`@Scheduled`, interval and
  window from `amansi.payments.*`).
- `paymentscommission` gets its four layers: `domain` (`Payment`, `PaymentStatus`, `PaymentProvider`,
  `PaymentRepository`), `application` (`PaymentService`, `WebhookService`, `RefundService`,
  `OrderCancelledListener`), `infrastructure` (JDBC repository, `StripePaymentProvider`),
  `interfaces` (customer, webhook and admin controllers).
- The provider is chosen by configuration (`amansi.payments.provider`, default `stripe`); nothing in
  the domain or application layers imports the Stripe SDK.
- Configuration under `amansi.payments`: `expiry-minutes` (15), `expiry-scan-interval-seconds` (60),
  `provider`, and the Stripe secret and webhook secret from the environment.
- Modulith verification must pass: `paymentscommission → cartordering` only.

## Testing

In order of importance:

1. **Money and state.** The payment and order state machines (every valid and every invalid
   transition); the payment amount always equals the order total; a mismatched webhook amount or
   currency never changes an order; refund is always the full captured amount.
2. **Webhook security.** Valid signature accepted; missing, wrong and stale signatures rejected with
   nothing processed; a duplicate event applied once; an unknown reference ignored; the raw body is
   what is verified.
3. **Concurrency and atomicity.** As listed under Concurrency; capture and `markPaid` in one
   transaction (a failure in either leaves both unchanged).
4. **Late and lost payments.** Payment after expiry is refunded; cancel of a paid order refunds; a
   refund listener retried after a crash refunds once; a failed refund is listed and retryable.
5. **Isolation.** Customer B cannot start, read or pay for customer A's order or payment (404
   identical to missing); a vendor tenant sees only its business's payment rows; the client secret
   only reaches the owner.
6. **Provider adapter.** The Stripe adapter is tested against a stubbed HTTP server (no real network
   in CI): request shape, idempotency keys, amount as an integer in XOF, error mapping. The
   webhook verification uses the SDK with a test secret and a locally signed payload.
7. **Controller.** 401 on every customer and admin route (and a vendor or driver token); 200, 404, 409
   and 502 shapes; the webhook path needs no bearer token but is refused without a signature.
8. **Migration and modules.** Migration applies to a database with existing orders; RLS as above;
   `ModularityTests` passes.

## Documentation updates that ship with this work

- `DOMAIN_MODEL.md` §9: the `PENDING_PAYMENT` status, the state machine, the paid-only rule for
  vendors and drivers; §10: the two refund statuses, the webhook and refund rules, late payments.
- `MULTI_TENANCY.md` §7: the payment row (tenant-owned and customer-owned, system-side writes).
- `PRODUCT_REQUIREMENTS.md` §7: a decision row for payments (this slice), and an update of `PRQ-1`
  notes (Stripe Test Mode only).

## Risks and assumptions

- **Assumption (unverified):** Stripe accepts `XOF` in test mode. See "Assumptions to verify".
- **Risk: cart not restored.** The cart is converted when the order is created, so a customer whose
  payment fails or expires has to rebuild the cart. Restoring it is possible later (it would need
  cart snapshots); not done here to keep the placement guarantees.
- **Risk: mobile money differs from cards.** Orange Money and Moov Money may have asynchronous
  confirmation, different refund rules and no idempotency keys. The port is shaped for them but is
  proven only against Stripe; the first real adapter may adjust it.
- **Risk: webhook delivery.** Stripe retries for days but can be late. The order stays
  `PENDING_PAYMENT` until the event arrives or the expiry cancels it; a payment that arrives after
  expiry is refunded (never kept). Reconciliation against Stripe (polling) is not built.
- **Assumption:** the full refund covers the commission and delivery fee. The Owner may later decide
  that some part is kept (`PRQ-6`); the refund amount is one value in one place.
- **Privacy and secrets:** Amansi never receives card data. The secret key, webhook secret and
  client secrets are never logged or returned outside their purpose. Delivery locations are not part
  of any payment record or provider request.
- **Open (PRQ-1):** production custody and the Orange Money and Moov Money contracts are not decided;
  nothing here claims they exist.
