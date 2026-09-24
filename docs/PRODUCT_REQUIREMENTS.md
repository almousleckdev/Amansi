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
- Manage staff accounts and their permissions/location scope.
- View orders, payouts (pending payment model decision), and reviews; respond to reviews.
- Create vendor-funded promotions.

### Platform Admin panel
- Own and manage the global product category taxonomy.
- Approve/suspend vendors and locations.
- Approve/reject driver applications.
- Configure default and per-vendor commission rates.
- Cross-tenant order/dispute visibility and resolution.
- Manage platform-funded promotions.
- Moderate reviews.

## 6. Explicitly Out of Scope for V1

- Multi-vendor cart / split checkout.
- Vendor-owned/managed delivery fleets (driver pool is platform-managed only).
- Actual payment gateway integration. Providers are now confirmed as Orange Money and Moov
  Money for V1 (§7), but no integration work happens until payment custody (§8.1) is resolved.
- Automated dispatch/matching algorithm design (the domain must support it; the algorithm itself
  is a later design task).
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
| Commission model | Per-vendor configurable rate, platform-set default |
| Delivery fee | Platform-calculated, not vendor-set |
| Catalog model | Generic Product/Category/Option model from day one, reusable beyond restaurants |
| Category taxonomy ownership | Platform Admin owns and manages the global category taxonomy. Vendors select existing categories for their products and cannot create duplicate global categories. Vendor-specific menu organization is a separate, vendor-owned concept. |
| Cancellation/refund authority | Tiered: customer can self-cancel before vendor acceptance; vendor can cancel/reject before preparation begins; platform admin can cancel/refund at any stage |
| Addressing | GPS-pin-first, with free-text landmark description; no dependency on formal street addressing |
| Promotion funding | Configurable per promotion: platform-funded, vendor-funded, or split |
| Mobile money providers (V1) | Orange Money and Moov Money (Mali) |
| Mobile stack | Flutter + Riverpod, shared design system, strict platform-adaptive UI (Cupertino/Material) |
| Backend architectural style | Clean Architecture + DDD + Modular Monolith |
| Backend language | Java 21 |
| Wishlist scope | Products only (not vendors/locations), customer-private, own module (`docs/DOMAIN_MODEL.md` §22) |
| Business type and category recommendation | A `Business` has a business type (`BusinessType`). Cuisine categories are recommended per business type (a restaurant sees Fast Food, Breakfast & Bakery, Coffee & Tea, etc.); type `OTHER` sees all. Vendors may suggest a new category, which Platform Admin approves, rejects, or merges into an existing one. |
| Driver rejection | Rejecting a driver application requires a reason. It is stored and shown to the driver. |
| Proof of delivery (confirmed 2026-09-24) | Customer OTP: the customer reads a short code to the driver to complete delivery. Photo proof may be added later. Not yet implemented. |
| Dispatch offer model (confirmed 2026-09-24) | Timed offer of roughly 30-45 seconds. If the driver does not accept in time, the task is re-dispatched to another driver. Not yet implemented. |
| Driver delivery state machine (confirmed 2026-09-24) | `docs/DOMAIN_MODEL.md` §11 is authoritative. `docs/RIDER.md` must follow it. An `ARRIVED_AT_CUSTOMER` state exists only if it is first added to the domain model. |
| Driver location reporting (confirmed 2026-09-24) | Only while online. About every 5-10 seconds during a delivery and about 30 seconds while idle. Background location is required while a delivery is active. Not yet implemented. |
| Vendor rejection (confirmed 2026-09-24) | A vendor application can be rejected with a required reason shown to the vendor, mirroring the driver flow. Implemented: `BusinessStatus.REJECTED`, `BUSINESS_REJECT` permission, reason shown to the vendor. A rejected vendor cannot resubmit yet; that flow is not decided. |
| Business logo (confirmed 2026-09-24) | Optional at registration. Can be added later from the vendor dashboard. |
| Overnight opening hours (confirmed 2026-09-24) | A location may close after midnight (for example 18:00 to 02:00). Implemented: a closing time earlier than the opening time means the next day; identical times are invalid. |
| Category mappings (confirmed 2026-09-24) | The seeded business-type to category mappings in migration V22 are accepted, including the bakery, dessert, and food-truck ones that were inferred. |
| Category taxonomy shape (confirmed 2026-09-23) | `Category` is a single platform-global taxonomy with multiple kinds, not separate systems: `CUISINE`/`DIETARY`/`TAG` (vendor-registration classification, confirmed during the vendor-registration work) and `MENU` (Product's menu categorization, e.g. "Starters"/"Beverages", per `docs/DOMAIN_MODEL.md` §7). All kinds share the same Platform-Admin-only CRUD/audit/permission machinery and the same public read path. |

## 8. Open Questions Requiring Project Owner Confirmation

These are **not implemented and not assumed**. Each blocks the directly related domain area.

1. **Payment custody** — Is Amansi the merchant of record (collects payment, holds funds, pays
   out vendors minus commission), or do vendors collect directly and get invoiced for commission
   separately? This blocks the entire Payments & Commission domain and payout mechanics. This
   remains open regardless of the mobile money providers now being confirmed (§7) — custody is a
   separate question from which providers are integrated.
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
19. **Customer account suspension** — `CustomerAccount` has no status today, so the admin
    Customers page is read-only (search by phone, sign-in method filter, detail). Can a Platform
    Admin suspend a customer? If so: does suspension block login immediately, what happens to
    in-progress orders and refunds, and can the customer see a reason (as drivers and vendors
    can)? Also: `CustomerAccount` stores no name, so search by name is not possible until the
    customer profile is modelled.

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

## 9. Risks

See `ARCHITECTURE.md` §14 and `MULTI_TENANCY.md` §9 for architecture- and tenancy-specific risks.
Product-level risks:

- Building Payments before the custody question is resolved would require rework of money-moving
  code — this domain is intentionally sequenced last among core flows.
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
