# Real-phone tests before the first release

The general checklist is in `docs/ENGINEERING_PROCESS.md`. This one covers the three apps together, on staging, with Stripe in test mode. Every line is done once on Android and once on iPhone. Nothing here has been run yet.

Write next to each line: OK, or what happened, with the phone model and the time.

## Before starting

- [ ] Staging runs the server version being released, with migrations V104 to V110 applied, and `btree_gist` available.
- [ ] The APNs key is in Firebase for the three iOS apps, and the Google Maps keys accept the three app identifiers.
- [ ] Three phones, or two and a browser: a customer, a restaurant, a rider.
- [ ] The three apps are installed as release builds, not debug builds.

- [ ] Each app shows the official logo as its icon, on iPhone and Android.
- [ ] Opening each app after closing it shows the green screen writing NADDINA, with no white flash before it, and an
      incoming call is still answered while it shows.

## 1. One full order

- [ ] The customer orders and pays with a Stripe test card.
- [ ] The restaurant phone rings with the app open, in the background, and closed with the screen locked.
- [ ] The restaurant accepts, prepares and marks the order ready.
- [ ] The rider receives the offer, accepts, picks up and delivers with the customer's code.
- [ ] The customer sees the rider move on the map and the progress on the lock screen.
- [ ] The rider sees the earning once, the restaurant sees the sale once.
- [ ] Lock-screen texts show no name, address, reference or amount.

## 2. Weak network (nothing happens twice)

- [ ] Customer: tap to order, turn on airplane mode at once, turn it off, tap again. One order in the list, and payment opens.
- [ ] Rider: accept an offer and cut the network at once. When it is back, the delivery is on the screen.
- [ ] Rider: confirm a step and cut the network at once. Tap again: the delivery moved one step only.
- [ ] Rider: enter the customer's code and cut the network at once. Tap again: delivered, one earning, never "cancelled".

## 3. Restaurant app

- [ ] Register a restaurant with photos and the address search. An admin accepts it and the phone is notified.
- [ ] Mark a dish as sold out: the customer app shows it.
- [ ] Pause the restaurant, then reopen it.
- [ ] An order shows the customer; message and call work while it is open, and disappear once it is delivered.
- [ ] The Ready tab shows the rider, then the number to check when the rider arrives.
- [ ] Customer phone, locked, on Android and iPhone: the card shows the chef and the promised time, then the rider before, at and after the restaurant.
- [ ] The bell opens from Orders; signing out works from Restaurant.
- [ ] Create a promotion on the whole menu in the three steps, publish it, and see it in the customer app.
- [ ] Create a promotion on one dish: the example shows what the customer pays. Order that dish: the checkout shows the discount (the menu shows it only from step P-4).
- [ ] As an admin, pause that promotion: the restaurant receives the reason and cannot put it back online.
- [ ] Tap "Refaire" on a finished promotion and publish it again.
- [ ] Answer a customer in the chat, then a review and a booking.
- [ ] With no table saved, open Réservations: the start page appears. Add tables, then check that the client app shows "Réserver".
- [ ] Accept a booking on another table than the proposed one, find it in the agenda, mark the customer as arrived, then free the table.
- [ ] In the client app, open that restaurant: "Réserver" is there. Switch bookings off, reload: the message replaces it.
- [ ] In Bookings, close bookings in the settings: the day says why customers cannot book. Open them again.
- [ ] In "Mes tables", tap "+": a table of that size is added. Change a rule: it is still changed after closing the app.
- [ ] "Voir comme un client" shows the same times as the client app for the same day and number of guests.
- [ ] Read a chat, go back: Messages has no back arrow. In Promotions, swipe a finished offer left, then another right.
- [ ] Add a booking for a customer who calls ("+" in Réservations) and find it in the agenda and on the web panel.
- [ ] Accept a booking about two hours ahead: the card with the countdown appears on a locked Android phone and a locked iPhone, rings 30 minutes before, says the table is ready at the time, and disappears when the restaurant marks the customer as arrived.
- [ ] Have an order and a booking at the same time: each keeps its own card, and a tap opens the right one.
- [ ] The evening before, open the alert, tap "Je viens": the restaurant sees "Confirmée". Then switch the booking reminders off in Notifications.
- [ ] Sign in on a second phone: the first one is signed out.
- [ ] Turn notifications off in the phone settings: the app says so.

## 4. Deleting an account

- [ ] Restaurant staff: deleting removes only that person; the restaurant stays open.
- [ ] Restaurant owner with an order in progress: refused, with the reason.
- [ ] Restaurant owner without open work: the restaurant closes and disappears from the customer app.
- [ ] Customer and rider: deletion works, and the phone number can register again.
- [ ] A new number without a restaurant: sign in, delete from the "Aucun restaurant" screen, then register with the same number.
- [ ] A wrong password is refused.

## 5. Calls and tracking

- [ ] Customer and rider call each other in the app, with the other phone locked.
- [ ] The rider's phone stays locked for 10 minutes during a delivery: the customer still sees the rider move.

## 6. Every app

- [ ] French and English, on a small phone, with large text in the phone settings.
- [ ] Permissions refused (location, camera, notifications): the app explains and keeps working.
- [ ] Log out, then sign in with another account: nothing of the first one remains.
