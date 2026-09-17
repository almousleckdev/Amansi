# Amansi

Amansi is a Mali-first, multi-tenant food marketplace. The platform connects independent
vendors (restaurants and, eventually, other retail verticals) with customers, through a
platform-managed delivery driver network.

The project is in its foundation phase: the domain model, multi-tenancy strategy, and
architecture are fully specified (see [Documentation](#documentation)), the backend is a working
Spring Boot modular monolith, and the four client applications are being brought up on a shared
frontend foundation (design system, environment configuration, loading-state UI). No business
features are implemented yet — this repository is the platform's engineering foundation.

## Architecture

Amansi is one unified Git repository containing an independent backend service and four client
applications, organized as:

- **Backend** — a Clean Architecture + DDD + Modular Monolith, built with Spring Boot and Spring
  Modulith. Each bounded context (Catalog, Ordering, Payments, Delivery, Tenancy, …) is an
  isolated module; cross-module interaction happens only through published application-layer
  interfaces or domain events.
- **Clients** — a Customer mobile app, a Driver mobile app, a Vendor operations panel, and a
  Platform Admin panel, each a thin shell over shared, per-ecosystem packages (Flutter apps share
  Flutter packages; web apps share TypeScript packages — the two ecosystems never share code with
  each other).
- **Multi-tenancy** — a tenant is a business/vendor, never a single location or `restaurant_id`.
  Tenant isolation is enforced at the database layer via PostgreSQL Row-Level Security, with a
  separate, audited path for platform-admin cross-tenant access.

Full architectural rationale, module maps, and diagrams live under [`docs/`](#documentation) —
this README stays at the orientation level and links out rather than duplicating that detail.

## Repository structure

```
amansi/
├── backend/            Spring Boot modular monolith (own README: backend/README.md)
├── apps/
│   ├── customer/        Flutter + Riverpod — customer-facing mobile app
│   └── driver/           Flutter + Riverpod — delivery driver mobile app
├── web/
│   ├── vendor/           Next.js + TypeScript — vendor operations panel
│   └── admin/            Next.js + TypeScript — platform admin panel
├── packages/
│   ├── design_system/    Flutter tokens, adaptive primitives, shimmer/skeleton widgets
│   ├── env_config/        Pure-Dart fail-fast environment variable validation
│   ├── ui-web/            Tailwind tokens and shimmer/skeleton components for the web
│   └── config/             zod-based fail-fast environment variable validation for the web
└── docs/                Domain model, architecture, multi-tenancy, and implementation docs
```

## Applications and platforms

| App | Path | Stack | Auth |
|---|---|---|---|
| Customer | `apps/customer` | Flutter + Riverpod | Phone + OTP, Google, Apple |
| Driver | `apps/driver` | Flutter + Riverpod | Phone + OTP only, platform-approval gated |
| Vendor panel | `web/vendor` | Next.js + TypeScript | Not yet confirmed — see open questions in `docs/PRODUCT_REQUIREMENTS.md` |
| Admin panel | `web/admin` | Next.js + TypeScript | Not yet confirmed — see open questions in `docs/PRODUCT_REQUIREMENTS.md` |

Both mobile apps use **strict platform-adaptive UI**: iOS renders Cupertino patterns, Android
renders Material patterns, via the shared `amansi_design_system` package. As of this foundation
phase, both apps' home screens are still generic placeholders on a plain `MaterialApp` shell —
`AmansiButton` exists but isn't wired into either app yet. The first real screen's implementation
should use it and introduce an adaptive shell (e.g. `AmansiScaffold`/`AmansiAppBar`) rather than
defaulting to Material everywhere. Both web apps share a
Tailwind-based design system (`@amansi/ui-web`) without coupling vendor and admin business logic
to one another.

## Backend

Spring Boot 4.1 on Java 21, with Spring Modulith 2.1 enforcing module boundaries
(`ApplicationModules.verify()` runs as part of the test suite). PostgreSQL (with PostGIS) is the
datastore, with two database roles enforcing tenant isolation: `amansi_app` (Row-Level-Security
restricted, used by every module) and `amansi_admin` (RLS-bypass, used only by the audited
Platform Admin path). Flyway manages migrations; Testcontainers backs every database-dependent
test with a real, ephemeral Postgres instance.

See [`backend/README.md`](backend/README.md) for local development, database roles, and
deployment environment variables, and [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) /
[`docs/IMPLEMENTATION_BLUEPRINT.md`](docs/IMPLEMENTATION_BLUEPRINT.md) for the full design.

## Frontend and mobile

- **Mobile** — Flutter 3.44 / Dart 3.12, with `flutter_riverpod` for state management. Each app
  follows feature-based organization with Clean Architecture layering
  (`domain/` → `data/` → `presentation/`), and consumes `amansi_design_system` and
  `amansi_env_config` as local path dependencies.
- **Web** — Next.js 16 with React 19, TypeScript in strict mode, and Tailwind CSS v4
  (CSS-first configuration). Managed as a pnpm workspace alongside the shared TypeScript
  packages.

## Shared packages

| Package | Ecosystem | Responsibility |
|---|---|---|
| `amansi_design_system` (`packages/design_system`) | Flutter | Design tokens, platform-adaptive primitives (`AmansiButton`), shimmer/skeleton loading widgets |
| `amansi_env_config` (`packages/env_config`) | Flutter (pure Dart) | Fail-fast environment variable validation, shared by both mobile apps |
| `@amansi/ui-web` (`packages/ui-web`) | TypeScript | Shared Tailwind design tokens and shimmer/skeleton components |
| `@amansi/config` (`packages/config`) | TypeScript | zod-based fail-fast environment variable validation, shared by both web apps |

Flutter and TypeScript code is never shared across the two ecosystems — only within each. A
package is only added when a concrete, current requirement needs it (no speculative `core` or
API-client packages exist yet, since no API contract is established between clients and backend).

## Environment configuration

Every app validates its required environment variables at startup and fails immediately with a
clear list of what's missing — there is no silent default and no partial startup.

- **Flutter apps** read `--dart-define-from-file` JSON files (e.g. `apps/customer/env/dev.json`),
  never a bundled `.env` asset — bundling `.env` as a Flutter asset would ship it inside the
  compiled binary. Copy the tracked `env/dev.json.example` to a gitignored `env/dev.json` before
  running.
- **Next.js apps** read `.env.local` and validate it once at server startup via
  `instrumentation.ts`. Copy the tracked `.env.example` to a gitignored `.env.local` before
  running.
- **Backend** reads Spring configuration properties and environment variables (see
  `backend/README.md` for the full list, including the datasource/Flyway split required in any
  non-local environment).

No secrets are committed anywhere in this repository — only `.example` files are tracked.

## Local development

**Backend:**

```bash
cd backend
docker compose up -d
./mvnw spring-boot:run
```

**Flutter apps** (from the app's own directory):

```bash
cd apps/customer   # or apps/driver
cp env/dev.json.example env/dev.json   # first run only
flutter pub get
flutter run --dart-define-from-file=env/dev.json
```

**Next.js apps** (from the repository root):

```bash
cp web/vendor/.env.example web/vendor/.env.local   # first run only
cp web/admin/.env.example web/admin/.env.local     # first run only
pnpm install
pnpm --filter vendor-pane dev
pnpm --filter admin-panel dev
```

## Testing

| Component | Command (run from its own directory) |
|---|---|
| Backend | `./mvnw test` |
| Flutter apps/packages | `flutter test` |
| TypeScript packages/apps | `pnpm test` (Vitest + React Testing Library) |

Money, commission, order-state-transition, and tenant-isolation logic require the highest test
rigor in the system. Domain and application layers (backend) are unit-testable without any
database or HTTP dependency; every database-dependent test uses a real, ephemeral Testcontainers
Postgres rather than a mock.

## Build and deployment

The backend is a single deployable Spring Boot application (see `backend/Dockerfile`). Initial
deployment targets are Railway (backend) and Vercel (web apps); the mobile apps build via the
standard Flutter release pipelines per platform. Deployment architecture, environment
promotion, and observability are detailed in `docs/IMPLEMENTATION_BLUEPRINT.md`.

## Documentation

| Document | Purpose |
|---|---|
| [`docs/PRODUCT_REQUIREMENTS.md`](docs/PRODUCT_REQUIREMENTS.md) | Actors, roles, feature scope per client surface, confirmed decisions, open questions |
| [`docs/DOMAIN_MODEL.md`](docs/DOMAIN_MODEL.md) | Full domain specification — entities, lifecycles, invariants, bounded contexts |
| [`docs/MULTI_TENANCY.md`](docs/MULTI_TENANCY.md) | Tenant definition, isolation strategy, vendor hierarchy, staff/permission model |
| [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) | Technical architecture — layering, module map, stack, auth architecture |
| [`docs/IMPLEMENTATION_BLUEPRINT.md`](docs/IMPLEMENTATION_BLUEPRINT.md) | Implementation-grade detail — aggregates, API/event contracts, database/concurrency, deployment |
| [`CLAUDE.md`](CLAUDE.md) | Engineering principles and working agreement for this repository |

See `CLAUDE.md` for the current project phase and the engineering principles (Clean
Architecture, multi-tenancy non-negotiables, testing standards) that govern all work here.
