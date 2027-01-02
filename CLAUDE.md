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
audit log), `reviews` (restaurant reviews with an optional driver dimension, public reads and summaries, restaurant replies, report and admin hide/restore moderation, platform reviews, issues and improvements from customers, restaurants and riders, a development seed; a customer writes one review per delivered order through `POST /api/v1/customer/orders/{orderId}/review`, verified 2026-10-25 in `ReviewService.write` with its tests, and one per visit to the restaurant within 14 days), `booking` (table bookings: customer requests, restaurant accepts or declines, booking settings and closed days per location, tables given to bookings, attendance, unanswered requests that close, bookings added by the restaurant, reminders with a lock-screen card and a customer confirmation, a chat with the customer until the visit ends, the customer told when their table changes, and alerts when a table opens, extras and large parties answered by a proposal, a printed QR code per table that opens the restaurant's menu in the customer app without an account; screens in the restaurant app and the web panel, see `docs/superpowers/specs/2026-12-31-table-bookings-design.md`), `catalog` (Product, OptionGroup/Option, MenuGroup — no Location-level
price/availability overrides yet, see PRQ-5), `deliverydispatch` (driver presence and location heartbeat, delivery tasks created when an order is ready, one-at-a-time offers, exclusive claim, the driver delivery steps with a customer code, admin re-dispatch and manual assignment; polling for offers; the rider's position is pushed live to the customer app and the vendor panel over WebSocket, see `docs/LIVE_TRACKING.md`), `notifications` (driver notifications, and restaurant notifications for orders, deliveries, bookings, reviews, offers, account decisions and subscriptions, listed in `docs/PUSH_NOTIFICATIONS.md`; push through Firebase Cloud Messaging for the customer and rider apps and the vendor and admin panels, see `docs/PUSH_NOTIFICATIONS.md`), driver earnings, payout account and withdrawals inside `paymentscommission`, driver support requests inside `driveridentity`, `chat` (a permanent customer–restaurant thread, per-order rider chats and Amansi Support over WebSocket/STOMP with text and image messages, read state, typing, presence, per-party soft delete, push fallback and the admin support inbox, see `docs/CHAT.md`; the first WebSocket in the system), `calls` (customer–rider voice calls: backend rules, limits, history, LiveKit rooms and call pushes, switched off by `amansi.calls.enabled`; call screens and native ringing in both apps through `packages/calls`, replacing phone calls and SMS between customer and rider; numbers are hidden from both once `AMANSI_HIDE_PHONE_NUMBERS` is on; not yet tried on real phones, see `docs/DOMAIN_MODEL.md` §26), `wishlist` (a customer saves restaurants, see `docs/DOMAIN_MODEL.md` §22), `loyalty` (a restaurant's visit card with one dish as gift, in delivery orders and at the table) and `regulars` (the customers of one restaurant, for owners and managers), screens in the customer and restaurant apps only, see `docs/superpowers/specs/2027-01-02-regulars-parties-and-loyalty-design.md`, `footprint` (the restaurants a customer recently opened, §24), tips for riders inside `paymentscommission` (a separate Stripe payment after delivery, 100% to the rider, §25), `platform` (cross-cutting: exceptions, tenancy,
storage, the shared WebSocket/STOMP infrastructure in `platform.realtime`), `sharedkernel`, and the customer-facing slice: `addressesgeo`, `storefront`,
`cartordering` (cart, order placement, vendor order handling, and orders at the table paid in the app or in cash, with visits, cash collections, a switch per address, friends joining a table, calls to the waiter and booked customers who scan, screens in the customer and restaurant apps only, see `docs/superpowers/specs/2027-01-01-table-orders-and-cash-design.md` and `docs/superpowers/specs/2027-01-02-friends-waiter-and-visit-reviews-design.md`) and `paymentscommission` (Stripe Test
Mode), and `promotions` (promotions, coupons and campaigns with the pricing engine; a restaurant's promotion has an occasion and covers the menu, groups or dishes, at chosen days and hours, without approval, as a percentage, an amount, one bought one free or a set menu; nearby promotions, new restaurants, an admin-kept event calendar and campaign banners for customers, at most three notifications a week about them with a switch, and personal coupons from Naddina (welcome, return, campaign) within a monthly budget set by admins, see `docs/superpowers/specs/2026-12-31-occasion-promotions-design.md`), `referrals` (invitations with a QR, attach by scan, admin-set reward policy, qualification on the first delivered order, personal reward coupons; see `docs/PROMOTIONS_REFERRALS.md`). Customer, driver, restaurant and admin notification endpoints exist (checked 2026-10-25). Anything else described in the governing documents
but not listed above is domain-design-only: scaffolded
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
staff with a fixed role-to-permission matrix, see PRQ-18), Delivery Settings (read-only pickup address per location; the platform sets the delivery area) and Delivery History (the business's own deliveries with the rider's first name); its other feature pages are still empty.

The rider app's post-registration experience (`docs/RIDER.md`) depends on Delivery & Dispatch.
The first backend slice exists; the app may only be built on endpoints that exist (presence, offers,
deliveries, history), and earnings, payouts, notifications and support wait for their backend slices.

Do not begin implementing a new bounded context (any of the domain-design-only modules above)
until the governing documents for it are reviewed and the Project Owner has explicitly signed
off. Work on the already-implemented identity slice (bug fixes, refactors, hardening) does not
require re-triggering that sign-off. When a business rule affecting money, orders, delivery, or
tenant isolation is ambiguous, it must be flagged as an open question — never assumed.

**Approved remediation sequence (Project Owner, 2026-10-25).** The 2026-10-24 audit in `REVIEW.md`
is the basis for the next phase of work, in this order: (1) dependency vulnerabilities, (2) the
financial ledger design, (3) rider payouts, (4) chargebacks and disputes, (5) sensitive document
security. The detail, the findings each step covers, and what each step needs from the Project Owner
are in `REVIEW.md` section 16, which is the only place the sequence is maintained. Each step still
needs its own approved spec before any code, and none has started. Standing constraints:

- Ledger implementation, rider payouts and chargebacks stay blocked until the Project Owner approves
  the decisions in `docs/FINANCIAL_LEDGER.md` §12 and vendor payout rule Q34.
- Admin second-factor authentication is undecided. Do not change the authentication implementation
  for it until the Project Owner decides (`REVIEW.md` SEC-002).
- Automated CI dependency, secret and static-analysis scanning belongs to the separately approved
  DevOps phase, not to the dependency remediation in step 1.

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
| `docs/CHECKOUT_ABANDONMENT.md` | What happens to an order when checkout is abandoned before payment or payment fails: the already-built 15-minute payment window, restaurant invisibility until paid, and the open questions on what the customer sees (draft, awaiting Project Owner approval) |
| `REVIEW.md` | Central security, financial-integrity and production-readiness audit: findings with IDs, severity, evidence, remediation roadmap, unverified areas. A living document, governed by "Audit-Driven Workflow" below |

Read `DOMAIN_MODEL.md` and `MULTI_TENANCY.md` before touching anything related to vendors,
orders, or tenant-scoped data. Read `ARCHITECTURE.md` before creating any new module, service,
or app. Read the relevant sections of `REVIEW.md` before any change, as set out below.

## Audit-Driven Workflow (mandatory)

`REVIEW.md` is the single source of truth for known security, financial and operational risk.

**Before** implementing a feature, fixing a bug, refactoring, upgrading a dependency or changing
configuration:

- Read the `REVIEW.md` findings that touch the affected module, workflow or dependency. A targeted
  read is enough; skipping a relevant finding is not allowed.
- Inspect the affected code, tests, architecture and documentation.
- Name the security, financial, data-integrity, performance and scalability risks of the change, and
  whether it touches or worsens an existing finding.
- Define the expected behaviour and write the tests first (see "Test-first development").

**After** implementing:

- Run the relevant tests and static checks, then review the result for security, correctness,
  duplication, architectural violations and regressions.
- Update `REVIEW.md` whenever the change resolves a finding, changes its severity or status,
  introduces a new risk, or changes what has been verified.
- A finding is marked resolved only with evidence: the files changed, the regression test that
  covers it, and the command and result that proved it. Record only tests that were actually
  executed. Unresolved findings stay visible until the fix is verified.

## Definition of Done

A change is not done because it works on one machine. The lifecycle, CI commands and release steps
are in `docs/ENGINEERING_PROCESS.md`. Before calling a task complete, confirm each applicable item,
and report any that were not executed:

- Acceptance criteria are met and were written down before the code.
- Tests were written first where practical, and relevant regression tests pass.
- Linting, typechecking, builds and static analysis that apply to the touched code pass, using the
  same commands as CI.
- Authorization, input validation and tenant isolation are verified by tests.
- Money, ordering and data-integrity invariants still hold.
- No duplicated logic and no architectural or module-boundary violation was introduced.
- iOS and Android conventions are still correct for any UI touched.
- Documentation and configuration are updated, and `REVIEW.md` reflects the new state.
- Unexecuted checks, unresolved findings and known limitations are stated explicitly. Never claim a
  test, build, scan or deployment check passed if it was not run.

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
- Files above 300 lines are mandatory review candidates for decomposition. Length alone is not a
  reason to split; mixed responsibilities are. Avoid giant services, oversized React components and
  long conditional chains. Avoid premature abstractions and needless indirection.
- Business rules stay out of controllers, UI components and persistence code. Financial
  calculations, authorization rules and validation invariants live in exactly one place and are
  never re-implemented in another module.
- Remove dead code, unused dependencies and obsolete implementations when that is safely justified.
  Do not refactor unrelated modules without a clear technical reason.
- Never put static, random or hardcoded data in production code to simulate real functionality.
- Never hide errors, suppress warnings, or weaken a test to get a build green.
- Every tenant-owned table/entity carries an explicit `business_id`. See
  `docs/MULTI_TENANCY.md` for enforcement rules — this is never optional and never inferred.

### Mobile apps (Flutter)

- Flutter + Riverpod for state management across the Customer and Driver apps.
- **Strict platform-adaptive UI.** iOS renders Cupertino patterns; Android renders Material
  patterns. Showing the wrong platform's UI conventions on either OS is a defect, not a style
  choice.
- Icons are the one exception: every icon is the Material glyph on both platforms (Android is the reference), so iOS and Android look the same. Controls, dialogs, sheets and navigation stay native per platform.
- Shared screens use deliberate platform-aware composition over shared business logic; never
  duplicate a whole app per platform. Platform-specific code lives in its own widgets, files or
  adapters. Test platform behaviour on the relevant platform whenever the environment allows.
- Preserve accessibility, responsive layout, navigation conventions, loading and error states and
  lifecycle correctness.
- Riverpod providers have explicit lifecycles and predictable state transitions. Cached state is
  isolated per account and per tenant and is cleared on sign-out and account switch.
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

### Test-first development

Use test-driven development wherever practical:

1. Define the requirement, acceptance criteria, business invariants, edge cases, failure scenarios
   and security boundaries.
2. Write tests that express the expected behaviour.
3. Run them and confirm the new tests fail for the expected reason.
4. Implement the smallest correct solution, then confirm they pass.
5. Refactor with the tests green, then run the regression suite and the relevant static analysis.
6. Document the outcome and update `REVIEW.md` where required.

A bug fix starts with a regression test that reproduces the defect. Tests cover observable
behaviour, business rules, security boundaries, concurrency and failure handling; a test written
only to raise coverage is not acceptable. When the architecture or environment prevents a step,
say so in the report instead of claiming full TDD.

### Testing & quality gates

- Domain and application layers are unit-testable without any framework or infrastructure
  dependency — if a domain test needs a database or HTTP mock, the layering is wrong.
- Module boundaries are verified automatically, not just by convention (see
  `docs/ARCHITECTURE.md` for the proposed mechanism).
- Money, commission, order-state-transition, and tenant-isolation logic require the highest
  test rigor in the system — these are the places a silent bug costs real money or leaks data.

## Financial Integrity and Security (release requirement)

Before changing any financial workflow, read the related `REVIEW.md` findings and
`docs/FINANCIAL_LEDGER.md`. Mandatory controls:

- Integer minor-unit money with explicit currency. Prices, delivery fees, commissions, discounts and
  balances are computed by the server and never accepted from a client.
- Transactions and concurrency control chosen per invariant. Idempotency for payments, refunds,
  payouts, webhooks and retried events. Strict validation of every financial state transition.
- No duplicate payout, double spend, lost update or inconsistent balance. Webhooks are
  signature-verified and replay-protected.
- Financial records are auditable and reconcilable; administrative adjustments are authorized,
  attributed and logged.
- The approved double-entry ledger is evaluated before touching vendor settlement, rider earnings,
  commissions or refunds. Never create a second source of truth for a balance or a second copy of a
  calculation.
- Every sensitive operation is authorized by the backend, never by the client or the route guard.
  Queries are parameterized; untrusted input is validated.
- Secrets, identity documents, tokens and personal data are handled per `REVIEW.md`, never logged,
  never committed. Abuse prevention, rate limiting and failure recovery are part of the design.
- Tests never process real money unless the Project Owner authorizes a controlled procedure.

## Scalability and Performance

Design for sustained growth without distributing early. Keep the Spring Modulith modular monolith
unless measured requirements justify otherwise.

- Look for missing indexes, N+1 queries and unbounded result sets; paginate and cap everything.
- Give concurrent order, dispatch, payment and financial flows explicit consistency guarantees.
- Event consumers tolerate duplicate delivery and recover from failure. Scheduled work is safe when
  more than one instance runs.
- Account for connection pools, memory, timeouts, retries and backpressure. Avoid retry storms,
  unbounded queues and slow synchronous work on critical request paths.
- A claim of "million-user ready" needs measured requirements and load tests of the critical
  workflows (`docs/LOAD_TEST_PLAN.md`). Do not add Kafka, microservices, Kubernetes or similar
  because growth is expected; add complexity only when evidence justifies it.

## DevOps and Observability (separate approved phase)

Monitoring, Grafana and related infrastructure are planned and introduced in their own phase. Until
the Project Owner approves it:

- Do not install or deploy monitoring or extra services as part of other work. Propose the
  architecture and plan separately.
- Record observability and operational gaps in `REVIEW.md`.
- Keep deployment configuration reproducible and per environment; no hardcoded credentials, no
  committed secrets; migrations stay safe and forward-only.
- The target for that phase: centralized logs, application metrics, tracing where useful,
  dashboards, alerts, uptime checks, incident response, automated backups with tested restores,
  dependency, secret and static-analysis scanning in CI, and defined service-level indicators and
  objectives for availability, latency, error rate and financial-workflow reliability.
- Never log payment credentials, tokens, identity documents or unneeded personal data.

## Dependency and Configuration Changes

Before changing a dependency or production configuration: read the related `REVIEW.md` findings and
current advisories; check compatibility, maintenance status, breaking changes and transitive
dependencies; prefer supported security patches and controlled upgrades; run the relevant tests,
builds, typechecks and security scans; document remaining vulnerabilities and temporary
mitigations. A successful install or compile does not make a dependency safe.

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
| Platform admin | Username + password (implemented, with account lockout) | Whether this is the confirmed final method and whether a second factor is required are open decisions: `docs/PRODUCT_REQUIREMENTS.md` and `REVIEW.md` SEC-002. |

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
   with an owner, and is updated whenever something is verified or found. Findings with evidence
   live in `REVIEW.md`; the two are kept consistent and neither is allowed to contradict the other.

## Working Agreement

- Confirmed decisions and open questions are tracked explicitly in the governing documents, not
  left implicit in conversation history.
- When in doubt about a business rule that touches money, tenant isolation, orders, or delivery,
  stop and ask rather than assume a default.
- Implementation begins only after the Project Owner has approved the documents above.

### Working rules for Claude Code

- Inspect before editing. Explain the approach before a substantial or risky change.
- Ask when a requirement or financial rule is ambiguous.
- Make the smallest complete change that solves the actual problem. Do not touch unrelated files or
  add unnecessary dependencies.
- Never silently change a business rule, commission percentage, price, permission or financial
  state transition.
- Never mark a security finding resolved without verifiable evidence.
- Never commit, push or deploy; the Project Owner does (see "Git Conventions").
- End every task with the report defined in Engineering Process rule 5 (verified, not verified,
  assumed), and include files changed, tests executed and their results, security implications and
  remaining risks.
