# Saved Addresses — Design

Status: **Implemented on branch `feat/addresses`.**

This is sub-project 2 of 7 in the Cart & Ordering slice (see
`docs/superpowers/specs/2026-09-25-storefront-reads-design.md`, "Context", for the decomposition).
It gives a customer saved delivery addresses. Cart and Order placement (sub-projects 3 and 4)
depend on it.

## Goal

A signed-in customer can add, list, edit, delete and choose a default from their saved delivery
addresses. Each address is GPS-pin-first with a landmark description, so a driver can find the
place even when the pin is off.

Success criteria:
- A customer manages only their own addresses; another customer's addresses are unreachable
  through every operation.
- A customer always has at most one default address, and at most 10 saved addresses, even under
  concurrent requests.
- Editing or deleting a saved address can never change a past order (the order keeps its own
  snapshot, sub-project 4).

## Decisions (confirmed by the Project Owner, 2026-09-25)

| # | Decision |
|---|---|
| 1 | This module holds **saved addresses only**. The order stores its own snapshot (pin, label, landmark, note) of the chosen address. A one-off "deliver here once" address is a pin and landmark entered at checkout and stored inside the order; no ownerless Address record exists. |
| 2 | A saved address has a required **label**, a required **pin**, a required **landmark**, and an optional **delivery note**. There are no street, postal, city or neighborhood fields. |
| 3 | A customer may have at most **10** saved addresses (taken by default, not contradicted). The limit is configuration. |

Decisions taken by the design (the Project Owner has seen them and approved the design that
contains them):
- The first saved address becomes the default automatically; choosing another default clears the
  previous one; deleting the default promotes the most recently updated remaining address.
- Deletion is a hard delete.
- The pin is validated only as a valid coordinate pair. There is no Mali bounding box or
  service-area check; delivery reach is checked per vendor location by the storefront.

## Non-goals

Reverse geocoding, address search or autocomplete, sharing addresses, ownerless (ad-hoc) address
records, a service-area (geofence) check, the order snapshot itself (sub-project 4), a published
cross-module query for Order (added by the Order slice when it needs it), and every client
screen.

## Model

Module `addressesgeo` (scaffolded and empty today) gets one aggregate, `Address`. It is
platform-global data that a customer owns, per `docs/MULTI_TENANCY.md` §7 (`CustomerAccount,
Address (customer-owned), WishlistItem | Platform-global`). It has no tenant and no `business_id`.
`customer_id` is a plain identifier with no foreign key to another module's table
(`docs/ARCHITECTURE.md` §4).

| Field | Rule |
|---|---|
| `id` | UUID |
| `customerId` | UUID of the owning customer, set at creation and never changed |
| `label` | required, trimmed, 1 to 50 characters (free text, for example "Home") |
| `pin` | required `GeoPoint`; latitude and longitude must be finite and in range (`GeoPoint` already enforces the range; non-finite values are rejected as well) |
| `landmark` | required, trimmed, 3 to 200 characters (for example "blue gate near Total station, Hamdallaye") |
| `deliveryNote` | optional, trimmed, at most 200 characters; blank is stored as absent |
| `isDefault` | boolean |
| `createdAt`, `updatedAt` | timestamps from the injected `Clock` |

Rules:
- The first address a customer saves is the default.
- Making an address the default clears the previous default in the same transaction.
- Deleting the default promotes the remaining address with the latest `updatedAt` (ties broken by
  `id`); if none remain there is no default.
- A customer has at most one default at any time and at most 10 addresses.
- Creating an 11th address fails with a domain error (HTTP 409).

## Persistence

Migration **`V36__customer_address.sql`** (`V35` belongs to the storefront work, which must merge
first; if the numbering has moved on when this is implemented, use the next free number):

- Table `addressesgeo.customer_address`: `id uuid primary key`, `customer_id uuid not null`,
  `label text not null`, `latitude double precision not null`, `longitude double precision not
  null`, `landmark text not null`, `delivery_note text`, `is_default boolean not null`,
  `created_at timestamptz not null`, `updated_at timestamptz not null`.
- Index on `(customer_id)`.
- Partial unique index on `(customer_id) where is_default`, so two defaults are impossible at the
  database level.
- `grant select, insert, update, delete` on the table to `amansi_app` (the schema and its usage
  grant already exist from `V3`).
- No row-level security: the data is customer-owned and platform-global, not tenant-scoped.

## Isolation

Ownership is enforced in two places, both required:
1. **Repository signatures.** Every method takes the customer id: `findByIdAndCustomerId`,
   `findByCustomerId`, `countByCustomerId`, and writes take the loaded aggregate. There is no
   lookup by address id alone.
2. **The controller takes the caller from the token only**, via
   `AuthenticatedActorContext.current().orElseThrow().accountId()`, exactly as the existing
   customer endpoints do. A customer id in a request body or query string is ignored.

An address that does not exist and an address owned by another customer both produce the same
404.

## Concurrency

The limit and the default are read-then-write rules, so two simultaneous requests could break
them. Create, set-default and delete each run in a transaction that first takes a per-customer
transaction lock (`pg_advisory_xact_lock` keyed on the customer id). The partial unique index is
the backstop for the default rule. A test issues parallel creates and asserts the customer never
exceeds 10 addresses and never has two defaults.

## API

Base path `/api/v1/customer/addresses`. Customer access token required (the
`/api/v1/customer/` prefix makes `ActorTypeAuthenticationFilter` demand it). Bodies are JSON.

| Call | Behavior |
|---|---|
| `GET /` | The caller's addresses, default first, then most recently updated, then `id` |
| `POST /` | Create. Body: `label`, `latitude`, `longitude`, `landmark`, optional `deliveryNote`. 201 with the address |
| `GET /{id}` | One address |
| `PUT /{id}` | Replace `label`, pin, `landmark`, `deliveryNote`. Does not change the default flag. 200 with the address |
| `POST /{id}/default` | Make it the default. 200 with the address |
| `DELETE /{id}` | Delete. 204 |

Response fields: `id`, `label`, `latitude`, `longitude`, `landmark`, `deliveryNote`, `isDefault`,
`createdAt`, `updatedAt`. There is no `customerId` in responses.

Errors use the existing normalized shape `{ status, detail, code, traceId }`:

| Case | Result |
|---|---|
| Missing token, or a token that is not a customer access token | 401 |
| Address does not exist or belongs to another customer | 404 (identical) |
| Blank or too-long label, landmark or note; missing or non-finite or out-of-range coordinates; a missing, malformed or mistyped JSON body (a fixed message that never echoes the input; needs a new `HttpMessageNotReadableException` mapping, which the shared handler lacks today) | 400 |
| Creating an 11th address | 409, code `CONFLICT`. `DomainException` maps to 422, so the limit is signalled with a new `ConflictException` in `platform.api`, mapped to 409 in `GlobalExceptionHandler` |

## Architecture

Standard layers in `addressesgeo`: `domain` (`Address`, `AddressRepository`), `application`
(`AddressService`, transactional, holds the per-customer lock), `infrastructure` (JPA entity and
repository implementation following the existing aggregates), `interfaces` (controller, request
and response records). `AddressService` is not published to other modules yet (see Non-goals). The repository is plain
JDBC on the application datasource, like the recent read repositories, so the per-customer
advisory lock and the upsert are direct SQL. The limit is read from
`amansi.addresses.max-per-customer` (default 10).
`Clock` is injected; no `Instant.now()`.

## Testing

In order of importance (customer-owned personal data and location carry the highest rigor):

1. **Isolation.** Customer B cannot read, edit, delete or set as default customer A's address;
   each returns 404, identical to a missing id. A customer id sent in the request is ignored.
2. **Domain (no framework or database).** First address is default; switching default; deleting
   the default promotes the latest-updated remaining address; deleting the last leaves none; the
   limit of 10 (the 10th succeeds, the 11th fails); every field boundary (label 1 and 50, landmark
   3 and 200, note 200 and 201, blank note becomes absent, `NaN`, infinite and out-of-range
   coordinates).
3. **Concurrency.** Parallel creates never exceed 10; parallel default changes leave exactly one
   default.
4. **Controller.** 401 with no token and with a vendor token; 201, 200, 204, 404, 400, 409 shapes;
   ordering of the list.
5. **Migration.** The partial unique index rejects a second default; the migration applies to a
   database that already has data.
6. **Module boundaries.** The Spring Modulith verification passes.

## Documentation updates that ship with this work

- `DOMAIN_MODEL.md` §16: the confirmed rules (required label, pin and landmark; optional note;
  limit of 10; default rules; order snapshot instead of ownerless addresses).
- `PRODUCT_REQUIREMENTS.md` §7: a decision row for saved addresses.

## Risks and assumptions

- **Assumption:** a customer's saved addresses are only ever read or changed by that customer.
  Admin support access to customer addresses, if ever needed, is a separate audited Platform Admin
  feature and is not part of this work.
- **Assumption:** 10 saved addresses is enough for V1; it is configuration, so changing it does
  not require a code change.
- **Risk:** GPS accuracy is poor in places, which is why the landmark is required. A landmark
  that is vague is a product-quality problem this design cannot enforce beyond its length.
- **Risk:** the migration number depends on when the storefront work (`V35`) merges. If another
  migration lands first, use the next free number.
- **Privacy:** addresses are personal location data. They are never logged and never included in
  audit or error messages.

## Addendum: recipient contact, richer address fields, and vendor visibility (2026-09-27)

Bounded follow-up, decided directly with the Project Owner and implemented without a separate
spec/plan pair (see the Working Agreement in `CLAUDE.md` — this stays proportionate to the size of
the change). Ships on `feat/vendor-orders`, migration `V43__delivery_contact_details.sql`.

**Trigger.** The Project Owner reversed an earlier vendor-order-handling decision: *"the vendor
must see the customer's name and their phone otherwise how they can contact them ... and the
vendor can even [see] the customer address ... on the receipt everything is writing"*. Getting
there required the checkout flow to always carry a recipient name and phone, which in turn was the
moment to add the richer address fields already specified in `docs/USER.md` §5.2.

**Decisions (confirmed by the Project Owner, 2026-09-27):**

| # | Decision |
|---|---|
| 1 | Recipient name and phone are **required on every order**, whether the customer picks a saved address or types a one-off delivery. They are always taken fresh from the checkout request body — never read back off a saved `Address` — because who receives a given order can differ from who owns the saved address (e.g. an office delivery). |
| 2 | `Address` (and the order's own `DeliveryAddress` snapshot) gain optional free-text `street`, `neighborhood`, `city`, `buildingDetails`, alongside the now-required `recipientName` and `recipientPhone`. All are `@Nullable` at the type level so historical rows created before this migration still load, but `create()`/`edit()` enforce name and phone as mandatory for anything written going forward. |
| 3 | The vendor order view now shows the customer's **recipient name, recipient phone, and full delivery address** (landmark, street, neighborhood, city, buildingDetails) on every order — list, detail, and after every status action. It still never shows the customer's account id, the raw GPS pin, or the commission breakdown; the pin stays reserved for the future driver, not the vendor. |
| 4 | A printable per-order receipt carrying the assigned driver's details is **explicitly deferred** — it depends on Delivery & Dispatch, which is domain-design-only (see `CLAUDE.md`, "Current Phase"). Only the underlying contact/address data needed to eventually print it is being added now. |

**Model changes.** `Address.recipientName`/`recipientPhone` follow the same required-but-nullable
pattern as the rest of this document; phone reuses `sharedkernel.PhoneNumber` (E.164). `street`,
`neighborhood`, `city`, `buildingDetails` are optional free text (200/100/100/200 chars) validated
with the existing `optional(value, maxLength, name)` helper — no structured address parsing, no
geocoding, consistent with this document's Non-goals. `cartordering.DeliveryAddress` mirrors the
same six fields as its 5th–10th components; a 4-argument constructor is kept for source
compatibility with call sites that never needed contact validation (tests constructing the value
object directly, outside checkout).

**Checkout changes.** `CheckoutRequest`/`DeliveryChoice` always carry `recipientName` and
`recipientPhone`; `OrderService.resolve()` rejects a missing or blank one before it looks at the
address form. When `addressId` is given, `street`/`neighborhood`/`city`/`buildingDetails` come from
the saved `Address`; contact fields never do. When a one-off pin is given, all of them come from
the request body. Mixing an `addressId` with any of the location fields (including the new ones)
remains a validation error, unchanged from decision #1 in the base design.

**Vendor visibility changes.** `VendorOrderResponse` gains a `delivery` object
(`recipientName`, `recipientPhone`, `landmark`, `street`, `neighborhood`, `city`,
`buildingDetails`) populated from the order's own snapshot — never a live join back to the
customer's saved `Address` or account. `latitude`/`longitude` and `commission` stay out of every
vendor-facing shape.

**Persistence.** `V43` adds the six columns to both `addressesgeo.customer_address` and
`cartordering.orders` (`delivery_recipient_name`, `delivery_recipient_phone`, `delivery_street`,
`delivery_neighborhood`, `delivery_city`, `delivery_building_details`), all nullable — no backfill,
no NOT NULL constraint, consistent with decision #2.

**Payments (docs-only, no code in this change).** Confirmed with the Project Owner: Stripe Test
Mode is the payment method for now; Orange Money and Moov Money remain future work. See
`docs/PRODUCT_REQUIREMENTS.md`.

**Testing.** Extended rather than replaced the base design's test list: every new `Address`/
`DeliveryAddress` field boundary (domain), checkout rejecting a missing/blank recipient name or
phone regardless of address form (application + controller), and the vendor order tests flipped
from asserting the customer's contact/address are *absent* to asserting they are *present* with
the exact expected key set (`interfaces`). No new isolation or concurrency surface was introduced.
