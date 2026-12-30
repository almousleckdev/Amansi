# Amansi — Multi-Tenancy Model

Status: **Foundation phase — no implementation yet.** This document defines how tenancy works and
how isolation is enforced. Cross-references: `DOMAIN_MODEL.md` (entity detail),
`ARCHITECTURE.md` (technical realization of isolation), `IMPLEMENTATION_BLUEPRINT.md` (exact RLS
session-variable mechanics and the admin-bypass database role).

## 1. Tenant Definition

**A tenant is an independent Business (vendor).** It is never a `restaurant_id`, never a
Location, and never a single order. This is a hard constraint on the entire system, chosen
specifically because:

- A vendor may own multiple Locations (restaurants/branches) that must be managed and billed as
  one business, not as unrelated units.
- Customers, Drivers, and Platform Admins are platform users — they are never tenants and are
  never scoped to a single Business.
- Future verticals (grocery, pharmacy) must fit the same tenant concept without redefinition —
  "Business" is vertical-agnostic; "restaurant" is not.

## 2. Tenant Isolation Strategy

**Confirmed: shared database, `business_id` on every tenant-owned record, enforced isolation.**

Rationale: Amansi will likely have many vendors, most of them small. Schema-per-tenant or
database-per-tenant isolation does not scale operationally at that shape (migrations,
connection pool exhaustion, backup complexity all multiply per tenant). A shared database with
disciplined tenant scoping is the standard, proven approach for this profile of multi-tenant
system, and defers the cost of stronger physical isolation until there's a concrete need for it
(e.g. a single enterprise vendor requiring dedicated infrastructure — not a V1 concern).

Enforcement is **two layers**, not one, because relying on "developers always remember the
WHERE clause" is not an acceptable isolation guarantee for a system handling vendor financial
data:

1. **Application layer (primary, day-to-day):** every repository/query path for a tenant-owned
   aggregate is scoped by construction — there is no code path that can query a tenant table
   without a `business_id` already bound into it. See `ARCHITECTURE.md` §10 for the concrete
   mechanism.
2. **Database layer (defense-in-depth):** PostgreSQL row-level security policies on every
   tenant-owned table, keyed to the current request's `business_id` context (set per-transaction,
   never per-connection — see `IMPLEMENTATION_BLUEPRINT.md` for why pooled connections make that
   distinction load-bearing). If the application
   layer ever has a bug that omits scoping, the database itself refuses to return other tenants'
   rows.

Both layers exist because a defect in either one alone is a data breach; requiring both to fail
simultaneously is the actual isolation guarantee.

## 3. Business/Vendor Hierarchy

```
Business (tenant boundary)
 └─ Location(s) (0..1 required to be ACTIVE before accepting orders; 0..* total)
 └─ VendorStaffAccount(s) — belong to the Business, optionally scoped to specific Locations
```

See `DOMAIN_MODEL.md` §3–4 for entity attributes. The key tenancy rule: **nothing about a
Location's isolation is independent of its Business** — a Location cannot be individually
suspended-and-reactivated around its Business's status, and a Location's data isolation is the
same `business_id` as its parent Business, not its own tenant id.

## 4. Vendor Onboarding & Lifecycle

Business status: `PENDING_REVIEW → ACTIVE ⇄ SUSPENDED → DEACTIVATED`.

- `PENDING_REVIEW`: created (onboarding flow details are **[OPEN: PRQ-8]**), not yet visible to
  customers, cannot accept orders.
- `ACTIVE`: at least one `ACTIVE` Location required; visible and can accept orders.
- `SUSPENDED`: platform-admin action (e.g. policy violation, payment dispute); reversible; all
  Locations stop accepting orders immediately.
- `DEACTIVATED`: terminal in practice (vendor left the platform); historical data retained for
  Orders/Payments already completed.

Only Platform Admin can move a Business between these states. A Vendor Owner cannot
self-activate after `PENDING_REVIEW` or self-reactivate after `SUSPENDED`.

## 5. Staff & Permission Model

Confirmed: staff accounts are **Business-level**, not Location-level (`PRODUCT_REQUIREMENTS.md`
§7). Roles:

| Role | Scope | Typical authority |
|---|---|---|
| Owner | Whole Business | Full authority: manage staff, catalog, commission visibility, all Locations. Exactly one Owner per Business. |
| Manager | Whole Business or a subset of Locations | Operational authority over their scope: catalog edits, order handling, staff management within their scope |
| Staff | Whole Business or a subset of Locations (typically one) | Day-to-day operations: accept/prepare orders, view catalog, mark a dish sold out or available. Narrower than Manager |

Exact per-role permission granularity (e.g. can Staff edit prices, can Manager invite other
Managers) is an RBAC implementation detail deferred to the implementation phase — the roles and
their scoping mechanism (Business-wide vs specific-Locations) are the part confirmed now.

A VendorStaffAccount, regardless of role, only ever operates within its own `business_id` — this
is enforced the same way as any other tenant-owned data access (§2).

## 6. Cross-Tenant Access (Platform Admin)

Platform Admin is the **only** actor permitted to read or act across multiple tenants in a single
session. This is modeled as an explicit, distinct code path — not as "an admin's `business_id`
filter happens to be empty." Concretely (detailed in `ARCHITECTURE.md`):

- Admin-facing application services are a separate module (Platform Administration, see
  `DOMAIN_MODEL.md` bounded context map) that is intentionally the only caller allowed to bypass
  the standard tenant-scoped repository path.
- Every cross-tenant read or write performed by an admin is attributable to an `AdminAccount` and
  is auditable (who, when, which tenant(s), what action) — required given how much trust this
  bypass represents.

**Implementation note (Spring Boot 4.1.1 specifically):** the admin-role `DataSource`/
`JdbcTemplate` beans must be declared `@Bean(defaultCandidate = false)`. Without it, Spring
Boot's own primary-datasource autoconfiguration (`@ConditionalOnMissingBean(DataSource.class)`,
type-only) backs off the moment any second `DataSource` bean of any name exists, and
`@ConditionalOnSingleCandidate` lookups (including JPA's `EntityManagerFactory` and the
application's own default `JdbcTemplate`) silently resolve to whichever `DataSource` remains —
meaning the *entire application*, not just the admin path, would connect as the RLS-bypassing
role. This was discovered and fixed during initial backend scaffolding (see
`backend/src/main/java/com/amansi/platform/tenancy/AdminDataSourceConfig.java`); any future
additional `DataSource`, `JdbcOperations`, or `EntityManagerFactory` bean introduced anywhere in
this codebase must follow the same pattern or re-introduce a silent, total RLS bypass.

## 7. Tenant-Scoped vs Platform-Global Data

| Entity | Scope |
|---|---|
| Business, Location, VendorStaffAccount | Tenant-scoped (`business_id`) |
| Product, OptionGroup, MenuGroup, CommissionRule | Tenant-scoped (`business_id`) |
| Category (global product taxonomy) | Platform-global — owned and mutated exclusively by Platform Admin; vendors have read-only, select-only access (`DOMAIN_MODEL.md` §7) |
| Cart, Order, OrderItem, Payment | Tenant-scoped (via `location_id` → `business_id`) |
| CustomerAccount, Address (customer-owned), WishlistItem | Platform-global |
| DriverAccount, DeliveryTask | Platform-global |
| AdminAccount | Platform-global |
| Review | Platform-global for reads (public); write/authorship tied to Customer, subject reference tied to a tenant Order |
| Public storefront reads (restaurant list, menus) | Platform-global, read-only. A customer session sees only rows meant to be public (`ACTIVE` businesses, their locations, active products with options and images, menu groups), enforced by additive `for select` row-level-security policies keyed on the transaction-local setting `app.storefront`, never by the admin pool |
| Cart, Cart line, Cart line option (customer-scoped access) | Tenant-scoped (`business_id`, `location_id`) and customer-scoped (`customer_id`). Row-level security has the standard tenant policy plus a customer policy keyed on the transaction-local setting `app.customer_id`, set by `@CustomerScoped` (in `customeridentity`) from the authenticated token; line and option rows follow their parent cart and must carry the same `business_id` |
| Order, Order line, Order line option (customer-scoped access) | Tenant-scoped (`business_id`, `location_id`) and customer-scoped (`customer_id`), exactly like the Cart: the standard tenant policy plus a customer policy keyed on `app.customer_id` set by `@CustomerScoped`; line and option rows follow their parent and must carry the same `business_id`. A vendor tenant reads and changes only its own business's orders through `@TenantScoped` and the tenant policy; the vendor queries limit visible rows to paid statuses, and the vendor response type omits customer, delivery, fee, commission and total data. Vendor status changes (accept, reject, prepare, ready, cancel) are compare-and-set |
| Payment (customer-scoped access, system-side writes) | Tenant-scoped (`business_id`, read-only: the tenant policy is `for select`, so a business can read but never insert or change its payments) and customer-scoped (`customer_id`). Row-level security does not hide `PENDING_PAYMENT` orders or unpaid payments from the owning business; vendor reads (later slices) must filter to paid statuses. Customers create and read only their own payment through the customer scope; the provider webhook, the order-expiry job and the reconciler act as the system on the admin datasource, touching only the payment or order named by a verified event or by their own query. The webhook event table is system data reachable only by the admin role |
| Promotion | Tenant-scoped if vendor-funded; platform-global if platform-funded (see `DOMAIN_MODEL.md` §12) |
| Notification, Conversation/Message | Platform-global, scoped to their owning Order/recipient rather than a tenant |

An Order/Payment/Cart is tenant-scoped through its Location, even though the Customer who owns
it is not a tenant — the isolation boundary follows the vendor side of the relationship, and a
customer's own query path (their own orders across many vendors) is a platform-global,
customer-scoped read, not a tenant-scoped one. These are different scoping dimensions on the
same table and both must be modeled correctly.

Public storefront reads are a third scope, distinct from tenant-scoped access and from the audited
Platform Admin path. They exist so a customer can browse across vendors. The policies are
read-only and additive: they never widen what a vendor or admin session can see or write, and the
`app.storefront` setting is set only by `@StorefrontRead` on storefront query methods, inside a
read-only transaction.

Customer-scoped access is a fourth scope. It exists so a customer can read and change their own
tenant-scoped rows (a cart at one restaurant, and their orders across many restaurants) without
a business context. It is enforced in the database, works in read-write transactions, is refused
without a transaction, without an authenticated customer, or inside a tenant context, and restores
the previous setting when the call ends. A vendor session never sees carts through it, and it never
widens the tenant policy.

## 8. Data Isolation Enforcement Checklist

Practical rules to hold the line during implementation (referenced by `CLAUDE.md`):

- Every tenant-owned table has a non-nullable `business_id` column, indexed.
- No repository method for a tenant-owned aggregate may exist without a `business_id` parameter
  baked into its signature or its construction (never an optional afterthought).
- Row-level security policies exist for every tenant-owned table before that table is used in
  any environment beyond local development.
- Platform Administration module is the only module permitted to construct a cross-tenant query,
  and every such query is logged with actor, tenant(s), and action. The one exception is public
  storefront reads, the only non-admin cross-tenant read path: it is enforced in the database by
  the additive `for select` policies and `@StorefrontRead`, never by the admin pool.
- Tests for any tenant-owned aggregate must include a case proving tenant B cannot read or
  mutate tenant A's data through the given code path.

## 9. Risks & Mitigations

| Risk | Mitigation |
|---|---|
| A missed `business_id` filter leaks data across tenants | Two-layer enforcement (§2): app-layer scoping by construction + DB row-level security as backstop |
| Admin cross-tenant bypass is misused or unaudited | Isolated Platform Administration module, mandatory audit logging on every cross-tenant action (§6) |
| Shared-DB approach becomes a scaling bottleneck for one very large vendor | Not a V1 concern; the model doesn't preclude moving a specific tenant to isolated infrastructure later if ever needed |
| Business suspension not correctly cascading to Locations/Orders in flight | Explicit invariant (§3, `DOMAIN_MODEL.md` §20) must be enforced in the Tenancy module, not left to each consuming module to remember |

## 10. Open Questions

Tracked centrally in `PRODUCT_REQUIREMENTS.md` §8. Tenancy-relevant ones: vendor onboarding
process (PRQ-8), whether per-location catalog overrides are needed in V1 (PRQ-5), and exact
staff role permission granularity (deferred to implementation, not a PRQ item since it doesn't
block architecture). Category taxonomy ownership (Platform Admin owns it, vendors select
only) is now confirmed and is no longer an open item — see §7 above.
