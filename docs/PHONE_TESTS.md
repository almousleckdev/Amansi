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
- [ ] Create a promotion on one dish: the example shows what the customer pays. Order that dish: the checkout shows the discount, and the menu shows the old price crossed out.
- [ ] As an admin, pause that promotion: the restaurant receives the reason and cannot put it back online.
- [ ] Tap "Refaire" on a finished promotion and publish it again.
- [ ] As an admin, open Growth, Coupons: enter the welcome coupon and switch it on. A new customer opens the home screen: the gift shows once, and is in Profile, "Mes coupons".
- [ ] Order with that coupon: it is already applied at checkout, and the customer can choose none. Cancel the order: the coupon can be used again.
- [ ] In the admin panel, Growth, Campaigns: give an event its dates, then create a campaign with a customer title for it. In the restaurant app, that event proposes its name and dates; publish it. The customer home then shows the banner under the categories, and it opens the event page.
- [ ] In the admin panel, set the low price amount: "Petits prix" appears on the customer home with the promoted dishes at that price or less. Empty it: the block disappears.
- [ ] Customer home: tap a promoted dish. Its restaurant opens on that dish, and the cart shows "Vous économisez".
- [ ] Offer "1 acheté, 1 offert" on one dish: order two, one is free; order three, one is free.
- [ ] Offer "Menu à prix fixe" on two dishes: the restaurant page shows the menu card, its button puts both dishes in the cart, and the checkout charges the menu price plus any paid option.
- [ ] Create and change the same promotions in the restaurant web panel: dishes, days, hours and event are kept.
- [ ] With a default address near a restaurant in promotion, between 9:00 and 20:00: one alert arrives and opens the restaurant. Switch it off in Profile, Notifications: no other comes.
- [ ] Approve a restaurant: it appears under "Nouveaux restaurants" near its address once it is open and has dishes.
- [ ] Answer a customer in the chat, then a review and a booking.
- [ ] With no table saved, open Réservations: the start page appears. Add tables, then check that the client app shows "Réserver".
- [ ] Accept a booking on another table than the proposed one, find it in the agenda, mark the customer as arrived, then free the table.
- [ ] In the client app, open that restaurant: "Réserver" is there. Switch bookings off, reload: the message replaces it.
- [ ] In Bookings, close bookings in the settings: the day says why customers cannot book. Open them again.
- [ ] In "Tables et QR codes", tap "Ajouter des tables": the new tables appear in their area. Change a rule: it is still changed after closing the app.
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

## Bookings and messages

- [ ] Customer: choose several dishes in one go, with options, then send a request. The Bookings tab shows it first.
- [ ] Restaurant: the request is in the green card of the day, with the proposed table. Accept it: the customer sees the table number.
- [ ] Restaurant: open the booking, give another table with a word. The customer gets an alert, a notice on the booking, and the change and the word in the chat.
- [ ] Both sides open the chat from the booking and write. Tap the booking at the top of the chat: it opens.
- [ ] Mark the customer as left: the chat can still be read, but not written in.
- [ ] Add a booking from the restaurant app: it has no chat button.

## Table QR codes

Deploy the server and the website before printing the first card.

- [ ] Restaurant: add tables 1 to 10 in one go, print the cards (1, 4 and 9 per page) on a real printer, and scan one from a meter away.
- [ ] Customer, signed out: scan a table with "+" in the app. The dialog shows the restaurant and the table; "Voir le menu" opens the menu.
- [ ] In a dark room, turn the light on in the scanner: the code is read, the frame turns green and one "tink" is heard. Leave the scanner: the light goes off. On a muted iPhone there is no sound; music keeps playing.
- [ ] Scan the same card with the phone's own camera, app closed then app open: the app opens on the table, on iPhone and Android.
- [ ] Scan it on a phone without the app: the website explains how to install it.
- [ ] Replace the code of a table: the old card says it no longer works, the new one works.
- [ ] Scan a friend's invitation with the same "+": it still works.
- [ ] Restaurant tab: "Tables et QR codes" opens the tables by area. Tap one: save its card. It is in the photos of the phone, on iPhone and Android. Refuse the photo permission once: the message says what to do.
- [ ] Customer and restaurant bookings: the day and the hour open the picker of the phone (wheel on iPhone, calendar and list on Android); a full hour is not offered.
- [ ] Customer: on a booking, the message icon opens the chat and the route icon opens the maps app.
- [ ] The profile of the customer, the rider and the restaurant look the same below the header; every tile opens.

## Orders at the table

Deploy the server first. Use one iPhone and one Android phone. "Commander à table" is on as soon as a table exists; switch it off once and check that the client only sees the menu.

- [ ] Customer, signed out: scan a table, add dishes, "Voir ma commande", choose cash. Sign-in comes only now, and the dishes are still there after it.
- [ ] Restaurant: the order rings and shows "Table 5" and "Espèces". Accept it, start cooking, serve it. The customer sees each step and gets an alert.
- [ ] Customer: "Ajouter des plats", this time paying in the app. The restaurant sees "Payé" only after the payment.
- [ ] Refuse an order already paid in the app, with a reason: the customer gets the reason and the full refund.
- [ ] A second customer scans the same table: "Rejoindre la table". Accept from the first phone, and another time from the restaurant. Refuse twice: they cannot ask again.
- [ ] Two people at one table order: each sees the other's first name and dishes, and can cancel only their own order.
- [ ] One pays "Mes plats", the other "Toute la table". While one is paying, the other sees "est en train de payer". Each receipt shows what that person paid.
- [ ] Restaurant: "Encaisser une personne", then "Encaisser toute la table". Remove someone who owes nothing.
- [ ] Customer: "Appeler le serveur" with a reason. The restaurant rings, app open and app closed, and the table is first in Salle. "J'y vais": the customer sees "Le serveur arrive".
- [ ] Book a table with dishes, have it accepted, arrive and scan it: the arrival is recorded and the dishes wait in the order. Scan another table: "Votre table est la ...".
- [ ] One hour after a visit, in the day: the customer is asked for a review. Write it with the three marks and a photo. The restaurant sees "Sur place" in the app and on the website.
- [ ] Restaurant: "Encaisser en espèces" shows the exact amount and calculates the change. Collect, correct it with a reason, collect again.
- [ ] As staff, without the owner's switch: no button to collect. With it: the button is there.
- [ ] Free the table. Try before the cash is collected: it is refused. Try "Parti sans payer" with a reason on another table.
- [ ] Customer: save and share the receipt. It is in the photos, and the visit is in "Reçus" of the profile.
- [ ] Restaurant, Revenus: "Espèces encaissées" is apart and the balance did not grow with the cash.
- [ ] Airplane mode while ordering, then retry: only one order exists.
- [ ] Customer, after a cash order is served: "Payer" shows the whole amount. Pay in the app: the restaurant gets an alert, sees the table paid and can free it.
- [ ] Customer: start paying in the app and go back. The amount is due again and the restaurant can collect the cash.
- [ ] Customer: "En espèces", "Prévenir le serveur". The restaurant gets an alert and sees "Veut payer en espèces" in Salle. Collect: the money of the day in the Restaurant header grows.
- [ ] Customer: "Mes réservations" in the profile shows what is coming, then the past. The "Réserver" tab shows the dishes and the note before booking.
- [ ] Restaurant and rider: clear the notifications with the bin. They are gone after a reload.
- [ ] Log out in the three apps: the same dialog.

## Parties, loyalty card and regular customers

- [ ] Customer: on a full day, ask to be told. Cancel a booking from the restaurant: the alert arrives and opens the booking page.
- [ ] Restaurant: add an extra. Customer: tick it while booking. The restaurant sees it with its price.
- [ ] Customer: ask for a party of 40. Restaurant: answer with a proposal. Customer: accept. The booking is in both apps.
- [ ] Customer: "Réserver à nouveau" and "Commander à nouveau", with a basket that is not empty: the app asks first.
- [ ] Restaurant: create the card with 5 visits. A delivered order and a paid table give one stamp a day at most.
- [ ] Customer: with a gift ready, add the dish to the basket: it is free. Pay, then cancel: the gift is back.
- [ ] Restaurant: at the table, tap "Offrir". The bill does not change and the gift is gone from the customer's app.
- [ ] Restaurant: take the gift dish off sale. The app asks for another dish first.
- [ ] Restaurant: "Mes clients" as owner. As an employee, the page is not there.
- [ ] Restaurant: "Bilan des réservations" and "Ventes" show the day's real numbers.

## 6. Every app

- [ ] French and English, on a small phone, with large text in the phone settings.
- [ ] Permissions refused (location, camera, notifications): the app explains and keeps working.
- [ ] Log out, then sign in with another account: nothing of the first one remains.
