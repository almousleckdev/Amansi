# Amansi — Domain Model

Status: **Foundation phase — no implementation yet.** This document is the detailed domain
specification. Cross-references: `MULTI_TENANCY.md` (tenant isolation detail),
`ARCHITECTURE.md` (technical realization), `PRODUCT_REQUIREMENTS.md` (confirmed decisions and
open questions).

Every open question referenced below is tracked centrally in `PRODUCT_REQUIREMENTS.md` §8 — it
is not repeated in full here, only flagged inline as **[OPEN: PRQ-n]**.

## Bounded Context Map

| Context | DDD classification | Owns |
|---|---|---|
| Customer Identity & Profile | Supporting | CustomerAccount, profile |
| Driver Identity & Profile | Supporting | DriverAccount, approval status, vehicle/documents |
| Tenancy & Vendor Management | **Core** | Business, Location, VendorStaffAccount, roles |
| Platform Administration | Supporting | AdminAccount, cross-tenant operations, global Category taxonomy |
| Catalog | Supporting | Product, OptionGroup, availability, vendor-specific menu organization (MenuGroup) — references Category by id |
| Cart & Ordering | **Core** | Cart, Order, OrderItem, order state machine |
| Payments & Commission | **Core** | Payment, CommissionRule, earnings records, Payout |
| Delivery & Dispatch | **Core** | Driver assignment, DeliveryTask, DeliveryOffer, delivery state machine |
| Promotions | Supporting | Promotion, Coupon, funding rules |
| Reviews & Ratings | Supporting | Review |
| Notifications | Generic | NotificationTemplate, delivery record |
| Chat | Generic | Conversation, Message |
| Addresses & Geo | Generic | Address, GeoPoint |
| Identity Infrastructure | Generic | OTP/phone verification, OAuth, session/token issuance (shared technical service, owns no business aggregate) |
| Wishlist | Supporting | WishlistItem — see §22 |

Core domains are where Amansi's competitive behavior lives and deserve the most design care.
Supporting and generic domains should stay simple and avoid inventing complexity the business
doesn't need yet.

---

## 1. Actors and Roles

See `PRODUCT_REQUIREMENTS.md` §3 for the full actor table. Domain-relevant point: **Customer**,
**Driver**, and **Platform Admin/Support** are platform-wide identities, never tenant-scoped.
**Vendor Owner/Manager/Staff** are always scoped to exactly one Business.

## 2. Multi-Tenant Model

Full detail in `MULTI_TENANCY.md`. Domain-relevant point: the tenant boundary is the **Business**,
never a Location and never a `restaurant_id`. Every entity owned by a vendor carries a
`business_id`, directly or by traceable ownership chain (e.g. an OrderItem belongs to an Order,
which belongs to a Location, which belongs to a Business).

## 3. Business/Vendor Hierarchy

```
Business (tenant)
 ├─ Location(s)          — one or more operating branches
 ├─ VendorStaffAccount(s) — staff, scoped to the Business and optionally to specific Locations
 ├─ Catalog               — Products/Categories/OptionGroups owned at Business level
 └─ CommissionRule        — effective-dated commission terms for this Business
```

**Business** attributes: id, legal name, display name, status (`PENDING_REVIEW`, `ACTIVE`,
`SUSPENDED`, `DEACTIVATED`), vertical/type (`RESTAURANT` initially, extensible), owner reference
(a VendorStaffAccount with the Owner role), default commission rate reference, created/updated
timestamps.

Business status transitions are platform-admin controlled (see §18). A Business in `SUSPENDED`
or `DEACTIVATED` cannot accept new orders at any of its Locations, and none of its Locations may
be independently reactivated around that restriction.

## 4. Restaurant/Location Model

**Location** attributes: id, `business_id`, name, GPS-pin address (see §16), operating hours,
status (`OPEN`, `CLOSED`, `TEMPORARILY_UNAVAILABLE`), catalog availability
overrides. A Location has no delivery radius of its own: the platform sets one delivery area for every
restaurant (Project Owner, 2026-12-28).

A Location is never independently a tenant — it inherits Business-level suspension/deactivation.
A Business may have zero Locations while `PENDING_REVIEW`, and must have at least one `ACTIVE`
Location to accept orders.

**[OPEN: PRQ-5]** Whether catalog availability/pricing overrides at the Location level are
required for V1, or whether V1 assumes one Location per Business initially. The model supports
overrides regardless; whether the UI/API surfaces this in V1 is a scoping decision, not a domain
one.

## 5. Customer Domain

**CustomerAccount** attributes: id, phone number (E.164, unique, verified flag), optional linked
Google subject id, optional linked Apple subject id, display name, created/updated timestamps,
status (`ACTIVE`, `SUSPENDED`).

A CustomerAccount is authenticated via phone+OTP, Google, or Apple (see `ARCHITECTURE.md` §8).
It owns zero or more saved Addresses (§16), a current Cart (§8, at most one active at a time),
Order history, Reviews it has authored, and a Wishlist of saved Products (§22).

A verified phone is mandatory for Google/Apple sign-in too, collected at the first sign-in together
with a password (PRQ-3, resolved 2026-12-28). An account without a verified phone is only a pending
one: when its phone turns out to belong to an existing account, the Google/Apple identity moves to
the existing account and the pending account is removed.

## 6. Driver/Delivery Domain

**DriverAccount** attributes: id, phone number (E.164, unique, verified flag), status
(`PENDING_APPROVAL`, `APPROVED`, `REJECTED`, `SUSPENDED`, `DEACTIVATED`, `DELETED`), vehicle type,
required documents (scope pending §8.5), availability, current location (ephemeral, not a durable
domain record — see `ARCHITECTURE.md` for how live location data is handled outside the
relational model).

**Availability is a separate value from status** (confirmed 2026-09-25): `OFFLINE`,
`ONLINE_AVAILABLE`, `ON_DELIVERY`. Status is the account lifecycle an admin controls; availability
is the operational state of a working driver. Rules:
- Only an `APPROVED` driver may be `ONLINE_AVAILABLE` or `ON_DELIVERY`. Any status other than
  `APPROVED` forces availability to `OFFLINE`.
- `OFFLINE` and `ONLINE_AVAILABLE` are set by the driver. `ON_DELIVERY` is set only by the system
  when the driver claims a DeliveryTask (§11) and cleared when that task reaches `DELIVERED` or is
  released.
- A driver whose location heartbeat stops for longer than a configurable timeout is treated as
  unavailable for new dispatches, without changing their status.
- **Suspension during a delivery:** suspending a driver who is `ON_DELIVERY` takes effect once the
  current DeliveryTask ends. An admin may explicitly force immediate suspension. **[OPEN: PRQ-22]**
  What happens to the active DeliveryTask on a forced suspension is not decided.

A DriverAccount is a platform-wide identity, never scoped to a Business — it is not "vendor
staff," even though a driver's day-to-day work involves picking up from vendor Locations.
Authentication succeeding (valid OTP) is necessary but not sufficient for app access: the app
only grants operational access once status is `APPROVED`. A `PENDING_APPROVAL` or `REJECTED`
driver can authenticate but only sees an approval-status screen, never the delivery workflow.

**[OPEN: PRQ-4]** Exact application/approval workflow and required KYC documents.

## 7. Catalog/Menu/Product Domain

Modeled generically so it is not restaurant-specific, per the confirmed decision in
`PRODUCT_REQUIREMENTS.md` §7. Category ownership follows a confirmed two-tier model: the
taxonomy is platform-global, product membership in it is vendor-controlled only at the
selection level.

```
ProductCategory (platform-global flat list — e.g. "Starters", "Beverages")
 — owned and managed exclusively by Platform Admin (Platform Administration module)
 — vendors have read-only access: they select existing entries and may suggest new ones
 — separate from the business Category taxonomy below (split 2026-10-06, `PRODUCT_REQUIREMENTS.md`
   "Category taxonomy shape"): a ProductCategory groups products, a Category classifies businesses
 └─ Product   — a sellable item; business-owned, id, name, description, base price,
                 reference to exactly one platform ProductCategory, image reference,
                 status (ACTIVE/INACTIVE)
     └─ OptionGroup — e.g. "Size", "Spice level"; required/optional, min/max selections
         └─ Option    — e.g. "Large" (+500 XOF), "Extra spicy" (no price delta)

Category (platform-level hierarchical taxonomy classifying businesses — e.g. "Food & Dining"
          ├─ "Pizza")
 — self-referencing: `parentId` null is top-level; any depth; slug unique platform-wide
 — owned and managed exclusively by Platform Admin; vendors select active entries only
 — a Business references one primary Category and any number of additional ones
 — invariants: no cycles; no child under a deprecated parent; deprecating cascades to the
   subtree; reactivating needs an active parent; hard delete only when unreferenced and childless

MenuGroup (vendor-owned, e.g. "Chef's Specials", "Today's Offers")
 — a separate, purely presentational concept: how a vendor organizes/orders its own Products
   for display, independent of which global ProductCategory each Product belongs to
 — business-owned; a Product may appear in zero or more MenuGroups
```

Product and OptionGroup are owned at **Business** level — one catalog per vendor, shared
conceptually across its Locations. **[OPEN: PRQ-5]** Whether a Location may override
availability (in-stock toggle) and price per Product, without duplicating the Product itself, is
not yet confirmed — see `PRODUCT_REQUIREMENTS.md` §8.5. The `catalog` module's first
implementation pass (2026-09-23) deliberately has no Location-override concept; Product
pricing/availability is business-wide only until this is answered. ProductCategory and Category, by contrast, are
**not** business-owned — they are shared platform-wide reference data that every vendor's Products
and Business draw from, which is what keeps category naming consistent across the whole marketplace
(customers searching "Beverages" get consistent results across every vendor).

For the restaurant vertical, "menu" is the customer-facing view of a Location's available
Catalog, optionally organized by the vendor's own MenuGroups — there is no separate `Menu`
entity distinct from Catalog. This is the mechanism by which the model stays reusable for future
verticals: a grocery Location's "shelf" and a pharmacy Location's "formulary" are the same
underlying Catalog concept, and the global Category taxonomy extends the same way (Platform Admin
adds new top-level categories for a new vertical; it is never a per-vendor decision).

## 8. Cart Domain

Per the confirmed decision: **single-vendor (single-Location) cart only.**

**Cart** attributes: id, `customer_id`, `location_id`, line items (product reference, selected
options, quantity, unit price captured at add-time), status (`ACTIVE`, `CONVERTED`,
`ABANDONED`).

A customer has at most one `ACTIVE` cart at a time (a database guarantee as well as a domain
rule). Adding a product from a different Location than the cart's current `location_id` requires
clearing the cart first (this is a UX rule enforced by the domain invariant "a Cart has exactly
one Location," not a separate business process). A Cart converts to an Order at checkout and is
never mutated afterward.

Confirmed 2026-09-25: a line is identified by its product plus the set of chosen options, and
adding the same selection again adds to its quantity; a line's quantity is 1 to 20 and a cart has
at most 30 lines (configuration); there are no per-line notes. A line stores the unit price it had
when it was added (base price plus the chosen options' deltas). Every read re-prices the line from
the current catalog and flags it `priceChanged` when the price differs; a line whose product or
option is no longer active is `unavailable`, is not counted in the subtotal, and blocks ordering
until removed. The cart shows a subtotal only, because the delivery fee is decided at checkout.
The customer's checkout request carries the total they saw, and checkout is refused if the
current total differs. A cart can be added to only while its Location can take an order (Business
`ACTIVE`, Location `OPEN`, inside opening hours); a cart that already exists stays when the
Location later closes and reports that it cannot be ordered. Clearing the cart, or removing its
last line, marks it `ABANDONED`.

The cart view reports `cannotOrderReason` as one of: the storefront reasons (`BUSINESS_NOT_ACTIVE`,
`LOCATION_CLOSED`, `LOCATION_TEMPORARILY_UNAVAILABLE`, `OUTSIDE_OPENING_HOURS`),
`RESTAURANT_UNAVAILABLE` when the Location is no longer public (for example its Business was
suspended), `UNAVAILABLE_ITEMS` when a line's product or option is no longer active, and
`EMPTY_CART` for a customer with no cart, in that order of precedence. The cart does not re-validate
a line's option selection against option rules a vendor changed after the line was added (for
example a group that became required); checkout must re-validate every line's selection against
the current rules before an Order is placed.

## 9. Order Lifecycle

**Order** is created from a Cart at checkout: immutable snapshot of items, options, and prices at
that moment — later Catalog changes never retroactively affect a placed Order.

Order attributes: id, `customer_id`, `location_id` (and thus `business_id` transitively),
OrderItems (snapshotted), delivery Address, applied Promotion (if any), Payment reference,
DeliveryTask reference, status, timestamps per status transition.

Order placement (confirmed 2026-09-26) is a two-step checkout. A quote prices the customer's cart
for a chosen delivery address (a saved address, or a one-off pin and landmark typed at checkout and
stored only inside the Order) and creates nothing. Placing the order carries the total the
customer saw; it is refused with a conflict if the current total differs, or if the cart changed
while placing. Placing re-checks that the Location can take the order (including the delivery
radius), that every line is still available, and that every line's option selection is still valid
against the current option rules, then creates the Order and converts the Cart in one transaction.
The Order snapshot holds the customer, Business and Location (with the restaurant and location
names), a human-readable reference (`AMS-` plus 8 characters), the delivery pin, landmark, label and
note, the distance, each line's product and option names and prices at placement, the menu
subtotal, the delivery fee, the commission amount and the rate used, and the total. Until the
vendor slice exists the customer may cancel an Order while it is `PENDING_PAYMENT` or `PLACED`.

State machine:

```
PENDING_PAYMENT (created; the customer has not paid yet)
  → PLACED (paid, confirmed by the payment provider's verified webhook)
  → CANCELLED (customer, or PAYMENT_EXPIRED after the payment window)
PLACED
  → ACCEPTED (vendor)
  → REJECTED (vendor, reason required)
  → CANCELLED (customer, before vendor acceptance; or system, VENDOR_NO_RESPONSE 15 minutes
    after payment, configurable)
ACCEPTED
  → PREPARING (vendor)
  → CANCELLED (vendor, reason required, before preparation starts)
PREPARING
  → READY_FOR_PICKUP (vendor)         → OUT_FOR_DELIVERY → DELIVERED
FAILED_DELIVERY  (terminal, reached from OUT_FOR_DELIVERY)
```

The vendor performs accept, reject (reason required), prepare, ready and, before preparation
starts, cancel (reason required). A paid order the vendor has not answered within 15 minutes of
payment (configurable) is cancelled by the system with the reason `VENDOR_NO_RESPONSE` and
refunded in full. A rejected or cancelled paid order is refunded in full by the payment
reconciler. **(Confirmed 2026-09-27, reversing an earlier decision.)** The vendor sees the order
reference, the items with options and quantities, the subtotal, statuses, reasons, timestamps, and
the delivery recipient's **name, phone number, and full delivery address** (landmark, street,
neighborhood, city, building details) — so the vendor can call the customer directly, for example
when an ordered item has sold out. The vendor never sees the customer's account id, the raw GPS
pin (reserved for the future driver), or the commission breakdown. **(Extended 2026-10-06 at the Project Owner's request:** the vendor also sees the customer's account **name and profile photo** and the address label, and gets a map link built from the address *text*; the account id and the raw GPS pin stay hidden.**)** A printable per-order receipt
carrying the assigned driver's details is planned but blocked on Delivery & Dispatch (§11), which
is domain-design-only today. Vendor reads and changes cover paid statuses only; `PENDING_PAYMENT`
orders are excluded in the queries because row-level security alone does not hide them.
`READY_FOR_PICKUP` is the hand-off to Delivery & Dispatch.

A driver likewise only ever sees a paid order: every driver read (a later slice) MUST filter to
paid statuses (`PLACED` and later), because row-level security alone does not hide
`PENDING_PAYMENT` orders.
Placing an order creates it `PENDING_PAYMENT`. An order that is not paid within a configurable
window (default 15 minutes) is cancelled with the reason `PAYMENT_EXPIRED`. Status changes are
compare-and-set, so a payment and a cancel that race have exactly one winner. The cart is
converted when the order is created and is not restored if the payment expires or the customer
cancels.

Authority per the confirmed tiered model:
- **Customer** may cancel while the order is `PENDING_PAYMENT` or `PLACED` (before vendor
  acceptance).
- **Vendor** may reject/cancel only before `PREPARING` begins.
- **Platform Admin** may cancel or force-refund at any stage.

**[OPEN: PRQ-6]** Exact cancellation time windows and refund percentages are not yet defined —
the state machine above is confirmed, the numeric thresholds are not.

`READY_FOR_PICKUP` is the handoff point to the Delivery & Dispatch context (§11) — Order status
and DeliveryTask status are deliberately separate state machines (see §11) so delivery logistics
never leak into order semantics. An Order whose DeliveryTask has failed dispatch stays at
`READY_FOR_PICKUP` and is handled through the Platform Admin resolution queue (§11); it is never
cancelled automatically.

### Orders at the table (V121)

Approved 2027-01-01, `docs/superpowers/specs/2027-01-01-table-orders-and-cash-design.md`.

- An order is `DELIVERY` or `TABLE` and is paid by `APP` or `CASH`. The database enforces the shape of each: a table order
  has a visit and no address, rider, delivery code, fee, commission or discount.
- A **TableVisit** belongs to one dining table and the people at it, and starts with the first order. Unique indexes
  allow one open visit per table, and one table at a time per person in a restaurant. Each addition is a new order on the same visit.
- `PENDING_PAYMENT` (app only), `PLACED`, `ACCEPTED`, `PREPARING`, `SERVED`, or `REJECTED` / `CANCELLED`. The customer can
  cancel until the restaurant accepts. An order unpaid or unanswered after 15 minutes closes; paid ones are refunded.
- Ordering at the table is a switch per Location (`LOCATION_MANAGE`), on by default since 2027-01-02, and needs a table in use.
  No `table_service` row means the switch was never touched, so it is on; a restaurant that switched it off stays off.
- A **CashCollection** records amount, amount given, staff member and time, and covers every accepted cash order due on
  the visit. A mistake is a **CashReversal** with a reason, only before the table is freed. Neither is ever changed.
- `CASH_COLLECT`: Owner and Manager always, Staff only when the Owner switches it on (`vendormanagement.cash_policy`).
- Freeing a table is refused while an order is under way, a payment is pending or cash is due. "Left unpaid" closes the
  visit with a reason and is never counted as a sale.
- A **TableBillPayment** (V122, `docs/superpowers/specs/2027-01-02-paying-at-the-end-of-a-table-design.md`) pays in the app
  everything due on a visit once all accepted dishes are served. One can be open per visit, for 15 minutes; its orders
  become `APP` orders only when it succeeds. Recording cash first cancels it with the payment provider; a payment that
  arrives after that is refunded in full. A customer can also ask to pay in cash: the restaurant is alerted and alone
  records the money.
- The sales a restaurant sees (`TenantSalesReports`) count a cash order once its cash is recorded, and no longer once it is
  corrected.
- Cash never enters a balance, payout or sales figure of Naddina: those queries read `APP` orders only. Table orders do
  not count as a first order, nor for referrals, tips, dispatch, calls or chat.

### Friends, the waiter and booked customers at a table (V123)

Approved 2027-01-02, `docs/superpowers/specs/2027-01-02-friends-waiter-and-visit-reviews-design.md`.

- A **TablePerson** is a customer at a visit, at most 20. They see the first names and dishes of the others, never a
  phone number, and only they cancel their own order. The limit of three unanswered cash orders is for the whole table.
- A **TableJoinRequest** is accepted or refused by anyone at the table or by the restaurant. It closes after 5 minutes;
  after two refusals the person cannot ask again during that visit.
- Someone who owes nothing and has nothing in the kitchen can leave, or be removed by the restaurant.
- A **TableBillPayment** covers the dishes of its payer or everything still due. One is open per visit and an order is
  never in two. Cash is collected for one person or for the whole table.
- A **TableCall** calls the waiter with a reason, never free text. One is open per visit; the next is possible 2 minutes
  after the answer. It closes when the table is freed.
- A booked customer who scans their table in the arrival window is marked as arrived (`BookingArrivalService`). The dishes
  of the booking go in the basket of the app at today's price; nothing is ordered for them.

## 10. Payment and Commission Model

> **Current pricing rules (confirmed by the Project Owner, 2026-10-06). These replace the flat
> 750 XOF service fee, the 150 XOF driver fee and the per-kilometre delivery formula described
> further down in this section and in `PRODUCT_REQUIREMENTS.md` decisions 23 and 24, which are kept
> only as history.** All amounts are integer XOF, calculated only by the backend (clients display
> what the API returns) and configurable under `amansi.pricing` and `amansi.subscription`.
>
> 1. **Restaurant revenue:** the restaurant always receives **100% of the food subtotal**. Amansi's
>    commission is never deducted from it.
> 2. **Amansi commission:** **15% of the food subtotal** (rounded half up to a whole XOF), charged
>    to the customer **on top** of the food and the delivery fee. Example: 5,000 XOF of food gives a
>    commission of 750 XOF.
> 3. **Minimum order:** the food subtotal must be at least **5,000 XOF**; below it the order cannot
>    be placed (`BELOW_MINIMUM_ORDER`, validated by the backend at quote and at placement).
> 4. **Delivery fee** from the real **road distance** between the restaurant and the delivery pin
>    (the configured routing service; the straight-line distance is used only when routing is
>    unavailable), by whole kilometres: under 3 km **500 XOF**; 3 km up to under 6 km **1,000 XOF**;
>    6 km up to under 16 km a fee rising evenly from **1,500 to 2,000 XOF**, rounded to the nearest
>    50 XOF; **16 km or more is not delivered** (`OUTSIDE_DELIVERY_AREA`). Since 2026-12-28 the platform
>    delivery radius (10 km in a straight line) is checked first, so the fees above it are not reached
>    unless that setting is raised. The calculated distance
>    and the applied fee are stored on the order. The fee never exceeds the configured maximum.
> 5. **Driver:** earns the whole delivery fee (the driver fee is 0, still configurable), credited
>    **only when the order reaches `DELIVERED`**, never when the delivery is accepted.
> 6. **Customer total** = food + delivery fee + commission. Examples: 5,000 food at 2 km pays
>    6,250 (restaurant 5,000, commission 750, delivery 500, driver 500 after delivery); at 4 km pays
>    6,750 (delivery 1,000).
> 7. **Restaurant subscription:** every restaurant pays **10,000 XOF a month**, separate from order
>    revenue and from the commission. Each month has a due date (first due one month after
>    approval) and a **3-day grace period** after it. A restaurant still unpaid when the grace ends
>    is **suspended automatically by the backend** (a job every minute, plus an immediate check on
>    the storefront and ordering path): it is hidden from customers and cannot receive orders. It is
>    reactivated when its payment is recorded, only if it was suspended for non-payment; an admin
>    cannot reactivate it while the subscription is unpaid. Payments are recorded by Platform
>    Admin (no payment provider is integrated). A payment made after a lapse starts a fresh month
>    from the payment date.

**[OPEN: PRQ-1]** — Production payment custody (who is merchant of record) is **not decided**.
**Payment providers (confirmed 2026-09-25):** Stripe Test Mode is the development and testing
provider, used to exercise the complete flow. It is not a production provider. Orange Money and
Moov Money are the intended production providers, but their APIs are not available to Amansi yet;
they are planned, not integrated, and nothing in the system may claim otherwise. The Payment
domain must not depend on any specific provider: a provider is reached through a port owned by
the Payments & Commission context, and adding Orange Money or Moov Money later is a new adapter,
not a change to the domain. The structures below are drawn regardless of custody model, since both
models need the same records; what differs is which party's system of record is authoritative for
the money movement.

**Payment** attributes: id, `order_id`, the order total charged to the customer (the breakdown of
subtotal, delivery fee, promotion discount and commission lives on the Order snapshot, not on the
Payment), status (`PENDING`, `CAPTURED`, `FAILED`, `REFUND_PENDING`, `REFUNDED`,
`REFUND_FAILED`), provider identifier and provider reference (opaque to the domain), the
provider refund reference and the refund attempt number.

One Payment per Order. A payment is captured **only** by a signature-verified provider webhook,
never by a client statement, and the amount and currency in the webhook must equal the Payment's;
a mismatch changes nothing. Money is charged immediately at payment (no authorise-then-capture
hold). A paid order that is cancelled, and a payment that arrives for an order that is already
cancelled or expired, is refunded **in full** (food, delivery fee and commission). The refund is
issued by a scheduled reconciler (about every 10 seconds) using a refund idempotency key per
Payment, so it happens at most once; a refund that fails is visible to Platform Admin and can be
retried. Cancellation windows and partial refunds remain open (`PRQ-6`).

Payment transitions (anything else is a domain error): `PENDING → CAPTURED`, `FAILED → CAPTURED`
(captured money is always recorded), `PENDING → FAILED`, `CAPTURED → REFUND_PENDING`,
`REFUND_FAILED → REFUND_PENDING` (retry), `REFUND_PENDING → REFUNDED`, `REFUND_PENDING →
REFUND_FAILED`, and, because a verified refund event is the truth, `REFUNDED → REFUND_FAILED` and
`REFUND_FAILED → REFUNDED`. A verified refund event overrides the refund state recorded from the
provider's answer to the refund call: a refund reported as succeeded that later fails moves the
Payment to `REFUND_FAILED` (and onto the admin list), and a refund recorded as failed after a
timeout that the provider reports as succeeded moves it to `REFUNDED`. An event whose refund id
differs from the Payment's recorded refund reference is ignored; when no reference is recorded
yet, the event's refund id is adopted.

Refund idempotency keys: the first attempt uses `refund-<paymentId>`; each retry after a
provider-confirmed failure (a verified failure event, which leaves a refund reference on the
Payment) is a new provider refund with `refund-<paymentId>-<n>`. A retry after a timeout or
outage, where the provider never confirmed a refund, reuses the same key so the provider replays
the original request. Only one caller at a time may drive a refund: a refund stuck without a
provider reference is re-claimed only after it has been untouched for a minute.

The Stripe webhook endpoint must be subscribed to `payment_intent.succeeded`,
`payment_intent.payment_failed`, `payment_intent.canceled`, `refund.updated` and `refund.failed`
(not `charge.refunded`). The reconciler runs about every 10 seconds and also asks Stripe about any
payment still pending after 20 seconds, so a payment is settled even when its webhook never arrives;
the customer app additionally asks the backend to confirm right after the card sheet succeeds.

**Service fee and driver fee (confirmed 2026-10-05).** The customer pays a **flat service fee of
750 XOF per order**, charged on top of the food and the delivery fee, whatever the order contains
(two dishes or ten cost the same fee). Amansi also keeps a fixed **driver fee of 150 XOF** per
order from the driver's earnings; it is never charged to the customer. Both amounts are
configuration, not constants in code, and both are snapshots on the Order: later changes never
alter historical orders (mirrors the Catalog-snapshot invariant in §9). Amansi's earnings, the
service fee plus the driver fee, are counted **when the customer pays**; an order that is refunded
earns nothing. The earlier 15% percentage of the menu subtotal and the per-vendor CommissionRule
are retired. **[OPEN]** How promotions affect the fees is not decided (no promotions exist yet).

**Separated earnings concepts (confirmed 2026-09-25).** Money owed to each party is recorded as
its own concept and never derived from another party's record at read time:
- **Payment** — what the customer paid.
- **Platform earnings** — the commission and any platform-retained amount, per Order.
- **Vendor earnings** — what the Business earns from an Order: **100% of its menu subtotal** (the
  commission is charged to the customer, not deducted from the vendor).
- **Driver earnings** — what the driver earns for a delivery: **the delivery fee**.

Visibility follows from this: a vendor sees its own order revenue and earnings, a driver sees its
own delivery earnings, and the Platform Admin sees total platform revenue, commissions and
financial activity across all parties.

**Delivery fee and total (confirmed 2026-09-26).** The fee is platform-calculated and
**distance-based**: 500 XOF plus 100 XOF per kilometre, measured in a straight line between the
Location's pin and the delivery pin, in whole XOF (halves up), never above 3,000 XOF. Its
parameters are configuration. The customer pays the **menu subtotal + the delivery fee + the
commission**. Worked example: food 5,000 XOF, 6.4 km gives a delivery fee of 1,140 XOF, the flat
service fee is 750 XOF, and the customer pays 6,890 XOF; the restaurant earns 5,000, the driver
1,140 less 150, and Amansi 750 plus 150. With 10,000 XOF of food the service fee is still 750. The fee and the commission are snapshots on the Order and never change after
placement.

**Payout** (vendor-facing aggregation of what a Business is owed): id, `business_id`, period,
gross amount, commission deducted, vendor-funded promotion deductions, net amount, status. This
entity's actual settlement mechanics depend entirely on the custody decision and are not
designed further until that's resolved.

## 11. Delivery Lifecycle

Driver pool is platform-managed (confirmed) — dispatch may assign any `APPROVED`,
`ONLINE_AVAILABLE` driver to any vendor's order, not just drivers tied to one Business.

**DeliveryTask** attributes: id, `order_id`, `driver_id` (nullable until claimed), status,
`version` (optimistic lock), timestamps per transition. Independent state machine from Order:

```
UNASSIGNED → ASSIGNED → EN_ROUTE_TO_VENDOR → ARRIVED_AT_VENDOR → PICKED_UP
  → EN_ROUTE_TO_CUSTOMER → ARRIVED_AT_CUSTOMER → DELIVERED
ASSIGNED / EN_ROUTE_TO_VENDOR / ARRIVED_AT_VENDOR → UNASSIGNED (driver cancels before pickup —
  automatic re-dispatch, bounded by the offer limit below)
UNASSIGNED → DISPATCH_FAILED (offers exhausted, or no driver found within the no-driver timeout —
  terminal for the DeliveryTask, requires human resolution)
```

`ARRIVED_AT_CUSTOMER` was added on 2026-09-25. `docs/RIDER.md` follows these names.

**Eligibility is distance-based (confirmed 2026-09-25).** A driver is eligible for a task only if
they are `APPROVED`, `ONLINE_AVAILABLE`, have a live heartbeat, and their current location is
within the configured radius of the pickup location. Initial radius options are 5 km and 10 km.
The radius is configuration. The geographic filter uses PostGIS (see `IMPLEMENTATION_BLUEPRINT.md`
§6). A driver only ever receives or sees offers inside that radius.

**Offers.** A **DeliveryOffer** is a timed invitation to one driver to take one DeliveryTask:
id, `delivery_task_id`, `driver_id`, status (`PENDING`, `ACCEPTED`, `DECLINED`, `EXPIRED`,
`WITHDRAWN`), expiry. An offer expires after **30 seconds** (configurable) and is then treated as
a rejection. A DeliveryTask is offered **at most 3 times** (confirmed 2026-09-25). The
no-driver timeout, for a task that finds no eligible driver at all, is also configurable.
**[OPEN: PRQ-22]** Whether offers go out one driver at a time or to several at once, and how a
post-acceptance cancellation counts toward the 3, are not decided.

**Claim invariant (critical, confirmed 2026-09-25).** Two drivers must never be able to accept or
claim the same DeliveryTask, including under concurrent requests. The backend enforces this
transactionally: accepting an offer atomically moves the task from `UNASSIGNED` to `ASSIGNED` for
exactly one driver, sets that driver `ON_DELIVERY`, and marks the offer `ACCEPTED`. Every other
offer for the task becomes `WITHDRAWN` and can no longer be accepted, and a late acceptance
attempt fails cleanly. The claim goes through the synchronous `ClaimDriver` operation with
row-level locking or optimistic locking described in `IMPLEMENTATION_BLUEPRINT.md` §6.

**Order/DeliveryTask synchronization is explicit, not implied:** while a DeliveryTask is
`UNASSIGNED` or being re-dispatched, the Order stays at `READY_FOR_PICKUP` — re-dispatch attempts
are invisible to Order status by design, since they're an operational retry, not a customer-facing
state change. Once a DeliveryTask is `PICKED_UP` or later, a failure (e.g. the driver cannot
complete delivery) moves the Order to `FAILED_DELIVERY` directly, since at that point the order
physically exists in the driver's possession and re-dispatch from scratch is not meaningful in
the same way.

**Dispatch failure and the admin resolution queue (confirmed 2026-09-25).** When a DeliveryTask
reaches `DISPATCH_FAILED` the DeliveryTask owns that state and the Order **remains
`READY_FOR_PICKUP`**. The Order is not cancelled automatically. The task enters a **Platform Admin
resolution queue**, the customer is notified, and it needs manual resolution. The queue is the set
of `DISPATCH_FAILED` tasks. For now an admin can:
- **re-dispatch** the task, which resets its offer count, or
- **assign a driver manually**.

Cancelling the Order from the queue is deliberately not offered yet, because it involves a
refund and Payments is sequenced later. The queue shows for each item how long it has been waiting
and raises age alerts, since the food is prepared and waiting at the vendor.

**Completion (confirmed 2026-09-24):** completing a delivery (`ARRIVED_AT_CUSTOMER` to
`DELIVERED`) requires the customer's OTP. Confirmed 2026-12-29: a rider whose arrival is refused by
the position check may go from `EN_ROUTE_TO_CUSTOMER` to `DELIVERED` with a photo and the same OTP;
`ArrivalProof` keeps the photo, the rider and the distance the phone reported.

**Implementation notes (2026-10-05).** The order publishes `OrderReadyForPickup` when the vendor
marks it ready, and the dispatch module turns it into a `DeliveryTask` keyed by `order_id` (so a
repeated event never makes a second task). Offers go to one driver at a time, nearest first;
`DispatchJob` expires offers and offers waiting tasks every few seconds. Every driver step has one
successor and the driver asks for it with the status they expect, so a stale tap is refused. When
the driver completes the delivery the Order moves to `DELIVERED` through the order module's
published service. Each time a driver takes a task the module records a delivery assignment
(`IN_PROGRESS`, `DELIVERED` or `RELEASED` with a reason) which feeds the driver's history. The
delivery code is stored with the task and shown only to its customer while the delivery is in
progress. Driver positions live in Redis and expire with the heartbeat timeout.

**Location reporting.** Driver location is ephemeral and never stored as a domain record. It is
reported only while online, every 4 seconds during a delivery and about every 30 seconds while idle,
with background location required during an active delivery. Only the current position is kept (Redis,
with the heartbeat timeout as time to live); an older fix never replaces a newer one. While a delivery
is in progress the position is also pushed in real time to the delivery's customer and to the business
that owns the order (`LIVE_TRACKING.md`). The heartbeat timeout
that makes a silent driver unavailable is configurable (**[OPEN: PRQ-25]** value).

The ranking of eligible drivers (nearest first, load balancing and so on) remains out of scope for
this phase (`PRODUCT_REQUIREMENTS.md` §6). The domain only needs to support "a DeliveryTask gets
claimed by one eligible driver", with the exclusivity, retry and failure semantics above being the
part that *is* decided now, because leaving it undefined would surface as a real bug (orders stuck
with no resolution path, or a double-booked driver) rather than a cosmetic gap.

## 12. Promotions

> **Superseded in part (2026-10-06):** the Project Owner asked for Promotion, Coupon and Referral to be
> three separate concepts, with explicit funding and stacking rules. The design is
> `docs/PROMOTIONS_REFERRALS.md`; the money side is `docs/FINANCIAL_LEDGER.md`. Where this section and
> those documents differ, those documents govern once approved. This section is kept until then.

**Built since 2027-01-01 (V114):** a restaurant's promotion has an occasion and covers the whole menu, menu groups or
named dishes, on chosen days and hours. Each order line keeps its own discount. V115 adds the **Feast** (name, optional
first and last day, kept by admins, never fixed in code), which a promotion and a platform campaign may point to, and the
**low price limit** in the promotion settings. A restaurant is new for 30 days after approval, a dish for 14 days after it
is created. V116 adds the **Coupon gift**: a personal coupon Naddina gives for a welcome, a return or a campaign, counted
in the **monthly coupon budget** when it is given and returned if it expires unused, and the two **gift rules** (amount,
smallest order, days) that an admin switches on. V117 adds two kinds of discount on chosen dishes: **one bought one free**
(two of the same dish) and the **set menu** (one of each named dish at one price). V118 remembers the **restaurant news**
sent to each customer, and who switched it off. Rules:
`docs/superpowers/specs/2026-12-31-occasion-promotions-design.md`.

**Promotion** attributes: id, funding source (`PLATFORM`, `VENDOR`, `SPLIT` with a defined ratio),
scope (`business_id` if vendor-funded, platform-wide if platform-funded), rules (minimum order
value, applicable Products/Categories, usage limit per customer, validity window), discount type
(fixed amount or percentage).

**Coupon** is a redeemable code instance of a Promotion (a Promotion may or may not require a
code — e.g. an automatic "10% off first order" has no code, while a marketing code does).

At Order placement, the discount is recorded on the Order/Payment breakdown (§10) and attributed
to the correct funding party so Payout calculations (§10) deduct it from the right side.

## 13. Reviews/Ratings

**Review** attributes: id, `order_id` (one review per completed Order), `customer_id`,
vendor/location rating + comment, **driver rating + comment as a separate dimension** (food
quality and delivery experience are independent concerns, per the confirmed design). Optional
**VendorResponse**: text reply from the vendor to a review, one per review.

The driver dimension is optional and carries its own rating, comment and driver id; it is never shown on the restaurant. A Review can only be created once an Order reaches `DELIVERED`. Reviews are visible platform-wide
(read model, not tenant-scoped for reading) but only editable by their author and moderatable by
Platform Admin.

**Reviews after a visit (V124, 2027-01-02).** A review is `DELIVERY` or `ON_SITE`. A **RestaurantVisit** is recorded for
each person with a dish served at a table and for the customer of a booking marked as arrived, never after "left unpaid".
It gives one review within 14 days: an overall note, and optional marks for food, service and atmosphere. Both kinds count
in the same score. The request is sent one hour after the visit, never between 21:00 and 9:00, with one reminder two days
later (`VisitReviewRequestJob`).

## 14. Notifications

Generic subdomain: **NotificationTemplate** (per event type, e.g. "order accepted") and a
per-recipient **NotificationDelivery** record (channel: push, SMS, in-app; status: sent,
delivered, failed). Triggered by domain events published from other contexts (Order accepted,
DeliveryTask assigned, Promotion applied, etc.) — Notifications never contains business logic
about *when* to notify, only *how*.

SMS is a first-class channel given Mali's connectivity profile, not an afterthought.

## 15. Chat

Confirmed 2026-10-08; the full specification is `docs/CHAT.md`.

**Conversation** has exactly two parties and is either scoped to an Order (Customer↔Vendor,
Vendor↔Driver, Customer↔Driver) or is an Amansi Support conversation with one Customer, Vendor or
Driver. Driver conversations exist only once the driver has accepted the delivery. **Message**
attributes: id, `conversation_id`, per-conversation `sequence`, sender party, sender account,
client message id (idempotency), kind (text or image), body, image reference, timestamp. Read and
delivered state is kept per party as a pointer to a sequence.

An order Conversation becomes read-only once its Order reaches a terminal state (`DELIVERED` after
the driver enters the correct delivery code, `CANCELLED`, `REJECTED`); the backend refuses new
messages and images, history stays readable. Support conversations are never suspended. Chat is not
part of Notifications: messages are not notifications, and offline recipients receive a generic push.

## 16. Addresses

Confirmed: **GPS-pin-first.** **Address** (a saved delivery address, owned by exactly one
CustomerAccount) attributes: id, `customer_id`, GeoPoint (lat/lng — the source of truth, required
and finite), label (required, 1 to 50 characters, e.g. "Home"), landmark description (required, 3
to 200 characters, e.g. "blue gate near Total station, Hamdallaye"), optional delivery note (up
to 200 characters), default flag, timestamps. Delivery routing still relies on the pin, not on
street/city text.

**Recipient contact and free-text address details (confirmed 2026-09-27):** every Address also
carries a recipient name (required, 1 to 100 characters) and recipient phone (required, E.164),
plus optional free-text street (200 chars), neighborhood (100 chars), city (100 chars) and building
details (200 chars) — added per `docs/USER.md` §5.2. These are informational only: nothing in
delivery routing depends on them. Recipient name and phone are not really properties of the saved
address itself — they are supplied fresh on every checkout (see §9), because who receives a given
order can differ from who owns the saved address (e.g. an office delivery); a saved Address simply
offers its own contact as the default to prefill. Rows created before this decision have these
fields absent (nullable at the type level), which is tolerated on read; the fields are mandatory
for anything created or edited going forward.

Rules (confirmed 2026-09-25): a customer has at most 10 saved addresses; the first saved address
is the default; choosing a default clears the previous one, so there is never more than one;
deleting the default promotes the remaining address with the latest update; deletion is a hard
delete. There are no ownerless address records: a one-off "deliver here once" address is a pin and
landmark entered at checkout and stored inside the Order as a snapshot, exactly like a saved one,
so editing or deleting a saved address never changes a past Order.

A **Location**'s address (§4) uses the same GeoPoint-first Address shape for consistency and
reuse of any geo/distance logic.

## 17. Vendor Staff and Permissions

**VendorStaffAccount** attributes: id, `business_id`, phone number (auth method pending
`PRODUCT_REQUIREMENTS.md` §8.3), role (`OWNER`, `MANAGER`, `STAFF`), Location scope (all Locations
of the Business, or an explicit subset).

Confirmed: staff accounts belong to the Business, not to an individual Location — one person, one
account, usable across whichever Locations they're granted. A Business has exactly one `OWNER` at
a time (transferable, not multi-owner in V1 — flag if that's wrong). `MANAGER` and `STAFF` are
granted by an `OWNER` or a `MANAGER` with sufficient rights; exact permission granularity per role
(e.g. can `STAFF` edit prices?) is an implementation-level RBAC decision, not resolved here.

## 18. Admin Capabilities

Platform Admin operates cross-tenant by design (never scoped to a `business_id`). Confirmed
capabilities:
- Create, edit, and deprecate entries in the global product Category taxonomy — the only actor
  permitted to do so; vendors only select from existing entries (§7). A Category is never
  hard-deleted while any Product still references it — it is marked `DEPRECATED` (hidden from
  new selection, existing Products keep functioning) to avoid orphaning references. Hard deletion
  is only possible once zero Products reference it.
- Approve/suspend/deactivate a Business; approve/reject a Location.
- Approve/reject/suspend a DriverAccount.
- Set the platform default commission rate and per-vendor CommissionRule overrides.
- Cancel/refund any Order at any stage.
- Create/manage platform-funded Promotions.
- Moderate Reviews (remove/hide, not edit content).
- View data across all tenants for support/dispute resolution.

All cross-tenant admin actions are auditable — see `MULTI_TENANCY.md` §6 for the enforcement
model (this is a hard requirement given how much trust the bypass represents).

## 19. Core Entities and Relationships

```
CustomerAccount 1───* Address
CustomerAccount 1───1 Cart (at most one ACTIVE)
CustomerAccount 1───* Order
CustomerAccount 1───* Review (as author)

Business 1───* Location
Business 1───* VendorStaffAccount
Business 1───* Product
Business 1───* MenuGroup
Business 1───* CommissionRule (effective-dated)
Business 1───* Promotion (when vendor-funded)

Platform 1───* Category (global taxonomy, owned by Platform Administration)
Category 1───* Product (cross-tenant reference — many businesses' products reference the same
                          global Category)

Location 1───* Product availability/price override
Location 1───* Cart
Location 1───* Order

MenuGroup *───* Product (vendor-owned display grouping, independent of Category)

Cart 1───* CartItem (product + selected options + quantity)
Order 1───* OrderItem (snapshot of product + options + price)
Order 1───1 Payment
Order 1───0..1 DeliveryTask
Order 1───0..1 Promotion applied
Order 1───0..1 Review
Order 1───* Conversation (Customer↔Vendor, Customer↔Driver)

Product *───* OptionGroup *───* Option

DriverAccount 1───* DeliveryTask
DeliveryTask 1───* DeliveryOffer

Promotion 1───* Coupon
```

## 20. Important Business Rules and Invariants

- A tenant is a Business; `restaurant_id` never appears as a boundary concept anywhere in the
  system.
- Every tenant-owned record carries (directly or transitively) a `business_id`.
- The product Category taxonomy is platform-global, not tenant-owned. Only Platform Admin may
  create, edit, or deprecate a Category (never hard-delete one still referenced by a Product —
  see §18). Vendors may only select existing Category entries for their Products — there is no
  vendor-facing category-creation path, which is what structurally prevents duplicate global
  categories. Vendor-specific menu organization (MenuGroup) is a separate, tenant-owned concept
  that never substitutes for or duplicates the global taxonomy.
- A Cart has exactly one Location; an Order has exactly one Location (single-vendor checkout).
- Order line items and applied commission rate are immutable snapshots at placement time.
- Order status and DeliveryTask status are independent state machines — never conflated.
- A DeliveryTask is claimed by at most one driver, enforced transactionally, including under
  concurrent accept requests. A claim invalidates every other offer for that task.
- A DeliveryTask is offered at most 3 times. A permanently failed dispatch never cancels the Order
  automatically; it goes to the Platform Admin resolution queue.
- Driver availability is separate from account status. Only an `APPROVED` driver can be online.
- The Payment domain never depends on a specific payment provider. Payments, commission, vendor
  earnings, driver earnings and platform earnings are separate records.
- A Business inherits suspension down to all its Locations; a Location cannot be independently
  reactivated while its Business is suspended.
- A DriverAccount must be `APPROVED` to access delivery workflow functionality, independent of
  successful authentication.
- A CustomerAccount and a DriverAccount are always distinct records, even under the same phone
  number — there is no unified login across the Customer and Driver apps.
- A Review requires a `DELIVERED` Order and rates vendor/location and driver as separate
  dimensions.
- Promotion discounts are attributed to a funding party (platform/vendor/split) at the moment
  they're applied, for correct Payout accounting later.
- Order Chat Conversations become read-only once the Order reaches a terminal state; a Support
  Conversation is independent of any Order and is never read-only.

## 21. Reusability for Future Verticals

Designed to require **no redesign** when a non-restaurant vertical (e.g. grocery, pharmacy) is
added:

| Context | Reusable as-is | Vertical-specific extension point |
|---|---|---|
| Tenancy & Vendor Management | Yes | `Business.vertical` field distinguishes type |
| Catalog | Yes | Product can carry vertical-specific metadata (e.g. "requires prescription") without schema change to the core |
| Cart & Ordering | Yes | None needed |
| Payments & Commission | Yes | None needed |
| Delivery & Dispatch | Yes | None needed — "deliver an Order" is vertical-agnostic |
| Promotions | Yes | None needed |
| Reviews & Ratings | Yes | None needed |
| Notifications, Chat, Addresses | Yes | None needed — already generic |
| Customer/Driver/Admin Identity | Yes | None needed |

The only contexts likely to gain genuinely new concepts for a future vertical are Catalog
(vertical-specific attributes) and possibly Delivery (e.g. temperature-controlled delivery for
groceries) — and even those extend the existing model rather than replacing it.

## 22. Wishlist Domain

Confirmed scope (updated 2026-10-08 by the Project Owner, replacing the earlier "products only" scope): a customer saves **businesses (restaurants)**, privately. Saving individual products is not built. It is its own bounded context (`wishlist`), not folded into Customer Identity or Catalog.

**WishlistItem** attributes: `customer_id`, `business_id` (reference to the Business by id, no foreign key, per `ARCHITECTURE.md` §4), created timestamp. The pair is the primary key. There is no wishlist aggregate: a customer's wishlist is the set of their rows.

Rules:
- Saving an already-saved business is a no-op, not a duplicate.
- A business can be saved only while it is publicly visible (active, with a public location); an unknown or non-public business answers `404`.
- A customer can save at most 200 businesses (`409 WISHLIST_FULL`). The check and the insert run under a per-customer lock so two parallel requests cannot exceed it.
- A saved business that later stops being public is kept in the list and shown as unavailable (name and logo from the business identity, no location), resolved at read time.
- WishlistItem is platform-global data owned by the Customer (see `MULTI_TENANCY.md` §7).
- The list shows the business's primary public location (the nearest to the customer when a position is sent), so the app can open it.

API (customer): `GET /api/v1/customer/wishlist?page=&size=&lat=&lng=`, `GET /api/v1/customer/wishlist/{businessId}` (`{wishlisted}`), `PUT /api/v1/customer/wishlist/{businessId}`, `DELETE /api/v1/customer/wishlist/{businessId}`.

**[OPEN]** Whether a wishlist entry should offer a shortcut into the cart is a screen-design question, not a domain one.

## 23. Table Booking

**Booking** (bounded context `booking`, tenant-owned: every row carries `business_id`) is a customer's
request to dine at one Location at a given time. Attributes: id, `customer_id`, `business_id`,
`location_id`, `starts_at`, party size, `Occasion` (`DINNER`, `LUNCH`, `BIRTHDAY`, `ANNIVERSARY`,
`BUSINESS`, `OTHER`), optional note, contact phone, `BookingStatus`, optional decline or cancel
reason, optional **pre-ordered items** (product, chosen options, quantity, snapshot name and
price), created, responded.

Lifecycle: `PENDING` -> `ACCEPTED` or `DECLINED` (the restaurant; a decline requires a reason);
`PENDING` or `ACCEPTED` -> `CANCELLED` (the customer at any time before it starts, with a required
reason, or the restaurant for an `ACCEPTED` booking with a reason). A customer may also **revise** a
`PENDING` or `ACCEPTED` booking before it starts (day, time, guests, occasion, note, phone, dishes):
the booking keeps its identity and returns to `PENDING`, its previous answer and reason are cleared,
and an `ACCEPTED` booking releases its seats until the restaurant accepts again. `DECLINED` and
`CANCELLED` are terminal.

Invariants:
- Each Location has its **booking settings** (owned by Vendor Management): how long a table is kept (1 to 4
  hours by half hours, 2 by default), how late a customer may book (2 to 48 hours ahead, 2 by default), the
  largest group (1 to 20, 20 by default) and its **closed days** (from today to one year ahead). Changing them
  needs `LOCATION_MANAGE`.
- The start time is on the hour or the half hour, inside the Location's opening hours and at least one hour
  before closing, at least the Location's notice ahead and at most 60 days ahead, in the operating time zone.
- A closed day takes no new booking, including its hours after midnight. Bookings already accepted on it stay.
- A Location may list its **tables** (Vendor Management: a number unique among the tables in use, 1 to 20 seats, an
  optional area). A table is switched off, never deleted, and not while it has coming bookings.
- A Location takes bookings when its settings allow it and it has a table in use or, if it never entered tables, a
  number of guests above zero. The restaurant page and the booking itself read this one rule (`BookableLocation`).
- A booking keeps its seats for the whole visit. The length is the Location's setting when the booking is made
  or revised, saved with it: changing the setting later does not move bookings already made.
- With tables, a time is free when one free table seats the group; only a group larger than every table may use
  several. The restaurant keeps the proposed table or chooses others, and may move an accepted booking. The database
  refuses two accepted bookings on one table at the same time. Bookings accepted before the tables were entered
  still take room.
- The customer sees the table numbers of their own booking once it is accepted, and is told when the restaurant moves it.
- Customer and restaurant may chat from the request until the visit ends; not for a booking the restaurant added itself.
- Without tables, the guests of `ACCEPTED` bookings present at the same moment never exceed the Location's number.
- Both are checked when the request is made and again when the restaurant accepts, one acceptance at a time per
  Location.
- The restaurant records the **attendance** of an `ACCEPTED` booking: arrived (from one hour before the start) or did
  not come (from 15 minutes after), who recorded it and when. It is a separate field; the status does not change. Not
  coming, or leaving early, frees the table. It can be corrected until the end of the day.
- A `PENDING` request closes 24 hours after it was made (or last changed), or one hour before the booked time: it
  becomes `DECLINED` and marked unanswered. The restaurant is reminded once, after one hour.
- A customer has at most one non-terminal booking per Location and slot.
- The restaurant may **add a booking itself** (a call or a walk-in): a name, a Malian phone, no `customer_id`, accepted at
  once. The limits on customers' requests (bookings switched off, closed days, notice, largest group) do not apply to it;
  opening hours, the last hour, 60 days ahead and the table or seat rules do. The name and phone are erased 30 days after
  the booked time. Naddina sends that person nothing.
- **Reminders** exist for `ACCEPTED` bookings without attendance, in the operating time zone, each claimed once per booking
  and start time in `booking.booking_reminder`, so several servers never send one twice and a moved booking is reminded
  again. Customer: the evening before (18:00 to 21:00, only when accepted at least 24 hours ahead), then a lock-screen card
  from 2 hours before to 30 minutes after. Restaurant: a morning summary per Location (08:00 to 11:00), one hour before,
  and 15 minutes after the time while no attendance is recorded. A reminder too late to be useful is dropped.
- The customer may **confirm** an `ACCEPTED` booking before it starts. It is a mark, not a status; a revision clears it.
  No answer changes nothing: the table is kept.
- A customer may switch booking reminders off (`booking.reminders_switched_off`, erased with the account). Answers and
  cancellations by the restaurant are still sent.
- Every dining table has a **TableCode** (96 random bits, unique, V120), printed as a QR code that opens
  `https://naddinaexpress.com/t/{code}`. An owner or manager (`LOCATION_MANAGE`) adds up to 200 tables at once, used numbers
  skipped, and can replace a code; the old one stops working at once. Anyone may read a table by its code, without an
  account: number, seats and the public restaurant. An unknown or replaced code, a table out of use and a restaurant that
  is not public all give the same answer. At the table the menu is at full price. Ordering there is described in
  "Orders at the table" (section 9).
- Pre-ordered items belong to the Business, are active, and satisfy the same option rules as a cart
  line (`ProductSpec`). They are informational: no payment, no order is created.
- A past booking can no longer be accepted, declined, revised or cancelled.
- A revision is held to the same rules as a request (lead time, opening hours, party size, seats left
  excluding the booking's own seats, one open booking per customer, Location and slot).

- **Alerts when a table opens** (V125): a customer asks to be told for an address, a day, hours and a number of people, five
  open requests at most. Everyone waiting is told together and nothing is kept for them.
- **Extras and parties** (V126): an address offers up to ten extras; name and price are copied into the booking and paid at
  the restaurant. A group above the largest online booking sends a **PartyRequest** (up to 200 people, 2 to 180 days
  ahead). `WAITING` -> `PROPOSED` by the restaurant -> accepted by the customer, which creates an accepted booking with its
  tables after the free tables are checked again. A proposal is valid 3 days. No deposit.

The rules are in `docs/superpowers/specs/2027-01-02-regulars-parties-and-loyalty-design.md`.

## 24. Footprint Domain

A customer's **footprint** is the private list of restaurants they recently opened. It is its own bounded context (`footprint`), modelled like the wishlist.

**FootprintVisit** attributes: `customer_id`, `business_id` (reference to the Business by id, no foreign key), `last_viewed_at`. The pair is the primary key; opening a restaurant again moves its visit to the top (an upsert), it never adds a second row.

Rules:
- A visit is recorded only for a publicly visible business (active, with a public location); an unknown or non-public business answers `404`.
- At most 100 visits are kept per customer. Recording a visit drops the oldest ones beyond the limit in the same transaction.
- A visited business that later stops being public stays in the list and is shown as unavailable, resolved at read time.
- Footprint is platform-global data owned by the Customer. It is erased with the customer account and when the business is closed.

API (customer): `GET /api/v1/customer/footprints?page=&size=&lat=&lng=`, `PUT /api/v1/customer/footprints/{businessId}`, `DELETE /api/v1/customer/footprints/{businessId}`, `DELETE /api/v1/customer/footprints`.

## 25. Tips

A **Tip** is money a customer gives to the rider of a delivered order. It lives in `paymentscommission` because it is a payment, next to the order payment and the driver earnings.

**Tip** attributes: id, `order_id`, order reference and business name (snapshots for the history), `customer_id`, `driver_id` (the rider who delivered), `business_id`, amount (XOF), `TipStatus` (`PENDING`, `CAPTURED`, `FAILED`), provider and provider reference (a Stripe PaymentIntent), `captured_at`.

Lifecycle: `PENDING` -> `CAPTURED` (Stripe confirms the payment, by webhook, by the customer's confirm call or by the reconciler) or `FAILED` (the payment was cancelled or replaced). A `FAILED` tip whose payment later succeeds is captured.

Rules:
- Only the customer of a `DELIVERED` order that a rider delivered can tip, and only within 24 hours of `delivered_at` (`409 TIP_ORDER_NOT_DELIVERED`, `TIP_NO_RIDER`, `TIP_WINDOW_CLOSED`).
- One captured tip per order (`409 TIP_ALREADY_GIVEN`); at most one pending tip per order, both enforced by partial unique indexes.
- The amount is whole FCFA between 500 and 50,000 (`422 TIP_AMOUNT_INVALID`). Starting again with the same amount resumes the pending payment; with another amount the pending payment is cancelled at the provider and replaced.
- A captured tip is credited **in full** to the rider: it adds to the rider's earned balance and is listed as a `TIP` transaction. It is not part of the delivery earning, the commission or the restaurant's money, and it is **never refunded**.
- The captured webhook amount and currency must equal the tip, otherwise the event is rejected.
- Capturing publishes `TipReceived`; Notifications records a `TIP_RECEIVED` notification and push for the rider.

API (customer): `GET /api/v1/customer/orders/{id}/tip` (eligibility and the existing tip), `POST …/tip {amountMinorUnits}` (start; returns the Stripe client secret), `POST …/tip/confirm`, `GET /api/v1/customer/tips` (tips given). Riders read tips through the earnings endpoints (`tips` in the summary, `TIP` in the transactions).

**[OPEN]** The amount limits, the 24-hour window and the no-refund rule are the confirmed or proposed defaults of 2026-10-10 (see `PRODUCT_REQUIREMENTS.md` section 7). Whether a tip dispute may be refunded by an admin is not decided.

## 26. Voice Calls

Approved 2026-12-28; the full specification is `docs/superpowers/specs/2026-12-28-in-app-voice-calls-design.md`. The backend rules, the LiveKit rooms and the backend side of ringing exist, and so do the call screens and the ringing inside the customer and rider apps (`packages/calls`). Everything is switched off (`amansi.calls.enabled`): the apps show no call button until `GET /availability` says calls work.

A **VoiceCall** belongs to one Customer↔Driver conversation. Attributes: id, `conversation_id`, order reference, caller and callee, client call id (idempotency), status, end reason, times (created, answered, connected, ended) and a deadline while live. No phone number and no audio is stored.

Lifecycle: `RINGING` -> `CONNECTING` (accepted) -> `CONNECTED` -> `ENDED`. End reasons: `REJECTED`, `MISSED`, `CANCELLED`, `FAILED`, `HUNG_UP`, `TIME_LIMIT`, `ORDER_ENDED`, `CONNECTION_LOST`.

Rules:
- A call is allowed exactly when a message may be sent in that conversation: after pickup, with the assigned rider, until the order ends. Checked when the call starts and again when it is accepted.
- Ringing lasts at most 45 seconds, connecting 20 seconds and the call 180 seconds. The backend enforces them.
- A person is in at most one live call (`409 CALL_BUSY`), enforced by a primary key.
- At most 5 calls per 10 minutes per person and conversation (`429`). Repeating a start with the same client call id returns the same call.
- The end of the order ends a live call at once. A finished call is written once into the conversation, in the same transaction.
- Calls are erased with the account of either person.
- An accepted call has one LiveKit room, named after the call, for two people. A join key opens that room only, for one person's microphone, for 60 seconds, and at most 10 are given per minute. While the call rings only the caller may get a key, and the app keeps the caller's microphone closed until the call is answered, so that the sound starts at once. The called person gets a key only after answering, and nobody gets one after the end (`409 CALL_NOT_JOINABLE`).
- A LiveKit event is only a hint: the backend asks LiveKit who is in the room and decides. The 180 seconds count from the moment the second person reached the room, usually a moment before both have sound.
- When the backend learns that somebody is missing, the call ends after 20 seconds without them (`CONNECTION_LOST`). A short network cut does not end it.
- Every end closes the room, also when nobody answered, because the caller may have waited there; while LiveKit does not answer, the backend tries again every 5 seconds. When LiveKit did not answer while a room was being opened, the close is sent 10 seconds later, in case the room was created late. The people are free at once.
- An account rings on one phone, the last one that registered it (`notifications.call_device`). It rings only while the sign-in it was registered with is the current one, so a phone that was signed out, or replaced by a sign-in on another phone, stops ringing at once. Without such a phone the start answers `409 CALL_NOT_SUPPORTED`, and the attempt is not counted as a call.
- Ringing starts after the call is stored, by a push (Android: Firebase data message; iPhone: Apple VoIP push sent directly by the backend) and by a live update. A push holds only its type, the call id and the end of the ringing. A call that is already over is not rung.
- When a call ends before an answer, the other phone is told by the live update, and an Android phone also by a push. An iPhone gets no stop push, because Apple requires every VoIP push to show a call.
- A push or live update is sent after the commit, away from the request, and is never stored to be sent later. One that is slow or fails never changes or delays the call. If the call ends while its push is on its way, the stop message is sent again after it.

In the apps:
- The backend decides everything; a push, a live update or the sound connection is only a reason to read the call again. The apps also ask every 3 seconds (10 while talking) and close a call by themselves 5 seconds after its limit when the backend cannot be reached.
- A phone rings while the person is signed in and notifications are on in the app. iPhone always uses Apple's own call screen; Android shows the system call notice and, when the app is open, also our screen with answer and decline.
- The microphone is asked for once, when calls become available, because the question cannot be shown on a locked phone. Without it no call starts, and an answered call is declined with an explanation.
- When both people call at the same moment, one call wins and the other phone shows it as an incoming call.
- The call screen shows the name and, until the call is answered, the hidden number of the other person (`7******8`).
- Pressing "call" on an order calls in the app. The ordinary phone call is offered only when that is not possible (calls switched off, the other app too old, no internet) and the app holds a complete number. SMS between customer and rider no longer exists. Calling the restaurant, support and emergency services stays an ordinary call.
- The caller hears a ringback tone until the call is answered or ends. An Android phone rings with our own sound, an iPhone with the sound of Apple's call screen.
- The app registers the phone for calls again each time it is opened, so a new sign-in does not leave a person unreachable.
- After a call nobody answered, or that failed, the rider app offers Naddina Support for 10 seconds.
- A missed call sends a push to the called person when they are not in the app (`MISSED_CALL`); tapping it opens the conversation. There, every call that was not answered can be tapped to call again, in both directions, while calls are still allowed for that order.
- The screen has mute, speaker and hang up, tells the person 15 seconds before the limit, and cannot be hidden while the call runs. Voice messages neither play nor record during a call.

- The call button never opens the phone by itself. When a call in the app is not possible, the person is asked first whether to call with the phone.

Phone numbers:
- `AMANSI_HIDE_PHONE_NUMBERS=true` makes every rider and customer answer about a delivery carry `7******8` instead of the other person's number: first and last digit of the local number, no country code. It is off by default; the Project Owner switches it on after most people have updated, because an older app would dial the hidden number.
- The customer keeps seeing the recipient number they entered. The restaurant and the admin panel keep the full number. A call answer always carries the hidden number.

API, under `/api/v1/customer/calls` and `/api/v1/driver/calls`: `POST /`, `GET /active`, `GET /{id}`, `POST /{id}/accept`, `POST /{id}/reject`, `POST /{id}/hang-up`, `POST /{id}/join-key`, `GET /availability` (whether calls work, and the live topic of this person). The phone is registered with `PUT` and `DELETE /api/v1/{customer|driver}/devices/call-token` (`platform`, `token`, and for an iPhone `environment`: `SANDBOX` or `PRODUCTION`). Live updates (`CALL_CHANGED`: call id, conversation id, status, end reason) arrive on `/topic/calls.party.<ROLE>.<id>` over the chat connection. LiveKit sends its events to `POST /api/v1/webhooks/livekit`; the signature and the checksum of the body are verified.

## 27. Loyalty card and regular customers

Approved 2027-01-02, specification `docs/superpowers/specs/2027-01-02-regulars-parties-and-loyalty-design.md`.

**LoyaltyProgramme** (one per Business): active, visits needed (5 to 20), smallest amount, one dish as gift. **LoyaltyCard**,
**LoyaltyStamp** and **LoyaltyGift** belong to one Customer and one Business (V127).

- A visit counts when it is finished and paid: a delivered order or the customer's own dishes at a table. One stamp a day at
  most, unique per order or visit. The amount is the food really paid, after discounts.
- A full card gives a gift for 60 days and a new card starts. One reminder 7 days before the end.
- In a delivery order the gift is a discount of the restaurant on that dish; options stay paid. It is never combined with a
  coupon and never partly used: when the 70% limit does not leave room, or another discount saves as much, the gift stays.
  The commission is on the price before discount, as for every promotion.
- At the table the waiter taps "Offrir"; the bill does not change.
- A cancelled or refunded order takes its stamp back and returns a gift used in it, with its original end date.
- A dish promised as a gift cannot be withdrawn before another of the same price or more replaces it (`409 DISH_IS_A_GIFT`).

**Customers of a restaurant** (module `regulars`, no table of its own): first name, photo, visits, last visit, bookings not
honoured, favourite dish and card, over 12 months and for that Business only. "Habitué": 3 paid visits in 90 days. Needs
`CUSTOMER_READ` (owner and managers). Phone, address, last name and other restaurants are never returned.
