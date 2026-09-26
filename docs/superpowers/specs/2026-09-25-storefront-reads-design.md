# Storefront Reads — Design

Status: **Draft for Project Owner review.** No implementation until this spec and the
implementation plan are approved.

This is sub-project 1 of 7 in the Cart & Ordering slice (see "Context" below). It is the first
customer-facing read path: listing restaurants and reading a menu.

## Context

Cart & Ordering is too large for one spec. Decomposition (confirmed 2026-09-25):

1. **Storefront reads** (this document)
2. Addresses (customer delivery address, pin-first with landmark)
3. Cart (single-vendor, clear-on-switch)
4. Order placement (checkout, price and fee snapshot, order state machine up to `PLACED`)
5. Stripe Test Mode payment (provider-agnostic port, Stripe adapter, webhook, awaiting-payment step)
6. Vendor order handling (accept, reject, preparing, ready for pickup)
7. Customer app screens

Order: 1, 2, 3, 4, 5, 6, 7. Delivery & Dispatch depends on 4 and 6.

Today every catalog endpoint is vendor-only (`/api/v1/vendor/catalog/...`), so a customer cannot
list vendors or read a menu. Nothing in slices 3 to 7 can start without this.

## Goal

A signed-in customer can list restaurants near them and read a restaurant's menu, and the backend
states, in one authoritative place, whether each restaurant can currently take an order from them.

Success criteria:
- The list returns every location of every `ACTIVE` business, each with its availability, whether
  it can deliver to the customer, and its distance.
- A menu returns only active products, grouped the way the vendor organized them.
- No data that is not meant to be public (suspended or pending businesses, inactive products,
  staff, documents, finance) is ever reachable through these endpoints.
- Vendor and admin behavior is unchanged.

## Decisions (confirmed by the Project Owner, 2026-09-25)

| # | Decision |
|---|---|
| 1 | Public cross-vendor reads use **database-enforced public visibility** (additional read-only row-level-security policies), not the admin pool. A separate storefront read model is a possible later upgrade, not part of this work. |
| 2 | The list shows **all locations of `ACTIVE` businesses** with their availability. Closed and unavailable ones are shown with their next opening time. Only an open location can take an order. |
| 3 | Ordering eligibility requires the business to be `ACTIVE`, the location status to be `OPEN`, **and** the current time to be inside the location's opening hours. |
| 4 | The client may send the customer's pin. With a pin, the list is sorted nearest first with distance, and locations whose delivery radius does not reach the customer are marked not deliverable. Without a pin, the list is alphabetical with no distance and no deliverability. |
| 5 | The existing customer token is used. No new authentication. |

## Non-goals

Search, filters, ranking, ratings on cards, popular or offer sections, favorites, saved addresses,
Location-level price or availability overrides (PRQ-5), delivery fee, and every client screen.
Each waits for its own sub-project or for `USER.md`.

## Architecture

### New module `storefront`

`storefront` is a read-only, customer-facing query module with the standard layers
(`interfaces → application ← domain`, `infrastructure`). It has no tables and no aggregates.
Tenant-owned data stays in `vendormanagement` and `catalog`.

- `vendormanagement` and `catalog` each publish a narrow read-only query interface
  (`@NamedInterface`) that returns DTOs. `storefront` composes them.
- `storefront` never reads another module's tables, entities, or domain objects.
- The query interfaces hide table structure, so replacing live-table reads with a dedicated read
  model later changes only what is behind them.

### Where each piece lives

| Concern | Module | Notes |
|---|---|---|
| Opening-hours evaluation ("open at this instant", "next opening time") | `vendormanagement` domain (`OpeningHours`) | Pure, unit-testable, handles overnight hours. |
| Ordering eligibility (`canOrder` and reason) | `vendormanagement` (published) | One rule, reused later by Cart and Order. |
| Public location and menu queries | `vendormanagement`, `catalog` | Read-only, run under the storefront setting. |
| Composition and response DTOs | `storefront` | |
| Paging types (`Page`, `PageRequest`) | `sharedkernel` | Pagination is listed as a shared-kernel primitive in `ARCHITECTURE.md`; none exists yet. |
| Customer-only access | existing actor-type filter, via the `/api/v1/customer/` path prefix | Vendor, driver and admin tokens are refused. |

## Tenancy and row-level security

Existing isolation keys on the transaction-local setting `app.current_business_id`
(`TenantScopedTransactionAspect`). This spec adds a second, read-only route:

- A new annotation `@StorefrontRead` and aspect set the transaction-local setting
  `app.storefront = 'on'` (via `set_config(..., true)`). It is only ever applied to storefront
  query methods, which are read-only transactions.
- New migration **`V35`** adds additive `for select` policies. PostgreSQL combines permissive
  policies with OR, so existing tenant policies and their behavior are unchanged.
- Visibility under `app.storefront = 'on'`:

| Table | Visible when |
|---|---|
| `vendormanagement.business` | status is `ACTIVE` |
| `vendormanagement.location` | its business is `ACTIVE` |
| `vendormanagement.location_opening_hours` | its location's business is `ACTIVE` |
| `catalog` product | product is `ACTIVE` and its business is `ACTIVE` |
| `catalog` option group, option, product image | their product is visible |
| `catalog` menu group, menu-group products | their business is `ACTIVE` |

- Category is platform-global reference data with no row security, so it needs no policy.
- Every other table (staff, documents, finance, customer data) has no storefront policy and stays
  invisible.
- The admin pool and the RLS-bypass role are not used.

`MULTI_TENANCY.md` §7 gets a new row and paragraph: **public storefront reads** are a distinct,
customer-facing, read-only scope, enforced in the database, separate from the audited Platform
Admin path.

## Geo data

Locations store plain `latitude` and `longitude` (`double precision`) today, with no spatial
column. `V35` also adds a generated `geography(Point, 4326)` column on `vendormanagement.location`
computed from those columns, and a GiST index on it. The domain and existing rows are untouched.
Distance uses `ST_Distance`. Deliverability uses the location's `delivery_radius_meters`.

## Opening hours and time

- `OpeningHours` gains `isOpenAt(Instant, ZoneId)` and `nextOpeningAfter(Instant, ZoneId)`.
- A closing time earlier than the opening time means the next day (existing rule); identical times
  are invalid (existing rule).
- Hours are evaluated in the zone **`Africa/Bamako`** (UTC, no daylight saving), defined as a single
  named constant in `vendormanagement`, not repeated elsewhere.
- Time comes from the injected `Clock`, never `Instant.now()`, so tests control it.

## Ordering eligibility

Computed once, on the backend. A location can take an order only if all hold, checked in this
order so the reported reason is stable:

| Reason code | Condition |
|---|---|
| `BUSINESS_NOT_ACTIVE` | business is not `ACTIVE` (not normally visible; defensive) |
| `LOCATION_CLOSED` | status is `CLOSED` |
| `LOCATION_TEMPORARILY_UNAVAILABLE` | status is `TEMPORARILY_UNAVAILABLE` |
| `OUTSIDE_OPENING_HOURS` | status is `OPEN` but the current time is outside its hours |
| `OUTSIDE_DELIVERY_AREA` | a pin was supplied and it is farther than `delivery_radius_meters` |

If none apply, `canOrder` is true and the reason is null. Without a pin, the delivery-area check is
skipped and `deliverable` is null. Clients never compute this themselves.

## API

Base path `/api/v1/customer/storefront`. Customer token required. Read-only. The
`/api/v1/customer/` prefix is what makes `ActorTypeAuthenticationFilter` demand a customer access
token; a path outside the `/api/v1/<actor>/` prefixes would match no rule and be publicly open.

### `GET /locations`

Query parameters: `lat`, `lng` (both or neither), `page` (default 0), `size` (default 20, max 50).

Each item:

| Field | Meaning |
|---|---|
| `id`, `name`, `address`, `city`, `province` | the location |
| `business` | `{ id, displayName, logoUrl, type }` |
| `availability` | `OPEN`, `CLOSED`, `TEMPORARILY_UNAVAILABLE`, or `OUTSIDE_OPENING_HOURS` |
| `nextOpensAt` | timestamp of the next opening when not currently open, else null |
| `deliverable` | true or false with a pin, null without one |
| `distanceMeters` | with a pin, else null |
| `canOrder` | boolean |
| `cannotOrderReason` | a reason code above, or null |

Sort: with a pin, `distanceMeters` then `id`. Without one, `name` then `id`. Sorting always ends in
`id` so paging never repeats or skips a row.

### `GET /locations/{locationId}/menu`

Query parameters: optional `lat`, `lng`, so `canOrder` and `deliverable` are consistent with the
list.

Returns the same location block, plus `menuGroups` (in the vendor's order), each with its products,
and `uncategorized` products that appear in no menu group. Each product has `id`, `name`,
`description`, `price` (XOF), the platform category (`id`, `name`), `images`, and `optionGroups`
(required, min and max selections, and options with price deltas). Only active products appear.

### Money

Whole XOF using the existing `Money` type and the existing `MoneyResponse` shape.

### Errors

Existing normalized shape `{ status, detail, code, traceId }`.

| Case | Result |
|---|---|
| Location does not exist or is not public | 404, identical for both, so hidden rows cannot be probed |
| Only one of `lat` and `lng`, or a value out of range | 400 |
| `size` above the maximum | clamped to the maximum |
| Non-customer token | refused by the existing actor-type filter |

## Testing

In order of importance (money, order, and tenant isolation carry the highest rigor):

1. **Isolation.** Under the storefront setting, `PENDING_REVIEW`, `REJECTED`, `SUSPENDED` and
   `DEACTIVATED` businesses, inactive products, staff accounts and documents are never returned.
   Outside the storefront setting, tenant behavior is unchanged, and business B cannot read
   business A's data. A vendor session never sees another business through the new policies.
2. **Domain (no framework).** `OpeningHours.isOpenAt` and `nextOpeningAfter`: every weekday,
   overnight hours, the exact opening and closing minute, week wrap-around, single-day schedules.
3. **Application.** Eligibility reason precedence, `deliverable`, distance, and sorting with and
   without a pin, with a fixed `Clock`.
4. **Integration.** Real PostgreSQL: paging stability, distance ordering, delivery radius boundary,
   404 for hidden locations, 400 for bad coordinates, refusal of non-customer tokens.
5. **Migration.** `V35` applies to an existing database, and the generated column matches the
   latitude and longitude.
6. **Module boundaries.** The Spring Modulith verification passes: `storefront` reaches other
   modules only through their published interfaces.

## Documentation updates that ship with this work

- `MULTI_TENANCY.md` §7: the public storefront reads category.
- `ARCHITECTURE.md`: `storefront` in the module map.
- `PRODUCT_REQUIREMENTS.md` §7: the five decisions above.

## Risks and assumptions

- **Assumption:** opening hours are evaluated in `Africa/Bamako` for all locations. Mali has one
  time zone, so this holds for V1; a future multi-country expansion would need a per-location zone.
- **Assumption:** `Location.status` stays a manual vendor toggle, and the hours are an additional
  check. If a location has status `OPEN` but is outside its hours, it is reported as
  `OUTSIDE_OPENING_HOURS` and cannot take orders.
- **Performance:** reads run on live tables with a GiST index. Adequate for V1 volume. If search
  and ranking outgrow it, a dedicated read model can replace the query interfaces without changing
  the API.
- **Risk:** a wrong policy could expose non-public rows. Mitigated by the isolation tests being
  written first and by policies being additive and read-only.
- **Price consistency:** prices are business-wide until PRQ-5 is decided. When location overrides
  are added, the menu query must apply them, and Cart and Order must snapshot the same value.
