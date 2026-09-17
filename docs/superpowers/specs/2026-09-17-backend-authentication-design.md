# Backend Authentication Module — Design Spec

## Goal

Implement real, working Customer and Driver authentication in the backend: phone+OTP for both,
plus Google and Apple Sign-In for Customer. No mock data anywhere — OTP codes are genuinely
random and genuinely verified; only the SMS *delivery* leg is a logging stand-in in dev/test,
swappable for a real provider later without touching calling code. Identity separation between
Customer and Driver (and, structurally, Vendor Staff and Platform Admin) is enforced at the
API boundary via token claims, not left to client-side discipline.

**Explicitly out of scope for this piece of work:**
- Mobile UI (Flutter screens) — a separate, later initiative.
- A real SMS gateway integration — `LoggingOtpSender` is the only sender implemented now.
- Vendor Staff and Platform Admin authentication — both remain open items per
  `docs/PRODUCT_REQUIREMENTS.md` PRQ-2, not touched here.
- A Platform Admin approval UI/endpoint for drivers — this spec adds the domain capability
  (`DriverAccount.approve()`) but not a caller for it.
- MFA for any actor type.
- Rate-limit tuning against real traffic — sensible defaults only, revisit with real data.

## Confirmed Decisions (carried in from brainstorming)

- **PRQ-3 resolved:** phone verification is required for every Customer account, regardless of
  entry method. Phone+OTP verifies phone during authentication itself. Google and Apple sign-in
  authenticate the identity first, but the account is not usable (no full access token) until a
  subsequent phone+OTP step completes.
- Customer, Driver, Vendor Staff, and Platform Admin are separate identity types in separate
  Spring Modulith modules, not one `User` entity with a role flag. This spec implements Customer
  and Driver only.
- One PostgreSQL database, one Redis instance, shared by all modules — module boundaries are
  schema/package boundaries, not database/infra boundaries.
- Vendor Staff will be associated with a Business/Tenant; Platform Admin is platform-level, not a
  tenant. Neither is implemented here, but the token/claim shape below reserves room for both.
- Identity separation is enforced at the **authentication/authorization and API boundary** — a
  Spring Security filter rejects a token whose `actor_type` claim doesn't match the endpoint's
  required actor type, before any business logic or database query runs.
- `identity-infrastructure` remains a shared technical service with **no aggregate of its own**:
  it verifies "this phone number is reachable by this person right now" and "this Google/Apple
  identity is valid," and never decides which business account (Customer vs Driver) that maps to
  — the calling module owns that decision.

## Architecture

```
identity-infrastructure (shared technical service — no aggregate)
 ├─ OtpService          — generate, store (Redis), rate-limit, verify OTP codes
 │   └─ OtpSender (interface) → LoggingOtpSender (dev/test) [only implementation in this task]
 ├─ GoogleIdTokenVerifier — verifies a Google ID token against Google's published JWKS
 ├─ AppleIdTokenVerifier  — verifies an Apple ID token against Apple's published JWKS
 └─ TokenService          — issues/validates JWT access tokens, issues/rotates refresh tokens

customer-identity
 └─ CustomerAccount (aggregate root)
     - id, phoneNumber (nullable until linked), phoneVerified, googleSubject (nullable),
       appleSubject (nullable), createdAt
     - factory: registerViaPhone(phoneNumber), registerViaGoogle(googleSubject),
       registerViaApple(appleSubject)
     - behavior: verifyPhone(phoneNumber) — sets phoneVerified=true, links phoneNumber if not
       already linked

driver-identity
 └─ DriverAccount (aggregate root)
     - id, phoneNumber, status (PENDING_APPROVAL | APPROVED | SUSPENDED | REJECTED), createdAt
     - factory: registerViaPhone(phoneNumber)
     - behavior: approve(), suspend(), reject() — status transitions, each validates the current
       state allows the transition (e.g. approve() only valid from PENDING_APPROVAL or SUSPENDED)
```

Each identity module exposes its own `/api/v1/customer/auth/*` and `/api/v1/driver/auth/*`
interface-layer endpoints; `identity-infrastructure`'s services are called from the application
layer of each, never exposed directly over HTTP.

## OTP Flow

1. `POST /api/v1/{customer|driver}/auth/otp/request` `{ phoneNumber }`
   - `OtpService.requestOtp(phoneNumber, purpose)` — `purpose` distinguishes a Customer-flow OTP
     from a Driver-flow OTP and from a "verify phone after Google/Apple" OTP, so a code issued
     for one purpose can't be replayed against another.
   - Rate limit: max 3 requests per phone number per 10 minutes (Redis counter, sliding window
     via key expiry). Exceeding it returns `429` with a `Retry-After` header.
   - Generates a 6-digit numeric code, stores `otp:{purpose}:{phoneNumber} → {code, attempts: 0}`
     in Redis with a 5-minute TTL.
   - Calls `OtpSender.send(phoneNumber, code)`. `LoggingOtpSender` logs
     `OTP for {phoneNumber} ({purpose}): {code}` at INFO level via SLF4J — this is the entire
     "delivery" in dev/test profiles.
   - Response: `202 Accepted`, no code in the body (even in dev — the log is the dev channel, the
     API contract stays identical to what a real-provider response would look like).

2. `POST /api/v1/{customer|driver}/auth/otp/verify` `{ phoneNumber, code }`
   - Looks up `otp:{purpose}:{phoneNumber}`. Missing/expired → `410 Gone` ("code expired, request
     a new one"). Wrong code → increment `attempts`; at 5 failed attempts the key is deleted
     early (forces a fresh request) and the response is `429`. Otherwise `400` with the standard
     problem-details error envelope.
   - Correct code → delete the Redis key (single use), then hand off to the calling module
     (customer-identity or driver-identity) to find-or-create the account and continue per the
     rules below.

## Customer Auth Outcomes

- **Phone+OTP path, new phone:** `CustomerAccount.registerViaPhone(phoneNumber)`,
  `phoneVerified = true` immediately → issue full access + refresh token.
- **Phone+OTP path, phone already linked to an account with a pending Google/Apple link:** this
  is the "verify phone after Google/Apple" purpose — links the phone to that existing account,
  sets `phoneVerified = true` → issue full access + refresh token.
- **Google/Apple path:** `POST /api/v1/customer/auth/google` / `/apple` `{ idToken }` →
  `GoogleIdTokenVerifier`/`AppleIdTokenVerifier` validates the token, extracts the stable
  subject claim → `CustomerAccount.registerViaGoogle(subject)` (or find existing by subject) →
  account exists but `phoneVerified = false` (unless a phone was already linked from a prior
  session) → issue a short-lived (10 min) **verification-scoped** token (a distinct
  `token_purpose: "phone_verification"` claim, accepted only by the OTP-request/verify endpoints
  for that account) → client then calls OTP request/verify with `purpose = link-phone` → on
  success, full access + refresh token issues.

## Driver Auth Outcome

- `POST /api/v1/driver/auth/otp/verify` succeeds → `DriverAccount.registerViaPhone(phoneNumber)`
  if new (status defaults `PENDING_APPROVAL`), or finds the existing account.
  - `status == APPROVED` → issue full access + refresh token.
  - `status != APPROVED` → issue a **status-only** token (`token_purpose: "status_check"`,
    10-minute TTL — matching the phone-verification token above, re-obtainable by repeating
    phone+OTP verify if it expires while still pending) accepted only by a
    `GET /api/v1/driver/auth/status` endpoint, plus the current `status` in the response body, so
    the app can render "pending approval" / "suspended" / "rejected" without a full session. No
    full access token issues until status flips to `APPROVED`.

## Token Architecture

- **Access token:** JWT, HMAC-SHA256, 15-minute TTL. Claims: `sub` (account id), `actor_type`
  (`customer` | `driver`, reserving `vendor_staff` | `admin` for later), `token_purpose`
  (`access` | `phone_verification` | `status_check`), `iat`, `exp`. Signing secret from config
  (`amansi.security.jwt-secret`, externalized env var, same pattern as existing
  `SPRING_DATASOURCE_*` config — no default in `application.yml`, fails fast at startup if unset
  via a `@ConfigurationProperties` validation, consistent with the project's existing fail-fast
  config philosophy).
- **Refresh token:** opaque random 256-bit value, stored in Redis as
  `refresh:{actor_type}:{token} → {accountId}` with a 30-day TTL. `POST /api/v1/{customer|driver}
  /auth/refresh` `{ refreshToken }` → validates, issues a new access token **and** a new refresh
  token, deletes the old refresh token (rotation — a replayed old refresh token is a hard
  failure, not silently accepted).
- **Enforcement filter:** a `OncePerRequestFilter` (mirroring the existing `TenantContextFilter`
  pattern) resolves the required `actor_type` from the request path prefix (`/api/v1/customer/**`
  → `customer`, `/api/v1/driver/**` → `driver`), validates the JWT, and rejects with `401` if the
  token's `actor_type` doesn't match or `token_purpose` isn't `access` (except for the two
  narrow-purpose endpoints above, which each require their own specific `token_purpose`). This
  runs before any controller method executes.

## Data Model (new Flyway migration, V7)

```sql
create table customeridentity.customer_account (
    id uuid primary key default gen_random_uuid(),
    phone_number varchar(20) unique,
    phone_verified boolean not null default false,
    google_subject varchar(255) unique,
    apple_subject varchar(255) unique,
    created_at timestamptz not null default now()
);

create table driveridentity.driver_account (
    id uuid primary key default gen_random_uuid(),
    phone_number varchar(20) unique not null,
    status varchar(20) not null default 'PENDING_APPROVAL',
    created_at timestamptz not null default now()
);
```

No `business_id` column on either table — Customers and Drivers are platform users, never
tenant-scoped, per `CLAUDE.md`'s Multi-Tenancy Non-Negotiables. Both tables live in their
module's existing schema (already created by `V3__module_schemas.sql`). Granted to `amansi_app`
only, same as every other module's tables — no admin-bypass concern here, these aren't
tenant-owned data.

## New Dependencies

- `spring-boot-starter-security` — for the actor-type filter chain and general security
  context wiring.
- `com.nimbusds:nimbus-jose-jwt` — handles both our own JWT signing/verification and
  JWKS-based verification of Google/Apple ID tokens with a single library, avoiding a second
  dependency for OAuth token parsing.

## Error Handling

All new failure modes route through the existing `GlobalExceptionHandler` /
`ProblemDetail` convention: new exception types (`OtpExpiredException`,
`OtpInvalidException`, `OtpRateLimitedException`, `InvalidIdTokenException`,
`TokenExpiredException`, `InvalidRefreshTokenException`, `DriverNotApprovedException`) each map
to the appropriate HTTP status with a clear `detail` message — no bare 500s for any
expected-in-normal-operation failure (wrong OTP, expired token, rate limit).

## Testing Strategy

Following the project's existing convention: domain logic (`CustomerAccount`, `DriverAccount`
state transitions) is unit-tested with zero framework dependency. `OtpService`, `TokenService`,
and the two ID-token verifiers get integration tests against a real Testcontainers Redis (and
Postgres, for the account modules) — no mocked Redis/DB, matching how `TenantIsolationIntegrationTests`
and friends already work in this codebase. Google/Apple verifier tests use recorded/known-good
and known-bad JWTs against a wiremocked JWKS endpoint (the one place a mock is appropriate: an
external third party's key-serving endpoint, not our own logic) rather than hitting Google/Apple's
real endpoints in CI. Rate-limiting and lockout behavior get explicit tests (N+1th attempt is
rejected, TTL expiry allows a fresh attempt).

## Follow-ups (not built now, explicitly deferred)

- Real SMS provider `OtpSender` implementation (Twilio / Africa's Talking / Orange SMS API — the
  interface added here makes this a config change plus one new class later, not a redesign).
- Platform Admin endpoint calling `DriverAccount.approve()`/`suspend()`/`reject()`.
- Vendor Staff and Platform Admin authentication (PRQ-2, still open).
- MFA for Admin (flagged as an open business decision in `IMPLEMENTATION_BLUEPRINT.md` §15).
- Token revocation on logout (out of scope until a logout requirement is confirmed — refresh
  rotation alone limits a stolen refresh token's usable window today).
