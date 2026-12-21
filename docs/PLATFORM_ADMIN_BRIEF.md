# Platform Admin Module — Implementation Brief

Status: **Implemented (2026-09-23), first pass complete.** This is a task brief for the
`platformadmin` bounded context, not a governing spec like the five documents in `CLAUDE.md`'s
table — it records what was asked for, corrected against the codebase's actual state at the time,
and scoped for a first pass. Steps 1-7 below are all built: exception hardening, the RBAC core
(`AdminUser`/`Role`/`Permission`), username+password admin auth with lockout,
`@RequiresPermission`/`PermissionCheckAspect` authorization, the append-only audit log,
environment-variable Super Admin bootstrap, and the global `Category` taxonomy (extended further
by the `catalog` module's `MENU` kind — see `PRODUCT_REQUIREMENTS.md` §7). The "explicitly
deferred" items at the bottom remain deferred.

## Corrections against the actual codebase (as of 2026-09-23)

The original request assumed some infrastructure exists that doesn't:

- **No Kafka anywhere** — not a dependency, not config, no code. The current (and deliberately
  chosen) event mechanism is Spring Modulith's in-process event bus, backed by the
  `event_publication` table (`V1__event_publication.sql`). Per `IMPLEMENTATION_BLUEPRINT.md` §13,
  a real broker is an explicit *future* step for when a module needs to become its own
  deployable — not something to introduce speculatively now, with no consumer built yet.
- **No WebSocket/STOMP anywhere** — planned for live driver tracking and chat (`ARCHITECTURE.md`),
  zero lines exist. *(Superseded: the shared STOMP infrastructure now exists in `platform.realtime`,
  used by `chat` and live tracking. This section is a dated snapshot of 2026-09-23; Kafka still does not exist.)*
- **Redis does exist and is real infrastructure to build on** — `identityinfrastructure` already
  uses it for OTP codes, refresh tokens, and rate limiting (`RedisConfig`, `RedisRateLimiter`).
- **Exception handling already exists** — `platform.api.GlobalExceptionHandler`, RFC7807
  `ProblemDetail` responses, typed `DomainException`/`ResourceNotFoundException`/
  `AccountNotFoundException`/etc., a 400 handler for `IllegalArgumentException`, and a catch-all
  500 that never leaks internals. This module **extends** that (adds `traceId`, adds
  authorization-specific exception types), it does not replace it.
- **`vendormanagement` already exists** and is waiting on this module for one specific thing:
  promoting `CategorySuggestion` rows into real `Category` taxonomy entries.

## A decision this brief makes that needs to be explicit, not implicit

Every other actor in this system (`CustomerAccount`, `DriverAccount`, `VendorStaffAccount`)
authenticates by **phone**. The Super Admin bootstrap described here is **username + password**
(`almousleck`). This brief treats Platform Admin as intentionally username-based, not an extension
of the phone-based pattern — a genuinely different shape for this codebase. Flagging this as a
confirmed design choice for platform admin specifically, not something to silently reconcile with
the phone-based modules.

## Scope for a first pass (recommended)

Build, in this order:
1. Shared exception hardening — add `traceId`/`code` to the existing `ProblemDetail` response
   shape; add `AuthorizationDeniedException`/`InvalidPermissionException`-style types alongside
   the existing hierarchy in `platform.api`.
2. `AdminUser`, `Role`, `Permission`, `RolePermission`, `AdminUserRole` — the RBAC core.
   Action-oriented permission strings as proposed (`RESTAURANT_SUSPEND`, `DRIVER_VERIFY`, etc.).
3. Admin authentication (username + password, `PasswordEncoder`, account lockout after N failed
   attempts — reuse the existing `RateLimiter` port from `sharedkernel`, same as OTP/password
   login rate limiting elsewhere).
4. Authorization — permission checks at the application-service boundary (method-level, not
   scattered `if` checks in controllers), deny-by-default.
5. Audit logging — append-only record of who/what/when/result/correlation-id for the operations
   listed in the original brief. This is genuinely new; nothing like it exists yet.
6. Super Admin bootstrap — read credentials from environment variables at startup, only when zero
   `AdminUser` rows exist; force a must-change-password flag on first login. No hard-coded
   credential anywhere in source, migrations, or committed config. No public "create super admin"
   endpoint.
7. Global `Category` taxonomy (`Category`, cuisine types, dietary tags, activation/deprecation,
   ordering) — this is the piece `vendormanagement`'s `CategorySuggestion` is waiting on.

**Explicitly deferred, not forgotten:**
- Kafka integration — wait until a real consumer module (`notifications`, `chat`,
  `deliverydispatch`) is actually being built.
- WebSocket/STOMP — same reasoning, wait for `chat`/live-tracking work.
- Notification delivery channels (SMS/push/email/WhatsApp) — build the domain event catalog and a
  `NotificationDelivery` record now if useful, but real channel integrations wait for the
  `notifications` module itself.
- MFA implementation — schema/architecture can stay MFA-ready (don't paint yourself into a corner),
  but don't build actual TOTP/SMS-MFA flows in this pass.

## Reference: original permission/notification taxonomy proposal

The action-oriented permission list (`RESTAURANT_READ/CREATE/UPDATE/SUSPEND`,
`DRIVER_READ/VERIFY/SUSPEND`, `CUSTOMER_READ/SUSPEND`, `ORDER_READ/CANCEL/REFUND`,
`CATEGORY_READ/CREATE/UPDATE/DEPRECATE`, `ADMIN_USER_*`, `ROLE_*`, `AUDIT_LOG_READ`) and the
notification-event taxonomy sketch (auth/security, restaurant, driver, orders/delivery, payments,
platform categories) from the original request are good starting points and should inform the
final enum design — reviewed against the actual domain model rather than adopted verbatim, since
the original request itself said not to use its list blindly.
