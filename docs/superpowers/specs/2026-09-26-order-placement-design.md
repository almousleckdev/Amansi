# Order Placement — Design

Status: **Draft for Project Owner review.** No implementation until this spec and the
implementation plan are approved.

This is sub-project 4 of 7 in the Cart & Ordering slice (see
`docs/superpowers/specs/2026-09-25-storefront-reads-design.md`, "Context", for the decomposition).
It turns a customer's cart into an Order. Payment (sub-project 5), the vendor's actions on an order
(sub-project 6) and the customer app screens (sub-project 7) build on it.

## Goal

A customer with a cart chooses a delivery address, sees exactly what the order will cost, and
places it. The order records everything as an immutable snapshot, and the customer can list their
orders, read one, and cancel it while it is still `PLACED`.

Success criteria:
- The customer never pays a total they haven't seen: placing an order is refused if the current
  total differs from the one the customer confirmed.
- The money is exactly as decided: the customer pays the menu subtotal, the delivery fee and
  Amansi's commission; the restaurant keeps 100% of the subtotal; the driver gets the delivery fee.
- Placing an order is atomic: either the order exists and the cart is converted, or nothing
  changed.
- A customer sees and changes only their own orders, enforced in the database.
- Later catalog, price or address changes never change a placed order.

## Decisions (confirmed by the Project Owner, 2026-09-26)

| # | Decision |
|---|---|
| 1 | **Delivery fee** = 500 XOF + 100 XOF per kilometre, in a straight line between the restaurant pin and the delivery pin, in whole XOF (halves up), never above 3,000 XOF (the 500 XOF minimum is implied by the base). All values are configuration. |
| 2 | **Commission** = 15% of the menu subtotal, charged to the customer on top, rounded to the nearest whole XOF with halves up (751.5 becomes 752). Configuration. |
| 3 | **Total** = menu subtotal + delivery fee + commission. The restaurant earns 100% of the subtotal, the driver earns the delivery fee, Amansi earns the commission. Worked example: food 5,000, delivery 1,140 (6.4 km), commission 750, total 6,890. |
| 4 | Payment is a **separate slice** and is not implemented here. The order is created `PLACED` with no payment; the payment slice later inserts an "awaiting payment" step before `PLACED`. |
| 5 | The order records the fee and the commission as a snapshot at placement. The earnings records, dashboards and payouts belong to the payments slice. |

Decisions taken by the design (the Project Owner has seen and approved the design that contains
them):
- Checkout has two steps: a quote, then placing the order with the total the customer confirmed.
- The order carries a random human-readable reference, not a sequence number.
- Only the customer's side is built: list, read and cancel while `PLACED`.
- The order is tenant-scoped and customer-scoped in the database, exactly like the cart.
- A one-off delivery address is a pin and landmark typed at checkout and stored only inside the
  order (no ownerless address record), as decided for Addresses.

## Non-goals

Payment and the awaiting-payment step, the vendor's accept, reject, prepare and ready actions,
delivery dispatch, promotions and coupons, the earnings records, dashboards and payouts,
notifications, a `OrderPlaced` event (no consumer exists yet), refunds, and every client screen.

## Money rules

All amounts are whole XOF held in the existing `Money` type. The distance is computed once, by the
existing storefront location query (PostGIS), rounded to whole metres (halves up) before use, and
the calculation is integer arithmetic:

- `deliveryFee = min(maxFee, baseFee + (perKmFee * distanceMetres + 500) / 1000)` (integer division;
  the `+ 500` is the half-up rounding of `perKmFee * metres / 1000`). With the defaults, 6,400 m
  gives `500 + (100 * 6400 + 500) / 1000 = 1,140`.
- `commission = (subtotal * rateBasisPoints + 5000) / 10000` (integer division, half up). With the
  default 1,500 basis points, 5,000 gives 750 and 5,010 gives 752.
- `total = subtotal + deliveryFee + commission`.
- The subtotal is the sum of `currentUnitPrice * quantity` over the cart's lines, priced from the
  current catalog at the moment of the quote or the placement.

Configuration (`application.yml`, under `amansi.pricing`): `delivery-base-fee` 500,
`delivery-fee-per-km` 100, `delivery-max-fee` 3000, `commission-rate-basis-points` 1500. The
calculation is a pure function in the domain layer, unit-testable without a framework.

## Checkout

### Delivery address input

Both checkout calls take the address as one of two forms, and exactly one must be given:
- `addressId`: a saved address of the caller; or
- `latitude`, `longitude`, `landmark` (3 to 200 characters), optional `label` (1 to 50) and optional
  `deliveryNote` (up to 200): a one-off address. Coordinates must be finite and in range.

A body that mixes the two forms, or gives neither, is a 400. A saved address that does not exist or
belongs to someone else is a 404 (identical for both).

### Quote: `POST /api/v1/customer/checkout/quote`

Prices the customer's active cart for the chosen address and creates nothing. It reads the location
through `StorefrontLocationQueryService.find(locationId, pin)`, which returns the distance and
whether the restaurant can take an order from that pin, and the menu through
`StorefrontMenuQueryService.menuOf(businessId)`. Reply: `subtotal`, `deliveryFee`, `commission`,
`total`, `distanceMeters`, `canOrder` and `cannotOrderReason` (the storefront reasons including
`OUTSIDE_DELIVERY_AREA`, `RESTAURANT_UNAVAILABLE`, `UNAVAILABLE_ITEMS`, `INVALID_OPTIONS`, and
`EMPTY_CART`). A cart that cannot be ordered still returns 200 with `canOrder: false`, like the
cart view; the amounts are zero for an empty cart.

### Place: `POST /api/v1/customer/orders`

Body: the address (either form) and `expectedTotal` (`{ amountMinorUnits, currency }`), the total
the customer saw in the quote. The service is not transactional (the storefront reads need their
own read-only transactions); it prices the cart exactly as the quote does, then calls a
transactional, `@CustomerScoped` bean that:

1. takes the per-customer advisory lock (the same lock the cart uses, so placing, adding, clearing
   and cancelling never interleave);
2. reloads the active cart and refuses with 409 `CART_CHANGED` if it differs from the cart that was
   priced (compared by cart id and `updatedAt`), so a concurrent edit is never silently ignored;
3. refuses with 422 if the cart is empty, the restaurant cannot take orders from that address
   (closed, outside hours, outside the delivery radius, business not active), any line is
   unavailable, or any line's option selection is no longer valid against the current option rules
   (`ProductSpec.unitPriceFor`);
4. refuses with 409 `TOTAL_CHANGED` if the recomputed total differs from `expectedTotal`, returning
   the fresh `subtotal`, `deliveryFee`, `commission` and `total` in the response body;
5. creates the order with `PLACED` status and the snapshot below, marks the cart `CONVERTED`, and
   saves both.

The order's line prices are the current prices at placement, not the cart's stale add-time prices
(the `expectedTotal` check guarantees the customer saw them). A double tap cannot create two
orders: the first request converts the cart under the per-customer lock, so the second finds no
active cart and gets the same 422 (`EMPTY_CART`) that an empty cart gets.

## Order model

Module `cartordering`, beside the cart. The `Order` aggregate holds:

- `id`, `customerId`, `businessId`, `locationId`, `reference`, `status`, timestamps (`placedAt`,
  `cancelledAt` when cancelled);
- the delivery snapshot: `deliveryLatitude`, `deliveryLongitude`, `deliveryLandmark`,
  `deliveryLabel` (optional), `deliveryNote` (optional), `distanceMeters`;
- the money snapshot: `subtotal`, `deliveryFee`, `commissionAmount`, `commissionRateBasisPoints`,
  `total`, currency `XOF`;
- lines, each with `productId`, `productName`, `unitPrice`, `quantity`, `lineTotal` and its options
  (`optionId`, `optionName`, `priceDelta`). Names are copied from the menu at placement.

**Status** in this slice: `PLACED`, `CANCELLED`. The customer may cancel only while `PLACED`. The
state machine in `DOMAIN_MODEL.md` §9 remains the target; the payment slice adds the awaiting-payment
step before `PLACED`, and sub-project 6 adds the vendor and delivery states.

**Reference:** `AMS-` followed by 8 characters from `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (no `I`,
`O`, `0` or `1`), unique. It is inserted with `on conflict (reference) do nothing` and regenerated
up to 5 times if it collides, so a collision never aborts the transaction.

## Reads and cancel

| Call | Behavior |
|---|---|
| `GET /api/v1/customer/orders` | The caller's orders, newest first (`placedAt` descending, then `id`), paged (`page`, `size` default 20, max 50; the existing `Page` shape) |
| `GET /api/v1/customer/orders/{orderId}` | One order with its snapshot and lines |
| `POST /api/v1/customer/orders/{orderId}/cancel` | Cancels while `PLACED`. Takes the same per-customer lock. 409 if the order is no longer `PLACED`; 404 if it is missing or not the caller's. 200 with the order |

Responses never contain `customerId`. Money is `{ amountMinorUnits, currency }`.

## Persistence and isolation

Migration **`V38__orders.sql`** (`V37` is the cart; if the numbering has moved on, use the next free
number). Tables in schema `cartordering`: `orders` (the name avoids the SQL keyword), `order_line`,
`order_line_option`, all with `business_id`, indexes on `customer_id`, `business_id` and the
foreign keys, a unique index on `orders (reference)`, and an index on
`orders (customer_id, placed_at desc)`.

Row-level security is enabled and forced on all three tables, with the same policies as the cart:
the standard tenant policy on each; a customer policy on `orders`
(`customer_id = current_setting('app.customer_id')`, false when empty); customer policies on the two
child tables that require the parent to be visible and the child's `business_id` to equal the
parent's. Grants: select, insert, update and delete to `amansi_app` (the application never deletes
orders, but the grant mirrors the cart; the repository has no delete). The `@CustomerScoped` aspect
and the storefront-read split are reused unchanged.

The repository is plain JDBC on the application datasource; every load takes the customer id;
saving an order uses an ownership-guarded upsert (the same pattern as the cart); there is no lookup
by order id alone.

## Published address query

`addressesgeo` gains a small published `AddressQueryService` (`@NamedInterface`) with
`find(UUID customerId, UUID addressId): Optional<AddressSnapshot>`, where `AddressSnapshot` is a
record of `label`, `latitude`, `longitude`, `landmark` and `deliveryNote`. It reads through the
existing customer-owned repository, so a foreign or missing address is empty. It is the "one
narrow method" Order needs; nothing else in `addressesgeo` is published.

## Shared error mapping

`ConflictException` gains an optional `code` (default `CONFLICT`) and optional response
`properties`, and `GlobalExceptionHandler` copies them into the problem body. The stale-total 409
uses code `TOTAL_CHANGED` and carries the fresh amounts; the changed-cart 409 uses `CART_CHANGED`;
existing uses are unchanged.

## Errors

| Case | Result |
|---|---|
| Missing token or a non-customer token | 401 |
| Order missing or not the caller's; saved address missing or not the caller's | 404 (identical) |
| Body mixes or omits the address forms; invalid coordinates, landmark, label or note; missing `expectedTotal`; malformed body | 400 |
| Cart empty or absent; restaurant cannot take the order (closed, outside hours, outside the delivery radius, business not active); unavailable line; invalid option selection | 422, code `DOMAIN_RULE_VIOLATED`, with the reason code in the message |
| Total differs from `expectedTotal` | 409, code `TOTAL_CHANGED`, with the fresh amounts |
| The cart changed while placing | 409, code `CART_CHANGED` |
| Cancelling an order that is not `PLACED` | 409, code `CONFLICT` |

## Testing

In order of importance (money, order state and tenant isolation carry the highest rigor):

1. **Money (domain, no framework).** The worked example exactly (subtotal 5,000, 6,400 m, fee 1,140,
   commission 750, total 6,890); commission half-up boundaries (751.5 gives 752, 750.4 gives 750);
   the fee at distance zero (500), at the cap (3,000), and just below and above it; rounding of the
   distance to whole metres; the total always equals the sum of its parts; configuration values are
   honored.
2. **Isolation in the database.** Customer B can never read or write customer A's orders, lines or
   options; a vendor tenant sees only its own business's orders, lines and options; the customer
   setting does not leak; child rows with a mismatched `business_id` are invisible; another
   customer's insert, update and delete of order rows are refused.
3. **Checkout rules.** A stale total gives `TOTAL_CHANGED` and creates nothing; an address outside
   the radius; an unavailable line; a required option group added after the line; a closed
   restaurant; an empty or absent cart; a foreign saved address; both address forms; a changed
   cart (`CART_CHANGED`).
4. **Atomicity and concurrency.** A failure leaves the cart `ACTIVE` and no order. Parallel
   placements of the same cart create exactly one order. Placing races cancelling and adding to the
   cart without breaking any invariant. Reference collisions are retried.
5. **Snapshot immutability.** Changing a product price or name, an option, or the saved address
   afterwards never changes the placed order.
6. **API.** Every status code above, identical 404s, ignored body ids (`customerId`, `status`,
   totals), saved and one-off addresses, listing order and paging, cancel twice.
7. **Migration and module boundaries.** The unique reference index and the policies exist and the
   migration applies to a database with data; the Spring Modulith verification passes.

## Documentation updates that ship with this work

- `DOMAIN_MODEL.md` §9 and §10: the money model (subtotal, delivery fee, commission, total and who
  earns what), the order snapshot, the `PLACED` and `CANCELLED` states in this slice, the
  reference format, and the two-step checkout.
- `MULTI_TENANCY.md` §7: orders in the tenant-and-customer scope.
- `PRODUCT_REQUIREMENTS.md` §7: a decision row for order placement.

## Risks and assumptions

- **Assumption:** straight-line distance is an acceptable approximation of road distance for the
  fee (confirmed by the Project Owner's wording); the fee parameters are configuration so the rate
  can be tuned without a code change.
- **Assumption:** the whole active menu is read on each quote and placement, as in the cart.
- **Risk:** placing reads the location and menu before the write transaction, so a price change in
  between is possible; the `expectedTotal` comparison inside the transaction is computed from the
  same priced data and catches any change the customer has not seen, and the cart-changed check
  catches concurrent cart edits. A catalog change that lands between the read and the write is
  accepted; it is visible in the order snapshot.
- **Risk:** the customer and tenant policies must never widen each other; the isolation tests are
  written first, as for the cart.
- **Risk:** the migration number depends on other migrations landing; use the next free number.
- **Privacy:** orders contain a delivery location; they are never logged and never included in error
  messages (the `TOTAL_CHANGED` body carries only amounts).
