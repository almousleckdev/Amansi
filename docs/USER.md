# Amansi Customer App — Product & UI/UX Specification

**Project:** Amansi
**Platform:** Flutter + Riverpod
**Market:** Mali, starting with Bamako
**Languages:** French (default), English
**Primary color:** `#1B3B36`
**Design reference:** Meituan, GrabFood — inspiration only, never a direct copy.

---

## Implementation Status

This table is the durable build tracker for this spec: a section flips to **Implemented** only
after the corresponding `apps/user` code has actually shipped (merged, not just designed), the
same discipline `CLAUDE.md`'s "Current Phase" table applies to the backend modules. Nothing here
is marked done ahead of the code. **Blocked** means the backend module it needs is still
domain-design-only (per `CLAUDE.md`) — that section cannot be built yet, not "not started yet."

| # | Section | Status | Notes |
|---|---|---|---|
| 1 | Product Vision | — | Vision statement, not a build item |
| 2 | Design System | 🚧 Partial | `packages/design_system` has tokens, adaptive buttons/dialogs/action sheets, form fields, shimmer states. Restaurant/food cards, category icons, rating/coupon badges, bottom nav, favorite buttons, quantity selectors not built |
| 3 | Application Navigation | ⏳ Not started | Only a single placeholder Home screen exists; no four-tab bottom nav yet |
| 4 | Authentication | ✅ Implemented | Phone+OTP, Google Sign-In, Apple Sign-In, password login and set all shipped |
| 5 | Location and Address Management | ✅ Implemented | List/create/edit/delete/default and the selected-address provider ship in `apps/user`; the Home banner UI itself is sub-project 2's job (§7) |
| 6 | Nearby Restaurant Discovery | 🚧 Partial backend | Backend does proximity sort + one platform delivery radius only; no progressive radius expansion or ranking algorithm exists |
| 7 | Home Screen | ⏳ Not started | Category grid is backend-ready (`/api/v1/categories`) but the storefront endpoint doesn't filter by category yet; promotions/favorites/recently-ordered/reviews sections are Blocked |
| 8 | Search and Explore | 🚫 Blocked | No backend search/filter/sort endpoint |
| 9 | Restaurant Details Page | 🚧 Partial | Cover image, floating info card (name, status, address, rating, distance), tabs Menu, Avis, Infos and Réserver, category chips and product cards ship in `apps/user`. Delivery time, minimum order, delivery fee and the cuisine line are not shown: no rule or data defines them yet (`docs/PRODUCT_REQUIREMENTS.md` question 31). Share and favourite buttons wait for the wishlist module |
| 10 | Food Item Details and Customization | 🚧 Partial | Item sheet with required and maximum option rules, quantity and a live estimated total ships; special instructions are not supported by the cart API |
| 11 | Favorites and Wishlist | 🚫 Blocked | `wishlist` module is domain-design-only |
| 12 | Cart | ⏳ Not started | Backend-ready (`cartordering` Cart) |
| 13 | Checkout | ⏳ Not started | Backend-ready (checkout/quote, place, Stripe payment). §13.4 lists Orange Money/Moov Money as the payment methods — the confirmed current decision (`PRODUCT_REQUIREMENTS.md`) is **Stripe Test Mode now**; Orange/Moov are later adapters behind the same port |
| 14 | Order Confirmation and Tracking | 🚧 Partial | Live tracking ships: moving rider on the road route, arrival window, delivery code, items, edit delivery details, speed up, call the restaurant, message the rider, cancel until pickup (full refund). In-app chat is not built |
| 15 | Order History and Reordering | ✅ Implemented | Order history, order again with price and availability revalidation, the to-review tab and the refunds tab |
| 16 | Reviews and Ratings | 🚧 Partial | Restaurant reviews are public and customers can write one (with an optional rider rating) for a delivered order. Food reviews and moderation are not built |
| 16b | Table Booking | ✅ Implemented | The Réserver tab: date, one-hour slots with seats left, guests, occasion, note, contact phone and dishes chosen in advance; the customer lists and cancels their bookings; the restaurant accepts or declines from the vendor dashboard. No payment. Defaults awaiting confirmation: `docs/PRODUCT_REQUIREMENTS.md` question 29 |
| 17 | Promotions and Coupons | 🚫 Blocked | `promotions` module is domain-design-only |
| 18 | Customer Profile | 🚧 Partial | Password/logout exist; saved addresses/favorites/order history sub-sections depend on their own rows above |
| 19 | Notifications | 🚫 Blocked | `notifications` module is domain-design-only |
| 20 | Customer Support | 🚫 Blocked | No support backend |
| 21 | Dietary Preferences and Personalization | 🚫 Blocked | No backend field for this yet |
| 22 | Address-Aware Home and Search Rules | ⏳ Not started | Depends on §5 and §6/§7 |
| 23 | Empty, Error, and Loading States | 🚧 Cross-cutting | Applied per screen as each one is built, not tracked as its own deliverable |
| 24 | Security and Privacy | 🚧 Cross-cutting | Applied per screen as each one is built |
| 25 | Technical Architecture | 🚧 Partial | Riverpod + design system exist; the shared `amansi_core` package (`IMPLEMENTATION_BLUEPRINT.md` §9) is deliberately deferred until `apps/rider` needs it too — `apps/user` extends its own networking code in place for now |
| 26 | Performance | 🚧 Cross-cutting | Applied per screen as each one is built |
| 27 | Analytics | ⏳ Not started | |
| 28 | Acceptance Criteria | — | Checklist, evaluated once the rows above are done, not a section of its own |
| 29 | Open Product Decisions | ⏳ Open | Unchanged — still needs Project Owner confirmation before the sections they block are built |

---

# 1. Product Vision

Amansi is a multi-vendor food delivery marketplace connecting customers with restaurants, enabling them to discover nearby food, browse menus, place orders, pay, and track deliveries.

The Customer app must provide a polished, reliable, and intuitive experience comparable in quality to leading food delivery platforms.

## Core principles

* Location-aware restaurant discovery.
* Fast restaurant and food search.
* Clear menus, prices, reviews, and delivery estimates.
* Simple cart and checkout.
* Reliable order tracking.
* Multiple saved delivery addresses.
* Consistent branding and reusable UI components.
* Production-grade performance, accessibility, and error handling.

# 2. Design System

## 2.1 Brand identity

* Primary color: `#1B3B36`
* Background: white and subtle neutral surfaces.
* Accent colors: only from the approved design system.
* Logo: Amansi elephant mascot and wordmark.
* Typography: consistent, legible, and adapted to French and English.
* Avoid random colors, excessive gradients, unnecessary shadows, and oversized buttons.

## 2.2 Shared components

Build and reuse components for:

* Primary and secondary buttons.
* Text fields and phone inputs.
* Search bars.
* Restaurant cards.
* Food item cards.
* Category icons.
* Rating and review badges.
* Price and delivery information.
* Discount and coupon badges.
* Address selector.
* Bottom sheets and confirmation dialogs.
* Loading skeletons and shimmer effects.
* Empty, error, success, and offline states.
* Image placeholders.
* Bottom navigation.
* Favorite buttons.
* Quantity selectors.

## 2.3 Platform adaptation

* iOS: native Cupertino interaction patterns where appropriate.
* Android: native Material interaction patterns where appropriate.
* Maintain the same Amansi branding across both platforms.

## 2.4 UI quality requirements

Every screen must have:

* Correct alignment and consistent spacing.
* Responsive layouts and safe-area handling.
* Proper keyboard handling.
* Clear visual hierarchy.
* Loading, error, and empty states.
* Accessible text sizes and touch targets.
* Smooth, performance-friendly transitions.

# 3. Application Navigation

Use a four-tab bottom navigation structure:

1. **Home** — restaurant discovery and recommendations.
2. **Explore** — search, categories, and restaurant discovery.
3. **Orders** — active and previous orders.
4. **Profile** — account, addresses, favorites, and settings.

The cart should remain easily accessible whenever the user has items in it, without adding unnecessary navigation complexity.

# 4. Authentication

## 4.1 Welcome and login

Support:

* Phone number + OTP.
* Google Sign-In.
* Apple Sign-In.
* Password login, if enabled by the approved authentication requirements.

## 4.2 Phone verification

* Country code and phone number.
* OTP verification.
* Masked phone number.
* Resend countdown.
* Input validation.
* Loading and error states.

## 4.3 Account requirements

* Every Customer account must have a verified phone number.
* Existing accounts must be recognized rather than duplicated.
* Password creation and recovery must use secure backend flows.
* Customer identity must remain separate from Driver, Vendor, and Admin identities.

# 5. Location and Address Management

**This is one of the most important parts of Amansi.**

## 5.1 Address selector

At the top of the Home screen, display the active delivery destination.

Example:

**Livrer à**

`Maison — ACI 2000, Bamako`

Tapping the address opens an address selector.

The selector must show:

* Current delivery address.
* Saved Home address.
* Saved Office address.
* Other saved addresses.
* Option to add a new address.
* Option to select a current GPS location.

## 5.2 Multiple saved addresses

Customers can save multiple independent addresses.

Each address should support:

* Label: Home, Office, or Custom.
* Recipient name.
* Phone number.
* GPS coordinates.
* Street, neighborhood, and city.
* Landmark and delivery instructions.
* Building, floor, apartment, or entrance details where applicable.
* Default address preference.

Home and Office must have separate coordinates and delivery instructions.

## 5.3 Active delivery address behavior

The app must distinguish between:

1. The customer's physical GPS location.
2. The currently selected delivery address.
3. Saved addresses such as Home and Office.

**The selected delivery address is the source of truth for restaurant discovery and checkout.**

Example:

* Customer is physically at the office.
* Home is saved in the address book.
* Office is saved separately.
* Customer selects Office.
* Amansi displays restaurants delivering to the Office address.
* When the customer selects Home, the restaurant feed refreshes for Home.

If the customer opens the app at a different physical location:

* Detect location only with appropriate permission.
* If GPS is near another saved address, optionally suggest switching.
* Do not silently replace the active delivery address.
* Let the customer confirm or manually choose another destination.

If the customer has not selected an address, request one before displaying delivery-specific restaurant results.

## 5.4 Address creation

Flow:

1. Search for an address or move the map pin.
2. Confirm the exact delivery location.
3. Enter recipient details.
4. Add a label.
5. Add building, landmark, or delivery instructions.
6. Save the address.
7. Optionally set it as the active delivery address.

## 5.5 Location permissions

Handle:

* Permission not requested.
* Permission granted.
* Permission denied.
* Permission permanently denied.
* GPS disabled.
* Location unavailable.

Customers must still be able to use manually saved addresses if GPS permission is denied.

# 6. Nearby Restaurant Discovery

## 6.1 Discovery radius

Use a configurable nearby discovery radius of approximately **5–10 km** around the active delivery destination.

The system must consider:

* Restaurant coordinates.
* Actual delivery coverage.
* Delivery zones.
* Road or estimated travel distance where available.
* Restaurant availability.
* Delivery capacity.
* Estimated delivery time.

Do not use straight-line radius alone to guarantee deliverability.

## 6.2 Radius expansion

If few or no restaurants are available within the initial radius:

1. Search the initial radius.
2. Expand progressively within configured limits.
3. Include only restaurants that can actually deliver to the active address.
4. Clearly indicate delivery estimates and distances.
5. If no restaurant is available, show a useful empty state and allow the customer to change the address.

Do not silently display unavailable restaurants as deliverable.

## 6.3 Restaurant ranking

Restaurant discovery may consider:

* Delivery availability.
* Estimated delivery time.
* Distance.
* Rating and review quality.
* Popularity.
* Promotions.
* Customer preferences.
* Relevance to the active address.
* Sponsored placements, clearly labeled.

Do not make the feed entirely dependent on sponsored results.

# 7. Home Screen

The Home screen should be the main restaurant discovery experience.

## 7.1 Header

Display:

* Active delivery address.
* Location selector.
* Search bar.
* Notification icon.
* Optional account/avatar shortcut.

The header should remain compact and readable.

## 7.2 Search bar

Placeholder example:

**Rechercher un restaurant ou un plat**

Support search for:

* Restaurant names.
* Dish names.
* Cuisine types.
* Food categories.
* Ingredients where supported.

## 7.3 Category grid

Display categories such as:

* African cuisine.
* Grilled food.
* Sandwiches.
* Desserts.
* Drinks.
* Breakfast.
* Fast food.
* Other platform-managed categories.

Categories must come from the backend, not a hardcoded list.

## 7.4 Promotional banners

Support:

* Platform promotions.
* Restaurant promotions.
* Discount campaigns.
* Featured collections.

Promotions must have valid dates, eligibility rules, and availability.

## 7.5 Restaurant sections

Possible sections:

* Nearby restaurants.
* Popular near you.
* Fast delivery.
* Top-rated restaurants.
* New restaurants.
* Offers and discounts.
* Recently ordered.
* Your favorites.
* Recommended for you.

Only display sections with valid data.

## 7.6 Restaurant cards

Each restaurant card should display:

* Restaurant image or logo
* Restaurant name.
* Rating and review count.
* Cuisine/category.
* Estimated delivery time.
* Delivery fee.
* Distance, where useful.
* Minimum order, if applicable.
* Open/closed status.
* Promotion or coupon badges.
* Favorite button.

Do not overload cards with too much information.

# 8. Search and Explore

## 8.1 Search experience

When the user taps the search bar:

* Display recent searches.
* Display popular searches.
* Display category suggestions.
* Allow immediate typing.
* Show results dynamically.

## 8.2 Search results

Support:

* Restaurant results.
* Food item results.
* Category results.
* Suggested alternatives when no exact match exists.

Results must respect the active delivery address and delivery availability.

## 8.3 Filters

Support relevant filters:

* Cuisine.
* Rating.
* Delivery fee.
* Delivery time.
* Price range.
* Promotions.
* Open now.
* Minimum order.
* Dietary preferences, where reliable data exists.

## 8.4 Sorting

Support:

* Recommended.
* Fastest delivery.
* Highest rated.
* Nearest.
* Lowest delivery fee.
* Popularity.

The backend should define the actual ranking and sorting semantics.

## 8.5 Search states

Include:

* Loading.
* No results.
* Network failure.
* Invalid query.
* Search suggestions.
* Clear search.
* Retry.

# 9. Restaurant Details Page

The restaurant details page must provide all information needed to decide whether to order.

## 9.1 Restaurant header

Display:

* Cover image.
* Logo.
* Restaurant name.
* Rating and review count.
* Cuisine types.
* Description.
* Address.
* Opening hours.
* Delivery availability.
* Delivery fee.
* Estimated delivery time.
* Minimum order, if applicable.
* Promotions.

## 9.2 Restaurant status

Support:

* Open.
* Closed.
* Temporarily unavailable.
* Not delivering to the selected address.
* Temporarily not accepting orders.

When unavailable, explain why and provide a useful alternative.

## 9.3 Restaurant information

Provide sections for:

* About.
* Location and address.
* Opening hours.
* Delivery information.
* Reviews.
* Policies and relevant contact information.

## 9.4 Menu navigation

The menu should support:

* Category navigation.
* Sticky category selector where appropriate.
* Search within menu.
* Food item images.
* Item descriptions.
* Prices.
* Availability.
* Popular or featured items.

Menu categories and items must come from the backend.

# 10. Food Item Details and Customization

## 10.1 Food item details

Display:

* Food image.
* Name.
* Description.
* Price.
* Availability.
* Ingredients or allergen information where provided.
* Customization options.

## 10.2 Customization

Support:

* Required options.
* Optional add-ons.
* Sizes.
* Variants.
* Quantity.
* Special instructions where permitted.

Example:

A burger may have required size selection and optional cheese or sauce additions.

## 10.3 Validation

The Add to Cart button must remain unavailable until all required options are selected.

Display clear validation messages.

## 10.4 Price calculation

The final item price must reflect:

* Base price.
* Selected variants.
* Add-ons.
* Quantity.

The backend must validate authoritative prices and option availability.

# 11. Favorites and Wishlist

## 11.1 Favorites

Customers can favorite:

* Restaurants.
* Food items, if supported.

Use a consistent favorite icon throughout the app.

## 11.2 Favorites screen

Display:

* Favorite restaurants.
* Favorite food items.
* Availability.
* Delivery information.
* Remove-from-favorites action.
* Direct navigation to restaurant or item details.

## 11.3 Persistence

Favorites must persist across sessions and devices for authenticated customers.

Handle:

* Loading.
* Empty favorites.
* Network errors.
* Favorite updates.
* Removed or unavailable restaurants.

## 11.4 Favorite behavior

Favoriting a restaurant must not automatically add items to the cart or create an order.

# 12. Cart

## 12.1 Single-vendor cart

**A cart can contain items from only one restaurant location.**

The cart must be associated with:

* Restaurant/business.
* Specific restaurant location.
* Customer.
* Active delivery address.

## 12.2 Adding items

When adding an item:

* Validate availability.
* Validate customization.
* Update quantity.
* Update totals.
* Show clear confirmation.

## 12.3 Switching restaurants

If the customer tries to add an item from another restaurant/location while the cart is not empty:

Display a confirmation:

"You already have items from another restaurant. Would you like to clear your cart and start a new order?"

Actions:

* Keep current cart.
* Clear cart and switch.

Never silently delete cart items.

## 12.4 Cart screen

Display:

* Restaurant name.
* Restaurant location.
* Food items.
* Selected options.
* Quantity controls.
* Item prices.
* Remove item.
* Special instructions.
* Promotion/coupon area.
* Delivery fee estimate.
* Subtotal.
* Applicable charges.
* Total.

## 12.5 Cart states

Support:

* Empty cart.
* Cart with items.
* Item unavailable.
* Price changed.
* Promotion expired.
* Restaurant closed.
* Address no longer serviceable.
* Cart expired.
* Network failure.

## 12.6 Cart persistence

Persist the cart according to the approved cart lifecycle.

When the active delivery address changes, revalidate:

* Restaurant delivery availability.
* Delivery fee.
* Delivery estimate.
* Minimum order requirements.

If the restaurant cannot deliver to the new address, explain the issue and let the customer retain or clear the cart.

# 13. Checkout

## 13.1 Checkout flow

**Cart → Address → Delivery Instructions → Payment Method → Order Review → Payment → Order Confirmation**

## 13.2 Delivery address

Display the selected address and allow the customer to change it.

Changing the address must trigger delivery availability and fee revalidation.

## 13.3 Delivery instructions

Allow:

* Recipient name.
* Contact phone number.
* Landmark.
* Building/entrance information.
* Delivery instructions.
* Contact preferences where supported.

## 13.4 Payment methods

Support the payment providers approved for Amansi

* Orange Money.
* Moov Money.

Payment methods must be loaded from the backend based on availability.

Do not assume that a payment method is available without confirmation.

## 13.5 Order review

Show a complete breakdown:

* Restaurant.
* Items and quantities.
* Subtotal.
* Delivery fee.
* Discount.
* Applicable fees and taxes.
* Total amount.
* Delivery address.
* Payment method.

## 13.6 Order placement

Prevent duplicate order creation.

Use backend idempotency and authoritative pricing.

Show clear states for:

* Order being created.
* Payment pending.
* Payment successful.
* Payment failed.
* Order confirmed.

Never display a successful order before the backend confirms the appropriate state.

# 14. Order Confirmation and Tracking

## 14.1 Confirmation screen

Display:

* Order reference.
* Restaurant.
* Total.
* Delivery address.
* Estimated delivery time.
* Order status.
* View order button.

## 14.2 Order lifecycle

Display the backend's valid order states, including where applicable:

1. Order placed.
2. Awaiting restaurant confirmation.
3. Accepted.
4. Preparing.
5. Ready for pickup.
6. Driver assigned.
7. Driver traveling to restaurant.
8. Order picked up.
9. Delivering.
10. Delivered.

Also support:

* Rejected.
* Cancelled.
* Payment failed.
* Refund pending.
* Refunded.

Do not invent order states that are not supported by the backend.

## 14.3 Live tracking

When a driver is assigned and location sharing is available, display:

* Driver location.
* Delivery route/map.
* Estimated arrival time.
* Driver name and profile photo, where permitted.
* Relevant delivery contact options.
* Last location update or fallback state.

Use Google Maps and the existing realtime infrastructure.

## 14.4 Order details

Display:

* Order items.
* Payment details.
* Delivery address.
* Order timeline.
* Restaurant details.
* Driver details when assigned.
* Support entry point.
* Cancellation/refund information where applicable.

## 14.5 Notifications

Send relevant notifications for:

* Order confirmation.
* Restaurant acceptance or rejection.
* Preparation updates.
* Driver assignment.
* Pickup.
* Delivery progress.
* Delivery completion.
* Payment/refund updates.

Use the approved notification infrastructure.

# 15. Order History and Reordering

## 15.1 Orders screen

Separate:

* Active orders.
* Past orders.

Each order card should display:

* Restaurant.
* Order reference.
* Date.
* Total.
* Status.
* Order details action.

## 15.2 Reorder

Allow customers to reorder a previous order when possible.

Before adding items:

* Validate current prices.
* Validate item availability.
* Validate restaurant status.
* Validate delivery availability.
* Validate customization options.

Never assume historical prices or items remain available.

# 16. Reviews and Ratings

## 16.1 Restaurant reviews

Display:

* Overall rating.
* Review count.
* Rating distribution where useful.
* Written reviews.
* Customer photos where supported.
* Review date.
* Relevant tags.

## 16.2 Food reviews

Where supported, display:

* Food item rating.
* Item-specific feedback.
* Customer photos.
* Verified purchase context.

## 16.3 Submitting reviews

Only eligible customers should be able to review completed orders.

Allow:

* Restaurant rating.
* Food rating where supported.
* Written feedback.
* Photo upload where supported.

Prevent duplicate reviews according to backend rules.

## 16.4 Review moderation

Support:

* Report review.
* Moderation status.
* Removed or hidden reviews.
* Backend-controlled eligibility.

# 17. Promotions and Coupons

## 17.1 Promotion discovery

Display valid promotions on:

* Home banners.
* Restaurant cards.
* Restaurant detail pages.
* Food items.
* Cart and checkout.

## 17.2 Coupon wallet

Provide a coupon section showing:

* Available coupons.
* Used coupons.
* Expired coupons.
* Eligibility requirements.
* Minimum order.
* Expiration date.

## 17.3 Coupon application

Validate coupons on the backend.

Clearly explain why a coupon cannot be applied.

Never apply expired or ineligible discounts.

# 18. Customer Profile

The Profile section should include:

* Personal information.
* Phone number.
* Email, if supported.
* Saved addresses.
* Favorites.
* Order history.
* Payment preferences where supported.
* Language settings.
* Notification settings.
* Security and password settings.
* Help and support.
* Legal documents.
* Logout.
* Account deletion.

## 18.1 Personal information

Allow customers to manage editable profile fields.

Identity-sensitive fields must follow the backend's verification requirements.

## 18.2 Language

Supported languages:

* French — default.
* English.

Persist the language preference.

All UI strings must use localization files.

# 19. Notifications

Support in-app notifications and approved push notifications.

Categories:

* Orders.
* Payments.
* Promotions.
* Account/security.
* Platform announcements.

Allow notification preferences where appropriate.

Do not send marketing notifications without the required consent.

# 20. Customer Support

Provide a Help and Support section.

Possible features:

* Frequently asked questions.
* Order-related support.
* Payment issues.
* Delivery issues.
* Missing or incorrect items.
* Refund status.
* Account issues.
* Contact support.

Support requests should be associated with the relevant order when applicable.

Do not promise refunds or compensation without backend authorization.

# 21. Dietary Preferences and Personalization

Allow customers to save preferences where the platform has reliable data:

* Dietary preferences.
* Allergies or ingredients to avoid.
* Preferred cuisines.
* Favorite restaurants.

Use preferences to improve discovery and filtering.

**Allergy information must not be inferred or presented as guaranteed safe unless verified by the restaurant and supported by reliable data.**

Personalized recommendations must not override delivery availability or user-selected filters.

# 22. Address-Aware Home and Search Rules

This section defines the core location behavior.

## 22.1 When the app opens

1. Load the customer's active delivery address.
2. If no address is selected, request or suggest one.
3. Retrieve restaurants that can deliver to that address.
4. Apply the configured nearby search radius.
5. Show available restaurants and relevant delivery estimates.
6. Display the active address prominently.

## 22.2 When the address changes

1. Update the active address.
2. Refresh restaurant discovery.
3. Recalculate delivery availability.
4. Revalidate cart delivery eligibility.
5. Refresh delivery estimates and fees.
6. Update search results and recommendations.

## 22.3 Home and Office example

A customer has:

* Home: ACI 2000.
* Office: Hamdallaye.

When Home is active, show restaurants serving Home.

When Office is active, show restaurants serving Office.

The two addresses must have independent coordinates, instructions, delivery fees, and availability results.

## 22.4 Location fallback

If GPS is unavailable:

* Continue using the active saved address.
* Allow manual address selection.
* Do not block the customer from browsing when a valid delivery address is already selected.

## 22.5 Chosen address (2026-12-29)

* An address the customer chose, after a confirmation, decides the restaurants everywhere in the app, wherever the phone is, so an order can be placed for someone else in another place.
* Without a choice, the phone's position decides when the customer is away from the default address.
* "Current position" in the address list goes back to the phone's position. The address in use and the default one are marked.
* Making an address the default also asks for confirmation and chooses it.
* With no restaurant around, Home and Explore show only the "no restaurants here yet" message: no categories, promotions, filters or table booking.

# 23. Empty, Error, and Loading States

Every feature must handle:

* Initial loading.
* Refreshing.
* Empty results.
* Network failure.
* Server error.
* Permission denied.
* Offline mode.
* Session expiration.
* Invalid or expired data.

Use skeletons for content loading where appropriate.

Do not display fake restaurant cards or fake order histories to fill empty screens.

Provide meaningful recovery actions such as Retry, Change Address, or Browse Restaurants.

# 24. Security and Privacy

* Keep authentication tokens secure.
* Never store passwords in plaintext.
* Validate all business rules on the backend.
* Enforce customer ownership for addresses, carts, favorites, and orders.
* Never expose another customer's private data.
* Request location permission only when needed.
* Explain why location is needed.
* Allow manual address entry.
* Protect payment operations with idempotency and backend verification.
* Avoid logging sensitive personal or payment information.

# 25. Technical Architecture

Follow the existing Amansi architecture.

## Mobile

* Flutter.
* Riverpod.
* Feature-based Clean Architecture.
* Reusable shared components.
* Platform-adaptive UI.
* French/English localization.

## Backend integration

Use the existing backend APIs and domain boundaries.

Separate:

* Presentation.
* Application/state management.
* Domain models and business rules.
* Repository contracts.
* Infrastructure/API implementations.

Do not put API calls, business rules, or pricing logic directly in widgets.

## Data integrity

The backend remains authoritative for:

* Restaurant availability.
* Menu prices.
* Delivery fees.
* Coupon eligibility.
* Cart validation.
* Order creation.
* Payment status.
* Delivery status.
* Review eligibility.

# 26. Performance

* Use pagination for restaurant lists, menus, reviews, and order history where appropriate.
* Optimize image loading and caching.
* Avoid unnecessary API calls.
* Debounce search requests.
* Cancel obsolete requests.
* Avoid excessive widget rebuilds.
* Use efficient state management.
* Keep map updates efficient.
* Provide responsive loading states.

# 27. Analytics

Where approved, track product events such as:

* App opened.
* Active address changed.
* Search performed.
* Restaurant viewed.
* Food item viewed.
* Favorite added/removed.
* Item added to cart.
* Checkout started.
* Order placed.
* Order completed.
* Review submitted.

Do not collect unnecessary personal information.

# 28. Acceptance Criteria

The Customer app is ready for production only when:

* Customers can register and authenticate.
* Customers can save Home, Office, and other addresses.
* The active address correctly controls restaurant discovery.
* Nearby discovery respects real delivery coverage.
* Search and filters work correctly.
* Restaurant detail pages display accurate information.
* Food customization and cart calculations are correct.
* Single-vendor cart rules are enforced.
* Checkout validates delivery address and pricing.
* Payment status is reliable.
* Customers can track orders.
* Order history and reordering work correctly.
* Reviews and favorites work correctly.
* French and English localization is complete.
* Loading, error, empty, and offline states are implemented.
* iOS and Android follow platform-appropriate UI patterns.
* Security and data isolation are verified.
* Automated tests cover critical customer journeys.
* Flutter analysis, builds, and relevant backend tests pass.

# 29. Open Product Decisions

Do not silently invent these values. Confirm them before implementation:

1. Exact initial nearby radius and maximum expansion.
2. Delivery zones and whether road distance or travel time determines eligibility.
3. Minimum order rules.
4. Delivery fee calculation and surge rules.
5. Tax/VAT handling.
6. Final payment methods and payment custody.
7. Cancellation and refund rules.
8. Coupon and promotion eligibility.
9. Restaurant rating and review moderation rules.
10. Exact home-feed ranking and sponsored placement policy.
11. Whether scheduled delivery is supported in V1.
12. Whether customers can place orders as guests.
13. Final bottom navigation labels and feature scope.
14. Per-location catalog and availability rules.

---

# Final Product Principle

**Amansi must feel like one coherent, premium product.**

Every screen must use the same brand identity, design system, and interaction standards. Restaurant discovery must always respect the customer's active delivery address, and every order must be validated against real backend availability.

Use Meituan and GrabFood to understand proven UX patterns, but build an original Amansi experience tailored to Mali.

## Guest browsing (confirmed 2026-10-10)

The customer app opens straight on the home screen. A visitor without an account can browse home, explore, restaurants, menus, reviews and offers, and sees a guest Profile and Orders tab.

Anything that touches private data asks to sign in first and opens the auth screens full screen: add to cart, save a restaurant, chat, table booking, saved addresses, notifications, invitations and scanning, orders, and the account screens. After signing in the customer returns to the screen they came from. The cart lives on the server, so there is no local guest cart.

The backend exposes only read endpoints without a token: `GET /api/v1/customer/storefront/locations`, its `menu`, `reviews` and `booking-slots`, `/api/v1/customer/offers`, `/pricing` and `/promotions/active`. Every other `/api/v1/customer/**` route still needs a customer token. Logging out, deleting the account or an expired session restarts the app as a guest with every cached provider cleared.

## Restaurant cards, menu buttons and dish page (approved 2026-12-29)

- `GET /api/v1/customer/storefront/locations` returns `previewProducts` for each location: up to three active dishes with a picture, in menu order. They are not presented as popular. A card without such dishes keeps its old shape.
- Home and Explore show a "no restaurant nearby" page with a drawing, "Change address" and "Open shop".
- The menu follows the layout the Project Owner supplied, in our colours. A light grey category column reaches the bottom of the screen; the open category is white, and a red number shows how many of its dishes are in the cart. Dishes are plain rows without a border: large picture, bold name, one description line, then the price and the yellow + or − quantity + on the same line. The price goes above the quantity only when there is no room, for example with very large text. The name of a dish in the cart is amber.
- While the menu scrolls, the back button, restaurant name, favourite, chat, share and tabs stay at the top.
- The cart bar is white: basket with the number of dishes, total, and a yellow "View cart" button. It names the other restaurant when the cart belongs to one.
- Sales counts, struck-out prices and discount labels from the reference are not shown, because the platform has no such data for a dish.
- On the menu, a dish without options has a + button, then − quantity +; a dish with options has "Choose", which opens its page. The cart rules are unchanged: one restaurant per cart, with a question before it is replaced.
- The dish page has chat and share buttons and shows two reviews of the restaurant, labelled as restaurant reviews, with a link to all of them.
- Not built: a delivery time on the cards. The rule for it is open.
