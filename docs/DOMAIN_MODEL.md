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
| Payments & Commission | **Core** | Payment, CommissionRule, Payout |
| Delivery & Dispatch | **Core** | Driver assignment, DeliveryTask, delivery state machine |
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
status (`OPEN`, `CLOSED`, `TEMPORARILY_UNAVAILABLE`), delivery zone/radius, catalog availability
overrides.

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

**[OPEN: PRQ-3]** Whether phone verification is mandatory even for Google/Apple sign-in, and at
what point in onboarding it's collected.

## 6. Driver/Delivery Domain

**DriverAccount** attributes: id, phone number (E.164, unique, verified flag), status
(`PENDING_APPROVAL`, `APPROVED`, `REJECTED`, `SUSPENDED`), vehicle type, required documents
(scope pending §8.5), availability state (`OFFLINE`, `ONLINE_AVAILABLE`, `ON_DELIVERY`), current
location (ephemeral, not a durable domain record — see `ARCHITECTURE.md` for how live location
data is handled outside the relational model).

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
Category (platform-global taxonomy — e.g. "Starters", "Beverages")
 — owned and managed exclusively by Platform Admin (Platform Administration module)
 — vendors have read-only access: they select existing entries, they cannot create, edit,
   or delete Category entries, which structurally prevents duplicate global categories
 — this is the same Category entity used for vendor-registration classification
   (`CUISINE`/`DIETARY`/`TAG`, see `MULTI_TENANCY.md`/vendor registration), distinguished by a
   `MENU` kind — one platform-global taxonomy with multiple kinds, not two separate systems
   (confirmed 2026-09-23, `PRODUCT_REQUIREMENTS.md` §7)
 └─ Product   — a sellable item; business-owned, id, name, description, base price,
                 reference to exactly one platform Category, image reference,
                 status (ACTIVE/INACTIVE)
     └─ OptionGroup — e.g. "Size", "Spice level"; required/optional, min/max selections
         └─ Option    — e.g. "Large" (+500 XOF), "Extra spicy" (no price delta)

MenuGroup (vendor-owned, e.g. "Chef's Specials", "Today's Offers")
 — a separate, purely presentational concept: how a vendor organizes/orders its own Products
   for display, independent of which global Category each Product belongs to
 — business-owned; a Product may appear in zero or more MenuGroups
```

Product and OptionGroup are owned at **Business** level — one catalog per vendor, shared
conceptually across its Locations. **[OPEN: PRQ-5]** Whether a Location may override
availability (in-stock toggle) and price per Product, without duplicating the Product itself, is
not yet confirmed — see `PRODUCT_REQUIREMENTS.md` §8.5. The `catalog` module's first
implementation pass (2026-09-23) deliberately has no Location-override concept; Product
pricing/availability is business-wide only until this is answered. Category, by contrast, is
**not** business-owned — it is shared platform-wide reference data that every vendor's Products
draw from, which is what keeps category naming consistent across the whole marketplace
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

A customer has at most one `ACTIVE` cart at a time. Adding a product from a different Location
than the cart's current `location_id` requires clearing the cart first (this is a UX rule
enforced by the domain invariant "a Cart has exactly one Location," not a separate business
process). A Cart converts to an Order at checkout and is never mutated afterward.

## 9. Order Lifecycle

**Order** is created from a Cart at checkout: immutable snapshot of items, options, and prices at
that moment — later Catalog changes never retroactively affect a placed Order.

Order attributes: id, `customer_id`, `location_id` (and thus `business_id` transitively),
OrderItems (snapshotted), delivery Address, applied Promotion (if any), Payment reference,
DeliveryTask reference, status, timestamps per status transition.

State machine:

```
PLACED
  → ACCEPTED (vendor)         → PREPARING → READY_FOR_PICKUP → OUT_FOR_DELIVERY → DELIVERED
  → REJECTED (vendor)
  → CANCELLED (customer, only while PLACED; or admin, any state before DELIVERED)
FAILED_DELIVERY  (terminal, reached from OUT_FOR_DELIVERY)
```

Authority per the confirmed tiered model:
- **Customer** may cancel only while status is `PLACED` (before vendor acceptance).
- **Vendor** may reject/cancel only before `PREPARING` begins.
- **Platform Admin** may cancel or force-refund at any stage.

**[OPEN: PRQ-6]** Exact cancellation time windows and refund percentages are not yet defined —
the state machine above is confirmed, the numeric thresholds are not.

`READY_FOR_PICKUP` is the handoff point to the Delivery & Dispatch context (§11) — Order status
and DeliveryTask status are deliberately separate state machines (see §11) so delivery logistics
never leak into order semantics.

## 10. Payment and Commission Model

**[OPEN: PRQ-1]** — Payment custody (who is merchant of record) is **not decided**. Mobile money
providers for V1 are confirmed as Orange Money and Moov Money (`PRODUCT_REQUIREMENTS.md` §7) —
that is a separate question from custody and does not resolve it. The structures below are drawn
regardless of custody model, since both models need the same records; what differs is which
party's system of record is authoritative for the money movement.

**Payment** attributes: id, `order_id`, amount breakdown (subtotal, delivery fee, promotion
discount, commission amount, total charged to customer), status (`PENDING`, `CAPTURED`,
`REFUNDED`, `FAILED`), provider reference (pending §8.2).

**CommissionRule** attributes: id, `business_id`, percentage, effective date range. An Order's
commission is computed using the CommissionRule effective **at order placement time** — later
rate changes never retroactively alter historical orders (mirrors the Catalog-snapshot
invariant in §9).

**Payout** (vendor-facing aggregation of what a Business is owed): id, `business_id`, period,
gross amount, commission deducted, vendor-funded promotion deductions, net amount, status. This
entity's actual settlement mechanics depend entirely on the custody decision and are not
designed further until that's resolved.

## 11. Delivery Lifecycle

Driver pool is platform-managed (confirmed) — dispatch may assign any `APPROVED`,
`ONLINE_AVAILABLE` driver to any vendor's order, not just drivers tied to one Business.

**DeliveryTask** attributes: id, `order_id`, `driver_id` (nullable until assigned), status,
timestamps per transition. Independent state machine from Order:

```
UNASSIGNED → ASSIGNED → EN_ROUTE_TO_VENDOR → ARRIVED_AT_VENDOR → PICKED_UP
  → EN_ROUTE_TO_CUSTOMER → DELIVERED
ASSIGNED → UNASSIGNED (driver rejects/cancels before pickup — automatic re-dispatch, bounded
  retry count)
UNASSIGNED → DISPATCH_FAILED (retry count exhausted, or no driver found within a timeout —
  terminal for the DeliveryTask, requires human resolution)
```

**Order/DeliveryTask synchronization is explicit, not implied:** while a DeliveryTask is
`UNASSIGNED` or being re-dispatched, the Order stays at `READY_FOR_PICKUP` — re-dispatch attempts
are invisible to Order status by design, since they're an operational retry, not a customer-facing
state change. Only when a DeliveryTask reaches `DISPATCH_FAILED` does the Order transition
(to `CANCELLED` with a system-attributed actor, or to a state awaiting Platform Admin
intervention — **[OPEN]** which of the two is the right default is a product decision, not a
domain one, and is not resolved here). Once a DeliveryTask is `PICKED_UP` or later, a failure
(e.g. the driver cannot complete delivery) moves the Order to `FAILED_DELIVERY` directly, since
at that point the order physically exists in the driver's possession and re-dispatch from scratch
is not meaningful in the same way.

**Offer and completion (confirmed 2026-09-24):** an assignment is a timed offer of roughly 30-45
seconds. If the driver does not accept in time it is treated like a rejection and the task
returns to `UNASSIGNED` for re-dispatch, within the same bounded retry count. Completing a
delivery (`EN_ROUTE_TO_CUSTOMER` to `DELIVERED`) requires the customer's OTP.

The actual assignment/matching algorithm (nearest driver, load balancing, etc.) is explicitly out
of scope for this phase (`PRODUCT_REQUIREMENTS.md` §6) — the domain only needs to support "a
DeliveryTask gets assigned a driver somehow," with the retry/failure semantics above being the
part that *is* decided now, because leaving it undefined would surface as a real bug (orders
stuck with no resolution path) rather than a cosmetic gap.

## 12. Promotions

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

A Review can only be created once an Order reaches `DELIVERED`. Reviews are visible platform-wide
(read model, not tenant-scoped for reading) but only editable by their author and moderatable by
Platform Admin.

## 14. Notifications

Generic subdomain: **NotificationTemplate** (per event type, e.g. "order accepted") and a
per-recipient **NotificationDelivery** record (channel: push, SMS, in-app; status: sent,
delivered, failed). Triggered by domain events published from other contexts (Order accepted,
DeliveryTask assigned, Promotion applied, etc.) — Notifications never contains business logic
about *when* to notify, only *how*.

SMS is a first-class channel given Mali's connectivity profile, not an afterthought.

## 15. Chat

**Conversation** is always scoped to an Order — there is no general-purpose messaging. Pairings:
Customer↔Vendor, Customer↔Driver. **Message** attributes: id, `conversation_id`, sender
reference, body, timestamp, read status. A Conversation becomes read-only once its Order reaches
a terminal state (`DELIVERED`, `CANCELLED`, `FAILED_DELIVERY`).

**[OPEN]** Whether Vendor↔Driver chat is needed is not confirmed — not included in V1 scope
(`PRODUCT_REQUIREMENTS.md` §6) unless raised later.

## 16. Addresses

Confirmed: **GPS-pin-first.** **Address** attributes: id, owner reference (CustomerAccount, or
none for an ad-hoc order-time address), GeoPoint (lat/lng — the source of truth), free-text label
(e.g. "Home"), free-text landmark description (e.g. "blue gate near Total station, Hamdallaye").
No dependency on formal street/postal fields; they may exist as optional free text but are never
required or relied upon for delivery routing.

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
- Chat Conversations are Order-scoped and become read-only once the Order reaches a terminal
  state.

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

Added after initial foundation work — confirmed scope: **products only** (not vendors/locations),
**customer-private** (no vendor-facing aggregate visibility in V1), modeled as its own bounded
context rather than folded into Customer Identity or Catalog.

**WishlistItem** attributes: id, `customer_id`, `product_id` (reference to Catalog's Product by
id — cross-module reference, not a foreign key, per `ARCHITECTURE.md` §4), created timestamp.
There is no separate `Wishlist` aggregate root wrapping the items — a customer's wishlist is
simply the set of their `WishlistItem` rows, mirroring how Cart/Order relate to their line items
but without a parent object, since a wishlist has no lifecycle state machine of its own (unlike
Cart, which converts to an Order).

Rules:
- A `(customer_id, product_id)` pair is unique — saving an already-saved Product is a no-op, not
  a duplicate entry.
- Removing a Product from the platform (Business/Location suspended, Product deactivated) does
  not delete existing WishlistItems referencing it — the customer's saved list is preserved, but
  the Catalog module's read path is responsible for indicating the item is currently unavailable
  when the wishlist is displayed (the same "reference by id, resolve at read time" pattern used
  elsewhere, e.g. Category in §7).
- WishlistItem is platform-global data (owned by the Customer, not a tenant) — see
  `MULTI_TENANCY.md` §7 for its classification alongside Cart/Order/Address.

**Reusability:** vertical-agnostic like the rest of the generic/supporting contexts — "save a
Product for later" needs no vertical-specific extension.

**[OPEN]** Whether a wishlist item should surface back into the Cart with one tap (e.g. an
"add saved items to cart" action) is a UX decision for the screen-design phase, not a domain
question — the domain only needs `WishlistItem` to exist and be queryable by `customer_id`.
