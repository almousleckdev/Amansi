# Amansi — Implementation Blueprint

Status: **Foundation phase — no implementation yet.** This document operationalizes
`ARCHITECTURE.md`, `DOMAIN_MODEL.md`, and `MULTI_TENANCY.md` into concrete, production-grade
engineering decisions: aggregate boundaries, API/event contracts, database and concurrency
design, resilience, client architecture, and deployment. It assumes you've read those three
documents; it does not repeat their content, only builds on it. The standard held throughout is
**production-grade from day one** — this is written for a long-term enterprise product, not an
MVP.

## 1. Purpose and Scope

Everything below is still design, not code. Where a decision genuinely cannot be made without
your input (a business rule, not an engineering tradeoff), it is listed in §15 rather than
assumed.

## 2. Corrections Applied to Prior Documentation

Reviewing `ARCHITECTURE.md`, `DOMAIN_MODEL.md`, and `MULTI_TENANCY.md` against the standard of
"production-grade, long-term enterprise system" surfaced several gaps that would have caused real
problems during implementation. These have been corrected directly in those documents; this is a
traceable summary of what changed and why.

| # | Problem found | Where it was | Fix |
|---|---|---|---|
| 1 | Platform Admin could "delete" a global Category, which would orphan any Product still referencing it | `DOMAIN_MODEL.md` §18, §20 | Category is now deprecate-only while referenced; hard delete only once zero Products reference it |
| 2 | DeliveryTask `FAILED` transitioned vaguely to "re-dispatch or Order-level FAILED_DELIVERY" — no defined trigger for which, meaning an order could get stuck with no resolution path | `DOMAIN_MODEL.md` §11 | Explicit bounded-retry re-dispatch, a terminal `DISPATCH_FAILED` DeliveryTask state, and a defined (though still partly open, see §15) Order-level consequence |
| 3 | Vendor/Admin panel stack was left as a generic "React + TypeScript SPA, proposed" | `ARCHITECTURE.md` §6, §7 | Updated to **Next.js**, two separate apps, per your direction this round |
| 4 | RLS enforcement was described as "keyed to the current request's business_id context" without saying how that context is actually scoped — with a pooled connection, a session-level `SET` can leak tenant context between unrelated requests, which is a real data-leak vector, not a theoretical one | `ARCHITECTURE.md` §10, `MULTI_TENANCY.md` §2 | Pinned to **transaction-scoped** `SET LOCAL`, never connection/session-scoped (detail in §6 below) |
| 5 | No DDD aggregate boundaries were defined — entities and relationships existed, but not transaction boundaries, which is what actually prevents lock contention and inconsistent writes | Absent from all three documents | Defined in §4 below |
| 6 | No concurrency-control strategy existed for two concrete, foreseeable race conditions: two dispatch attempts assigning the same driver, and a coupon being redeemed past its usage limit under concurrent checkouts | Absent | Defined in §6 below |
| 7 | Money/price fields had no defined precision rule — a plain "amount" field invites floating-point arithmetic, which is a classic source of financial discrepancies | Absent | `Money` value object defined as integer minor units in §4 below; XOF treated correctly as a zero-decimal currency |
| 8 | No idempotency strategy existed for order placement or payment capture, despite Mali's connectivity profile making client-side retries likely — without one, a dropped response after a successful order creation leads the client to retry and create a duplicate order | Absent | Mandatory `Idempotency-Key` header on money-affecting/state-creating endpoints, defined in §5 below |
| 9 | Driver live location was flagged "ephemeral, not a durable domain record" without saying where it actually lives — left unresolved, the natural mistake is writing every location ping into Postgres, which does not scale | `DOMAIN_MODEL.md` §6 (unchanged text, resolved here) | Pinned to Redis geospatial storage, §7 below |
| 10 | No geospatial indexing strategy existed for "vendors near me" / "nearest available driver" queries, which do not scale as naive lat/lng range scans over a growing table | Absent | PostGIS proposed, §6 below |

## 3. Module & Layering Recap

No changes to `ARCHITECTURE.md` §1–§5 (Clean Architecture layering, the 14-module map, inter-
module communication via application interfaces and domain events, Shared Kernel scope). This
document assumes that structure and adds the detail underneath it.

## 4. Domain Model Deep Dive: Aggregates, Invariants, State Machines

### 4.1 Aggregate roots per module

The **golden rule: one aggregate is modified per transaction.** Anything that looks like it needs
two aggregates updated together instead goes through the domain-event mechanism (eventually
consistent) or, in the narrow, explicitly justified cases in §6.3, a deliberate synchronous
cross-module command.

| Module | Aggregate root(s) | Notes |
|---|---|---|
| customer-identity | `CustomerAccount` | Address is a **separate** aggregate (own lifecycle — added/edited/removed independently), referencing `customer_id` |
| driver-identity | `DriverAccount` | Contains `VehicleProfile` as an internal value object. Live position is **not** part of this aggregate — see §7.2 |
| vendor-management | `Business`, `Location` (separate), `VendorStaffAccount` (separate) | See §4.2 — deliberately not nested, to avoid serializing unrelated writes through one row |
| platform-admin | `AdminAccount`, `Category` (separate) | `Category` is independently versioned reference data, not part of any admin session aggregate |
| catalog | `Product` (contains `OptionGroup`/`Option` as internal entities), `MenuGroup` (separate) | Options never make sense outside their Product — true aggregate-internal parts. MenuGroup references many Products by id and is edited independently, so it is its own aggregate |
| cart-ordering | `Cart`, `Order` (separate) | Despite Order originating from Cart, they are different aggregates: Cart is mutable/session-like, Order is an immutable snapshot plus a state machine — conflating them would mean every cart edit and every order-status change contend for the same lock |
| payments-commission | `Payment`, `CommissionRule` (separate), `Payout` (separate) | |
| delivery-dispatch | `DeliveryTask` | |
| promotions | `Promotion` (rules), `CouponRedemption` (separate, see §6.3) | Redemption tracking is split out specifically so high-frequency checkout redemption checks never contend with low-frequency promotion-rule edits |
| reviews | `Review` | |
| notifications | `NotificationDelivery` (per attempt) | `NotificationTemplate` is simple reference data, not a transactional aggregate |
| chat | `Conversation` (metadata/status only), `Message` (separate) | Splitting these means appending a message never requires loading a conversation's full history — only `Conversation`'s lightweight last-activity marker is touched alongside the new `Message` |
| addresses-geo | `Address` | |

### 4.2 Business/Location: why two aggregates, and how the invariant still holds

`Business` and `Location` are separate aggregate roots, not one nested aggregate, specifically so
that unrelated writes (Location A's hours changing, Location B's status toggling, a staff
member's permissions changing) never serialize through a single `Business` row lock — a real
concern once a vendor has more than a couple of locations.

This does **not** weaken the confirmed invariant that a Location's isolation and suspension
follow its Business (`MULTI_TENANCY.md` §3). It's enforced two ways instead of one implicit way:

- **Write-time:** a `LocationActivated` event is only accepted by an application-layer domain
  service if the referenced Business is currently `ACTIVE` — checked at the moment of the
  transition, not assumed.
- **Read-time:** "can this Location currently accept orders" is always a derived check —
  `Location.status == OPEN AND Business.status == ACTIVE` — computed at query time, never a flag
  denormalized onto Location that could drift out of sync with its Business.

### 4.3 Money

**`Money`** (Shared Kernel value object): `{ amountMinorUnits: long, currency: CurrencyCode }`.
XOF (CFA franc) is a zero-decimal ISO 4217 currency — its "minor unit" is one whole franc, not a
subdivided cent. All arithmetic (commission calculation, discount application, totals, payout
math) happens on `long` integers. No module represents a price/amount as a floating-point number
anywhere — this is a Shared Kernel type specifically so it's impossible to accidentally reach for
a raw `double` in one module while another uses integers correctly.

### 4.4 State machines (new/expanded beyond `DOMAIN_MODEL.md`)

**Payment** (payments-commission): `PENDING → CAPTURED → (REFUNDED | PARTIALLY_REFUNDED)`,
`PENDING → FAILED`. Exact trigger timing (authorize-then-capture vs. capture-at-placement) is
downstream of the payment custody decision (PRQ-1, `PRODUCT_REQUIREMENTS.md` §8) and is not fixed
here — see §15.

**DriverAccount availability** (driver-identity): `OFFLINE ⇄ ONLINE_AVAILABLE ⇄ ON_DELIVERY`.
Entry to `ON_DELIVERY` only happens via a successful DeliveryTask assignment (§6.3); exit back to
`ONLINE_AVAILABLE` only when that DeliveryTask reaches `DELIVERED` or is released back to the
pool (driver cancels, dispatch reassigns).

**Promotion** (promotions): `DRAFT → ACTIVE → (EXPIRED | EXHAUSTED | DEACTIVATED)`. `EXHAUSTED`
is reached automatically when `CouponRedemption` count hits its limit (§6.3); the others are
time- or admin-driven.

`Business`, `Order`, and `DeliveryTask` state machines are unchanged from `DOMAIN_MODEL.md`
except for the DeliveryTask correction in §2 item 2.

## 5. API Contracts, Domain Events, Inter-Module Communication, Idempotency, AuthZ

### 5.1 API style

**REST + JSON over HTTPS** for every client (Customer app, Driver app, Vendor panel, Admin
panel). Chosen over GraphQL because the majority of screens are resource-oriented (list orders,
get catalog, get profile), REST pairs cleanly with OpenAPI-generated typed clients for both
Flutter and Next.js, and a GraphQL resolver layer doesn't map cleanly onto Modulith's module
boundaries — it would need to reach across modules in ways the architecture otherwise forbids.
Real-time channels (live driver position, chat) are the one deliberate exception — WebSocket,
detailed in §7.3.

- **Versioning:** URL-path versioned (`/api/v1/...`). The OpenAPI spec is generated from the
  interface layer's DTOs, never hand-written separately, so it cannot drift from what the backend
  actually returns. Breaking changes require a new version path.
- **DTOs:** explicit request/response types at every module's interface layer — a domain entity
  never serializes directly to JSON.
- **Errors:** a consistent problem-details-style envelope (`type`, `title`, `status`, `detail`,
  `instance`, `errors: []` for field-level validation) produced by a shared, thin API-conventions
  library used by every module's interface layer — this lives outside the domain Shared Kernel
  (§`ARCHITECTURE.md` §5), since it's a presentation-layer concern, not part of the ubiquitous
  language.
- **Pagination:** cursor-based for high-growth lists (Orders, Reviews, Notifications), offset-
  based acceptable for small bounded admin lists (the Category taxonomy). Standard envelope:
  `{ items, nextCursor }`.

### 5.2 Idempotency

Decided on 2026-12-30 (`docs/superpowers/specs/2026-12-30-idempotency-design.md`), replacing the earlier
plan of an `Idempotency-Key` header with replies kept in Redis, which was never built.

The client creates one identifier per action and repeats it on every retry. The server stores it on the
row it creates, in the same transaction, unique per owner of the action, and answers a repeated request
with the stored result. The same identifier with different content is refused with
`REQUEST_ALREADY_USED`. Provider calls keep their own keys (Stripe). Built for chat messages, calls,
subscription payments, rider withdrawals and order placement. A rider's delivery steps need no
identifier: the delivery itself says what was done, and a repeated step returns it unchanged.

### 5.3 Authorization

JWT access tokens, issued by `identity-infrastructure`, scoped per actor type:

- A **Customer** token is only ever accepted by customer-facing endpoints; a **Driver** token
  only by driver-facing endpoints — checked at the interface layer, before any business logic
  runs. This is the runtime enforcement of "a customer account cannot authenticate into the
  Driver app" (`CLAUDE.md`) — it isn't just that the accounts are different records, the token
  itself is rejected at the door of the wrong app's API surface.
- A **VendorStaffAccount** token additionally carries `business_id`, `role`, and Location-scope
  claims, checked against the request's target resource before the request ever reaches the
  database's row-level security layer (fail fast in the application layer; RLS in §6.1 is
  defense-in-depth, not the only check).
- An **Admin** token is issued through a distinct, more tightly audited flow. **[OPEN]** whether
  MFA is required for admin login is not specified anywhere in prior documentation and is
  flagged in §15 rather than assumed, given how much trust the admin role carries
  (`MULTI_TENANCY.md` §6).

### 5.4 Domain events (representative catalog)

| Event | Published by | Consumed by |
|---|---|---|
| `BusinessActivated` / `BusinessSuspended` | vendor-management | notifications, catalog (visibility), cart-ordering (reject new carts against suspended businesses) |
| `LocationActivated` / `LocationDeactivated` | vendor-management | vendor-management itself (§4.2 invariant check), catalog |
| `DriverApproved` / `DriverSuspended` | driver-identity | notifications |
| `OrderPlaced` | cart-ordering | payments-commission, notifications |
| `PaymentCaptured` / `PaymentFailed` | payments-commission | cart-ordering, notifications |
| `OrderAccepted` / `OrderRejected` | cart-ordering | notifications |
| `OrderReadyForPickup` | cart-ordering | delivery-dispatch (creates the DeliveryTask — this is the handoff point per `DOMAIN_MODEL.md` §9, not `OrderAccepted`), notifications |
| `DeliveryTaskAssigned` / `DeliveryTaskDispatchFailed` | delivery-dispatch | cart-ordering, notifications |
| `OrderDelivered` | cart-ordering (derived once DeliveryTask reaches `DELIVERED`) | payments-commission (payout accrual), reviews (unlocks review creation), notifications |
| `PromotionApplied` | cart-ordering | payments-commission (payout deduction attribution to the correct funding party) |
| `ReviewSubmitted` | reviews | notifications, vendor-management (vendor-facing visibility) |

### 5.5 Reliability of event delivery

Because this is in-process (Spring Modulith), event publication uses Modulith's **event
publication registry** — a transactional outbox: the event is recorded atomically in the same
database transaction as the aggregate change, and delivery to each consumer is tracked and
retried until acknowledged. A crash between "Order saved" and "DeliveryTask created" cannot
silently lose the event. Every consumer must be idempotent in effect — e.g. DeliveryTask creation
is keyed by `order_id` with a uniqueness constraint, not "create a new one every time the event
is observed," so at-least-once delivery never produces duplicate side effects.

## 6. Database Structure, Indexing, Transactions & Concurrency

### 6.1 Schema structure and RLS mechanics

**One PostgreSQL schema per module** (e.g. `vendormanagement.business`, `catalog.product`,
`paymentscommission.payment`), not one flat schema. This mirrors the enforced code-level module
boundary at the database level too: each module's infrastructure layer is granted privileges only
on its own schema, so a bug in Catalog's SQL cannot physically touch the Payments schema's tables
— a second, independent layer of the same discipline that keeps modules from becoming a tangle.
Cross-schema foreign keys are deliberately not used; cross-module referential integrity is
maintained at the application layer via domain events (§5.5), consistent with modular-monolith
practice — a cross-schema FK would silently recreate the tight coupling modules exist to prevent.

**Row-level security, precisely:** every tenant-owned table's RLS policy checks a Postgres
session-local setting, e.g. `current_setting('app.current_business_id')`. That setting is applied
with **`SET LOCAL`** at the start of every transaction — never a plain `SET`, and never something
assumed to persist on a pooled connection. `SET LOCAL`'s value is automatically discarded at
transaction end, which is what makes it safe under connection pooling (HikariCP): a connection
returned to the pool after one request's transaction commits carries no leftover tenant context
into the next request that happens to reuse it. This is the concrete mechanism behind the
"application layer + DB RLS, two independent layers" claim in `MULTI_TENANCY.md` §2.

**Admin bypass, precisely:** the `platform-admin` module's infrastructure layer connects using a
**separate database role** from every other module (e.g. `amansi_admin` vs. `amansi_app`), with
its own RLS bypass policy or `BYPASSRLS` attribute, scoped only to that role. This is a distinct
set of database credentials, not a flag any module's code could accidentally set — the isolation
guarantee doesn't depend on every developer remembering not to call an "admin mode" function from
the wrong place, because that function is physically unreachable outside the platform-admin
module's own connection pool.

### 6.2 Indexing

- Every tenant-owned table: index on `business_id`; composite `(business_id, status)` for the
  common filtered vendor/admin queries; `(business_id, created_at)` for chronological listing.
- `Order`/`Cart`: `(location_id, status)`, `(customer_id, created_at)`.
- `CommissionRule`: `(business_id, effective_from, effective_to)` for point-in-time lookup at
  order placement (`DOMAIN_MODEL.md` §10).
- **Geospatial:** the **PostGIS** extension is enabled on Postgres; `Location.geo_point` gets a
  GIST index for "vendors near me" queries. Driver live position is explicitly **not** indexed in
  Postgres at all — see §7.2.

### 6.3 Transactions and concurrency — the specific, foreseeable races

The one-aggregate-per-transaction rule (§4.1) has two deliberate, narrow, documented exceptions,
because both involve a correctness requirement (not just convenience) that eventual consistency
cannot satisfy:

**Driver assignment.** Claiming a driver for a DeliveryTask touches two aggregates in two
modules: `DeliveryTask.driver_id` (delivery-dispatch) and `DriverAccount.availability`
(driver-identity). This is resolved as a **synchronous command**, not an event — delivery-
dispatch's application layer calls a narrow `ClaimDriver` operation on driver-identity's
application layer, which performs `SELECT ... FOR UPDATE` on the target `DriverAccount` row (or
an optimistic `version` column with retry-on-conflict) before flipping it to `ON_DELIVERY`. This
is the one deliberate, documented case where cross-module coordination is synchronous rather than
event-driven, precisely because dispatch needs a strongly-consistent "is this driver actually
still free" answer — eventual consistency here would let two dispatch attempts both succeed and
double-book a driver.

**Coupon redemption.** Incrementing a Promotion's usage count under concurrent checkouts uses a
single atomic conditional statement —
`UPDATE ... SET redemption_count = redemption_count + 1 WHERE redemption_count < usage_limit`,
returning whether a row was updated — rather than a read-then-write in application code. Postgres
handles this correctly under concurrent load without explicit application-level locking. This is
why `CouponRedemption` is its own aggregate (§4.1): high-frequency redemption checks never
contend with low-frequency Promotion rule edits.

**Optimistic locking (`version` column)** is applied to `Order` and `DeliveryTask` specifically,
since both have more than one realistic concurrent writer (customer/vendor/admin for Order; the
driver app and the dispatch process for DeliveryTask) — a lost update here (e.g. a cancel and an
acceptance racing) is a business-facing bug, not a cosmetic one.

## 7. Scalability, Caching, Observability, Resilience, Failure Handling

### 7.1 Caching

Redis cache-aside for Catalog reads (`Product`/`Category`/`OptionGroup` — high read, low write),
keyed by `location_id`/`business_id`, invalidated on the relevant domain event (e.g.
`ProductUpdated`) rather than TTL-only — a vendor sees their own catalog edit immediately while
customers still get cache-speed reads. Idempotency keys (§5.2) and OTP throttling live in
logically separate Redis keyspaces from the catalog cache, so a cache eviction policy tuned for
hit-rate can never threaten idempotency or OTP-throttling correctness.

### 7.2 Driver live location

**Not stored in Postgres at all** — this resolves the gap flagged in §2 item 9. Redis
geospatial commands (`GEOADD`/`GEOSEARCH`) hold each online driver's current position, overwritten
on every ping with no history retained by default. This is what makes "find the nearest available
driver" a fast operation instead of a scan over a fast-growing location-history table. If delivery
analytics ever need historical route data, that is a deliberate, separately designed append-only
store — never an accidental side effect of reusing the operational live-position store for both
purposes.

### 7.3 Real-time channels

WebSocket connections (a customer watching their DeliveryTask's driver position and Order status;
chat messages) are served by a thin real-time gateway that subscribes to the relevant Redis
pub/sub channels and Modulith domain events. It holds no business logic of its own — it only
pushes state other modules already computed. Real-time is a delivery mechanism here, not a
bounded context of its own. **Built 2026-10-18** as `com.amansi.platform.realtime` (`ARCHITECTURE.md`
§4a); chat and live rider tracking (`LIVE_TRACKING.md`) are its two users.

### 7.4 Observability

Structured JSON logs correlated by `business_id`/`order_id`/`driver_id`/`customer_id` where
applicable, plus a `trace_id` propagated across the whole request **and into asynchronous event
processing**, so an Order's full journey across Cart, Payments, Delivery, Notifications, and Chat
is traceable as one trace despite crossing module and transaction boundaries. **OpenTelemetry**
is proposed as the instrumentation standard — framework-agnostic, first-class Spring Boot support
— carrying both metrics (per-endpoint latency/error rate, event-processing lag, dispatch success
rate) and traces.

### 7.5 Resilience and failure handling

- External calls (mobile money provider APIs, push/SMS providers) go through a circuit breaker
  plus bounded retry with backoff (proposed: Resilience4j) — a degraded payment provider must
  never cascade into thread-pool exhaustion for the whole backend.
- Every external call has an explicit timeout budget; there is no unbounded-wait call anywhere in
  the system.
- Failed async event processing (e.g. a Notification failing to send) retries with backoff via
  the event publication registry (§5.5); after retries are exhausted it lands in a dead-letter
  state visible to Platform Admin/ops — never silently dropped.
- Payment provider webhooks are signature-verified and idempotent by construction (keyed on the
  provider's own transaction id), since providers themselves retry webhook delivery on their end.

## 8. Customer, Driver, Vendor, Admin Architecture

- **Customer app (Flutter):** REST API + WebSocket (live tracking, chat). Riverpod providers per
  feature, repository pattern wrapping the generated API client. Offline-tolerant UI states given
  the connectivity profile — a dropped connection shows cached last-known state and a retrying
  indicator, never a blank or broken screen.
- **Driver app (Flutter):** same technical foundation as the Customer app (shared `amansi_core`
  package — networking, auth-token handling, error mapping — kept separate from the design system
  package, which is UI-only), but a distinct app target: distinct identity (driver-identity module,
  §`ARCHITECTURE.md` §8) and distinct feature set (availability toggle, task queue, navigation).
- **Vendor panel (Next.js):** real-time order board, catalog management (product CRUD, category
  selection from the read-only global taxonomy, MenuGroup organization), staff management, payout/
  commission visibility (pending payment custody resolution, PRQ-1).
- **Admin panel (Next.js):** category taxonomy management, vendor/location/driver approval queues,
  commission configuration, cross-tenant order/dispute views, promotion management, review
  moderation — every action here goes through the audited, distinct-DB-role path (§6.1,
  `MULTI_TENANCY.md` §6).
- All four clients consume **one** OpenAPI-generated contract — there are no app-specific
  backends-for-frontends, since actor-scoped tokens (§5.3) already limit what each client can see
  and do.

## 9. Flutter Shared Architecture / Design System

- **`amansi_design_system`** package: design tokens (color/spacing/typography, per platform) and
  adaptive primitive widgets (buttons, nav bars, dialogs, list tiles, form fields), each with a
  Cupertino and a Material rendering path selected once, at the primitive level
  (`Platform.isIOS`/`Theme.of(context).platform`) — feature code never re-checks platform itself.
- **`amansi_core`** package: the generated OpenAPI client, auth/token storage, error-mapping to
  typed exceptions, logging/analytics hooks. Shared by Customer and Driver apps, and deliberately
  independent of the design system, so a non-UI consumer (a CLI, a test harness) could depend on
  it without pulling in Flutter widgets.
- **Navigation:** `go_router`, with platform-adaptive transitions (Cupertino slide-from-right vs.
  Material fade-through) configured once in the design system's routing helpers.
- **State management:** Riverpod, feature-sliced (`features/catalog`, `features/cart`,
  `features/order_tracking`, ...), each feature owning its providers/notifiers and a thin
  repository interface over `amansi_core`. Business rules with real logic (e.g. "can this cart
  accept this item") live on the backend; the Flutter layer is presentation and orchestration
  only — this is what prevents a second, drifting copy of domain rules living in the client.
- **Meituan-inspired research — status, not results:** Mobbin MCP is registered in this workspace
  (`claude mcp add mobbin`), but **OAuth sign-in has not been completed**, and it is not connected
  in this session. No Meituan-specific UX pattern has actually been pulled or analyzed as part of
  this blueprint — that research belongs to the screen-design phase (once wireframing starts), not
  the foundation phase. Nothing in this document should be read as claiming verified Meituan-
  derived specifics; none have been gathered yet.

## 10. Next.js Vendor/Admin Architecture & Shared Components

- Two separate Next.js apps (`vendor-panel`, `admin-panel`) in the monorepo — mirroring the same
  separation-of-identity principle as §5.3: an admin session and a vendor session are never the
  same app instance, the same way a Customer and Driver identity are never the same account.
- Shared **`ui-web`** package: design tokens and a component library for these desktop/business-
  operator surfaces — visually distinct from the consumer-facing Flutter design system, since the
  audiences and contexts differ.
- Shared **`api-client-web`** package: generated from the **same** OpenAPI spec as the Flutter
  `amansi_core` client, so mobile and web clients are generated from one contract, never hand-
  maintained twice.
- Both apps stay thin: business logic is server-side (the backend), these apps orchestrate API
  calls and render state — no duplicated domain logic (same principle as §9).
- App Router; server components for low-interactivity views (login, settings); client components
  for real-time/interactive views (order board, dispatch status); TypeScript strict mode, no
  `any` in API-boundary code, since the generated client is fully typed end to end.

## 11. Reusability for Future Verticals — Technical Addendum

Extends `DOMAIN_MODEL.md` §21 with the concrete mechanism that keeps it true:

- `Product` carries a validated JSONB `attributes` column for vertical-specific data (e.g.
  "requires prescription" for a future pharmacy vertical), with the expected shape per Category
  defined by Platform Admin — not a new column or table per vertical. A GIN index on `attributes`
  supports attribute-filtered search without a schema change.
- `DeliveryTask` is already vertical-agnostic; any future vertical-specific delivery handling
  (e.g. temperature control) is additive metadata on the same aggregate, not a new one.

## 12. Testing Strategy and Quality Gates

Expands `ARCHITECTURE.md` §12:

- Domain and application layers get the highest testing rigor, focused specifically on state-
  machine transitions and money/commission calculations — not a blanket coverage percentage
  applied uniformly, which tends to produce low-value tests elsewhere.
- **Contract tests:** the OpenAPI spec is verified against actual controller behavior in CI, so
  the generated Flutter/Next.js clients can never silently drift from what the backend returns.
- **Tenant isolation tests** (`MULTI_TENANCY.md` §8) run as a named, mandatory CI suite.
- **Concurrency tests:** dedicated tests exercising the driver-assignment race and the coupon-
  redemption race (§6.3) under actual concurrent requests, not just unit-tested in isolation.
- **E2E:** the critical path — browse → cart → checkout → vendor accept → dispatch → deliver →
  review — exercised end-to-end against a real test environment before release. Flutter
  `integration_test` for mobile; Playwright for the two Next.js panels.
- **CI merge gates:** module boundary verification (Spring Modulith `ApplicationModules` test)
  passing, tenant-isolation suite passing, OpenAPI contract test passing, plus standard build/
  lint/type-check.

## 13. Deployment Architecture

### 13.1 Initial: Railway + Vercel

> **Correction (2026-10-25).** The web panels and the marketing site are deployed on Railway, not Vercel, and no Vercel configuration exists in the repository. `docs/DEPLOYMENT.md` is authoritative for what runs where. The Vercel wording below is the original plan, kept as history.

- **Backend:** a Railway service running a plain Docker image (not Railway-specific build magic)
  so the same image is portable to another host later without rework (§13.2). Railway-managed
  PostgreSQL with the **PostGIS extension enabled** — flagged as an operational check to confirm
  against Railway's current Postgres offering before backend scaffolding starts, not assumed.
  Railway-managed Redis addon.
- **Vendor panel & Admin panel:** two separate Vercel projects, each configured with the backend's
  public API URL as an environment variable. No backend secret ever ships in client-side Next.js
  code — standard server/client boundary discipline.
- **Environments:** at minimum `staging` and `production`, each a separate Railway project and
  Vercel environment, each with its **own** database — never shared, since staging will hold real
  vendor financial data once real vendors reach UAT.
- **Secrets:** Railway/Vercel environment variable stores only — never committed to the
  repository. Covers mobile money provider credentials, OAuth client secrets, JWT signing keys.
- **CI/CD:** GitHub Actions (or equivalent) runs the §12 quality gates on every PR; a merge to
  main triggers Railway/Vercel deployment only after gates pass — deployment is a consequence of
  a green pipeline, never a manual step that can bypass it.
- **Region/latency:** flagged as an operational risk (§14) — Railway's and Vercel's available
  regions may add latency for Mali-based users versus a West-Africa-local deployment. Accepted
  for V1 given the alternative (self-managed infrastructure) carries a much higher operational
  cost for a team this size; revisit once real usage data exists.

### 13.2 Future scaling path

- The plain-Docker backend is portable to any container host (AWS ECS/Fargate, GCP Cloud Run, a
  self-managed Kubernetes cluster) without redesign — Railway is a starting point, not a lock-in.
- If a specific module's load justifies it (most plausibly Delivery & Dispatch, given real-time
  and location load), its events can be externalized from Spring Modulith's in-process bus to a
  real broker (Kafka/RabbitMQ) and the module extracted into its own deployable — domain and
  application code don't change, only the transport, per the module-boundary discipline
  established from day one (`ARCHITECTURE.md` §13).
- Read replicas or a dedicated reporting store become relevant once cross-tenant admin analytics
  queries start competing with transactional load — not a V1 concern, and the schema-per-module,
  no-cross-schema-FK design (§6.1) doesn't preclude adding them later.

## 14. Consolidated Risks (new or materially updated by this document)

| Risk | Mitigation / status |
|---|---|
| Pooled DB connections leaking tenant context between requests | Resolved by design: `SET LOCAL` (transaction-scoped), never session-scoped (§6.1) |
| Two dispatch attempts double-booking the same driver | Resolved by design: synchronous `ClaimDriver` command with row locking (§6.3) |
| Coupon over-redemption under concurrent checkouts | Resolved by design: atomic conditional `UPDATE` (§6.3) |
| Floating-point drift in money calculations | Resolved by design: integer-minor-unit `Money` value object (§4.3) |
| Duplicate orders/charges from client retries on flaky connections | Resolved by design: mandatory idempotency keys (§5.2) |
| Driver location pings overwhelming the relational database | Resolved by design: Redis geospatial store, not Postgres (§7.2) |
| Railway's Postgres offering may not support enabling PostGIS | **Open operational check** — verify before backend scaffolding begins |
| Railway/Vercel region latency for Mali-based users | Accepted tradeoff for V1; revisit with real usage data (§13.1) |
| Admin authentication strength (MFA) unspecified | **Open business decision** — see §15 |
| Order-level consequence when DeliveryTask dispatch permanently fails | **Open business decision** — see §15 |

## 15. Remaining Business Decisions Requiring Your Approval

**Carried forward, unchanged, from `PRODUCT_REQUIREMENTS.md` §8** (this blueprint does not
resolve any of these — it only builds the technical scaffolding that will need them):
PRQ-1 (payment custody — also determines exact Payment authorize/capture timing, §4.4),
PRQ-2 (Vendor/Admin panel auth method), PRQ-3 (phone requirement alongside Google/Apple),
PRQ-4 (driver approval workflow/KYC), PRQ-5 (per-location catalog overrides in V1),
PRQ-6 (cancellation/refund windows), PRQ-7 (tax/VAT), PRQ-8 (vendor onboarding process),
PRQ-9 (final backend stack sign-off).

**New, raised by this blueprint:**

1. **Order-level consequence of permanent dispatch failure** (§4.4, `DOMAIN_MODEL.md` §11) — when
   a DeliveryTask exhausts its redispatch retries, should the Order auto-cancel, or move to a
   queue awaiting Platform Admin intervention? Both are implementable; this is a customer-
   experience/ops-capacity tradeoff, not an engineering one.
2. **Admin authentication strength** (§5.3) — is MFA required for `AdminAccount` login, given the
   scope of cross-tenant trust that role carries?
3. **PostGIS availability on Railway's managed Postgres** (§13.1) — an operational verification
   rather than a business decision, but it blocks backend scaffolding if unavailable and Railway
   would need a workaround (e.g. a separate Postgres provider) decided before implementation
   starts.
