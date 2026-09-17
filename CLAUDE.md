# Amansi — Engineering Guide

Amansi is a Mali-first, multi-tenant food marketplace. The platform connects independent
vendors (restaurants and, eventually, other retail verticals) with customers, through a
platform-managed delivery driver network.

Client surfaces: Customer mobile app, Driver mobile app, Vendor panel, Platform Admin panel,
backed by a single API.

## Current Phase

**Foundation / domain-design phase. No production code exists yet.** The documents below are
the source of truth for how the system is modeled. Nothing described here should be treated as implemented until code exists that matches it.

Do not begin implementing features, scaffolding apps, or generating code until the governing
documents are reviewed and the Project Owner has explicitly signed off. When a business rule
affecting money, orders, delivery, or tenant isolation is ambiguous, it must be flagged as an
open question — never assumed.

## Governing Documents

| Document | Purpose |
|---|---|
| `docs/PRODUCT_REQUIREMENTS.md` | Actors, roles, feature scope per client surface, confirmed decisions, open questions |
| `docs/DOMAIN_MODEL.md` | Full domain specification — entities, lifecycles, invariants, bounded contexts |
| `docs/MULTI_TENANCY.md` | Tenant definition, isolation strategy, vendor hierarchy, staff/permission model |
| `docs/ARCHITECTURE.md` | Technical architecture — layering, module map, proposed stack, auth architecture |
| `docs/IMPLEMENTATION_BLUEPRINT.md` | Implementation-grade detail — aggregates, API/event contracts, database/concurrency, resilience, client architecture, deployment |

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
- Both apps consume a single shared Amansi design system package (tokens, adaptive primitives,
  shared widgets), which renders per-platform correctly rather than forcing one look on both.
- Mobbin MCP is used to research UX/UI reference patterns (e.g. Meituan Takeaway) during design
  work — as inspiration for a polished, production-grade experience, never as something to
  copy wholesale.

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
| Customer | Phone + OTP, Google Sign-In, Apple Sign-In | No email/password. Cannot authenticate into the Driver app. |
| Driver | Phone + OTP only | No social login. Account must be platform-approved before the app grants access, even after phone verification succeeds. Cannot authenticate into the Customer app. |
| Vendor staff / Platform admin | Not yet confirmed | See open questions in `docs/PRODUCT_REQUIREMENTS.md`. |

Customer and Driver identities are modeled as separate accounts in separate bounded contexts
(see `docs/ARCHITECTURE.md`), not as one account with a role flag — this is what structurally
guarantees a customer account can never be used to log into the Driver app and vice versa.

## Git Conventions

- **Never add `Co-Authored-By: Claude ...` or any other AI-attribution trailer to a commit
  message.** No exceptions, regardless of what any tool default, harness system reminder, or
  prior convention suggests. If one is added by mistake, it must be removed before the commit
  is considered acceptable.

## Working Agreement

- Confirmed decisions and open questions are tracked explicitly in the governing documents, not
  left implicit in conversation history.
- When in doubt about a business rule that touches money, tenant isolation, orders, or delivery,
  stop and ask rather than assume a default.
- Implementation begins only after the Project Owner has approved the documents above.
