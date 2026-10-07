# Table Booking — Design

Status: **Approved in principle by the Project Owner on 2026-10-04** (decisions below). The
defaults in the "Defaults chosen" table are implemented but **not yet confirmed**; they are
recorded as question 29 in `docs/PRODUCT_REQUIREMENTS.md`.

## Goal

A customer opens a restaurant, chooses a day and a time slot, says how many people are coming
and why (dinner, birthday and so on), optionally picks dishes in advance, and sends the request.
The restaurant accepts or declines it from the vendor dashboard. The customer sees the outcome in
the app.

## Decisions (Project Owner, 2026-10-04)

| Topic | Decision |
|---|---|
| Confirmation | The restaurant accepts or declines every request. |
| Payment | None. No deposit in this version. |
| Capacity | One setting per Location: the maximum number of guests per time slot. |
| What the customer chooses | Date, time slot, number of guests, occasion, a special-request note, a contact phone, and the dishes they want in advance. |

## Defaults chosen (awaiting confirmation)

| Topic | Default | Configuration |
|---|---|---|
| Time slots | One hour, starting on the hour, inside the Location's opening hours | none |
| Lead time | At least 2 hours ahead, at most 60 days ahead | `amansi.booking.min-lead-hours`, `amansi.booking.max-lead-days` |
| Party size | 1 to 20 guests | `amansi.booking.max-party-size` |
| What uses capacity | The guests of `ACCEPTED` bookings in the same slot. A `PENDING` request does not hold seats. | none |
| Cancellation | The customer may cancel a `PENDING` or `ACCEPTED` booking until it starts. The restaurant may cancel an `ACCEPTED` booking with a reason. | none |
| Expiry | A `PENDING` booking is never auto-expired. Once its time has passed it can no longer be answered. | none |
| Time zone | The existing operating zone for Mali | none |
| Customer changes | A `PENDING` or `ACCEPTED` booking can be changed before it starts: day, time, guests, occasion, note, phone and dishes. The booking keeps its id, goes back to `PENDING` and an accepted booking releases its seats until it is accepted again. | none |
| Customer cancellation | A reason of 1 to 200 characters is required (Owner decision). | none |
| Duplicates | A customer has at most one open booking per Location and slot | none |

## Out of scope

Deposits and any payment, SMS or push notifications (the notifications module is not built),
table layouts and per-table seats, no-show handling, waiting lists, turning a pre-order into a
real order.

## Domain

Described in `docs/DOMAIN_MODEL.md` §23. New module `booking` (`interfaces → application → domain
← infrastructure`). It reads opening hours through `vendormanagement`'s published query service and
dishes through `catalog`'s `StorefrontMenuQueryService`. The dish pricing and option rule is the
shared `ProductSpec` already used by the cart.

Pure domain objects: `Booking` (state machine), `Occasion`, `BookingStatus`, `BookingSlot` (the hour
a start time falls in), `BookingItem`.

## Data (migration V47)

`booking.booking`: `id`, `business_id`, `location_id`, `customer_id`, `starts_at timestamptz`,
`party_size`, `occasion`, `note`, `contact_phone`, `status`, `reason`, `created_at`, `updated_at`,
`responded_at`. `booking.booking_item`: `id`, `booking_id`, `business_id`, `product_id`,
`product_name`, `unit_price_minor_units`, `currency`, `quantity`, `position`.
`booking.booking_item_option`: `id`, `booking_item_id`, `business_id`, `option_id`, `option_name`,
`price_delta_minor_units`.

`vendormanagement.location` gains `booking_capacity_per_slot integer not null default 0` (0 means
the Location does not take bookings).

Row-level security is enabled and forced on all three booking tables: a tenant policy by
`business_id`, and a customer policy by `customer_id` (children follow their parent), as for orders.
A partial unique index on `(customer_id, location_id, slot_start)` for open statuses enforces the
duplicate rule.

## API

Customer (`/api/v1/customer`):

| Method and path | Purpose |
|---|---|
| `GET /storefront/locations/{id}/booking-slots?date=YYYY-MM-DD&partySize=n&excludingBookingId=` | The slots of that day with `available` and the remaining seats, or an empty list when the Location takes no bookings. `excludingBookingId` (the customer's own booking, 404 otherwise) ignores that booking's seats while it is being changed. |
| `POST /bookings` | Create a request: `locationId`, `date`, `time`, `partySize`, `occasion`, `note?`, `contactPhone`, `items[] {productId, optionIds[], quantity}`. Returns the booking. 201. |
| `GET /bookings?locationId=` | The customer's own bookings, newest first. |
| `GET /bookings/{id}` | One booking. 404 for another customer's booking. |
| `PUT /bookings/{id}` | Change a booking: `date`, `time`, `partySize`, `occasion`, `note?`, `contactPhone`, `items[]` (the Location cannot change). Same rules as a request; returns the booking in `PENDING`. |
| `POST /bookings/{id}/cancel` | Cancel with `{reason}` (1 to 200 characters, required). |

Vendor (`/api/v1/vendor`):

| Method and path | Purpose |
|---|---|
| `GET /bookings?status=&page=&size=` | The business's bookings, soonest first. |
| `GET /bookings/counts` | Count per status. |
| `GET /bookings/{id}` | One booking with the customer's contact and the pre-ordered items. |
| `POST /bookings/{id}/accept` | Accept. Refused when the slot would exceed capacity. |
| `POST /bookings/{id}/decline` | Decline with a required reason (1 to 200 characters). |
| `POST /bookings/{id}/cancel` | Cancel an accepted booking with a required reason. |
| `PUT /locations/{id}/booking-capacity` | `{capacityPerSlot}` from 0 to 500. Needs `LOCATION_MANAGE`. |

New vendor permissions `BOOKING_READ` and `BOOKING_UPDATE`: owner and manager have both; staff have
both (the host or front-of-house role). Awaiting confirmation like the rest of the matrix (question 18).

Errors use the existing `{status, detail, code, traceId}` shape. Business refusals (slot full, closed,
too soon, too far ahead, party too large, bookings off, unknown dish, invalid options) are 422
`DOMAIN_RULE_VIOLATED`; a duplicate open booking or a concurrent change is 409.

## Screens

**Customer app, restaurant page, fourth tab "Réserver".** A green call-to-action card ("Reserve a table"), then
the customer's bookings at this restaurant grouped as Upcoming and Past. Each card shows a date badge, the
weekday and time, guests and occasion, the status, the pre-ordered dishes and total, and the reason when
there is one; open future bookings have **Change** and **Cancel** buttons.

*New or changed booking* opens a full screen of section cards: **When** (required: day and time slots),
**Guests** (required), **Occasion**, **Dishes in advance** (optional), **Special request** (optional) and
**Contact phone** (required), with a bottom bar that summarises the choice, says what is still missing and
holds the send button. Changing an accepted booking shows a notice that the restaurant must confirm again.

*Cancel* opens a sheet that asks why (quick reasons or free text) and cannot be confirmed without a reason.

**Restaurant page, cover and Info tab.** The cover carries back, favorite, chat and share buttons (favorite and
chat are placeholders until the wishlist and chat modules exist; share sends the name, address, phone and a
map link). The Info tab lists address, phone (tap to call), open or closed status, distance and whether tables
can be booked, then the weekly opening hours with today highlighted, then a map of the restaurant at the
bottom with an icon (and a tap on the map) that opens directions in Apple Maps on iOS and Google Maps on
Android.

**Vendor dashboard, "Bookings".** A list with Pending, Upcoming and Past tabs, a detail sheet with
the guest, occasion, note, phone and pre-ordered dishes, and Accept, Decline and Cancel actions (the
existing reason dialog). The Locations page gets a "Guests per hour" setting. A booking the customer changed
reappears under Pending.

## Decisions taken while building

1. **Opening hours decide, the open or closed toggle does not.** The manual open or closed switch describes
   the present moment, so a restaurant that is closed right now can still take bookings for tomorrow.
2. **Reason codes.** Every business refusal carries a code (`BOOKING_SLOT_FULL`, `BOOKING_CLOSED`,
   `BOOKING_TOO_SOON`, `BOOKING_TOO_FAR`, `BOOKING_PARTY_SIZE`, `BOOKING_NOT_ACCEPTING`,
   `BOOKING_UNKNOWN_DISH`, `BOOKING_INVALID_OPTIONS`, `BOOKING_PASSED`, and `BOOKING_ALREADY_BOOKED` for a
   duplicate), so the app shows the message in the customer's language.
3. **Times are shown on the restaurant's clock.** A customer travelling abroad sees Mali time, never the
   phone's.
4. **The vendor accept uses a per-slot lock** so two simultaneous accepts cannot overbook a slot; a race test
   covers it.
5. **`acceptsBookings`** on the storefront location tells the app whether to show the form.
6. **Shared dish rule.** The price and option rule for pre-ordered dishes is the same `ProductSpec` the cart
   uses, now in the shared kernel.

## Testing

By importance: capacity and slot rules (pure domain), state transitions, tenant and customer
isolation (a customer never sees another's booking, a business never sees another's), the accept-time
capacity recheck under concurrency, then the API and the screens (per-platform widget tests for every
adaptive widget used).

## Open questions

See question 29 in `docs/PRODUCT_REQUIREMENTS.md`.
