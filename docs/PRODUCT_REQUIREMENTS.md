# Amansi — Product Requirements

Status: **Foundation phase.** This document captures confirmed product decisions and open
questions for a Mali-first, multi-tenant food marketplace. See `DOMAIN_MODEL.md` for entity-level
detail and `MULTI_TENANCY.md` for the tenant model.

## 1. Vision

A multi-tenant marketplace connecting independent food vendors in Mali with customers, fulfilled
by a platform-managed driver network. Built so that the same core (tenancy, catalog, ordering,
payments, delivery, promotions, reviews) can support additional retail verticals later without a
redesign.

## 2. Client Surfaces

| Surface | Users | Platform |
|---|---|---|
| Customer app | End customers placing orders | Flutter mobile |
| Driver app | Platform-approved delivery drivers | Flutter mobile |
| Vendor panel | Vendor owners/managers/staff | Web (proposed — see `ARCHITECTURE.md`) |
| Platform Admin panel | Amansi platform operators | Web (proposed — see `ARCHITECTURE.md`) |
| Backend/API | Serves all of the above | See `ARCHITECTURE.md` |

## 3. Actors & Roles

| Actor | Description | Tenant-scoped? |
|---|---|---|
| Customer | Places orders, browses vendors, rates orders | No — platform user |
| Driver | Delivers orders, part of the platform driver pool | No — platform user |
| Vendor Owner | Ultimate owner of a Business; full authority over it | Yes — scoped to one Business |
| Vendor Manager | Delegated authority over a Business or specific Locations | Yes |
| Vendor Staff | Operational role (e.g. order acceptance, catalog updates) | Yes, and optionally further scoped to specific Locations |
| Platform Admin | Operates across all tenants; approvals, disputes, configuration | No — cross-tenant by design |
| Platform Support/Ops | Narrower admin capabilities (support tooling) | No — cross-tenant, permission-limited |

Full role/permission detail: `MULTI_TENANCY.md` §5.

## 4. Authentication Requirements (Confirmed)

### Customer app
- Phone number + OTP.
- Google Sign-In and Apple Sign-In as alternatives.
- Phone number + password as a further alternative, added 2026-09-21 — the password is always
  tied to the same phone-verified `CustomerAccount` (set from within the app after establishing
  identity via OTP or OAuth), never a standalone email/password identity. There is no
  forgot-password-by-email flow; a customer who forgets their password re-authenticates via
  phone + OTP and sets a new one.
- A customer account cannot authenticate into the Driver app.

### Driver app
- Phone number + OTP. No Google/Apple sign-in.
- Phone number + password as a further alternative, added 2026-09-23 — mirrors the customer
  model: the password is always tied to the same phone-verified `DriverAccount` (set from within
  the app after establishing identity via OTP), never a standalone email/password identity.
- Driver accounts are created and approved by the platform.
- A driver cannot authenticate/use the Driver app until their account is confirmed/approved,
  even if phone verification (or password authentication) succeeds.
- A driver account cannot authenticate into the Customer app.

### Vendor panel (staff)
- Phone number + OTP, or phone number + password — confirmed 2026-09-23, mirrors the
  customer/driver model. Resolves PRQ-2 for vendor staff (Platform Admin auth remains open).
- A prospective Business Owner authenticates via phone **before** any Business exists — the
  resulting `VendorStaffAccount` starts unlinked (`role = OWNER`, no `business_id`). Submitting
  registration (business details + certificate + owner identity documents) creates the `Business`
  (`PENDING_REVIEW`) and links the account to it in the same transaction.
- Manager/Staff accounts are not self-registered: they're created by an existing Owner/Manager
  for their already-linked Business, and only ever exist with a `business_id` already set.
- A vendor staff account cannot authenticate into the Customer or Driver apps.

### Platform Admin panel
**Not yet confirmed — open question, see §8.**

Architecturally, Customer and Driver identities are separate accounts in separate bounded
contexts (not one account with a role switch) — see `ARCHITECTURE.md` §8. This is what makes the
"cannot cross-login" rule structural rather than a UI restriction. The same phone number may
independently hold a Customer account, a Driver account, and a Vendor staff account — these are
distinct records, not a shared identity.

## 5. MVP Feature Scope

### Customer app
- Discover vendors/locations by proximity, browse catalog, search.
- Build a single-vendor cart, checkout, track order status and driver location live.
- Manage saved addresses (GPS-pin based).
- Rate completed orders (vendor and driver separately).
- Order-scoped chat with vendor and driver.
- Apply promotions/coupons at checkout.
- Save products to a personal wishlist for later (products only, private to the customer).
- Book a table in advance (date, time slot, party size, occasion, note, contact phone) and optionally pick dishes ahead; the restaurant accepts or declines.

### Driver app
- Apply/onboard as a driver; see approval status.
- Go online/offline, receive and accept/reject delivery assignments.
- Navigate to vendor and customer, update delivery task status.
- Order-scoped chat with customer.
- View earnings per delivery (payout mechanics depend on §8 payment custody decision).

### Vendor panel
- Manage Business profile and Location(s).
- Manage catalog: products and option groups, per-location availability/pricing, and
  vendor-specific menu organization. Products are assigned to existing platform categories —
  vendors cannot create or edit categories.
- Accept/reject/prepare incoming orders.
- Accept or decline table bookings and set how many guests each location seats per time slot.
- Upload, replace or remove the restaurant's cover image.
- Manage staff accounts and their permissions/location scope.
- View orders, payouts (pending payment model decision), and reviews; respond to reviews.
- Create vendor-funded promotions.

### Platform Admin panel
- Own and manage the global product category taxonomy.
- Approve/suspend vendors and locations.
- Approve/reject driver applications.
- Configure the service fee and the driver fee (per-vendor overrides are not built).
- Cross-tenant order/dispute visibility and resolution.
- Manage platform-funded promotions.
- Moderate reviews.

## 6. Explicitly Out of Scope for V1

- Multi-vendor cart / split checkout.
- Vendor-owned/managed delivery fleets (driver pool is platform-managed only).
- Production payment gateway integration. Orange Money and Moov Money are the intended
  production providers (§7) but no API access exists yet, so they are not integrated and must not
  be described as available. Stripe Test Mode is the development and testing provider only (§7).
  Stripe Test Mode integration is approved as part of the Cart & Ordering slice (§7, confirmed
  2026-09-25). Production payment custody (§8.1) remains open.
- Automated dispatch/matching algorithm design beyond the confirmed rules in §7 (the domain must
  support it; the ranking of eligible drivers is a later design task).
- Multi-currency support (assume CFA franc only unless told otherwise).
- Any non-restaurant vertical content (grocery, pharmacy, etc.) — the domain must not preclude
  it, but no vertical-specific features are built now.
- Real-time chat infrastructure choice, push/SMS provider integration.
- Any UI screens — this phase is domain/architecture only.

## 7. Confirmed Business Decisions

| Decision | Choice |
|---|---|
| Cart scope | Single-vendor (single-location) cart only |
| Driver model | Platform-managed driver pool, dispatched across vendors |
| Tenant isolation strategy | Shared database, `business_id` on every tenant-owned record, enforced isolation (app layer + DB row-level security) |
| Staff scope | Staff accounts belong to the Business (tenant), assignable to specific Locations |
| Service fee and driver fee (confirmed 2026-10-05, replaces the 15% commission of 2026-09-26) | The customer pays a **flat service fee of 750 FCFA per order**, charged on top of the food and the delivery fee, **whatever the customer orders** (two dishes or ten cost the same fee). Amansi also keeps a fixed **driver fee of 150 FCFA** per order from what the driver earns; it is not charged to the customer and is saved on the order. Both are configuration (`amansi.pricing.service-fee`, `amansi.pricing.driver-fee`), never hard-coded, and both are snapshots on the order. The restaurant receives **100% of its menu subtotal**. Amansi's earnings (service fee + driver fee) are counted **when the customer pays**, not when the restaurant accepts; a refunded order earns nothing. A per-vendor rule is not built. Whether the driver fee is deducted at payout or per delivery is open until Delivery & Dispatch exists. |
| Delivery fee (confirmed 2026-09-26) | Platform-calculated, not vendor-set, and **distance-based**: **500 XOF plus 100 XOF per kilometre**, measured in a straight line between the restaurant pin and the customer's delivery pin, rounded to the nearest whole XOF (halves up), **never above 3,000 XOF** (the 500 XOF minimum is implied by the base amount). Every value is configurable. Example: 6.4 km gives 1,140 XOF. Implemented at checkout and saved on the order snapshot; earnings records are left to the payments slice. |
| Earnings split (confirmed 2026-09-26, updated the same day) | The customer pays the **menu subtotal + the delivery fee + Amansi's commission**. The restaurant earns 100% of the menu subtotal, the **driver earns the delivery fee**, and **Amansi earns the commission**. Worked example: food 5,000 XOF, delivery 1,140 XOF, commission 750 XOF; the customer pays 6,890 XOF; the restaurant earns 5,000, the driver 1,140 and Amansi 750. Vendor and driver dashboards must show earnings, transaction history and payout status (the payments slice). Not yet implemented. |
| Catalog model | Generic Product/Category/Option model from day one, reusable beyond restaurants |
| Category taxonomy ownership | Platform Admin owns and manages the global category taxonomy. Vendors select existing categories for their products and cannot create duplicate global categories. Vendor-specific menu organization is a separate, vendor-owned concept. |
| Cancellation/refund authority | Tiered: customer can self-cancel before vendor acceptance; vendor can cancel/reject before preparation begins; platform admin can cancel/refund at any stage |
| Addressing | GPS-pin-first, with free-text landmark description; no dependency on formal street addressing |
| Promotion funding | Configurable per promotion: platform-funded, vendor-funded, or split |
| Payment providers (confirmed 2026-09-25) | **Development and testing:** Stripe Test Mode, used to exercise the whole marketplace payment flow (customer payment, platform commission, vendor earnings, driver earnings). It is not a production provider. **Production:** Orange Money and Moov Money are planned, but their APIs are not available to Amansi yet and nothing is integrated. The payment architecture is provider-agnostic: adding a provider must not change the payment domain, and the domain must never depend on Stripe directly. Not yet implemented. |
| Financial visibility (confirmed 2026-09-25) | The customer pays for the order. The platform receives its commission. A vendor sees its order revenue and earnings. A driver sees its delivery earnings. The admin sees total platform revenue, commissions and financial activity. Payments, commissions, vendor earnings, driver earnings and platform earnings are separate concepts. Not yet implemented. |
| Mobile stack | Flutter + Riverpod, shared design system, strict platform-adaptive UI (Cupertino/Material) |
| Backend architectural style | Clean Architecture + DDD + Modular Monolith |
| Backend language | Java 21 |
| Wishlist scope | Products only (not vendors/locations), customer-private, own module (`docs/DOMAIN_MODEL.md` §22) |
| Business type and category recommendation | A `Business` has a business type (`BusinessType`). Cuisine categories are recommended per business type (a restaurant sees Fast Food, Breakfast & Bakery, Coffee & Tea, etc.); type `OTHER` sees all. Vendors may suggest a new category, which Platform Admin approves, rejects, or merges into an existing one. |
| Driver rejection | Rejecting a driver application requires a reason. It is stored and shown to the driver. |
| Proof of delivery (confirmed 2026-09-24) | Customer OTP: the customer reads a short code to the driver to complete delivery. Photo proof may be added later. Implemented 2026-10-05: a 4-digit code generated per delivery, shown to the customer once a driver is assigned, hidden after delivery, and checked by the backend; 5 wrong attempts lock the delivery (see question 39). |
| Dispatch offer model (confirmed 2026-09-25, supersedes the 2026-09-24 30-45 second range) | An offer to a driver expires after **30 seconds**, treated as a rejection. A `DeliveryTask` is offered at most **3 times**. Both the offer timeout and the no-driver timeout are configurable. Implemented 2026-10-05 with the defaults in question 22. |
| Dispatch eligibility (confirmed 2026-09-25) | Distance-based. A driver only receives or sees offers within a configured radius of their current location. Initial radius options are 5 km and 10 km. The radius is configurable. Geographic filtering uses PostGIS. Implemented 2026-10-05 with Redis geospatial search, as `IMPLEMENTATION_BLUEPRINT.md` §7.2 specifies (driver locations are not stored in Postgres); the radius default is in question 25. |
| Driver claim invariant (confirmed 2026-09-25) | Two drivers must never be able to accept or claim the same `DeliveryTask`, including under concurrent requests. The backend enforces this transactionally. When one driver claims a task, every other offer for it becomes invalid. Implemented 2026-10-05: row locks on the offer, the task and the driver, plus a unique index allowing one in-progress delivery per driver; covered by concurrent tests. |
| Dispatch failure (confirmed 2026-09-25) | When a `DeliveryTask` reaches `DISPATCH_FAILED` the Order stays `READY_FOR_PICKUP` and is **not** cancelled automatically. It enters a Platform Admin resolution queue, the customer is notified, and it needs manual resolution. For now the admin can re-dispatch or assign a driver manually. Cancelling from the queue involves a refund and is not offered until payments exist. The queue shows how long each item has been waiting and raises age alerts. Implemented 2026-10-05 for the task, the admin list, re-dispatch and manual assignment (audited); the customer notification and the Deliveries page of the admin panel are not built yet (question 49). |
| Driver availability (confirmed 2026-09-25) | A separate availability value (`OFFLINE`, `ONLINE_AVAILABLE`, `ON_DELIVERY`), distinct from the account lifecycle status. Only an `APPROVED` driver can be online. `ON_DELIVERY` is set by the system when a task is claimed, never by the driver. Implemented 2026-10-05. |
| Driver heartbeat (confirmed 2026-09-25) | A driver whose location heartbeat stops for longer than a configurable timeout is treated as unavailable for new dispatches. Implemented 2026-10-05; the timeout value is in question 25. |
| Driver suspension during a delivery (confirmed 2026-09-25) | Suspension normally takes effect after the driver's current delivery finishes. An admin can force immediate suspension explicitly. Implemented 2026-10-05 for the normal case (suspension takes effect when the delivery ends); the forced immediate suspension is not built (question 22). |
| Driver delivery state machine (confirmed 2026-09-24, updated 2026-09-25) | `docs/DOMAIN_MODEL.md` §11 is authoritative and `docs/RIDER.md` follows its terminology. `ARRIVED_AT_CUSTOMER` was added to the domain model on 2026-09-25. |
| Implementation order (confirmed 2026-09-25, revised the same day) | Cart & Ordering first, including a **Stripe Test Mode payment of the order total** at checkout using the existing test keys, then Delivery & Dispatch. The commission and delivery fee rules are decided (§8, PRQ-23, PRQ-24) and applied at checkout; earnings records, vendor and driver earnings dashboards and payouts follow in a later payments slice. The Stripe integration sits behind the provider-agnostic payment port and is development and testing only. Not yet implemented. |
| Driver location reporting (confirmed 2026-09-24) | Only while online. About every 5-10 seconds during a delivery and about 30 seconds while idle. Background location is required while a delivery is active. Implemented 2026-10-05 on the server: a heartbeat endpoint that keeps the position for the heartbeat timeout; the app side comes with the rider app. |
| Driver app languages (confirmed 2026-10-05) | French is the default language and English is the second. The app has no Chinese. |
| Vendor rejection (confirmed 2026-09-24) | A vendor application can be rejected with a required reason shown to the vendor, mirroring the driver flow. Implemented: `BusinessStatus.REJECTED`, `BUSINESS_REJECT` permission, reason shown to the vendor. A rejected vendor cannot resubmit yet; that flow is not decided. |
| Business logo (confirmed 2026-09-24) | Optional at registration. Can be added later from the vendor dashboard. |
| Overnight opening hours (confirmed 2026-09-24) | A location may close after midnight (for example 18:00 to 02:00). Implemented: a closing time earlier than the opening time means the next day; identical times are invalid. |
| Category mappings (confirmed 2026-09-24) | The seeded business-type to category mappings in migration V22 are accepted, including the bakery, dessert, and food-truck ones that were inferred. |
| Category taxonomy shape (confirmed 2026-09-23) | `Category` is a single platform-global taxonomy with multiple kinds, not separate systems: `CUISINE`/`DIETARY`/`TAG` (vendor-registration classification, confirmed during the vendor-registration work) and `MENU` (Product's menu categorization, e.g. "Starters"/"Beverages", per `docs/DOMAIN_MODEL.md` §7). All kinds share the same Platform-Admin-only CRUD/audit/permission machinery and the same public read path. |
| Storefront reads (confirmed 2026-09-25) | Public cross-vendor reads use database-enforced public visibility, not the admin pool. The customer list shows all locations of `ACTIVE` businesses with availability and next opening time. A location can take an order only when its business is `ACTIVE`, its status is `OPEN`, and the current time (Mali time) is inside its opening hours. The client may send the customer's pin, which sorts nearest first and marks locations whose delivery radius does not reach the customer. Implemented: `GET /api/v1/customer/storefront/locations` and `/locations/{id}/menu`. |
| Saved addresses (confirmed 2026-09-25) | Saved addresses only in the addresses module; the Order stores its own snapshot of the chosen address, and a one-off address is a pin and landmark entered at checkout and stored inside the Order. A saved address has a required label, pin and landmark and an optional delivery note, with no street or city fields. At most 10 per customer, exactly one default, hard delete. Implemented: `/api/v1/customer/addresses`. |
| Recipient contact and richer address fields (confirmed 2026-09-27) | A saved Address also carries a required recipient name and phone and optional free-text street, neighborhood, city and building details (per `docs/USER.md` §5.2). Recipient name and phone are required at checkout on every order — saved address or one-off — and are always taken fresh from the checkout request, never read back off a saved address, because who receives an order can differ from who owns the saved address. Historical rows without these fields still load; the fields are mandatory for anything created or edited going forward. Implemented: `/api/v1/customer/addresses`, `/api/v1/customer/checkout/quote`, `/api/v1/customer/orders`. |
| Cart (confirmed 2026-09-25) | Single-restaurant cart, tenant-scoped and customer-scoped, both enforced in the database. A line stores its add-time unit price; every read re-prices from the catalog and flags `priceChanged`; the checkout request carries the total the customer saw and checkout refuses if it differs. Lines merge by product plus option set; quantity 1 to 20 per line and 30 lines per cart; no per-line notes. Adding requires the restaurant to be able to take orders now. The cart shows a subtotal only; the delivery fee is decided at checkout. Implemented: `/api/v1/customer/cart`. |
| Order placement (confirmed 2026-09-26) | Two-step checkout: a quote for the chosen delivery address (saved, or a one-off pin and landmark stored only inside the order), then placing the order with the total the customer saw; refused if the total or the cart changed. The customer pays the menu subtotal + the delivery fee (500 XOF + 100 XOF per km in a straight line, capped at 3,000 XOF) + the flat 750 XOF service fee; the restaurant earns 100% of the subtotal, the driver the delivery fee less the 150 XOF driver fee, Amansi the service fee and the driver fee. Placing re-checks the restaurant, the delivery radius, availability and option rules and converts the cart atomically; the order is an immutable snapshot with a random `AMS-` reference. The customer can list, read and cancel their orders while `PENDING_PAYMENT` or `PLACED`. Earnings records are a later slice; the vendor's actions are covered by the Vendor order handling row below. Implemented: `/api/v1/customer/checkout/quote` and `/api/v1/customer/orders`. |
| Payments, Stripe Test Mode (confirmed 2026-09-26) | The customer pays a Stripe PaymentIntent (client secret returned by the backend); a signature-verified webhook is the only thing that marks it paid. Money is charged immediately. An order is created `PENDING_PAYMENT` and becomes `PLACED` only when paid; unpaid orders expire after 15 minutes; only paid orders may be shown to vendors and drivers, and because row-level security alone does not hide `PENDING_PAYMENT` orders from the owning business, the vendor reads filter to `PLACED` and later (see Vendor order handling) and driver reads (a later slice) must do the same. A paid order that is cancelled, or a payment that arrives after cancellation or expiry, is refunded in full by a scheduled reconciler (about every 10 seconds, at most once per payment through a refund idempotency key); failed refunds are listed for Platform Admin to retry. A verified refund event overrides the recorded refund state, and a retry after a provider-confirmed failure is a new refund with the key `refund-<paymentId>-<n>` (a retry after a timeout reuses the same key). The Stripe webhook must be subscribed to `payment_intent.succeeded`, `payment_intent.payment_failed`, `payment_intent.canceled`, `refund.updated` and `refund.failed`; the reconciler never polls Stripe, so late payments depend on the webhook. Stripe Test Mode is for development and testing only; Orange Money and Moov Money are later adapters behind the same port. Implemented: `POST/GET /api/v1/customer/orders/{id}/payment`, `POST /api/v1/payments/webhooks/stripe`, `GET /api/v1/admin/payments` and `POST /api/v1/admin/payments/{id}/refund` (`PAYMENT_REFUND`). |
| Vendor order handling (confirmed 2026-09-26; vendor visibility reversed 2026-09-27) | A paid order flows `PLACED` → `ACCEPTED` → `PREPARING` → `READY_FOR_PICKUP`, or `PLACED` → `REJECTED` (reason required), or `ACCEPTED` → `CANCELLED` (vendor, reason required, only before preparation starts). A paid order the vendor has not answered within 15 minutes of payment (configurable) is cancelled by the system with the reason `VENDOR_NO_RESPONSE`; a rejected, vendor-cancelled or system-cancelled paid order is refunded in full by the existing payment reconciler. `PENDING_PAYMENT` orders are never shown to the vendor — the vendor queries filter to paid statuses because row-level security alone does not hide them. The vendor sees the order reference, the items with options and quantities, the subtotal, statuses, reasons, timestamps, and the delivery recipient's **name, phone and full delivery address** (landmark, street, neighborhood, city, building details) — so the vendor can call the customer directly, for example when an item has sold out. The vendor never sees the customer's account id, the raw GPS pin (reserved for the future driver), the fees or the commission. A printable per-order receipt with the assigned driver's details is planned but blocked on Delivery & Dispatch. Access is business-level, not per-location. The panel polls rather than receiving push notifications. Implemented: `/api/v1/vendor/orders` (list, counts, get, accept, reject, prepare, ready, cancel) and the panel pages `/orders/active`, `/orders/all`, `/orders/history`. |
| Table booking (confirmed 2026-10-04) | A customer books a table at a restaurant location in advance for a date and time slot, with a party size, an occasion (dinner, lunch, birthday, anniversary, business, other), an optional note, a contact phone and optionally dishes chosen ahead of time. The restaurant **accepts or declines** the request (a decline needs a reason). **No payment or deposit** is taken in this version. A restaurant limits seating with a **maximum number of guests per time slot** per location. `docs/superpowers/specs/2026-10-04-table-booking-design.md` lists the defaults chosen where the Project Owner has not yet decided. |
| Reviews (confirmed 2026-10-04) | A review rates the restaurant and may also rate the driver, as two separate dimensions (`docs/DOMAIN_MODEL.md` §13). Reviews are public to customers per restaurant, newest first, with an average, a count and a 1 to 5 distribution; driver ratings are never shown on the restaurant page. Filters: all, recent (last 30 days), positive (4 and 5), negative (1 and 2). A customer can only write a review for a `DELIVERED` order, which needs Delivery & Dispatch, so submission is not built yet. In development every restaurant location without reviews gets two sample reviews at startup. |
| Restaurant cover image (confirmed 2026-10-04) | A business has an optional cover image shown at the top of its restaurant page. Owners and managers (`PROFILE_UPDATE`) can upload, replace and remove it from the vendor dashboard. JPG, PNG or WebP, up to 10MB. |

## 8. Open Questions Requiring Project Owner Confirmation

These are **not implemented and not assumed**. Each blocks the directly related domain area.

1. **Payment custody** — Is Amansi the merchant of record (collects payment, holds funds, pays
   out vendors minus commission), or do vendors collect directly and get invoiced for commission
   separately? This blocks the entire Payments & Commission domain and payout mechanics. This
   remains open regardless of the mobile money providers now being confirmed (§7) — custody is a
   separate question from which providers are integrated. Stripe Test Mode is integrated for
   development; production custody is still undecided.
2. **Platform Admin panel authentication method** — Not specified. (Vendor panel/staff auth is
   now confirmed — phone + OTP or phone + password, §4 — this item now covers Platform Admin
   only.)
3. **Customer identity when signing in via Google/Apple** — Is a verified phone number still
   mandatory (collected before first order), given SMS is used for delivery communication? If
   so, at what point in the flow is it collected?
4. **Driver application/approval workflow** — Does a driver self-register in the app (phone OTP
   verifies identity, then submits documents, then waits for admin approval), or are accounts
   created entirely by platform staff with no driver-initiated flow? What documents/KYC are
   required for Mali?
5. **Per-location catalog** — Assumed that catalog is owned at Business level with per-Location
   availability/price overrides (a location can hide or reprice an item). Needs confirmation.
   The `catalog` module's first implementation pass (2026-09-23) deliberately does not build any
   Location-level override — `Product` pricing/availability is business-wide only — pending this
   answer. This is a scoping decision, not an oversight; Location overrides are a distinct,
   additive piece of work once PRQ-5 is resolved.
6. **Exact cancellation/refund windows** — The tiered authority model is confirmed; the specific
   time windows and refund percentages are not defined yet.
7. **Tax/VAT handling** — Does Mali require tax to be calculated/itemized on orders? Not
   addressed yet.
8. **Vendor onboarding process** — Partially confirmed 2026-09-23: self-service, phone-first
   (§4), submitting business legal/display name, business phone/email, a business certificate
   document, and the Owner's full name + passport/national ID (front and back) — a `Business`
   created this way starts `PENDING_REVIEW`. Still open: exactly which certificate/registration
   document Malian regulation requires (this scaffold accepts any document upload without
   validating its type against a specific legal registry), and whether bank/payout details are
   collected at this stage or deferred to when Payments & Commission (PRQ-1) is built.
9. **Backend and Vendor/Admin panel tech stack** — Proposed in `ARCHITECTURE.md`, pending your
   approval before anything is scaffolded.
19. **Customer account suspension** — Partly resolved 2026-09-25. Implemented: a Platform Admin
    can block, unblock and delete a customer, each with a required reason recorded and audited. A
    blocked or deleted customer is refused at sign-in immediately and sees a localized message
    that tells them to contact support; the reason itself is not shown to the customer. Still
    open: what happens to in-progress orders and refunds when a customer is blocked (blocked on
    Cart & Ordering and Payments), whether the customer should see the reason, as drivers and
    vendors can, and name search, since `CustomerAccount` stores no name until the customer
    profile is modelled.

18. **Vendor staff permission matrix** — Defaults implemented, awaiting Owner confirmation (not
    confirmed). `OWNER`: every permission. `MANAGER`: everything except assigning roles
    (`STAFF_ROLE_ASSIGN`); a manager may invite, deactivate and change the location scope of `STAFF`
    accounts only, never other managers or the owner. `STAFF`: read menu and locations, read and
    update orders (`LOCATION_READ`, `MENU_READ`, `ORDER_READ`, `ORDER_UPDATE`). Permissions:
    `PROFILE_UPDATE`, `LOCATION_READ`, `LOCATION_MANAGE`, `STAFF_READ`, `STAFF_MANAGE`,
    `STAFF_ROLE_ASSIGN`, `MENU_READ`, `MENU_UPDATE`, `ORDER_READ`, `ORDER_UPDATE`, `FINANCE_READ`.
    The matrix is fixed per role; custom per-staff permissions are not built. Deactivated staff
    cannot sign in. Open: should managers see finance, may staff toggle a location open/closed, and
    should the owner be able to grant per-person permissions?

20. **Vendor staff account rules** — Defaults implemented, awaiting Owner confirmation (not
    confirmed). An Owner or Manager creates a staff account with a phone number, a temporary
    password and a role; the staff member signs in with phone and password and must choose their own
    password before using anything else (enforced by the backend: other vendor endpoints return
    `PASSWORD_CHANGE_REQUIRED` until they do). Any staff member can change their own password by
    giving the current one. "Block" and "deactivate" are the same reversible state: the account
    cannot sign in, its session cannot be refreshed, and it can be reactivated ("unblocked").
    "Remove" is a soft delete: the account disappears from the list, cannot sign in or be
    reactivated, and its phone number can be used for a new account. Who may act on whom: the Owner
    may manage Managers and Staff, a Manager may manage Staff only, nobody may deactivate, remove or
    reset the password of themselves (use Profile to change your own) or of the Owner, and the
    Owner cannot be deactivated, removed or re-roled, which also guarantees a business always keeps
    its one Owner. Open: should a removed account's history be retained for audit, should managers
    be allowed to reset passwords at all, is a temporary-password hand-over acceptable versus an
    SMS invitation, and should staff have a display name (the header shows the phone number).

21. **Admin sidebar structure** — `docs/PlatformAdminDashboard.md` lists Orders, Customers,
    Vendors, Drivers, and Deliveries both as analytics views and as marketplace management pages.
    Implemented: Marketplace holds the management pages (Vendors, Customers, Drivers, Orders,
    Deliveries); Analytics keeps only Overview and Sales until real analytics data exists, and
    per-entity metrics are to be shown inside the corresponding management page. The header help
    icon was removed and the notification bell shows an empty state, since neither has a backend.
    Open: confirm this structure, or state which per-entity analytics views should return.

22. **Offer concurrency model** — The confirmed rules say a driver claims a task exclusively and
    that a task is offered at most 3 times with a 30 second timeout. They do not say whether an
    offer goes to one driver at a time (sequentially) or to several eligible drivers at once. The
    claim invariant holds either way. Also open: whether a driver cancelling after having accepted
    counts as one of the 3 offers, and whether a driver who declined or timed out may be offered
    the same task again. Also open: what happens to an active `DeliveryTask` when an admin forces
    a driver's suspension mid-delivery, especially after pickup.
    Implemented 2026-10-05 as defaults, awaiting confirmation: an offer goes to one driver at a
    time, nearest first, with 30 seconds to answer; a driver who declined, timed out or gave the
    task up is never offered that task again; giving the task up before pickup counts as one of the
    3 offers; a driver already holding an open offer or a delivery is skipped; after pickup a driver
    cannot give the task up; a forced suspension mid-delivery is not built.
23. **Delivery fee formula** — Resolved 2026-09-26 (§7): 500 XOF plus 100 XOF per kilometre in a
    straight line between the restaurant pin and the delivery pin, whole XOF (halves up), capped at
    3,000 XOF, all configurable.
24. **Commission base and earnings split** — Resolved 2026-09-26 (§7): the customer pays the menu
    subtotal, the delivery fee and, since 2026-10-05, a flat 750 XOF service fee that no longer
    depends on the menu subtotal; the restaurant earns 100% of the subtotal, the driver the
    delivery fee less 150 XOF, Amansi the service fee and the 150 XOF driver fee. Still open: how
    promotions affect the fees (no promotions exist yet).
25. **Dispatch timing values** — Not defined: the no-driver timeout (how long a task keeps
    looking when no driver is online before it becomes `DISPATCH_FAILED`), the heartbeat timeout
    after which a driver is treated as unavailable, and which of the 5 km and 10 km radii is the
    default.
    Implemented 2026-10-05 as defaults, awaiting confirmation: radius 10 km, no-driver timeout 10
    minutes, heartbeat timeout 90 seconds (three missed idle pings), all configurable under
    `amansi.dispatch`.
26. **Payment method during Cart & Ordering** — Resolved for development 2026-09-25: orders are
    paid with a Stripe Test Mode payment at checkout. Not decided: whether another method such as
    cash on delivery is ever supported, and if so whether the driver handles cash. No other method
    is built in this slice. Whether the vendor sees an order before the payment succeeds was
    resolved 2026-09-26 (§7, Vendor order handling): the vendor never sees an unpaid order.
27. **Accepted-order timeout** — An `ACCEPTED` order that the vendor never marks `PREPARING` or
    `READY_FOR_PICKUP` has no timer in this slice; a timeout here needs the Delivery & Dispatch
    context and is not designed yet.
28. **Location-scoped vendor staff for orders** — Vendor order handling is business-level access
    only; staff scoped to specific Locations are not modelled for orders, and whether they should
    be is not decided.

38. **Driver pay per delivery** — Implemented as a default on 2026-10-05, awaiting confirmation: the
    driver earns the delivery fee less the 150 XOF driver fee, never below zero, stored on the
    delivery when it is created. The driver design shows other figures (a gain of 2 500 XOF on the
    home card and 3 000 XOF with a 500 XOF delivery fee on the offer screen) that do not follow
    this rule, so the amounts in the app come from the backend and not from the design. Open: the
    real rule, and how tips, waiting time or long distances change it.
39. **Delivery code attempts** — Implemented as a default on 2026-10-05: a driver gets 5 wrong
    codes, after which the delivery is locked and needs support. There is no admin tool yet to
    unlock or complete a locked delivery. Open: the limit, and what support does when the customer
    cannot give the code.
40. **Arrival checks** — The driver's arrival at the restaurant and at the customer is not checked
    against their position; the driver taps the button. Open: whether the backend should refuse the
    arrival when the driver is far from the stop, and how far counts as near.
41. **Distance and time estimates** — Shown figures are straight-line distances and a time computed
    at an average of 20 km/h (`amansi.dispatch.average-speed-kmh`), not a road route. Open: use a
    routing service for real road distance and time.
42. **Driver offers are polled, not pushed** — The backend has no WebSocket or push channel, so
    the driver app asks for offers every few seconds while online. Open: when to add push
    notifications and a real-time channel, which also unblocks customer notifications.
43. **Who can read delivery data** — Delivery tasks belong to a business but are read by drivers,
    customers and platform admins, who are not tenants, so the delivery tables have no row-level
    security yet. Vendor access to their own deliveries (a Delivery History page) will need a
    policy on `business_id` before it is built.
44. **Stripe is test mode only** — Confirmed 2026-10-05: Stripe is used for development and testing
    only, never for production money. The driver design shows a Stripe payout account; the real payout
    provider and rule for drivers are undecided (see questions 1 and 34), so the payout screens are built
    provider-agnostic and run on test mode.
45. **Driver earnings, balance and withdrawals** — Built 2026-10-05 as defaults, awaiting confirmation.
    Each completed delivery adds the driver's earning (the delivery fee less the 150 XOF driver fee) to a
    ledger once. Available balance is earnings minus withdrawals that are requested or paid. A withdrawal is
    a request for a chosen amount, never below `amansi.payouts.minimum-withdrawal` (default 1 000 XOF) and
    never above the available balance; it needs a payout account and is held as "pending" until a Platform
    Admin marks it paid or rejects it with a reason (the amount then returns to the balance). Two requests
    at once cannot spend more than the balance. There is no automatic payout, no payout schedule, no fee on
    withdrawals and no bonus or incentive system (the design's "Bonus / Incitations" line is left out).
    Open: the real minimum, whether payouts are automatic or on request, a payout schedule, bonuses, and
    who bears the payout provider's fees. The admin panel has no page for withdrawals yet; the endpoints
    (`/api/v1/admin/driver-withdrawals`, permissions `PAYOUT_READ` and `PAYOUT_MANAGE`) exist.
46. **Driver payout account** — Built 2026-10-05: one account per driver with a free-text reference
    (for now an email or identifier) and the provider `STRIPE_TEST`, which is test mode only (question 44).
    Orange Money and Moov Money are not offered because they are not integrated. Open: the real providers,
    what an account holds for each, and any verification of the account.
47. **Driver notifications** — Built 2026-10-05: stored notifications for a new delivery offer, an earning
    added, a withdrawal paid and a withdrawal rejected, listed in the app and marked read when opened. There
    is no push notification, no document-status notification, no announcement tool and no notification
    preferences. Open: which other events notify, push delivery, and announcements.
48. **Driver support** — Built 2026-10-05: the driver sends a typed report (delivery, customer, restaurant,
    lost order, accident, other) with a message and optionally a delivery; the Platform Admin can list and
    resolve reports through the API (`SUPPORT_READ`, `SUPPORT_MANAGE`). The support and emergency phone
    numbers are configuration (`amansi.support.phone`, `amansi.support.emergency-phone`) and are empty
    until the Owner gives the real numbers; the app says so instead of calling. There is no chat with the
    support and no admin page yet. The FAQ and the terms of use are draft texts written in the app, to be
    replaced by approved ones. Open: the real numbers, the approved FAQ and terms, answer times, chat.
49. **Not built yet in the driver experience** — Bonuses and incentives, push notifications, the "work
    preferences" line of the profile, document details and renewal, editing the profile, in-delivery chat,
    the customer notification when a delivery fails, and the admin pages for deliveries, withdrawals and
    support requests. The rider app screens of the design are all built except these.
50. **Customer order tracking** — The customer app follows an order from payment to delivery: a floating
    banner for the ongoing order, a tracking screen with a map, the steps (waiting for the restaurant,
    preparing, finding a rider, rider heading to the restaurant, rider on the way, arrived, delivered), an
    arrival window, the 4-digit delivery code once a rider is assigned, calls to the restaurant and the rider,
    the order summary and "order again". **Open:** the arrival window is the rider's straight-line travel
    time at the average speed plus a fixed 15-minute width, and shows nothing before a rider is assigned;
    the real rule (restaurant preparation time, traffic) is not decided. The design's "change delivery
    details", "rush the order" and "request after-sales" actions are not built because they need business
    rules (can the address change after payment, what a rush does, refund and after-sales flow). A customer
    support contact and in-order chat with the rider are not built. The "to review" and "refunds" tabs of
    the orders list stay empty until review writing and refunds exist.

## 9. Risks

See `ARCHITECTURE.md` §14 and `MULTI_TENANCY.md` §9 for architecture- and tenancy-specific risks.
Product-level risks:

- Building Payments before the custody question is resolved would require rework of money-moving
  code — this domain is intentionally sequenced last among core flows. Stripe Test Mode does not
  remove this risk: it exercises the flow in development, but production custody (§8.1) is still
  undecided and Orange Money and Moov Money are not integrated.
- Running a Stripe-based flow in development could be mistaken for a production payment
  capability. It is a test provider only.
- Undefined driver KYC/approval requirements could block the Driver app's core value proposition
  (a working, trustworthy delivery pool) at launch.
- GPS-pin-first addressing depends on customers having reasonable location accuracy/data
  connectivity at signup and checkout — worth validating early with real Malian address data.

## 10. Non-Functional Notes

- **Confirmed:** UI language support is **English and French only** across all client
  applications (Customer, Driver, Vendor panel, Admin panel) — no other language (e.g. Bambara)
  is in scope. All UI text must go through an i18n layer (no hard-coded English-only strings in
  any client), even though only two locales are supported today, so adding a third later is a
  translation-file change, not a code change.
- **Confirmed 2026-09-21:** the Customer app's default/fallback locale is **French**, not English
  — device locale resolves to French or English if the device is set to one of those, and falls
  back to French (not English) for any other device locale. Driver/Vendor/Admin default locale is
  not yet confirmed; do not assume French applies there without asking.
- Currency: assume CFA franc (XOF) unless told otherwise (open question §8.2 covers payment
  rails, not currency itself).
- Connectivity: design should tolerate intermittent/low-bandwidth mobile connections common in
  the target market — this affects later technical choices (e.g. sync strategy, image sizes),
  not the domain model itself.
29. **Table booking defaults** — Implemented as defaults, awaiting Owner confirmation (not confirmed):
    one-hour time slots on the hour inside the location's opening hours; a booking must start at
    least 2 hours from now and at most 60 days ahead; 1 to 20 guests; capacity counts the guests
    of `ACCEPTED` bookings in the same slot and a request that would exceed it is refused; a
    customer may cancel a `PENDING` or `ACCEPTED` booking any time before it starts and must give a
    reason (Owner decision, 2026-10-04), and a restaurant may cancel an `ACCEPTED` one with a
    reason; a customer may change the day, time, guests, occasion, note, phone and dishes of a
    `PENDING` or `ACCEPTED` booking before it starts (Owner decision, 2026-10-04), and a change
    to an `ACCEPTED` booking sends it back to `PENDING` so the restaurant confirms again (default,
    not confirmed: it protects the restaurant from a table it never agreed to); a `PENDING`
    booking is not auto-expired. Open: cancellation windows, no-show handling, whether a PENDING request should
    expire, whether pre-selected dishes become a real order on arrival, deposits (blocked on
    payment custody, question 1), and whether bookings should notify by SMS or push (the
    notifications module is not built).
30. **Review submission** — Writing a review needs a `DELIVERED` order, which does not exist until
    Delivery & Dispatch is built, so only reading, summaries and the development seed exist. Orders now reach `DELIVERED` when the driver completes the delivery, so the way is clear to build review writing; it is not built yet.
    Open: whether a customer may rate only the driver, how long after delivery a review stays
    editable, and the moderation workflow for hiding a review.
31. **Restaurant page figures** — The design shows delivery time, minimum order, delivery fee and
    cuisine line on the restaurant card. None of these has a defined source yet: no delivery time
    estimate rule, no minimum-order setting, and the fee is only computed at checkout. They are
    not shown until the Project Owner defines them.
32. **Menu categories and "Popular"** — The category chips on the restaurant menu (for example Populaire,
    Entrées, Plats de résistance) are the restaurant's own menu groups, created in the vendor
    dashboard. An automatic "Popular" section needs a ranking rule that does not exist yet (most
    ordered over which period, and whether a vendor may pin dishes). Until the Project Owner defines
    it, "Popular" is only a group the restaurant creates itself.
33. **Sales, earnings and payout definitions** — Built as a working proposal on 2026-10-05, not
    confirmed. Reports count an order on the day it is **paid** (not delivered, since Delivery &
    Dispatch does not exist). *Sales* are the dish prices of paid orders that were not cancelled or
    rejected; *refunded* is the same measure for paid orders that were later cancelled or
    rejected; *earnings* are sales after refunds. The restaurant keeps 100% of dish prices; the
    service fee is the platform's. Delivery fees are shown as *collected*, not as anyone's revenue.
    Time is bucketed in UTC, which is Mali's time. Customers are counted, never named, and a
    *new* customer is one whose first paid order with that restaurant (or on the platform) falls in
    the period. Not decided: when revenue should be recognised once delivery exists, who bears
    the payment provider's fees and refund costs, and whether refunded service fees are returned.
34. **Payouts** — No payout rule exists. The vendor and admin Payouts pages only show the balance
    each restaurant is owed (dish prices of paid orders minus refunds) and say that nothing has
    been paid out. Not decided: the payout schedule and minimum, the payout method (bank, Orange
    Money, Moov Money), who triggers a payout, how a payout is reconciled with refunds that
    arrive later, and the currency and fee treatment. No payout data model or action is built.
35. **Reports access** — Vendor analytics and finance require the `FINANCE_READ` permission, held
    by the Owner and Manager roles and not by Staff. Admin reports use two new permissions,
    `ANALYTICS_READ` and `FINANCE_READ`, plus `ORDER_READ` for orders; the Super Admin role gets
    them automatically when the backend starts, other roles need them added. Whether Manager
    should see finance is not confirmed.
36. **Payment confirmation** — Resolved 2026-10-05: the backend no longer depends only on the
    payment provider's webhook. After the card sheet succeeds the app asks the backend to confirm
    the payment, the backend asks the provider itself, and a background job does the same for any
    payment older than 20 seconds that is still pending. The webhook stays and is applied once.
    Open: nothing; the webhook secret must still be configured for refunds to be confirmed quickly.
37. **Paying after the restaurant closes** — Decided 2026-10-05 as a safeguard, not confirmed: a
    customer cannot start or restart a payment for an unpaid order once the restaurant can no longer
    take orders (closed, outside its opening hours, temporarily unavailable or inactive); the order
    then expires on its own. A payment that was already taken is still settled, and the order is
    refunded if the restaurant does not answer. The customer app also refreshes its restaurant
    lists every minute, when it returns to the foreground and when the customer returns to Home or
    Explore, so a card never keeps showing a stale Open or Closed.
