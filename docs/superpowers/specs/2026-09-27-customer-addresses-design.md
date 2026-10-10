# Customer App — Saved Addresses (Sub-project 1 of the Customer Ordering Flow) — Design

Status: **Design phase.**

This is sub-project 1 of 5 in the Customer app ordering work (decomposed 2026-09-27 because
`docs/USER.md` covers the whole app in one document, far too large for one spec):

1. **Saved addresses** (this document)
2. Discovery / Home (proximity restaurant list, restaurant detail + menu)
3. Cart
4. Checkout + payment
5. Order confirmation, tracking, history

Each sub-project gets its own spec → plan → implementation cycle. This one also lays the
networking foundation (`ApiClient` verbs, auth interceptor) every later sub-project depends on,
since it is the first `apps/user` feature to make an authenticated session call.

Covers `docs/USER.md` §5 (Location and Address Management). On completion, flip §5's row in that
document's Implementation Status table to Implemented.

## Goal

A signed-in customer can manage their saved delivery addresses from the Flutter customer app
(`apps/user`) — list, add, edit, delete, set a default — against the already-implemented
`addressesgeo` backend (`docs/superpowers/specs/2026-09-25-addresses-design.md` and its
2026-09-27 addendum). This sub-project also establishes the client-side "selected delivery
address" concept later sub-projects (Discovery, Checkout) will read.

Success criteria:
- Every screen matches the backend's actual field set and validation rules — no client field the
  backend doesn't have, no client validation looser than the server's.
- The four-tab bottom nav, restaurant discovery, cart and checkout are explicitly **out of scope**
  here; this ships as reachable from a temporary Profile/menu entry point.
- Every screen has loading, empty, and error states — no screen ships bare.
- French is the primary language (template ARB); English is complete alongside it.

## Non-goals

The four-tab navigation shell (sub-project 2's concern), the Home screen's "Livrer à" banner and
its address-selector bottom sheet (sub-project 2 wires these to the state this sub-project
produces), restaurant discovery, cart, checkout, the shared `amansi_core` package (deferred — see
Architecture), server-side address search/autocomplete (the backend explicitly has none — see the
base addresses design's Non-goals), reverse-geocoding as a persisted field (used only to prefill
the free-text address fields, which the customer can edit).

## Decisions (confirmed with the Project Owner, 2026-09-27)

| # | Decision |
|---|---|
| 1 | Authenticated networking is extended **inside `apps/user` now** (new HTTP verbs on `ApiClient`, a token-attaching + refresh-on-401 interceptor), not by building the shared `amansi_core` package the blueprint (`IMPLEMENTATION_BLUEPRINT.md` §9) describes. `apps/rider`'s next phase is blocked on Delivery & Dispatch (`CLAUDE.md`), so there is no second consumer yet — building the shared package now would be speculative. Revisit when `apps/rider` starts real feature work. |
| 2 | Address creation uses **full text search/autocomplete** (Google Places API) in addition to drag-the-pin, matching the ambition of `docs/USER.md` §5.4 more closely than a pin-only v1. Called directly via `dio` against the Places API (New) REST endpoints — no new third-party Places wrapper package, consistent with the codebase's existing "call Google's APIs directly" pattern (see `web/vendor`'s `location-map-picker.tsx`). |
| 3 | Sub-project boundary: this ships the addresses screens **and** the `selectedAddressProvider`, but not the Home banner/selector UI that displays it — that UI has no screen to attach to until sub-project 2. |

## Model (client-side, mirrors the backend exactly)

`AddressDto` fields — all mirror `com.amansi.addressesgeo.interfaces.AddressResponse` exactly, same
names, same nullability:

| Field | Type | Notes |
|---|---|---|
| `id` | `String` (UUID) | |
| `label` | `String` | 1–50 chars |
| `latitude`, `longitude` | `double` | |
| `landmark` | `String` | 3–200 chars |
| `deliveryNote` | `String?` | ≤200 chars |
| `recipientName` | `String` | 1–100 chars — required |
| `recipientPhone` | `String` | E.164 — required |
| `street`, `neighborhood`, `city` | `String?` | ≤200/100/100 chars |
| `buildingDetails` | `String?` | ≤200 chars |
| `isDefault` | `bool` | |
| `createdAt`, `updatedAt` | `DateTime` | |

No client-only fields beyond a UI label picker (`Home` / `Office` / `Custom`) that maps to and from
the plain-text `label` field — the backend has no enum, "Home"/"Office" are just conventional label
text a customer might use, matching `docs/USER.md` §5.2's "Label: Home, Office, or Custom" language
without inventing a backend concept.

## Architecture

### Networking foundation (new, shared by every future authenticated feature)

`ApiClient` (`apps/user/lib/core/network/api_client.dart`) gains `get`, `put`, `delete` alongside
the existing `post`, all going through the same `_mapError` `DioException` → `ApiException`
mapping already in place.

A new `Dio` interceptor (`AuthInterceptor`, in `core/network/`) is attached to the client's
interceptor chain:

- **`onRequest`:** for any request under `/api/v1/customer/` that does not already carry an
  explicit `Authorization` header (the OTP/link-phone flows keep passing their short-lived
  verification token explicitly via the existing `bearerToken` parameter, and are left alone), read
  the stored access token from `AuthTokenStore` and attach `Authorization: Bearer <token>`. A
  request with no stored token proceeds unauthenticated (the backend rejects with 401 as today).
- **`onError`:** on a 401 from a request that went through the stored-token path, call
  `POST /api/v1/customer/auth/refresh` with the stored refresh token. On success, save the new pair
  and retry the original request once with the new access token. On failure (refresh itself
  rejected, or the retry still 401s), clear the token store and reject with a new
  `ApiException(kind: ApiErrorKind.sessionExpired)`.
- **Single-flight refresh:** concurrent 401s share one in-flight refresh `Future` (a nullable
  `Future<TokenPair>?` field on the interceptor, cleared when it completes) so N simultaneous
  requests never trigger N refresh calls.
- The verification-token flows (OTP verify, link-phone) never trigger a refresh — a 401 there is a
  real "wrong code" and must surface as today, unchanged.

`ApiErrorKind` gains `sessionExpired`. The UI layer (not built as a screen here, but wired) reacts
to it the same way the existing manual logout does: clear navigation stack, route to
`PhoneEntryScreen`, no crash, no silent retry loop.

### Feature module — `apps/user/lib/features/addresses/`

```
data/
  address_dto.dart              AddressDto, fromJson/toJson
  address_repository.dart       AddressRepository: list/get/create/update/makeDefault/delete
  place_autocomplete_service.dart   Places API (New) autocomplete + place-details, over dio
presentation/
  providers/
    address_list_provider.dart      AsyncNotifier<List<AddressDto>> wrapping the repository
    selected_address_provider.dart  Notifier<SelectedAddress?>, persisted locally
  screens/
    address_list_screen.dart
    address_form_screen.dart        one screen, used for both create and edit
  widgets/
    address_list_tile.dart
    address_label_badge.dart        Home/Office/Custom icon + text
```

`AddressRepository` takes the shared `ApiClient` (via `apiClientProvider`, already in
`network_providers.dart`) and issues plain REST calls to `/api/v1/customer/addresses` — no caching
layer beyond what `AsyncNotifier`/Riverpod already gives for free. Every write (`create`, `update`,
`makeDefault`, `delete`) invalidates `addressListProvider` so the list re-fetches, mirroring the
existing simple-invalidation pattern rather than manual cache patching.

`PlaceAutocompleteService.suggest(String query)` returns place predictions;
`.details(String placeId)` returns a resolved `(latitude, longitude, street, neighborhood, city)`
record via the Places Details endpoint, used to prefill the form's free-text fields and move the
map pin. The API
key is read from `EnvConfig` (a new `placesApiKey` field, `--dart-define`-overridable, defaulting
to the same key already embedded in the native Android/iOS Maps configuration) rather than
hard-coded a second time.

`selectedAddressProvider` persists the chosen address id (or a `useCurrentGps` marker) in
`flutter_secure_storage` under a new key, mirroring `AuthTokenStore`'s pattern. On first read with
nothing stored, it resolves to the customer's default saved address (`isDefault == true`) once the
address list loads, or `null` if the customer has no saved addresses yet. This is the interface
sub-project 2 (Home banner) and sub-project 4 (checkout) will consume; nothing in this sub-project
reads it back into a screen beyond the "deliver here" action that writes it.

## Screens

**`AddressListScreen`** — the list from `addressListProvider`, backend ordering preserved
(default first, then most-recently-updated, then id — no client resort). Each row
(`AddressListTile`) shows the label badge, a one-line summary (`recipientName` — `landmark`), a
default badge when applicable, and a trailing menu (`Edit`, `Make default` when not already
default, `Delete`, `Deliver here`). Empty state: "No saved addresses yet" + a prominent "Add
address" button. Loading: `ShimmerListView` (already in the design system). Error: same
network/server error convention as the auth screens (banner + retry). A conflict on create (409,
the 10-address limit) surfaces as a clear message, not a generic error.

**`AddressFormScreen`** — one screen for both create and edit, single scrollable layout (map at
top, form fields below), per Decision area covered earlier — no multi-step wizard for v1:

1. Map with a draggable pin (`google_maps_flutter`, already a dependency) defaulting to the
   customer's last-known GPS location (with permission) or Bamako center as a fallback, plus a
   search field wired to `PlaceAutocompleteService`. Selecting a suggestion or dragging the pin
   reverse-geocodes into the street/neighborhood/city fields below (still freely editable
   afterward — the pin, not the text, is the source of truth for delivery, per the base addresses
   design).
2. Recipient name, recipient phone (`PhoneNumberField`, already in the design system, reused from
   the auth flows).
3. Label — a segmented control (`Home` / `Office` / `Custom`); `Custom` reveals a text field.
4. Street, neighborhood, city, building details, delivery note — free text, all optional except
   what the backend requires.
5. Save button — disabled until the client-side mirror of the backend's own validation passes
   (label 1–50, landmark 3–200, recipient name 1–100, recipient phone a valid E.164 number, the
   optional fields within their max lengths). A 400 from the server (should the two ever disagree)
   still surfaces via the existing `ApiErrorKind.validation` + field errors, unchanged from the
   existing error-mapping convention — the client check is instant feedback, never the authority.
6. On successful save from the create flow, offer "Set as active delivery address" (per
   `docs/USER.md` §5.4 step 7) — accepting writes `selectedAddressProvider` immediately.

Deletion goes through the existing `showAmansiConfirmationDialog` (already used for logout), no new
dialog widget needed.

## Location permissions (§5.5)

The map step handles, distinctly:
- **Not requested** — a compact prompt explaining why location helps ("so we can find you faster"),
  never requested silently on screen entry.
- **Granted** — center the map on the current position.
- **Denied** (soft) — fall back to Bamako center or the customer's most recent selected address;
  the map and manual pin placement remain fully usable.
- **Permanently denied** — same fallback, plus a "open settings" affordance instead of re-prompting
  (re-prompting a permanently-denied permission is a no-op on both platforms).
- **GPS disabled** (location services off at the OS level, distinct from app permission) — same
  fallback with a message explaining GPS is off, not that permission was refused.
- **Location unavailable** (a transient failure resolving position) — same fallback, retry
  affordance.

None of these ever block saving a manually-placed pin, per §5.5's explicit requirement.

## Error handling

- **Network/offline:** existing `ApiErrorKind.network` → same offline banner/retry convention the
  auth screens already use.
- **Session expired:** the interceptor's refresh-and-retry; on final failure, clear navigation and
  route to `PhoneEntryScreen`, same target the manual logout button already uses.
- **Validation (400):** inline field errors from `ApiException.fieldErrors`, same mapping the auth
  screens already do for their own 400s.
- **Conflict (409, 10-address limit):** a specific message, not the generic error banner.
- **Not found (404, editing/deleting a since-deleted address):** treat as if the row disappeared —
  refresh the list, no crash.

## Testing

In order of importance:

1. **Interceptor.** Attaches the stored token to a customer request; leaves an explicit
   `bearerToken` request untouched; refreshes once on 401 and retries with the new token;
   concurrent 401s trigger exactly one refresh call; a failed refresh clears the token store and
   surfaces `sessionExpired` without retrying forever.
2. **Repository.** Every method's JSON mapping (`AddressDto.fromJson`/request bodies) and error
   propagation (a fake `Dio`/`ApiClient`, no real HTTP).
3. **`selectedAddressProvider`.** Defaults to the default address once the list loads; resolves to
   `null` with no saved addresses; persists across a simulated app restart (fake secure storage);
   updates immediately on an explicit "deliver here" action.
4. **`AddressListScreen`.** Empty, loading, populated, error, and conflict states; each row action
   (edit navigates with the right address, delete confirms then calls the repository, make-default
   calls the repository and the list re-sorts, deliver-here updates the selected-address provider).
5. **`AddressFormScreen`.** Client-side validation boundaries mirroring the domain tests already in
   `AddressTests.java` (same limits, so the two never drift); successful create/edit; server-side
   validation and conflict surfaced correctly; the map/search interaction is tested at the
   `PlaceAutocompleteService`/provider level, not by driving the real Google Maps widget (matches
   how `web/vendor`'s equivalent picker is tested — logic, not the third-party map surface).
6. **Location permission states.** Each of the six states in §5.5 renders its distinct affordance,
   using `geolocator`'s testable permission API, not the real OS permission dialog.

No test exercises the real backend or real Google APIs — all fakes, consistent with every existing
`apps/user` test.

## Documentation updates that ship with this work

- `docs/USER.md`: flip §5's Implementation Status row to Implemented once this ships.
- No backend documents change — this sub-project only consumes existing, already-documented APIs.

## Risks and assumptions

- **Assumption:** the Google Cloud project behind the existing Maps API key also has the Places API
  (New) enabled. If not, enabling it is a console change, not a code change — flagged here so it
  isn't discovered mid-implementation.
- **Assumption:** `flutter_secure_storage` (already a dependency, used by `AuthTokenStore`) is an
  acceptable store for the selected-address marker; it is not sensitive data, but reusing the
  existing secure-storage dependency avoids adding `shared_preferences` for a single small value.
- **Risk:** this is the app's first authenticated session call — if the interceptor's refresh logic
  has a bug, every future feature inherits it. This is exactly why its test list (above) is the
  most detailed of this sub-project's testing section.
- **Risk:** Places Autocomplete billing is usage-based; no request-volume guardrail (debouncing
  aside) is specced here beyond the existing UX debounce pattern used by `web/vendor`'s picker.
