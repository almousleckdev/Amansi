# Vendor mobile app: build plan

Status: approved by the Project Owner on 2026-12-29, with the three recommended decisions. Design: 16 screens, approved the same day (https://claude.ai/artifact/AEMAxpGvij2knpcbV8zYkC).

## Goal

A restaurant runs its day from a phone: answers orders, follows the kitchen, manages the menu, talks to customers and sees its sales. The vendor web panel stays. Both use the same backend, so an order accepted on one shows on the other. Phones first; tablets and desktop come later from the same project.

## Rules for the build

- Every input, button, sheet, tab bar, message and colour comes from `packages/design_system`. Where the picture and a shared widget differ, the shared widget wins. This applies to all the inputs in the design.
- Nothing is copied from `apps/user` or `apps/rider`. If the vendor app needs something that one of them owns, it moves to a shared package first and the other apps use it from there.
- A new widget is made only when no equivalent exists, and goes in the design system when it is not specific to restaurants.
- iOS shows Cupertino patterns and Android shows Material patterns, as in the other apps. French and English.
- What a person sees follows the permissions returned by `GET /api/v1/vendor/staff/me`. The backend stays the only security boundary.
- No sample data. A screen without data shows its empty state.

## What already exists

| Need | Source |
|---|---|
| Login by code or password, refresh, logout | `/api/v1/vendor/auth` |
| Orders, counts, accept with cooking time, refuse, prepare, ready, cancel | `/api/v1/vendor/orders` |
| Rider on the map | `/api/v1/vendor/delivery-tracking` |
| Menu, photos, options, available or not | `/api/v1/vendor/catalog` |
| Open, pause, close, opening hours | `/api/v1/vendor/locations` |
| Bookings, reviews and replies, notifications | `bookings`, `reviews`, `notifications` under `/api/v1/vendor` |
| Sales, earnings, payments | `analytics/sales`, `finance/earnings`, `finance/transactions` under `/api/v1/vendor` |
| Chat and support | `/api/v1/vendor/chat` and `packages/chat` |
| Alerts and ringing sound | `packages/push_messaging`, already used for rider offers |

## What is missing

1. **Phone and web at the same time.** Today one account has one session: a login on the phone logs the same account out of the web panel (`TokenService.openSession`). One account also has one alert device (`notifications.device_token`, primary key `account_id`), so the phone would replace the browser. Settled by decision 1.
2. **Ringing for a new order.** `NEW_ORDER` is sent today as a normal alert. The backend can already send a ringing alert, but only rider offers use it. The alert also carries the order number and not the order id, so a tap cannot open the order. Settled by decision 2.
3. **Shared code.** 15 files are identical in the user and rider apps, and the network client, login token storage and error handling are near copies. A third copy is not acceptable.

## Steps

Each step is one pull request or more, about 400 changed lines at most, with its tests first.

| # | Step | Result |
|---|---|---|
| 0 | Project setup | The project sits in `apps/vendor`, with theme, languages, environments and the four tabs |
| 1 | Shared code | Network client, session storage, errors and alert setup move to shared packages. User and rider apps use them, behaviour unchanged |
| 2 | Login (built, awaiting review) | Code or password, forced password change, and the waiting, refused and suspended states. A number without a restaurant is offered the registration (step 6b) and is never signed in |
| 3 | Backend: two devices (built, awaiting review) | Decision 1. The app sends `device: PHONE` when it signs in; a login that does not say what it is counts as the browser. Changing the password ends the other device |
| 4 | Orders (built, awaiting review) | New, in the kitchen, ready, history, details, accept, refuse, prepare, ready, cancel. The search icon of the design is not built: the backend has no order search |
| 5 | New order alert (built, awaiting review) | Decision 2, backend and app. The repeats every 2 minutes go to phones only; the web panel is alerted once, as before |
| 6 | Rider on the map (built, awaiting review) | Live position, first name and step in the details of a ready order. The map closes when the delivery ends. Never the customer's position. Needs a Google Maps key for `com.amansi.vendor` |
| 6b | Registration in the app (built, approved for release 2026-12-30) | Decision 5. See "Registration" below |
| 7 | Menu (built, awaiting review) | List, available switch (decision 3, backend and app), add and edit a dish, photos, options. See "Menu" below |
| 8 | Restaurant (built, approved for release 2026-12-30) | Today's figures, pause, opening hours, profile, team. See "Restaurant" below |
| 9 | Messages (built, awaiting review) | `packages/chat` with the restaurant role. See "Messages" below |
| 10 | Bookings and reviews (built, awaiting review) | Answer requests, read and reply. See "Bookings and reviews" below |
| 11 | Money (built, awaiting review) | Sales, earnings, payments, subscription, all read-only. See "Money" below |
| 12a | Deliveries, addresses, settings | Delivery history, the restaurant's addresses, language, notifications, password, help and logout |
| 12b | Promotions | Offers, coupons and campaigns |

After step 5 the app is already useful to a restaurant, and can be tried on real phones.

## Widgets

- **Reused as they are:** inputs, buttons, action sheets, tab bar, bottom bar, switch, status pill, count badge, avatar, star rating, distribution bar, section card, search bar, shimmer, messages.
- **Moved to a shared package when their step needs them:** the category column and price from the user app menu, the review cards from the user app, the countdown and ringing logic from the rider offers.
- **New:** the timer circle and the bar chart, in the design system. The order ticket, in the vendor app.

## Risks

- **Login code changes (steps 1 and 3).** Step 1 touches the login storage of two working apps; step 3 changes sessions. Both need the Project Owner's review before release. Related: `REVIEW.md` SEC-007.
- **Alerts can be lost.** A failed push is not sent again (`REVIEW.md` NOTIF-001). While the app is open it also checks for orders every 5 seconds, as the web panel does for waiting orders.
- **iPhone limits.** An iPhone alert sound lasts at most 30 seconds, and a closed app cannot keep ringing. Only a real phone can prove this step.

## Registration

- **Same form as the rider.** Both apps use `packages/application_form`: sections, fields, document cards, picker and progress card.
- **Path.** "Inscrire mon restaurant" → phone number and code → one form (restaurant, address and hours, owner, documents) → password and terms → "being reviewed" screen.
- **Same rules as the web.** Same required fields and endpoints: `POST /api/v1/vendor/registration`, then `POST /api/v1/vendor/locations`. The logo is optional. Files may total 14 MB, because the server refuses a request above 15 MB.
- **Address.** The form asks for the neighbourhood, the place on the map, the city and the opening hours (2026-12-30). The street and the region come from the map. If the map gives no region, the city is sent, because the server requires one.
- **Checks.** "Continuer" is always active. Pressed too early, it marks every missing or wrong field and goes to the first one, opening a folded section if needed. The rider's application uses the same checks (`packages/application_form`).
- **Address not saved.** If the registration arrives but the address does not, the button sends only the address again. It is never created twice.
- **While waiting for review** (2026-12-30). The server lets a pending restaurant read and create its first location, and lets any restaurant account register or remove its phone for alerts whatever its status. Everything else stays closed until approval.
- **Address search** (2026-12-30). The map screen searches places by name, as in the customer app. The place found fills the street and city only when they are still empty. It needs `PLACES_API_KEY` in `apps/vendor/env`; without it the pin still works.
- **Categories** (2026-12-30). The type of business sets the main category when only one fits, and the form then asks "Que proposez-vous ?". The main category is asked only when none or several fit. The data sent is unchanged. Names come from the admin panel in one language, today English.
- **Google Maps key.** The position is chosen on a map. Without `GOOGLE_MAPS_API_KEY` (iOS) or `MAPS_API_KEY` (Android) the map stays blank and the build or the log says why; it must not close the app.
- **Session.** The app sends `device: PHONE`, so a restaurant that registers on its phone keeps that session when it later opens the web panel. Without a device the registration counts as the browser, as before.

## Menu

- **List.** The same menu as the customer app, from the design system: category column, every section on one page, same dish row. A dish in no menu section is shown under its product category, in both apps; "Autres" is only for a dish whose category is unknown. Filters by all, available and sold out, and a search by name.
- **Sold out.** One tap, for everyone including staff (`MENU_AVAILABILITY`). The customer no longer sees the dish. Everything else needs `MENU_UPDATE`.
- **A dish.** Name, price in whole francs, description, category, menu sections and up to 6 photos, several picked at once from the gallery, saved together. A failed save can be tried again without adding the dish or a photo twice.
- **Options.** Saved one at a time, on their own screen, once the dish exists. Same rules as the web panel.

## Restaurant

- **Today.** Sales, orders and average order of the day in Mali time, for the owner and managers only (`FINANCE_READ`), with the average rating. Read-only; the detail is under "Money".
- **Receiving orders.** Open, paused or closed, per location, for the owner and managers. A pause has no end time, because the server has none: it lasts until someone resumes. A closed location cannot be paused. The card also says when an open restaurant is outside its opening hours.
- **Opening hours and profile.** Same rules as the web panel. Photos are sent as soon as they are chosen; the logo can be replaced but not removed. The legal name cannot be changed.
- **Team.** Add a person with a temporary password, change a role, set a new password, deactivate, reactivate, remove. The owner manages everyone; a manager manages staff only and cannot give a role. The server enforces both.
- **Notifications.** A bell with the unread number, also on the tab and the app icon, opens the list. Opening it marks everything read. A notification about an order opens that order; any other opens its details. A touched alert does the same; a message alert opens its conversation. A restaurant that waits for approval already receives alerts, and its screen changes by itself when the answer comes.

## Messages

- **Same chat as the other apps.** List, conversation, text, photos, voice messages, read marks, typing, online state and deletion come from `packages/chat`. Nothing is copied into the app.
- **Who.** Naddina Support first, then customers and riders. A chat belongs to the restaurant: every staff member sees and answers the same ones.
- **From an order.** "Écrire au client" while the order is open, and a message button with its unread number on the rider's card. The server decides whether a chat may be opened; a refusal is explained.
- **Help.** Every staff member finds "Support Naddina" in the Restaurant tab.
- **Unread.** Counted on the Messages tab and, with the notifications, on the app icon.
- **Alerts.** One alert per message while the app is open, none for the conversation being read. Touching it opens the conversation.
- **No calls.** Voice calls are between customer and rider only.

## Bookings and reviews

Shared with the customer app through `packages/bookings` and `packages/reviews`. No backend change.

- **Where.** Two tiles in the Restaurant tab. "Réservations" shows the number of requests waiting.
- **Requests.** Accept, or refuse with a reason the customer reads. An accepted booking is cancelled from its details, also with a reason. No button once the time has passed.
- **Seats.** The server decides whether enough seats are left; a refusal is explained. The number of seats is set on the web.
- **Reviews.** All, to answer, answered. Owner and managers publish or correct one public reply, and report a review once. Staff read only. A review removed by Naddina shows it and cannot be answered.
- **Alerts.** Touching a booking or review notification opens the right list, which also refreshes when one arrives.

## Money

Read-only, with the figures the server already gives the web panel. No backend change and no money rule changed.

- **Who.** Owner and managers (`FINANCE_READ`). Staff do not see the tiles, and the server refuses them.
- **Periods.** 7, 30 or 90 days, or this month, in Mali time.
- **Sales.** Price of the dishes in paid orders that were not cancelled, compared with the period before, by day, by dish, by location when there are several, and the busiest hour.
- **Earnings.** The same net amount, before and after refunds, and the total since the restaurant joined. The screen says that payouts are not available yet.
- **Payments.** What customers paid and the restaurant's share of each order. Touching a payment opens its order.
- **Subscription.** Fee, status, next payment, suspension date and recorded payments. Paying still goes through Naddina. A suspended restaurant opens it from its waiting screen, and a subscription notification opens it too.

## Deliveries, addresses and settings

No backend change. The rules are those of the web panel.

- **Deliveries.** Every delivery of the restaurant, newest first: order, rider's first name, destination, distance and state. Read-only (`ORDER_READ`). Touching one opens its order.
- **Addresses.** Everyone sees them (`LOCATION_READ`); the owner and managers change them (`LOCATION_MANAGE`). The address form is the one of the registration, with the place chosen on the map. A new address starts closed and without bookings, so the app says to open it.
- **Places for bookings.** Guests per hour for each address, from 0 (no bookings) to 500.
- **Settings.** Language, notifications, password, contact, terms, privacy and logout, for everyone. Changing the password logs the other device out.
- **Notifications off.** Stops push notifications on this phone and message alerts while the app is open. New orders still ring while the app is open. The screen warns that a closed app will be silent.

## Promotions

The rules are those of the web panel. The server calculates every discount and decides what needs approval.

- **Three tabs.** Offers, coupons and campaigns, each with its state, dates, uses and discounts given. An offer still marked active after its end date reads "expired", and "upcoming" before its start date.
- **Who.** Everyone sees them (`PROMOTION_READ`); the owner and managers change them (`PROMOTION_MANAGE`).
- **Create and edit.** A new offer or coupon is saved as a draft, then published. The app says when it was sent to Naddina for approval. Only a draft, a paused or a refused one can be edited. A campaign cannot be edited: the server has no way to do it.
- **Actions.** Pause, resume and end. Ending asks for confirmation because it is final. A refusal shows its reason.
- **Paused by Naddina.** The restaurant cannot resume it. The screen says so and opens Amansi Support.

## Deleting the account

Rules in `docs/ACCOUNT_DELETION.md`. The button is in the settings and on the waiting, refused and suspended screens, and asks for the password.

- **Owner.** The app says that the restaurant closes and that every team account is deleted. Refused while an order or a booking is open, with the reason.
- **Manager and staff.** Only their own account is deleted.
- **No restaurant yet.** The button is on the "Aucun restaurant" screen and at the end of the registration form, with a confirmation and no password (`2026-12-31-unregistered-restaurant-account-deletion-design.md`). This part has its own server call.
- The button and the password dialog are shared with the customer and rider apps (`packages/sign_in`).

## Not included

- Creating, renaming or ordering menu sections, and suggesting a category for dishes: still on the web.
- Deleting a dish: the server has no way to do it. Mark it as sold out instead.

- Correcting a refused registration in the app: still on the web.
- Suggesting a new category during registration: still on the web.
- Payouts and settlement: wait for the ledger decisions (`docs/FINANCIAL_LEDGER.md`).
- Automatic acceptance and receipt printing: no rule and no backend today.
- Tablet and desktop layouts: after the phone version.

## Decisions of the Project Owner (approved 2026-12-29)

1. **Devices per restaurant account.** One phone and one web browser at the same time, both receiving alerts. A second phone replaces the first, and a second browser replaces the first. Restaurant accounts only.
2. **How long a new order rings.** It rings when it arrives, then again every 2 minutes until someone answers or the 15 minutes end. While the app is open it rings without stopping.
3. **Permissions.** Staff may mark a dish as sold out or available again. Pausing, opening and closing the restaurant stay with the owner and managers, and so does every other menu change.
4. **Password change** (approved 2026-12-30). Changing the password signs the other device out.
5. **Registration** (approved 2026-12-30). A restaurant registers in the mobile app, with the same flow and components as the rider. The web registration stays available.
