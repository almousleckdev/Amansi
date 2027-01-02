# Amansi — Architecture

Status: **Foundation phase — no implementation yet.** Sections marked **PROPOSED** are
recommendations pending your explicit approval, distinct from confirmed decisions. Cross-
references: `DOMAIN_MODEL.md` (bounded contexts and entities), `MULTI_TENANCY.md` (isolation
enforcement mechanism), `IMPLEMENTATION_BLUEPRINT.md` (aggregate design, API/event contracts,
database/concurrency detail, deployment architecture — the technical depth this document
intentionally stays above).

## 1. Architectural Style

**Confirmed: Clean Architecture + DDD tactical patterns + Modular Monolith.**

Rationale for Modular Monolith over microservices at this stage: Amansi's core domains (Tenancy,
Ordering, Payments, Delivery) are tightly related and evolving together during the foundation
years of the product — microservices would impose network-boundary costs (distributed
transactions, eventual consistency, deployment complexity) before the team has a proven reason
to pay them. A modular monolith with **strict, enforced** module boundaries gets the design
discipline of microservices (clear ownership, no hidden coupling) without the operational cost,
and gives a real extraction path later (§13) if a specific module's scale or team ownership ever
justifies it.

## 2. Layering (per module)

Every module (bounded context) is internally layered identically:

```
interface (API controllers, DTOs)
     ↓ depends on
application (use cases / application services, orchestration, ports)
     ↓ depends on
domain (entities, value objects, domain events, business rules — zero framework dependencies)
     ↑ implemented by
infrastructure (persistence, external services — implements ports defined in application/domain)
```

Dependency rule: **domain depends on nothing.** Application depends only on domain.
Infrastructure implements interfaces (ports) that application/domain define — infrastructure
depends inward, never the reverse. Interface/API layer depends on application, never touches
domain or infrastructure internals directly.

This is what makes "no comments needed" and "domain logic is unit-testable without a database"
true simultaneously — the domain layer is pure enough to read and test on its own.

### Code organisation rule

One type per file, always. Every class, record, enum and interface has its own file named after it.
Types are never nested in other types and never grouped in container files (`XxxResponses`, `Dtos`,
`Models`). This holds in every layer, in Java, Dart and TypeScript, and in tests. Request and response
objects, views, rows, events and value objects are each a top-level file. Existing nested types are
legacy: new code never adds one, and they are migrated out in dedicated cleanups.

## 3. Module Map

One module per bounded context from `DOMAIN_MODEL.md`'s context map:

```
shared-kernel            (money, geo-point, pagination, id types, result/error types)
identity-infrastructure  (OTP/phone verification, OAuth integration — technical service, no aggregate)
customer-identity
driver-identity
vendor-management        (Business, Location, VendorStaffAccount)
platform-admin           (AdminAccount, cross-tenant operations, global Category taxonomy)
catalog                  (Product, OptionGroup, MenuGroup — references Category by id)
cart-ordering
payments-commission
delivery-dispatch
promotions
referrals               (invitations, referrals, reward policy; rewards are personal coupons issued through promotions)
reviews
booking                 (table reservations: customer requests, restaurant accepts or declines, guests-per-slot capacity)
notifications
chat
calls                    (customer–rider voice calls: lifecycle, limits, history entry, LiveKit rooms behind the `VoiceRooms` port, ringing behind `CallRinger`; switched off until the last part is released)
addresses-geo
wishlist
loyalty                 (a restaurant's visit card: programme, cards, stamps, gifts; the gift is a discount line priced by promotions)
regulars                (read-only: the customers of one restaurant, composed from cart-ordering, booking, loyalty and customer-identity; no tables)
storefront               (read-only customer browsing: composes vendor-management and catalog queries; no aggregates or tables)
platform                 (cross-cutting, an open module: exceptions, tenancy, storage, real-time sockets — see §4a)
```

Rule: a module may depend on `shared-kernel`. No other cross-module dependency is direct — see
§4.

## 4. Inter-Module Communication

Modules communicate only through:

1. **A module's published application-layer interface** (a narrow, intentional contract — e.g.
   Cart & Ordering calls Catalog's `GetAvailableProduct` port, not Catalog's repository).
2. **Domain events, routed through an in-process event bus**, for anything that should be
   decoupled/asynchronous — e.g. `OrderPlaced` triggers Delivery & Dispatch to create a
   DeliveryTask and Notifications to alert the vendor, without Cart & Ordering knowing either of
   those modules exists.

This event-driven pattern is not incidental complexity — it is the mechanism that keeps 15
modules from becoming a tangle, and it is also what gives a clean extraction path to real
services later (an event consumer becomes a message-queue consumer with no domain-logic change).

**PROPOSED:** Spring Modulith is the concrete mechanism for enforcing this at compile/test time
(§6) — it verifies module boundaries automatically rather than relying on code review discipline
alone, and provides the in-process event bus with an externalization path to a real message
broker later without changing application code.

## 4a. Real-time infrastructure (platform)

WebSocket/STOMP infrastructure is cross-cutting and lives in the `platform` module, package
`com.amansi.platform.realtime`. It is not part of any bounded context: `chat` and
`deliverydispatch` (live rider tracking, see `LIVE_TRACKING.md`) are two users of it, and neither
depends on the other's sockets.

What `platform.realtime` owns:

- The STOMP endpoint `/ws`, the simple broker on `/topic`, the application prefix `/app`, the
  heartbeat scheduler, the frame size limit and the allowed origins
  (`amansi.realtime.allowed-origin-patterns`, with the older `amansi.chat.allowed-origin-patterns` as a fallback until deployments are updated).
- Single-use socket tickets (30 seconds, stored hashed in Redis, bound to the login session and to a
  **scope** such as `chat` or `tracking`), and the authentication of the `CONNECT` frame.
- The registry of open sockets, the 30-second sweep that closes sockets whose login session was
  replaced, and the check of the session on every frame.
- Two extension points that features implement; platform knows no feature:
  - `SocketDestinationAuthorizer`: a feature declares for its scope which destinations it handles
    for `SUBSCRIBE` and which for `SEND` (two separate answers, so a client can never publish into
    a topic it may only listen to), and decides whether a given identity may subscribe. A
    destination no authorizer of the identity's scope handles is refused, with the same answer as
    one the identity may not use, so destinations cannot be probed. A socket holds at most 20
    subscriptions.
  - `SocketSessionObserver`: told when an identity connects, stays alive and disconnects (chat uses
    it for presence).
  - `SocketSessionVerifier`: gives the login session of the current request, to which a ticket is
    bound, and answers whether a session is still current. A restaurant account has two sessions, one
    phone and one browser; every other account has one. It is
    implemented in `identityinfrastructure`, which owns tokens, so `platform` does not depend on it.

What it does not own: any event payload, any topic name, any business rule. A feature publishes
through its own port in its own domain layer and implements it over Redis pub/sub; the shared piece
is the relay that turns a Redis message into a broker message.

Dependency direction: `chat` -> `platform.realtime`, `deliverydispatch` -> `platform.realtime`,
`identityinfrastructure` -> `platform.realtime` (to implement `SocketSessionVerifier`). Never the
reverse. `ModularityTests` verifies it.

`calls` -> `chat` (`ConversationCallAccess` decides who may call, `ConversationCallLog` stores the finished
call) and `calls` -> `cartordering` (the order has ended). It also uses `notifications` (`CallPushService` rings a phone) and the chat socket scope for its own live topic. Neither `chat` nor `notifications` depends on `calls`.

## 5. Shared Kernel Scope

Deliberately minimal — only concepts that are truly part of the ubiquitous language across
every module: `Money`/`Currency`, `GeoPoint`, `PhoneNumber`, identifier types, pagination
primitives, and a `Result`/error-handling type. If a concept is only needed by two modules, it
does not belong in the Shared Kernel — it's either duplicated deliberately (rare, and a
documented tradeoff) or one module exposes it through its application interface (§4).

## 6. Proposed Tech Stack — **PROPOSED, pending approval**

### Backend
- **Java 21 + Spring Boot 4 + Spring Modulith.** Spring Modulith directly supports the module
  map in §3: it verifies module boundaries in tests, provides the in-process event bus described
  in §4, and has a defined path to externalize events to a broker if a module is later extracted
  into its own service.
- **PostgreSQL**, chosen specifically because its native row-level security feature is the
  database-layer half of the tenant isolation strategy in `MULTI_TENANCY.md` §2 — this is not
  an arbitrary RDBMS choice.
- **Spring Data JPA** for persistence within each module's infrastructure layer.
- **Flyway** for schema migrations.
- **Redis** for OTP throttling/short-lived codes, session/token state, and general caching.

### Mobile — **Confirmed**
- **Flutter + Riverpod** for the Customer, Driver and Vendor apps.
- A shared `amansi_design_system` Flutter package (tokens + adaptive primitives + shared
  widgets), consumed by both apps, rendering Cupertino on iOS and Material on Android per the
  platform-adaptive requirement (§9).

### Vendor panel & Platform Admin panel — **Confirmed: Next.js**
- **Next.js + TypeScript**, deployed on Railway (`docs/DEPLOYMENT.md`; the original plan named Vercel, and no Vercel configuration exists in the repository). Two separate Next.js applications
  (`vendor-panel`, `admin-panel`), not one app with a role switch — this mirrors the same
  separation-of-identity principle as §8: an admin session and a vendor session are never the
  same app instance. Both consume the backend API only; neither talks to the database directly.
  Server-rendering is used where it earns its cost (initial dashboard loads, SEO is irrelevant
  for either panel) but most interactive screens (order boards, catalog editors) are client-
  rendered against the API, same as a SPA would be — Next.js is chosen here for its
  deployment fit and shared React tooling with a future public storefront, not because these
  panels need SSR for content reasons.

### Why this combination
The stack was chosen to directly serve the confirmed architectural style: Spring Modulith gives
Clean Architecture + DDD + Modular Monolith an enforcement mechanism rather than just a
convention, and Postgres RLS gives the tenant isolation strategy a real database-layer backstop
instead of an aspiration. Nothing here is locked in — this section is explicitly a
recommendation for your sign-off, not a decision already made.

## 7. Repository Layout — **PROPOSED, not created**

Described only; nothing below has been scaffolded, per "no implementation yet":

```
amansi/
├── docs/
├── backend/                  (Spring Modulith application; one package per module from §3)
├── apps/
│   ├── customer_app/         (Flutter)
│   ├── driver_app/           (Flutter)
│   └── vendor/               (Flutter, restaurant app)
├── packages/
│   ├── design_system/        (shared Flutter package)
│   ├── network/              (shared Flutter package: API client, session refresh, token storage, API error texts)
│   ├── sign_in/              (shared Flutter package: phone, code and password screens, help sheet, website links)
│   ├── application_form/     (shared Flutter package: registration form of the rider and restaurant apps)
│   ├── location_picker/      (shared Flutter package: choosing a place by GPS, pin or search)
│   ├── live_tracking/        (shared Flutter package: live rider position and map, customer and restaurant apps)
│   ├── external_links/       (shared Flutter package: phone, WhatsApp, e-mail and website links)
│   └── shared_kernel/        (shared Flutter package: money, clock, countdown and periodic refresh)
├── vendor-panel/              (Next.js)
└── admin-panel/                (Next.js)
```

A monorepo is proposed because the shared Flutter design system and (later) generated API
clients benefit from being versioned alongside the backend contract they depend on, and because
a project this size does not yet need the independent release cadence that polyrepo buys you.

## 8. Authentication Architecture

**Confirmed structural decision:** Customer and Driver identities are **separate aggregates in
separate modules** (`customer-identity`, `driver-identity`), not one `User` entity with a role
flag. This is what structurally guarantees a Customer account can never authenticate into the
Driver app and vice versa — it isn't a login-screen restriction, there is no shared account to
restrict.

```
identity-infrastructure (shared technical service — no aggregate of its own)
 ├─ Phone verification / OTP issuance & validation
 ├─ Google OAuth verification
 └─ Apple OAuth verification

customer-identity
 └─ CustomerAccount — auth via phone+OTP, Google, Apple, or phone+password

driver-identity
 └─ DriverAccount — auth via phone+OTP or phone+password; app access additionally gated on
    status == APPROVED, independent of successful authentication

vendor-management
 └─ VendorStaffAccount — auth via phone+OTP or phone+password, confirmed 2026-09-23
    (PRODUCT_REQUIREMENTS.md §4). A prospective Owner registers via phone before any Business
    exists (account starts unlinked); Manager/Staff accounts are created against an
    already-linked Business instead, with no self-registration.

platform-admin
 └─ AdminAccount — auth method not yet specified (same open item)
```

The same phone number may independently back a CustomerAccount, a DriverAccount, and a
VendorStaffAccount simultaneously — these remain three distinct records with three distinct
sessions/tokens. `identity-infrastructure` only verifies "this phone number is reachable by this
person right now" or "this Google/Apple identity is valid" — it never decides which
account(s) that maps to; that decision belongs to the calling module (`customer-identity` vs
`driver-identity`), keeping the separation real rather than incidental.

## 9. Platform-Adaptive Mobile UI Architecture

**Confirmed.** The `amansi_design_system` package exposes adaptive widgets (e.g. an
`AmansiButton` that renders as a Cupertino-style button on iOS and a Material button on Android)
rather than a single cross-platform look. Screens are composed from these adaptive primitives so
individual feature code never hand-rolls a platform check — the platform-adaptive rule is
enforced once, in the design system, not re-decided per screen.

Mobbin MCP is used during screen-level design work to study reference apps' UX patterns for
inspiration — explicitly as a reference, never a template to copy, and always filtered through
the platform-adaptive requirement (a borrowed pattern still has to become properly Cupertino on
iOS, not transplanted as-is). Mobbin has no Meituan driver/rider app indexed (only the
customer-facing "Meituan Takeaway" app exists there — confirmed by search, not assumed), so the
two client apps use different references:

- **Customer app** — Meituan Takeaway (information density, order-tracking presentation, etc.).
- **Driver app** — Grab Driver (order acceptance, active-delivery/navigation, earnings — the
  closest available analog to Amansi's driver role, since no Meituan rider app exists in Mobbin).

## 10. Multi-Tenancy Enforcement at Architecture Level

Full rationale in `MULTI_TENANCY.md` §2 and §8; concrete mechanics (session-variable scoping,
the separate database role used for admin bypass, and why) are in `IMPLEMENTATION_BLUEPRINT.md`.
Architecturally: every tenant-owned module's infrastructure layer implements repositories that
require a `business_id` as part of their construction (e.g. a `TenantScopedRepository<T>` base
that cannot be instantiated without one), so there is no method signature capable of running an
unscoped tenant query. PostgreSQL row-level security policies back this up at the database layer
independently, using a database role distinct from the one the `platform-admin` module's
infrastructure layer uses — the admin bypass is a different set of database credentials, not a
flag any module could accidentally set. The `platform-admin` module is the sole module permitted
to use that role, and every query issued through it is audited (`MULTI_TENANCY.md` §6).

## 11. Observability, Config, Environments, Deployment

Detailed in `IMPLEMENTATION_BLUEPRINT.md` (observability/resilience section and deployment
architecture section). Baseline expectation carried over here: structured logging with
`business_id`/`order_id`/`driver_id` correlation fields given how much cross-context tracing
this domain needs (an order touches Cart, Payments, Delivery, Notifications, Chat in sequence).

## 12. Testing Strategy

- **Domain layer:** pure unit tests, no framework/database involved (guaranteed by §2's
  dependency rule).
- **Module boundaries:** verified automatically (Spring Modulith's `ApplicationModules` test, if
  §6's proposed stack is approved) rather than by convention alone.
- **Application layer:** use-case-level tests against fake/in-memory infrastructure ports.
- **Cross-module flows:** integration tests exercising real event publication/consumption (e.g.
  "placing an Order actually creates a DeliveryTask").
- **Tenant isolation:** explicit "tenant B cannot see tenant A's data" tests required for every
  tenant-owned aggregate's repository (`MULTI_TENANCY.md` §8).

## 13. Future Evolution Path

The modular monolith is a starting topology, not a permanent ceiling. If a specific module (most
plausibly Delivery & Dispatch, given real-time/location load characteristics) later needs
independent scaling or an independent team, the module boundary and event-based communication
(§4) mean extraction is a deployment change, not a redesign — the module's domain/application
code doesn't need to change, only how its events/interfaces are transported (in-process → message
broker). This is a reason for the module discipline now, not a plan being executed now.
Today there is no message broker: events travel through Spring Modulith's in-process bus, persisted
in the `event_publication` table and re-submitted when incomplete (at-least-once delivery).

## 14. Risks

| Risk | Notes |
|---|---|
| Module boundaries erode without enforcement tooling | Mitigated by proposing Spring Modulith specifically for its compile/test-time boundary verification (§4, §6) — a convention-only approach was considered and rejected for this reason |
| Tech stack proposal (§6) is not yet approved | Nothing should be scaffolded against it until you sign off |
| Platform Admin panel auth method undecided | Blocks `platform-admin` module auth design; tracked as PRQ-2 (vendor-management auth is now confirmed, see Authentication Architecture below) |
| Payment custody undecided | Blocks `payments-commission` module design entirely; tracked as PRQ-1, sequenced last in implementation order for this reason |
| Generic Catalog model adds upfront complexity vs. a restaurant-only V1 | Accepted tradeoff per your explicit decision (`PRODUCT_REQUIREMENTS.md` §7) — flagged here only as a reminder it's a deliberate cost, not an oversight |

## 15. Open Questions

Tracked centrally in `PRODUCT_REQUIREMENTS.md` §8. Architecture-relevant ones specifically: §6
tech stack approval, §7 repository layout approval, and PRQ-2 (Platform Admin panel auth method
— vendor-management's own auth is now confirmed).
