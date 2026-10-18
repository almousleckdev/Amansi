# Amansi — Engineering Guide

Amansi is a Mali-first, multi-tenant food marketplace. The platform connects independent
vendors (restaurants and, eventually, other retail verticals) with customers, through a
platform-managed delivery driver network.

Client surfaces: Customer mobile app, Driver mobile app, Vendor panel, Platform Admin panel,
backed by a single API.

## Current Phase

**Domain-design phase for most of the system, with the identity slice implemented.** The
governing documents below remain the source of truth for how the system is modeled overall.

Implemented today (backend, Spring Modulith): `customeridentity`, `driveridentity` (including
admin driver-application review with a required rejection reason), `identityinfrastructure`,
`vendormanagement` (Business with business type and logo, Location with address and opening
hours, VendorStaff, self-service vendor registration, admin vendor-application review),
`platformadmin` (admin auth, roles/permissions, the hierarchical Category taxonomy for businesses, the flat product categories and category suggestions,
audit log), `reviews` (restaurant reviews with an optional driver dimension, public reads and summaries, restaurant replies, report and admin hide/restore moderation, platform reviews, issues and improvements from customers, restaurants and riders, a development seed; writing a review waits for Delivery & Dispatch), `booking` (table bookings: customer requests, restaurant accepts or declines, guests-per-slot capacity), `catalog` (Product, OptionGroup/Option, MenuGroup — no Location-level
price/availability overrides yet, see PRQ-5), `deliverydispatch` (driver presence and location heartbeat, delivery tasks created when an order is ready, one-at-a-time offers, exclusive claim, the driver delivery steps with a customer code, admin re-dispatch and manual assignment; polling for offers; the rider's position is pushed live to the customer app and the vendor panel over WebSocket, see `docs/LIVE_TRACKING.md`), `notifications` (driver notifications, and restaurant notifications for new paid orders, customer cancellations, table requests, reviews and subscription changes; push through Firebase Cloud Messaging for the customer and rider apps and the vendor and admin panels, see `docs/PUSH_NOTIFICATIONS.md`), driver earnings, payout account and withdrawals inside `paymentscommission`, driver support requests inside `driveridentity`, `chat` (a permanent customer–restaurant thread, per-order rider chats and Amansi Support over WebSocket/STOMP with text and image messages, read state, typing, presence, per-party soft delete, push fallback and the admin support inbox, see `docs/CHAT.md`; the first WebSocket in the system), `wishlist` (a customer saves restaurants, see `docs/DOMAIN_MODEL.md` §22), `footprint` (the restaurants a customer recently opened, §24), tips for riders inside `paymentscommission` (a separate Stripe payment after delivery, 100% to the rider, §25), `platform` (cross-cutting: exceptions, tenancy,
storage, the shared WebSocket/STOMP infrastructure in `platform.realtime`), `sharedkernel`, and the customer-facing slice: `addressesgeo`, `storefront`,
`cartordering` (cart, order placement, vendor order handling) and `paymentscommission` (Stripe Test
Mode), and `promotions` (promotions, coupons and campaigns with the pricing engine), `referrals` (invitations with a QR, attach by scan, admin-set reward policy, qualification on the first delivered order, personal reward coupons; see `docs/PROMOTIONS_REFERRALS.md`). Everything else described in the governing documents —
customer and admin notifications, and review writing — is domain-design-only: scaffolded
module packages with no implementation. Nothing in those areas should be treated as built until code
exists that matches it.

Client surfaces: the `apps/user` (customer) and `apps/rider` (driver) Flutter apps have their
first real features (phone/OTP/password auth for `apps/user`; a multi-step onboarding flow plus
application-status and rejection-reason display for `apps/rider`). `web/admin` (including the Growth → Referrals area) has auth, dashboard
shell, vendor and driver application review, catalog taxonomy management, customers
(read-only), Administration (admin users, roles and permissions, audit log), orders, subscriptions, review moderation, platform feedback, deliveries, live deliveries, rider support, service areas and a read-only view of the platform rules. `web/vendor` has auth, a multi-step registration
wizard (business, location with Google Maps picker and opening hours, owner ID, documents), and a
dashboard shell with working Menu pages (products with image and options, menu groups, platform
categories, options), and the Restaurant section (business profile, locations, opening hours,
staff with a fixed role-to-permission matrix, see PRQ-18), Delivery Settings (read-only delivery radius per location) and Delivery History (the business's own deliveries with the rider's first name); its other feature pages are still empty.

The rider app's post-registration experience (`docs/RIDER.md`) depends on Delivery & Dispatch.
The first backend slice exists; the app may only be built on endpoints that exist (presence, offers,
deliveries, history), and earnings, payouts, notifications and support wait for their backend slices.

Do not begin implementing a new bounded context (any of the domain-design-only modules above)
until the governing documents for it are reviewed and the Project Owner has explicitly signed
off. Work on the already-implemented identity slice (bug fixes, refactors, hardening) does not
require re-triggering that sign-off. When a business rule affecting money, orders, delivery, or
tenant isolation is ambiguous, it must be flagged as an open question — never assumed.

## Governing Documents

| Document | Purpose |
|---|---|
| `docs/PRODUCT_REQUIREMENTS.md` | Actors, roles, feature scope per client surface, confirmed decisions, open questions |
| `docs/DOMAIN_MODEL.md` | Full domain specification — entities, lifecycles, invariants, bounded contexts |
| `docs/MULTI_TENANCY.md` | Tenant definition, isolation strategy, vendor hierarchy, staff/permission model |
| `docs/ARCHITECTURE.md` | Technical architecture — layering, module map, proposed stack, auth architecture |
| `docs/IMPLEMENTATION_BLUEPRINT.md` | Implementation-grade detail — aggregates, API/event contracts, database/concurrency, resilience, client architecture, deployment |
| `docs/PLATFORM_ADMIN_BRIEF.md`, `docs/PlatformAdminDashboard.md` | Platform Admin panel scope and dashboard specification |
| `docs/VendorDashboard.md` | Vendor dashboard and registration specification |
| `docs/RIDER.md` | Driver app post-registration experience specification (blocked on Delivery & Dispatch) |
| `docs/PROMOTIONS_REFERRALS.md` | Promotions, coupons, referrals, the pricing engine and stacking rules (approved; promotions, coupons, campaigns and referrals built) |
| `docs/FINANCIAL_LEDGER.md` | Order allocation, double-entry ledger and settlement design (awaiting Project Owner approval; fee-model conflict open) |
| `docs/LIVE_TRACKING.md` | Live rider tracking: the 4-second rider uplink, accuracy and ordering rules, the WebSocket downlink to the customer app and the vendor panel, who may subscribe, the shared real-time infrastructure in `platform` (approved 2026-10-18; building) |
| `docs/ACCOUNT_DELETION.md` | Self-service account deletion for customers, riders and restaurant staff: what is erased, what is kept anonymously, when it is refused, and the open retention questions (confirmed 2026-10-10) |

Read `DOMAIN_MODEL.md` and `MULTI_TENANCY.md` before touching anything related to vendors,
orders, or tenant-scoped data. Read `ARCHITECTURE.md` before creating any new module, service,
or app.

## Core Engineering Principles

### Architectural style (backend)

- **Clean Architecture + DDD tactical patterns + Modular Monolith** topology. See
  `docs/ARCHITECTURE.md` for the full layering and module map.
- Each module = one bounded context. Dependency direction inside a module is always
  `interface → application → domain ← infrastructure`. The domain layer depends on nothing
  outside itself.
- Modules never reach into another module's domain or infrastructure layers directly.
  Cross-module interaction happens only through a module's published application-layer
  interface, or asynchronously through domain events.
- The Shared Kernel is limited to true ubiquitous-language primitives (money, geo-coordinates,
  pagination, identifiers, result/error types). It does not become a dumping ground for
  convenience code — if something is only used by one module, it stays in that module.

### Code quality

- **No comments in source files.** Code must be self-explanatory through naming and structure.
  If a comment feels necessary, restructure or rename instead.
- No hacks, no temporary workarounds, no speculative abstractions, no prototype-quality code.
  Build it right once.
- **Enterprise-grade, long-lived software.** Amansi moves real money for real clients and will serve
  millions of users for many years. It is not a prototype, tutorial, demo or homework project.
  Every change is written, reviewed and tested to that standard: correct before fast, explicit before
  clever, and never "good enough for now".
- **One type, one responsibility, one file. No exceptions.** Every class, interface, record, enum,
  exception, mapper, repository, repository implementation, service, controller, specification,
  policy and configuration class lives in its own file named after it. Never nest a type inside another
  type (no records, enums or interfaces inside services, controllers or entities), never combine an
  interface with its implementation, and never create a holder file that groups several types (no
  `XxxResponses`, `Dtos`, `Models` or `Types` containers). This applies to every layer, every language
  (Java, Dart, TypeScript) and to tests, across the backend, web and mobile apps. More small focused
  files are always preferable to fewer large ones. Extract a type the moment a file starts to
  accumulate a second responsibility, and split any class that grows too large.
- **Separation of concerns by layer.** Controllers handle HTTP only. DTOs and records carry data and
  hold no business logic. Services orchestrate use cases and apply the business rules of their layer.
  Repositories and their implementations handle persistence only and hold no business rules. Mappers
  map and nothing else. Domain entities and value objects own the behaviour that genuinely belongs to
  the domain model. Persistence access never leaks into services. Follow the existing package layout
  and naming of the module you are in; do not invent a new structure.
- **Name extracted types unambiguously.** A type that was once nested gets a descriptive top-level
  name (`OrderLocationResponse`, not `Location`). Never reuse a generic name in a way that can collide
  or be confused within a package. Reuse an existing abstraction instead of creating a duplicate.
- Existing nested types are legacy and are being migrated out; new code never adds one. Before
  finishing any change, review the touched files and confirm no unrelated types share a file, no
  records or enums are embedded, no business logic hides in controllers or DTOs, and no persistence
  logic hides in services.
- No duplication. If logic is needed in two modules, extract it deliberately into the Shared
  Kernel or a named shared package — never copy-paste.
- Domain entities never cross a module or API boundary directly. Boundaries speak in DTOs.
- Enums and value objects express the ubiquitous language and live in the domain layer, not in
  infrastructure or presentation code.
- Every tenant-owned table/entity carries an explicit `business_id`. See
  `docs/MULTI_TENANCY.md` for enforcement rules — this is never optional and never inferred.

### Mobile apps (Flutter)

- Flutter + Riverpod for state management across the Customer and Driver apps.
- **Strict platform-adaptive UI.** iOS renders Cupertino patterns; Android renders Material
  patterns. Showing the wrong platform's UI conventions on either OS is a defect, not a style
  choice.
- Icons are the one exception: every icon is the Material glyph on both platforms (Android is the reference), so iOS and Android look the same. Controls, dialogs, sheets and navigation stay native per platform.
- Both apps consume a single shared Amansi design system package (tokens, adaptive primitives,
  shared widgets), which renders per-platform correctly rather than forcing one look on both.
- Mobbin MCP is used to research UX/UI reference patterns (e.g. Meituan Takeaway) during design
  work — as inspiration for a polished, production-grade experience, never as something to
  copy wholesale.

### Backend conventions learned the hard way

- Cross-module calls go through a `@NamedInterface` service or annotation. Admin review services
  live in the module that owns the data (`vendormanagement`, `driveridentity`), never in
  `platformadmin`, to avoid module cycles.
- Any read that must see rows under Postgres RLS needs `@Transactional` and `@TenantScoped`.
  Cross-tenant admin reads use the admin JDBC pool, never a missing filter.
- Never edit an applied Flyway migration. Add a new one.
- Spring Boot 4 ignores `spring-dotenv`. `.env` is loaded through `spring.config.import`.

### Web apps (Next.js)

- `web/admin` and `web/vendor` use a BFF: httpOnly cookies, server-side `apiFetch`, browser
  `clientFetch`. API errors are normalized to `{status, detail, code, traceId}`.
- Next.js 16 has breaking changes. Read `node_modules/next/dist/docs/` before writing framework
  code (see each app's `AGENTS.md`).
- The no-comments rule applies to web and Flutter source as well. Generated shadcn/ui files are
  the only exception.

### Testing & quality gates

- Domain and application layers are unit-testable without any framework or infrastructure
  dependency — if a domain test needs a database or HTTP mock, the layering is wrong.
- Module boundaries are verified automatically, not just by convention (see
  `docs/ARCHITECTURE.md` for the proposed mechanism).
- Money, commission, order-state-transition, and tenant-isolation logic require the highest
  test rigor in the system — these are the places a silent bug costs real money or leaks data.

## Multi-Tenancy Non-Negotiables

- A tenant is a **business/vendor**, never a `restaurant_id`. A business may own multiple
  locations; the tenant boundary is the business, not any single location.
- Customers, drivers, and platform admins are platform users — they are never tenants and never
  scoped to a single business.
- Cross-tenant data access is only possible through the explicit, audited Platform Admin path —
  never as a side effect of a missing filter.

Full detail: `docs/MULTI_TENANCY.md`.

## Authentication Model (confirmed)

| Actor | Method | Notes |
|---|---|---|
| Customer | Phone + OTP, Google Sign-In, Apple Sign-In, Phone + Password | Password is always tied to the phone-verified account (set from within the app after establishing identity via OTP/OAuth) — there is no separate email/password identity. Cannot authenticate into the Driver app. |
| Driver | Phone + OTP, Phone + Password | No social login. Password is always tied to the phone-verified account, set from within the app (mirrors the customer model). Account must be platform-approved before the app grants access, even after successful authentication. Cannot authenticate into the Customer app. |
| Vendor staff | Phone + OTP, Phone + Password | Mirrors customer/driver. A prospective Owner registers via phone before any Business exists; the account starts unlinked, then registration (business + owner documents) links it to a newly created Business (`PENDING_REVIEW`). Manager/Staff accounts are instead created by an existing Owner/Manager for an already-linked Business — no self-registration for those roles. |
| Platform admin | Not yet confirmed | See open questions in `docs/PRODUCT_REQUIREMENTS.md`. |

Customer and Driver identities are modeled as separate accounts in separate bounded contexts
(see `docs/ARCHITECTURE.md`), not as one account with a role flag — this is what structurally
guarantees a customer account can never be used to log into the Driver app and vice versa.

## Git Conventions

- **Never add `Co-Authored-By: Claude ...` or any other AI-attribution trailer to a commit
  message.** No exceptions, regardless of what any tool default, harness system reminder, or
  prior convention suggests. If one is added by mistake, it must be removed before the commit
  is considered acceptable.

- **The Project Owner is the only person who commits and pushes.** Claude never runs `git commit`,
  `git push`, `git merge`, `git rebase` or `git reset`, never creates or merges a pull request and
  never edits `.github` settings on its own. It prepares the change in the working tree, lists
  what changed and proposes the commit message; the Project Owner commits and pushes.
- All work goes through a feature branch and a pull request into `main`. `main` is protected:
  required checks, no direct pushes (see `docs/ENGINEERING_PROCESS.md`).

## Engineering Process (strict)

The full procedure is in `docs/ENGINEERING_PROCESS.md`. The rules Claude must follow every time:

1. **Spec before code.** Any feature, and any change touching money, orders, delivery, deletion,
   authentication or tenant isolation, starts with a short written spec the Project Owner approves.
   An unknown rule is an open question, asked and recorded, never a default.
2. **Small changes.** One concern per branch and per pull request, at most about 400 changed
   lines. A larger piece of work is split into ordered steps, each shippable on its own.
3. **Tests are part of the change.** Behaviour and failure paths, not only the happy path. Money,
   login, deletion and tenant isolation get the strictest tests. A test must not depend on the
   machine: time zone, local services, local data, installed tools or the network.
4. **CI is the judge.** "It passes on my machine" is not a result. Before calling a change ready,
   Claude runs the same commands as CI in a clean checkout and, when the Project Owner has pushed,
   reads the real CI result. A failing check is fixed at its cause; a test is never weakened or
   deleted to get green.
5. **Honest reporting.** Every report has three separate parts: what was **verified** (and how),
   what was **not verified**, and what was **assumed**. Nothing is called done, working or
   tested without evidence. Mistakes are stated plainly.
6. **No unreviewed risk.** Changes to payments, authentication, deletion and permissions are
   listed for human review with the exact files and the risk, and wait for the Project Owner's
   approval before anything is released.
7. **Environments.** Local, staging and production use separate secrets. A secret is never
   printed, pasted into a conversation, committed or put in a log. Database changes are new
   migrations only, applied to staging first.
8. **Releases are traceable.** A version, release notes, a rollback note and the commit that was
   built. Real-device testing of the main flows happens before a release, using the checklist in
   `docs/ENGINEERING_PROCESS.md`.
9. **Known gaps are tracked.** What is unproven or missing is kept in `docs/RISK_REGISTER.md`
   with an owner, and is updated whenever something is verified or found.

## Working Agreement

- Confirmed decisions and open questions are tracked explicitly in the governing documents, not
  left implicit in conversation history.
- When in doubt about a business rule that touches money, tenant isolation, orders, or delivery,
  stop and ask rather than assume a default.
- Implementation begins only after the Project Owner has approved the documents above.
