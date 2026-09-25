# Cart — Design

Status: **Draft for Project Owner review.** No implementation until this spec and the
implementation plan are approved.

This is sub-project 3 of 7 in the Cart & Ordering slice (see
`docs/superpowers/specs/2026-09-25-storefront-reads-design.md`, "Context", for the decomposition).
It gives a customer a single-restaurant cart. Order placement (sub-project 4) turns it into an
Order.

## Goal

A signed-in customer can put products with options into a cart for one restaurant location, see
what it costs now, change or remove lines, and clear it. The backend decides whether the cart can
currently be ordered from, and flags any price that has changed since an item was added.

Success criteria:
- A customer sees and changes only their own cart; another customer's cart, lines and options are
  unreachable, enforced in the database as well as in the application.
- A customer has at most one active cart, even under concurrent requests.
- A customer never sees a stale price presented as current: every read re-prices from the catalog
  and flags changes.
- Adding is refused unless the restaurant can take an order right now.

## Decisions (confirmed by the Project Owner, 2026-09-25)

| # | Decision |
|---|---|
| 1 | The cart is **tenant-scoped through its location and customer-scoped**, both enforced by row-level security. Rows carry `business_id`, `location_id` and `customer_id`. The standard tenant policy applies, plus a customer policy keyed on a transaction-local `app.customer_id` set by a new `@CustomerScoped` aspect. |
| 2 | Each line stores its **add-time unit price** (as `DOMAIN_MODEL.md` §8 says). Every read re-prices from the current catalog and flags a line `priceChanged` when the price differs. The customer's checkout request will carry the total they saw, and checkout refuses if the current total differs (that check belongs to sub-project 4). |

Decisions taken by the design (the Project Owner has seen and approved the design that contains
them):
- The cart shows a **subtotal only**. The delivery fee formula is undecided (PRQ-23) and the
  address is chosen at checkout.
- No per-line notes in this slice.
- Identical product and option set merge into one line; limits are quantity 1 to 20 per line and
  30 lines per cart, as configuration.
- The catalog and location data are read through the existing storefront queries, each in its own
  read-only transaction, before the cart's write transaction.

## Non-goals

Checkout and the expected-total check (sub-project 4), the delivery fee, promotions and coupons,
delivery-area checks (there is no address in the cart), a cart expiry or abandonment job, notes on
lines, guest carts and merging, a single-product catalog lookup (the whole menu is read in V1),
and every client screen.

## Model

Module `cartordering` (scaffolded and empty today) gets the `Cart` aggregate with its lines.

**Cart:** `id`, `customerId`, `businessId`, `locationId`, `status` (`ACTIVE`, `CONVERTED`,
`ABANDONED`), `createdAt`, `updatedAt`. `CONVERTED` is set by checkout in sub-project 4; this
slice creates carts as `ACTIVE` and ends them as `ABANDONED`.

**Line:** `id`, `productId`, `optionIds` (a set), `quantity`, `unitPrice` (a `Money`: the product
base price plus the chosen options' price deltas, as of the moment the line was created),
`createdAt`, `updatedAt`.

Rules:
- A customer has at most one `ACTIVE` cart. The first add creates it.
- The cart belongs to one location. Adding from a different location while the cart has lines is
  refused (409) until the customer clears the cart. A cart with no lines has no location conflict.
- Clearing the cart, or removing its last line, marks it `ABANDONED`. The next add creates a fresh
  `ACTIVE` cart.
- **Line identity is product plus the set of chosen options.** Adding the same product with the
  same option set adds to that line's quantity; a different option set is a separate line.
- A line's quantity is 1 to 20 (configuration `amansi.cart.max-quantity-per-line`, default 20),
  including after merging. A cart has at most 30 lines (`amansi.cart.max-lines`, default 30).
- Option validation against the product's option groups: every chosen option belongs to that
  product, every required group has between `minSelections` and `maxSelections` chosen, no group
  exceeds `maxSelections`, and the same option is not chosen twice.
- A line's `unitPrice` is fixed when the line is created. It is not updated by later reads; a
  changed catalog price is shown as `currentUnitPrice` with `priceChanged`.

## Read model (re-pricing)

`GET` builds the cart view by reading the location and the restaurant's active menu through
`StorefrontLocationQueryService.find(locationId, null)` and
`StorefrontMenuQueryService.menuOf(businessId)`:

| Field | Meaning |
|---|---|
| `currentUnitPrice` | the product's current base price plus the current price deltas of the line's options |
| `priceChanged` | `currentUnitPrice` differs from the stored `unitPrice` |
| `lineTotal` | `currentUnitPrice` times quantity for an available line |
| `available` | the product and every chosen option are still active in the current menu |
| `subtotal` | the sum of `lineTotal` over available lines, in whole XOF |
| `canOrder` and `cannotOrderReason` | first the storefront eligibility of the location (business `ACTIVE`, location `OPEN`, inside opening hours; no delivery-area check); if the location is no longer public at all (for example its business was suspended, so the storefront hides it) the reason is `RESTAURANT_UNAVAILABLE`; otherwise `UNAVAILABLE_ITEMS` when any line is unavailable |

An unavailable line is not counted in the subtotal, and the cart cannot be ordered until the
customer removes it.

## Persistence and isolation

Migration **`V37__cart.sql`** (`V36` belongs to the addresses work, which this branch contains; if
the numbering has moved on when this is implemented, use the next free number). Schema
`cartordering` already exists from `V3`.

- `cartordering.cart`: `id uuid primary key`, `customer_id uuid not null`, `business_id uuid not
  null`, `location_id uuid not null`, `status text not null`, `created_at timestamptz not null`,
  `updated_at timestamptz not null`.
- `cartordering.cart_line`: `id uuid primary key`, `cart_id uuid not null references
  cartordering.cart (id)`, `business_id uuid not null`, `product_id uuid not null`, `quantity
  integer not null`, `unit_price_minor_units bigint not null`, `unit_price_currency text not
  null`, `created_at timestamptz not null`, `updated_at timestamptz not null`.
- `cartordering.cart_line_option`: `id uuid primary key`, `cart_line_id uuid not null references
  cartordering.cart_line (id)`, `business_id uuid not null`, `option_id uuid not null`, with a
  unique constraint on `(cart_line_id, option_id)`.
- Indexes on `customer_id`, `business_id` and the foreign keys. A partial unique index on
  `cart (customer_id) where status = 'ACTIVE'` makes two active carts impossible at the database
  level.
- Row-level security is enabled and forced on all three tables. Policies:
  - the standard tenant policy on each (`business_id = current_setting('app.current_business_id')`,
    following the existing pattern), so a vendor session sees only its own business's rows;
  - a customer policy on `cart`: `customer_id = current_setting('app.customer_id', true)::uuid`,
    false when the setting is empty;
  - customer policies on `cart_line` and `cart_line_option` that require the parent to be visible
    (`exists` on the parent), and that the child's `business_id` equals the parent's, as the
    storefront policies do.
- Grants: select, insert, update, delete on the three tables to `amansi_app`.
- A vendor never needs to read carts; the tenant policy exists for isolation and consistency.

**`@CustomerScoped`** (new, in `customeridentity.application`, a `@NamedInterface` annotation like
`RequiresVendorPermission`; it cannot live in `platform.tenancy` because it must read the
authenticated actor from `identityinfrastructure`, which already depends on `platform`, and a
reverse dependency would be a module cycle): an `@Around` aspect at the same order as the other
tenancy aspects. It reads the customer id from
`AuthenticatedActorContext`, requires an active transaction (read-write is allowed), refuses if
there is no authenticated customer or if a tenant context is set, sets `app.customer_id` with
`set_config(..., true)`, and restores the previous value in a `finally`.

The repository is plain JDBC on the application datasource, and every method takes the customer id
(there is no lookup by cart or line id alone), so ownership is enforced in both the repository
signatures and the database.

## Concurrency

Every cart write runs in a transaction that first takes a per-customer advisory transaction lock
(`pg_advisory_xact_lock(hashtextextended('cart:' || customer_id, 0))`; the `cart:` prefix keeps it
separate from the addresses lock). The partial unique index is the backstop against two active
carts.

## Structure

`CartService` (application, not transactional) orchestrates: it resolves the location and the menu
through the storefront queries, each in its own read-only transaction, then calls a separate
transactional, `@CustomerScoped` bean that takes the lock and applies the change through the
`Cart` aggregate. The separation is required: the storefront aspect is deliberately refused inside a
read-write transaction, and calling a proxied method from the same class would bypass the proxy.
A price change between the read and the write is caught again at checkout.

The `Cart` aggregate is pure domain code (merging, limits, the location rule, clearing, option
validation against a plain description of the product's option groups passed in by the service).
`cartordering` depends only on the published `vendormanagement` and `catalog` query services and on
open modules.

## API

Base path `/api/v1/customer/cart`. Customer access token required (the `/api/v1/customer/`
prefix). The caller comes only from the token; a `customerId` in a body is ignored.

| Call | Behavior |
|---|---|
| `GET /` | The active cart view, or an empty cart view (no lines, subtotal 0) when there is none |
| `POST /items` | Body `locationId`, `productId`, `optionIds`, `quantity`. Adds or merges. 201 with the cart view |
| `PUT /items/{lineId}` | Body `quantity`. Sets the quantity. 200 with the cart view |
| `DELETE /items/{lineId}` | Removes the line; removing the last line abandons the cart. 200 with the cart view |
| `DELETE /` | Clears the cart (abandons it). 204 |

Cart view fields: `location` (`id`, `name`, `businessDisplayName`), `lines` (each: `id`,
`productId`, `productName`, `options` (`id`, `name`), `quantity`, `unitPrice`, `currentUnitPrice`,
`priceChanged`, `lineTotal` or null when unavailable, `available`), `subtotal`, `canOrder`,
`cannotOrderReason`. Money is `{ amountMinorUnits, currency }`, whole XOF. There is no `customerId`
in responses.

Adding requires the location to be able to take an order now (business `ACTIVE`, location `OPEN`,
inside opening hours) and the product to be active in that business's menu.

Errors use the existing normalized shape:

| Case | Result |
|---|---|
| Missing token or a non-customer token | 401 |
| Line does not exist or belongs to another customer | 404 (identical) |
| Location does not exist or is not public, or the product is not in that business's active menu | 404 (identical) |
| Cart already belongs to another location | 409, code `CONFLICT` |
| Location cannot take orders now (closed, outside hours, business not active) | 422, code `DOMAIN_RULE_VIOLATED`, with the reason code |
| Invalid quantity, options (missing required, too many, foreign, duplicate) or a missing or malformed body | 400 |
| More than 30 lines | 409 |

## Testing

In order of importance (customer-owned data and money carry the highest rigor):

1. **Isolation, in the database.** Under a customer setting, only that customer's cart, lines and
   options are visible and writable; another customer's are not; with no setting nothing is
   visible; a vendor tenant sees only its own business's carts; the customer setting does not leak
   into the next transaction; child rows whose `business_id` differs from their parent's are not
   visible.
2. **Aspect.** `@CustomerScoped` is refused without a transaction, refused with a tenant context,
   works in a read-write transaction, and restores the previous value.
3. **Domain (no framework or database).** Merging identical lines, distinct option sets as
   separate lines, quantity limit after merging, line limit, one location per cart, clearing then
   a new cart, option validation cases.
4. **Application.** Re-pricing (`currentUnitPrice`, `priceChanged`), unavailable lines excluded from
   the subtotal and blocking `canOrder`, a closed restaurant refusing adds while an existing cart
   is kept and reports `canOrder: false`, subtotal arithmetic in XOF, product and location
   resolution errors.
5. **Concurrency.** Parallel first adds never create two active carts; parallel adds of the same
   product and options end with one line and the summed quantity.
6. **Controller.** 401 with no token and with a vendor token on every route; every status code
   above; identical 404 for missing and foreign lines; ignored body ids; empty cart view.
7. **Migration and module boundaries.** The partial unique index rejects a second active cart;
   the migration applies to a database with data; the Spring Modulith verification passes.

## Documentation updates that ship with this work

- `DOMAIN_MODEL.md` §8: the confirmed price behavior, the limits, no per-line notes, and clearing
  semantics.
- `MULTI_TENANCY.md` §7: the customer-scoped policy mechanism (`app.customer_id`,
  `@CustomerScoped` in `customeridentity`), beside the tenant and storefront scopes.
- `PRODUCT_REQUIREMENTS.md` §7: a decision row for the cart.

## Risks and assumptions

- **Assumption:** the whole active menu of a restaurant is small enough to read on every cart read
  and add in V1. If menus grow, a single-product lookup replaces it without changing the API.
- **Assumption:** a price or availability change between reading the menu and writing the cart is
  acceptable, because checkout re-validates and refuses if the total the customer saw differs.
- **Risk:** the customer policy must never widen what a vendor or another customer can see. The
  isolation tests are written first and cover the cross cases.
- **Risk:** the migration number depends on when the addresses work (`V36`, PR #3) merges. If
  another migration lands first, use the next free number.
- **Privacy:** carts reveal customer intent; they are never logged and never included in audit or
  error messages.
