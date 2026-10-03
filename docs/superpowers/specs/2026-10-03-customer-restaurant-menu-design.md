# Customer App: Restaurant Page and Item Selection — Design

Status: **Draft for Project Owner review.** No implementation until this spec is approved.

This is the first part of sub-project 7 (Customer app screens) of the Cart & Ordering slice. See
`2026-09-25-storefront-reads-design.md` for the decomposition. Sub-project 7 is too large for one
spec, so it is split into four parts, built in this order:

1. **Restaurant page and item selection** (this document)
2. Cart screen
3. Checkout and Stripe Test Mode payment
4. Order confirmation, status and history

The four parts follow `docs/USER.md` sections 9 and 10, 12, 13, and 14 and 15.

## Goal

A signed-in customer taps a restaurant on Home or Explore, reads its menu, opens an item, chooses
its options and quantity, and adds it to the cart. The backend decides everything about
availability and price; the app displays it.

Success criteria:
- A restaurant card on Home and Explore opens the restaurant page.
- The page shows the header, a truthful status and the menu grouped as the vendor organized it.
- An item sheet enforces required and maximum option selections and shows a live total.
- Add to cart calls the existing cart API and surfaces its reason codes in the customer's language.
- On iOS every control is Cupertino and on Android every control is Material, with no exceptions.

## Non-goals

Reviews, favorites, promotions, search within a menu, delivery fee and estimated time on the
header (no backend source yet), the cart screen, checkout, and live driver tracking. Each waits for
its own part or its own backend module (see the status table in `docs/USER.md`).

## Existing backend contract (no backend change in this part)

- `GET /api/v1/customer/storefront/locations/{locationId}/menu?lat&lng` returns the location block
  (`canOrder`, `cannotOrderReason`, `availability`, `nextOpensAt`, `deliverable`, `distanceMeters`),
  `menuGroups` with products, and `uncategorized` products. A product has `id`, `name`,
  `description`, `price`, `images` and `optionGroups` (required, min and max selections, options
  with price deltas).
- `POST /api/v1/customer/cart/items` takes `locationId`, `productId`, `optionIds`, `quantity`.
- Money is whole XOF in the existing `MoneyResponse` shape.

The app never computes availability, eligibility or authoritative price. The item sheet shows an
estimated total for feedback only; the cart response is the source of truth.

## Architecture (`apps/user`)

New feature folder `features/restaurant` with `data`, `application` and `presentation`, following
the existing `home` feature.

| Piece | Responsibility |
|---|---|
| `RestaurantMenuDto`, `MenuProductDto`, `OptionGroupDto`, `OptionDto` | JSON parsing only |
| `RestaurantRepository` | `fetchMenu(locationId, pin)` through the existing `ApiClient` |
| `restaurantMenuProvider(locationId)` | `AsyncValue` of the menu, pin from `selectedAddressProvider` |
| `ItemSelection` (plain Dart class) | selected option ids, quantity, validity, estimated total |
| `RestaurantScreen` | header, status banner, sticky group selector, product list |
| `ItemSheet` | option groups, quantity stepper, add button |
| `cart` data layer | `CartRepository.addItem`, shared with part 2 |

`StorefrontLocationDto` already exists in `features/home/data`. The menu response contains the same
location block, so the restaurant feature reuses that DTO and does not define a second one. If it
lacks `address`, `city` or `province`, those fields are added to it in place.

`ItemSelection` holds the rules (required groups satisfied, no group above its maximum, quantity at
least 1) and has no Flutter dependency, so it is unit-tested without a widget tree.

## Platform-adaptive UI

The design system gets the missing adaptive primitives, each rendering per platform:

| Primitive | iOS | Android |
|---|---|---|
| `AmansiQuantityStepper` | Cupertino-styled stepper | Material icon buttons |
| `AmansiSelectionTile` (single and multi choice) | `CupertinoListTile` with checkmark | `RadioListTile` and `CheckboxListTile` |
| Item sheet container | `showCupertinoModalPopup` | `showModalBottomSheet` |
| Status banner | Cupertino palette | Material palette |
| Back and app bar | `CupertinoNavigationBar` | `AppBar` |

Each primitive has a widget test per platform asserting the right widget type is present and the
other platform's type is absent, as `amansi_button_test.dart` does.

## Screen behavior

**Restaurant page.** Header with logo, name, address and distance. A status banner whenever
`canOrder` is false, with a localized message per `cannotOrderReason` and `nextOpensAt` when
closed. The group selector scrolls to its group. Products show name, description, price and image.
When `canOrder` is false the page is still readable, and add buttons are disabled.

**Item sheet.** Required groups are marked, the add button stays disabled until they are all
satisfied, and each group shows its limits. Quantity stepper from 1. The button shows the estimated
total.

**Add to cart.** On success the sheet closes and a cart bar appears at the bottom with the line
count and total, opening the cart screen in part 2. On an API reason code the sheet stays open and
shows the localized message. All reason codes come from `docs/superpowers/specs/2026-09-25-cart-design.md`.

**States.** Shimmer while loading, error with retry (`ErrorRetryView`), and an empty-menu message.
All strings go through `app_en.arb` and `app_fr.arb`.

## Testing

In order of importance:
1. `ItemSelection` rules and estimated total (pure Dart).
2. Repository and DTO parsing against sample JSON, including null and missing fields.
3. Restaurant screen states: loading, error, closed with each reason code, open.
4. Item sheet: add button gating, limits, payload sent to the cart repository.
5. Per-platform widget tests for every new adaptive primitive and both sheet containers.

## Decisions taken while building

1. **Switching restaurants.** Resolved from the cart API: adding from another location returns 409
   `CONFLICT`. The app asks the customer to confirm, then clears the cart and repeats the add.
2. **Delivery fee and estimated time on the header.** Shown only at checkout (part 3), where the
   quote computes them.
3. **Special instructions.** Not built; `AddCartItemRequest` has no such field.
4. **A restaurant that cannot take orders is still opened** from its card, dimmed, so the customer
   sees the reason. Its products cannot be added.
5. **A 422 on add** carries only an English sentence, no reason code. The app shows a fixed
   localized message instead of the backend text.
6. **The cart bar is informational** in this part; it opens the cart screen once part 2 exists.
