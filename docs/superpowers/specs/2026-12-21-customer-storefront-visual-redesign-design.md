# Customer App: Product Detail and Menu Grid — Visual Redesign Design

Status: **Approved by the Project Owner (2026-12-21)**, including the merge rule in decision 2
below. Implemented on branch `feat/customer-storefront-visual-redesign`; two open items surfaced
by the final review remain for the Project Owner before merge — see `REVIEW.md`-style findings in
the plan's ledger: (1) `dish_picker_sheet.dart` (booking) already constructs `ItemSheetBody`
directly, so this redesign changes its appearance too, which this spec did not call out as in
scope; (2) a merged group that is not literally "size" (e.g. a required "Sauce" or "Cuisson" choice
with ≤4 options) loses its name and required cue entirely in the merged bar, which may read as
unlabeled/confusing — the segmented control itself still works correctly.

This redesigns two already-built, already-working screens in `apps/user`'s restaurant feature
(shipped under `2026-10-03-customer-restaurant-menu-design.md`): the item sheet (product detail)
and the menu list. It changes visual presentation and one layout structure only; it does not
change the API contract, the cart flow, or option-selection rules from that spec.

## Intent and why

The Project Owner wants the look of these two screens brought closer to a reference (a
single-restaurant pizza-app concept: full-bleed product photo with a floating back/favorite pair,
a merged size-and-quantity control, vendor/rating badges, a related-items row; a two-column
image-forward menu grid) — adapted to Naddina's own brand, and built so it works for any vendor,
any product category, at platform scale, not just one restaurant's pizza menu.

## Goals

- Restyle `ItemSheetBody` (the product detail sheet) to match the reference's composition:
  full-bleed hero carousel with floating controls, a merged size/quantity bar, vendor and rating
  badges, a "more from this vendor" row.
- Replace `MenuProductTile`'s compact list row with an image-forward two-column grid card.
- Add an opt-in "peek" mode to the shared `AmansiImageGallery` (next/previous image slivers
  visible at the edges while swiping), since the reference's hero carousel shows this and nothing
  in the design system does yet.
- Use only existing Amansi tokens (`AmansiColors`, `AmansiSpacing`, existing button radius) — no
  new colors, no coral/peach gradient from the reference.
- Keep every element driven by real data already in `MenuProductDto`/`StorefrontLocationDto`.
  Nothing invented to look fuller than the data actually is.

## Non-goals / anti-goals

- No new backend endpoint, no new field on any DTO, no change to `ItemSelection` validation rules
  or the cart API contract.
- No per-product rating or per-product discount/original-price display — no such data exists
  (reviews are restaurant-level; `MenuProductDto` has no "original price"). Faking either is an
  anti-goal.
- No per-dish favorite/wishlist. Wishlist today is restaurant-level only (`docs/DOMAIN_MODEL.md`
  §22); adding a per-dish version is a new bounded-context-adjacent feature needing its own spec
  and Project Owner sign-off, not a side effect of a visual pass.
- No delivery-time estimate badge. The original menu spec explicitly deferred ETA to checkout,
  where the delivery quote computes it (`2026-10-03-...-design.md`, decision 2); there is still no
  ETA field on `StorefrontLocationDto` today. A fabricated "15–20 min" would violate the project's
  no-fake-data rule.
- Does not change the item sheet's presentation container (`showAmansiModalSheet` already renders
  Cupertino on iOS and Material on Android) — stays a sheet, not a full page.
- Does not touch `RestaurantScreen`, `RestaurantHeader`, `RestaurantHero`, booking, reviews, or any
  other feature outside these two widgets and the shared gallery.

## Approaches considered

1. **Full-screen product detail page** (matches the reference's literal back-chevron navigation).
   Rejected: requires new routing/navigation state, a bigger change than a visual pass, and the
   existing bottom-sheet pattern already works well; nothing the Project Owner said asked to change
   navigation structure.
2. **Keep `MenuProductTile` as a list row, only restyle colors.** Rejected: the dominant,
   recognizable trait of the reference is the image-forward 2-column grid; a restyled list row
   would not read as "the design," which is what was asked for.
3. **Chosen: restyle in place, keep the sheet, switch the grid.** Keep the existing bottom-sheet
   item detail and existing navigation; restyle its internals to match the reference's visual
   language; change only `MenuProductTile`'s layout from list row to grid card. Smallest change
   that actually delivers the requested look.

This was validated interactively with an HTML mockup (`/tmp` scratch file, not committed) built
against real `AmansiColors` values, iterated twice against reference screenshots until the Project
Owner confirmed the direction. See "Decisions settled during the mockup" below for what changed
and why.

## Decisions settled during the mockup

1. **Hero carousel gets a peek effect.** `AmansiImageGallery` adds an optional peek mode (e.g. a
   `peekWidth` or reduced `viewportFraction` parameter, default unchanged) so its one other caller
   (`review_photo_strip.dart`) is unaffected. `ItemSheetHeroGallery` opts in.
2. **Size selector and quantity stepper merge into one pill-shaped bar — under a stated rule, since
   `OptionGroupDto` carries no "this is the size group" marker and a real vendor's option groups
   vary widely (zero groups, one multi-select group, several groups at once).** Proposed rule,
   **confirmed by the Project Owner (2026-12-21)**: the bar merges quantity with the *first* option group
   only when that group is `required`, single-choice (`maxSelections == 1`), and has no more than 4
   options — the shape a size/variant choice actually takes. Any other group on the product
   (a second group, a multi-select group, a single-choice group with many options) keeps rendering
   exactly as today, via the existing `OptionGroupCard` list, placed below the merged bar. A
   product with no eligible group still gets the merged bar, just quantity alone, styled the same.
   **Correction found while planning:** the merged group is still a required single-choice option
   group — the same thing `AmansiSelectionTile` renders today as `CupertinoListTile`/`RadioListTile`
   per the original menu spec's platform-adaptive table, and `restaurant_screen_test.dart` already
   asserts `CupertinoListTile`/`ListTile` findsWidgets for exactly this product on each platform. A
   neutral, non-adaptive pill row would silently violate the project's own "no exceptions" rule.
   Corrected: the segmented part of the bar is `CupertinoSlidingSegmentedControl<String>` on iOS and
   `SegmentedButton<String>` on Android (the existing codebase already uses the Cupertino one
   elsewhere, for the restaurant tab selector) — one segment per option, each segment showing the
   option's name and, when its price delta is non-zero, a small caption under it (reusing the same
   `priceDeltaLabel` string already shown by `OptionGroupCard` today, so that information is not
   lost). The quantity side keeps reusing `AmansiQuantityStepper(compact: true)`, already adaptive.
3. **Vendor + rating badge row**, real data only: business display name (already on
   `StorefrontLocationDto.businessDisplayName`), and a star-rating pill only when
   `location.rating` is non-null (hidden otherwise, never shown as "no rating" or a fake number).
   No ETA badge (see non-goals).
4. **"More from this vendor" row** replaces "You might also like": other products already present
   in the already-fetched menu response for the same location, excluding the current product,
   image + name + price only, capped at a small count (proposed 6), horizontal scroll. No
   per-product rating.
5. **No favorite heart.** Dropped — no per-dish wishlist exists; a non-functional heart would be a
   half-finished feature, which the project's engineering principles rule out.
6. **Category icon strip dropped.** On a single-product detail view, a category switcher (Food /
   Snack / Drinks / Fruits) has no clear destination — tapping it would have to leave the dish
   entirely. This was flagged as an open question during the mockup and not objected to; this is
   my call, reversible if the Project Owner wants it back.
7. **Menu grid is a new widget, not a mutated `MenuProductTile`.** `MenuProductTile` is reused as-is
   by `apps/user/lib/features/booking/presentation/widgets/dish_picker_sheet.dart`, rendered in a
   plain `ListView` for picking a dish at booking time — unrelated to this redesign and explicitly
   out of scope. Turning `MenuProductTile` itself into a grid card would silently break that list.
   Corrected approach: add a new `MenuProductGridCard` widget for the storefront menu; leave
   `MenuProductTile` and the booking dish picker completely untouched.
8. **"More from this vendor" row is non-interactive for this pass** — image, name, price only, no
   tap target. There is no existing pattern anywhere in `apps/user` for opening a second product
   detail sheet from inside one already open, and wiring that (stack another sheet? replace the
   current one? pop then reopen?) is its own small interaction decision, not needed to deliver the
   requested look. My call, easy to add later as a separate, smaller change.

## Architecture / files touched

| File | Change |
|---|---|
| `packages/design_system/.../amansi_image_gallery.dart` | Add opt-in peek mode |
| `apps/user/.../item_sheet_hero_gallery.dart` | Opt into peek mode; restyle floating close button position |
| `apps/user/.../item_sheet_body.dart` | New layout: merged size/quantity bar, badge row, "more from this vendor" row |
| New: `apps/user/.../item_size_quantity_bar.dart` | The merged pill composite (one responsibility, own file per project convention) |
| New: `apps/user/.../more_from_vendor_row.dart` | The related-items row |
| New: `apps/user/.../menu_product_grid_card.dart` | The grid-card layout for the storefront menu only |
| `apps/user/.../menu_section.dart` / `menu_section_block.dart` | Lay out `MenuProductGridCard` in a 2-column grid instead of `MenuProductTile` in a list |
| `apps/user/.../menu_product_tile.dart` | **Unchanged** — stays as-is for `dish_picker_sheet.dart` |
| Existing tests for all of the above | Updated, not weakened; `menu_product_tile_test.dart` and booking's dish-picker tests stay green untouched |

Each new widget stays one type per file per the project's non-negotiable rule. No change to
`MenuProductDto`, `OptionGroupDto`, `ItemSelection`, `CartRepository`, or any backend code.

## Platform-adaptive UI

The merged bar's segmented control is a genuine adaptive primitive (see the correction above):
`CupertinoSlidingSegmentedControl` on iOS, `SegmentedButton` on Android, each with its own widget
test asserting the right type is present and the other platform's is absent, the same way
`amansi_button_test.dart` and `restaurant_screen_test.dart`'s existing per-platform tests do. The
badge row, grid card and related-items row are not OS-chrome controls (no navigation, no system
dialog, no native list) and stay visually identical on both platforms via the existing shared
theme. The item sheet's modal container (`showAmansiModalSheet`) is unchanged.

## Testing

1. `AmansiImageGallery` peek mode: widget test asserting neighbor slivers render only when the
   option is enabled, and that `review_photo_strip.dart`'s existing tests still pass unmodified.
2. `ItemSizeQuantityBar`: unit/widget tests for selection state and increment/decrement, replacing
   the equivalent assertions currently split across `OptionGroupCard`/`AmansiQuantityStepper`
   widget tests for this screen.
3. `ItemSheetBody`: updated widget tests for the new layout, including the rating badge hidden
   when `location.rating` is null and the related-items row excluding the current product.
4. `MenuProductGridCard`: new widget test (image, name, description, price, add button,
   opacity-disabled state) — `menu_product_tile_test.dart` is untouched and keeps passing as-is.
5. `menu_section`/`menu_section_block`: updated to assert a 2-column grid of `MenuProductGridCard`
   renders instead of a list of `MenuProductTile`; booking's `dish_picker_sheet.dart` and its tests
   are unaffected since it never used these two files.
6. No change to `ItemSelection` tests, cart payload tests, or any backend test — none of that
   logic changes.

## What's left to the builder

- Exact peek width/fraction for the carousel (tune against the mockup, no hard number mandated).
- Whether "more from this vendor" caps at 6 or a different small number — pick one and keep it
  consistent with any similar row elsewhere in the app, if one already sets a precedent.
- Exact grid card image aspect ratio and corner radius — follow the mockup, adjust for real photos
  (which are rectangular, not circular test shapes).
