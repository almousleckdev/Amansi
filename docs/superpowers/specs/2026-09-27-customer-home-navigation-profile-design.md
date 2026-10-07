# Customer App — Home, Navigation Shell, and Profile Suite Design

**Spec status:** Draft, pending Project Owner review.

**Depends on:** `docs/USER.md` (product/UI spec, source of truth for scope), `CLAUDE.md` (engineering
principles, platform-adaptive rule, multi-tenancy rules), the already-implemented
`customeridentity`, `platformadmin` (Category taxonomy), and `storefront` backend modules.

**Supersedes for this scope:** the placeholder `HomeScreen` at
`apps/user/lib/features/home/presentation/screens/home_screen.dart`, and the temporary
Home-app-bar entry point into Saved Addresses.

**Explicitly out of scope (deferred to a dedicated future brainstorm):** Cart, Checkout, payment,
order placement, order status/tracking, order history, reorder — these touch real money and order
state and get their own careful design pass, not a corner of this one. Also out of scope: Favorites
(`wishlist`), Chat (`chat`), Reviews/Ratings (`reviews`) — their backend modules are
domain-design-only; nothing in this spec builds screens against them.

---

## 1. Goal

Replace the single placeholder Home screen with the customer app's real first experience: a
four-tab navigation shell (Home / Explore / Orders / Profile per `USER.md` §3), a real Home screen
backed by the already-implemented storefront and category APIs, a real Explore tab (category
browsing), and a real Profile suite (Profile home, My Account, Settings, Privacy), with Saved
Addresses moved from its temporary Home entry point into Profile where it belongs. The visual
language follows a curated set of reference mockups (`apps/ui-design/user/`), restyled to the
Amansi brand and cut down to only what the backend can actually back today.

## 2. Design references used

Read as layout/structure inspiration only, never copied verbatim (`CLAUDE.md`: "Mobbin MCP ...
inspiration only, never a direct copy" — the same rule applies to any curated reference set):

- `apps/ui-design/user/homescreen/image0-3.png` — Home header/search/category/restaurant-list
  layout.
- `apps/ui-design/user/Browseallcategories/image0-2.png` — full category browsing layout.
- `apps/ui-design/user/profile/image0-1.png`, `profile/account/image0-2.png`,
  `profile/settings/image0-2.png`, `profile/privacy/image0-2.png` — Profile suite layout.
- `apps/ui-design/user/location/image0-2.png` — address add/edit layout.

## 3. Governing constraint: platform-adaptive "Liquid Glass"

There is no public Flutter API for Apple's iOS 26 Liquid Glass material. The bottom navigation bar
approximates the look — `BackdropFilter` blur, translucent brand-tinted surface, a subtle
specular top-edge highlight — as a new shared `AmansiGlassNavBar` in `packages/design_system`:

- **iOS:** Cupertino-shaped tab bar with the glass treatment.
- **Android:** Material 3's own elevated `NavigationBar`, with the same blur/translucency applied
  where the platform supports it.

Both render through their own platform's real navigation widget (never a custom-painted bar
forced onto both), satisfying `CLAUDE.md`'s "showing the wrong platform's UI conventions on
either OS is a defect, not a style choice."

## 4. Navigation shell

New `AppShell` widget (`apps/user/lib/app/app_shell.dart`) hosts four tabs via `AmansiGlassNavBar`:

1. **Home** — real, see §5.
2. **Explore** — real, see §6 (browse-all-categories; not a placeholder).
3. **Orders** — placeholder screen ("coming soon"). No backend can ever produce a real order yet
   (no Cart/Checkout UI exists), so there is nothing real to show.
4. **Profile** — real, see §7.

`apps/user/lib/app/app.dart` routes here post-authentication instead of directly to `HomeScreen`.

## 5. Home screen

File: rebuilt `apps/user/lib/features/home/presentation/screens/home_screen.dart`.

- **AppBar**, background `AmansiColors.primary` (`#1B3B36`): left = location-pin icon + active
  delivery address text, reusing the existing `selectedAddressProvider` (tapping opens the
  existing address list/selector); right = a message/notification icon, visual only —
  `notifications` module is Blocked, so non-interactive, no fabricated badge count.
- **Search bar** directly below the AppBar, matching the reference's placement. Visual shell only
  — `Explore`/search backend for restaurant/dish search is Blocked. Tapping shows a lightweight
  "coming soon" affordance rather than pretending to search.
- **Category grid** — real names from `GET /api/v1/categories?kind=CUISINE`. That endpoint returns
  `id/kind/name/displayOrder/status` only, no icon field, so a local `Map<String, IconData>`
  name→icon lookup (case-insensitive, with a sensible default icon for any unmapped name) supplies
  the visual per §7.3 of `USER.md`. Tapping a category does not filter — `GET
  /storefront/locations` has no category parameter — so tapping shows the same "coming soon"
  affordance as search, never a silently-broken filter.
- **"Nearby restaurants" section** — real data via `GET /api/v1/customer/storefront/locations`
  (proximity-sorted, paginated). Card content is limited to what `StorefrontLocationResponse`
  actually returns: `business.logoUrl`, `business.displayName`, `distanceMeters` (rendered in km),
  `availability`/`nextOpensAt` (open/closed + "opens at" when closed), and a visually disabled
  card state when `canOrder` is false (with `cannotOrderReason` as a tooltip/subtitle if present).
  No ratings, delivery fee, delivery time estimate, price, or promotion badges — none of those
  fields exist on this endpoint.
- **Loading:** shimmer versions of the address bar, search bar, category grid, and restaurant list
  while each loads, using the existing `ShimmerListView`/`ShimmerBox`/`ShimmerLine` primitives from
  `packages/design_system`.
- **Background:** white (`AmansiColors.surface`).

## 6. Explore tab — browse all categories

File: new `apps/user/lib/features/explore/presentation/screens/explore_screen.dart`.

- AppBar with back-style layout matching the reference (`AmansiBackButton` where a prior screen
  exists; the tab itself has no back arrow since it's a root tab).
- Search bar, visual-only, same treatment and same reasoning as Home's.
- One flat grid of all active `CUISINE` categories from `GET /api/v1/categories?kind=CUISINE`,
  same name→icon lookup as Home. The reference's thematic marketing sections ("Discount helper",
  "Meal-time", "Quality picks", "Featured recommendations") do not exist in our data model — there
  is no `CategoryKind` or metadata that supports them — so they are not built. One flat grid,
  matching the reference's own bottom "Food Collection" section, is the honest equivalent.
- Tapping a category: same "coming soon" affordance as Home (no filtering support yet).

## 7. Profile suite

### 7.1 Profile home

File: new `apps/user/lib/features/profile/presentation/screens/profile_screen.dart`.

- Header: phone number (masked or full — match whatever `AddressListScreen`'s existing patterns
  use for display), no avatar (no backend field), no username (no backend field).
- "My Features" grid, styled like the reference's icon-tile grid, containing only:
  - **My Addresses** → opens the existing `AddressListScreen` (moved here from Home's temporary
    app-bar icon, which is removed).
  - **Language** → French (default)/English toggle, see §7.4.
- Everything else in the reference's grids (My Assets/wallet, My Favorites, footprint, reviews,
  invoices, corporate dining, tableware, help/support, waste sorting, growth/marketing tiles) is
  omitted entirely — not shown disabled — because no backend exists behind any of it.

### 7.2 My Account

File: new `apps/user/lib/features/profile/presentation/screens/my_account_screen.dart`.

**Update (2026-09-27):** the backend now supports self-service name/email/avatar and account
deletion — delivered in `customeridentity` (migration V44, `CustomerProfileService`,
`CustomerProfileController`). This section is no longer scoped to the read-only version below;
the client screen is built against the real endpoints:

- **Avatar** — tap to pick an image, uploads via `POST /api/v1/customer/account/avatar`
  (JPG/PNG/WebP only, mirrors `BusinessProfileController`'s logo upload exactly).
- **Name** — editable text field, `PUT /api/v1/customer/account/profile`.
- **Email** — editable text field, same endpoint. **Ruling:** email is a plain profile field, not
  a login credential — unverified, no uniqueness constraint, same trust level as "name." Email
  verification/uniqueness is a separate, bigger decision if wanted later.
- **Phone number** — still view-only (masked, matching the reference's `183****9957` style).
  There is no phone-change flow; changing it would require re-verification that doesn't exist as
  a customer-facing flow.
- **Account Password** — real, opens the existing `SetPasswordScreen`.
- **Delete Account** — real, `POST /api/v1/customer/account/delete`. Client shows a destructive
  confirmation (`showAmansiConfirmationDialog`) before calling it, then clears the session and
  returns to the phone-entry screen (mirrors `AddressListScreen._logInAgain`'s post-session-clear
  navigation pattern). This is self-service and distinct from the admin-initiated delete path
  (`CustomerAdminController./{customerId}/delete`) — same domain method
  (`CustomerAccount.delete`), different caller and a fixed system reason server-side.
- **Log out** — moved here from `HomeScreen`'s temporary logout action.

### 7.3 Settings

File: new `apps/user/lib/features/profile/presentation/screens/settings_screen.dart`.

- **Clear cache** — real, local (whatever the app's actual local cache is — image cache /
  shared-preferences — computed and cleared for real, not a fake number).
- **About Amansi** — app version (from `package_info_plus`, already a dependency) + link to
  Privacy Policy (see §7.4).
- No elder/senior mode, no network diagnostics, no ad/content-personalization toggles, no
  data-download, no third-party-data-sharing management — none of these have any Amansi system
  behind them (they are Meituan-specific regulatory/ad-tech features).

### 7.4 Privacy

File: new `apps/user/lib/features/profile/presentation/screens/privacy_screen.dart`.

- A single **Privacy Policy** row opening a static legal document (in-app webview or bundled
  document — match whatever pattern `AmansiDocument`/`amansi_document.dart` in
  `packages/design_system` already provides).
- No personalized-content/ad toggles, no personal-data download, no rider recording-protection
  explainer, no minor-protection section — no backend or policy exists behind any of these.

### 7.5 Language

Lives as a row under Profile home (§7.1), not a separate full screen unless the picker needs one.
French (default) / English, per `USER.md` §18.2. If `apps/user` has no locale-switch-with-
persistence mechanism yet, this task adds one (a `SharedPreferences`-backed locale provider), since
`USER.md` requires the preference to persist.

## 8. Addresses — visual restyle only

Files: `apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart`,
`address_list_screen.dart`, `apps/user/lib/features/addresses/presentation/widgets/
address_map_picker.dart`.

This is a restyle, not a rebuild — the reference's add/edit-address flow
(`apps/ui-design/user/location/image0-2.png`) is structurally the same as what already exists: map
+ pin at top, a bottom sheet/inline form below with a detail field, label chips, recipient
name/phone, save button.

- Label selection changes from the current `SegmentedButton` to chip-style buttons matching the
  reference's `家`/`公司`/`学校`/`父母家` (Home/Office/School/Parents') visual style — kept to the
  existing `AddressLabel` enum's `home`/`office`/`custom` values; no new label values are added
  since the backend's address label field doesn't support more than free-text custom labels today.
- The reference's gender radio (Mr/Ms) next to the recipient name is **not** carried over — it has
  no field on `AddressDto` or the backend, and `USER.md` never asks for it. Not built.
- No country-code dropdown next to the phone field — the app is Mali-only per `CLAUDE.md`
  ("Mali-first"), and the existing fixed `maliCountryCode` prefix stays as-is.
- All other restyling (spacing, corner radius, section grouping) follows the reference's visual
  language, using only the existing `AmansiTextField`/`AmansiButton`/`AmansiBackButton` shared
  components — no new input or button widgets.

## 9. New shared design-system components

Per `USER.md` §2.2's own list of shared components to build/reuse:

- `packages/design_system/lib/src/adaptive/amansi_glass_nav_bar.dart` — §3.
- `packages/design_system/lib/src/cards/amansi_category_tile.dart` — used by Home and Explore.
- `packages/design_system/lib/src/cards/amansi_restaurant_card.dart` — used by Home.

## 10. File structure summary

```
packages/design_system/lib/src/adaptive/amansi_glass_nav_bar.dart      (new)
packages/design_system/lib/src/cards/amansi_category_tile.dart          (new)
packages/design_system/lib/src/cards/amansi_restaurant_card.dart        (new)

apps/user/lib/app/app_shell.dart                                        (new)
apps/user/lib/app/app.dart                                              (modified: route to AppShell)

apps/user/lib/features/home/presentation/screens/home_screen.dart       (rebuilt)
apps/user/lib/features/home/data/storefront_repository.dart             (new)
apps/user/lib/features/home/data/category_repository.dart               (new)
apps/user/lib/features/home/presentation/providers/...                  (new)

apps/user/lib/features/explore/presentation/screens/explore_screen.dart (new)

apps/user/lib/features/orders/presentation/screens/orders_screen.dart   (new, placeholder)

apps/user/lib/features/profile/presentation/screens/profile_screen.dart     (new)
apps/user/lib/features/profile/presentation/screens/my_account_screen.dart  (new)
apps/user/lib/features/profile/presentation/screens/settings_screen.dart    (new)
apps/user/lib/features/profile/presentation/screens/privacy_screen.dart     (new)
apps/user/lib/features/profile/data/locale_provider.dart                    (new, if needed)

apps/user/lib/features/addresses/presentation/screens/address_form_screen.dart   (restyled)
apps/user/lib/features/addresses/presentation/screens/address_list_screen.dart   (restyled)
apps/user/lib/features/addresses/presentation/widgets/address_map_picker.dart    (restyled)
```

## 11. Open questions (not assumed, tracked explicitly per `CLAUDE.md`)

1. ~~Self-service account deletion~~ — resolved 2026-09-27: implemented (§7.2). Backend delivered
   in `customeridentity`; client screen still to build.
2. **Cart/Checkout/Ordering** — deliberately deferred to its own dedicated brainstorm (§0), given
   it involves real payment and order-state logic.
3. **Favorites, Chat, Reviews** — cannot be designed into working screens until their backend
   bounded contexts exist and are signed off per `CLAUDE.md`'s bounded-context rule.
