# Push notifications

Status: customer and rider apps, and the vendor and admin web panels (confirmed 2026-10-08).

## How it works

1. The app asks for notification permission after login, gets its Firebase token and registers it:
   `PUT /api/v1/customer/devices/push-token` or `PUT /api/v1/driver/devices/push-token` with `{token, platform, locale}`.
2. The backend keeps one token per account in `notifications.device_token` (V80), except for a restaurant account, which keeps one phone and one browser (V100, see "Restaurant accounts" below). A new registration replaces the old one, and a token that moves to another account is removed from the first. Logging out calls `DELETE` on the same path. The phone that rings for voice calls is kept apart in `notifications.call_device` (V95), see `docs/DOMAIN_MODEL.md` §26; removing the push token removes it too.
3. Every notification recorded for a customer or rider (`NotificationPublisher`) is also sent through Firebase after the transaction commits. A token Firebase reports as unregistered is deleted. A push failure never affects the stored notification.
4. The text comes from `PushMessageCatalog` in French or English by the device locale (French by default). It never contains names, addresses, references, reasons or amounts. The data payload carries only `type` and `notificationId`.
5. A tap opens the notifications screen, or the home tab for a delivery offer. A push received while the app is open refreshes the unread count and the lists.
6. In the customer app a notification opens a detail page, with a button to the order or the invitations when there is one. The bin icon clears the whole list after a confirmation (`DELETE /api/v1/customer/notifications`): the rows are hidden, not deleted, and the account deletion still erases them.

## Unread marks and details in the apps (2026-12-29)

- The bell and the chat icon on the home screen of both apps show the number of unread items (`99+` above 99).
- In the list, an unread notification has a tinted row, a bold title and a dot. Opening the list marks everything as read on the server; the marks stay for that visit until a notification is opened.
- A tap on a notification opens its detail screen in both apps, with the facts it carries and a button to the order, invitations, earnings, deliveries or home.

## Unread number on the app icon (2026-12-29)

- A push to an iPhone carries the number of unread notifications plus unread chat messages (`UnreadCounter`), so the icon is right while the app is closed. When the number cannot be read, the push is sent without it.
- While the app runs, it sets the same number itself (`UnreadOnAppIcon`, small plugin in `packages/push_messaging/ios`) and removes it when everything is read or the person signs out.
- Android launchers count the alerts still in the notification tray. When everything is read, both apps remove their own alerts (`AlertPresenter.clearAlerts`). Call notices use another channel on Android and stay.
- Opening a push marks that notification as read, and reading a conversation refreshes the number even when the chat is closed at once.

## Order tracking on the lock screen (2026-12-29)

- One silent card per running order follows it from the kitchen to the door: chef cooking, looking for a rider, rider going to and at the restaurant, rider coming, rider arrived. Before a rider is assigned the row goes from the restaurant to the home; after that the rider passes the restaurant on the way to the home. While cooking, the card gives the promised time. It is removed when the order is delivered, refused or cancelled. A tap opens the order tracking screen.
- The backend is the only source of the card. `OrderProgressCards` computes it from the current order and delivery at each change (`OrderProgressed`, `DeliveryMilestoneReached`, `DeliveryRiderReleased`), so a late or repeated event never moves it back. The card names the restaurant, by decision of the Project Owner, and never contains the delivery code.
- The open app reads the same card on `GET /api/v1/customer/order-progress/{orderId}`, which covers a missed push.
- Android: a Firebase data message `ORDER_PROGRESS`, shown by the plugin in `packages/order_progress` on its own channel, also while the app is closed. The chef moves continuously; the rider is the picture of the map. Older messages than the shown card are ignored. The card removes itself after three hours without news.
- iPhone: a Live Activity (iOS 16.2 or later), drawn by the `OrderProgress` widget extension in `apps/user/ios` and updated directly through Apple with the key already used for calls. The phone registers its start token on `PUT /api/v1/customer/order-progress/iphone` (iOS 17.2 or later) and each activity on `PUT .../{orderId}/iphone`. Apple allows no endless animation there: the chef and the rider move only when the order changes.
- Before iOS 17.2 the card starts only when the app is opened during the order. If the person force-quits the app, iOS does not wake it for the new activity, so a card started by push may stay on its first step until the app is opened.
- Tokens (`notifications.activity_device`, `notifications.order_activity`) belong to one account and one sign-in, and are erased on sign-out and with the account. An activity token is also erased when the order closes, or after a day.

### Table bookings on the same card (V112)

- `ProgressCard` serves an order or a booking (`ProgressSubject`); each keeps its own card. `BookingReminderJob` looks every 30 seconds (`amansi.booking.reminder-scan-interval`) and publishes `BookingReminderDue`; `ProgressCardListener` and the two recorders send.
- Steps: table soon (2 hours before), time to leave (30 minutes before, with a sound), table ready, closed (30 minutes after, or when the customer arrives, cancels or changes the booking). The countdown runs on the phone. The card shows the restaurant, the time and the number of people only.
- Android: data message `BOOKING_PROGRESS`; "time to leave" uses its own channel, `amansi_booking_reminders`. An unchanged card is not posted again, so a refresh never cuts the sound.
- iPhone: the same Live Activity, with `subject` in its attributes. `notifications.order_activity.order_id` holds the id of the order or of the booking. When the card cannot be started or updated, "table soon" and "time to leave" arrive as an ordinary alert (`BOOKING_REMINDER`).
- The evening-before alert opens the booking, where "Je viens" and "Modifier" are: the notification itself has no buttons.
- Endpoints: `GET /api/v1/customer/booking-progress`, `GET .../{bookingId}`, `PUT .../{bookingId}/iphone`, `POST /api/v1/customer/bookings/{bookingId}/confirm`, `GET` and `PUT /api/v1/customer/booking-reminders`.

## Voice calls in the apps

- `MISSED_CALL` is an ordinary notification, sent when a call was not answered and the called person is not in the app. A tap opens the conversation, where the call can be tapped to call back.

- `INCOMING_CALL` and `CALL_ENDED` are never shown as ordinary notifications. On Android they arrive as Firebase data messages: a closed app shows the system call notice from its background handler, and declining there tells the backend without opening the app.
- On iPhone the call arrives as a VoIP push and is shown with Apple's call screen by the small plugin in `packages/calls/ios`. The app registers for it only while signed in with notifications on. The Flutter engine therefore starts at launch (`AppDelegate`), also without a window.
- The phone is registered on `devices/call-token` after sign-in. An iPhone reports `SANDBOX` or `PRODUCTION` from its own signing profile.
- iPhone sign-in tokens are readable after the first unlock since the restart, so a call can be answered on a locked phone. Tokens saved by an older version are moved once.

## Web panels (vendor and admin)

- A staff member or admin turns alerts on from a small banner in the dashboard ("Turn on alerts"). The browser permission is asked only after that click. Once allowed, the browser registers itself again on every visit. "Not now" hides the banner for the visit.
- Token registration goes through the panel's BFF route `/api/push-token` to `PUT` or `DELETE /api/v1/vendor/devices/push-token` or `/api/v1/admin/devices/push-token` with platform `WEB`.
- Vendor notifications are stored per business, so a restaurant push goes to **every logged-in staff member's browser of that business** (`device_token.business_id`). Admin notifications go to each admin who registered a browser. One browser per account: a new login replaces the previous one.
- **Restaurant accounts** (confirmed 2026-12-29): one phone and one browser at the same time, both alerted. A second phone replaces the first and a second browser replaces the first. Each row keeps the login it was registered with (`session_id`), and a device whose login ended is no longer alerted. When the login cannot be checked, the alert is sent anyway. `DELETE` on the vendor path removes only the calling device.
- Web pushes are data-only. The service worker `public/firebase-messaging-sw.js` shows the system notification when no tab of the panel is focused. When a tab is focused it only tells the page, which refreshes its data and shows an in-app toast. Clicking a notification focuses or opens the panel on the page named by the `path` the backend sent (`/orders/active`, `/delivery/live`, ...). Paths are checked to start with a single `/`.
- Events pushed today: every restaurant event listed in "Who is told about what" below; admin delivery code locked and dispatch failed (no rider found).
- Rider: `DRIVER_SET_OFFLINE` (2026-12-23) when the server closes an online session because no position arrived for the heartbeat timeout; a tap opens the home tab.
- Rider applicant: `DRIVER_APPLICATION_APPROVED` and `DRIVER_APPLICATION_REJECTED` (2026-12-29) when an admin decides. An applicant has no rider session yet, so the waiting screen registers the phone at `/api/v1/driver/profile/push-token` with the onboarding token. The text never contains the refusal reason.
- Restaurant applicant (2026-12-30): the phone registers at `/api/v1/vendor/devices/push-token` right after the registration. The server accepts it whatever the status of the restaurant, so an approval, a refusal or a suspension reaches the phone. Before this, a pending restaurant was answered 403 and never alerted. An iPhone that gets its Firebase token late now registers when the token arrives.
- Logging out calls the backend to remove the browser token, then deletes the Firebase token.
- Configuration lives in each panel's `.env.local` (gitignored, see `.env.example`): `NEXT_PUBLIC_FIREBASE_API_KEY`, `..._AUTH_DOMAIN`, `..._PROJECT_ID`, `..._STORAGE_BUCKET`, `..._MESSAGING_SENDER_ID`, `..._APP_ID` and `NEXT_PUBLIC_FIREBASE_VAPID_KEY` (Firebase console, Project settings, Cloud Messaging, Web Push certificates). Use the vendor web app id for the vendor panel and the admin web app id for the admin panel. Without them the panel shows no banner and registers nothing.
- Browsers only allow push on HTTPS or `localhost`.

## Setup you must do once

Backend:
- Firebase console, Project settings, Service accounts, Generate new private key. Save the JSON outside the repository.
- Set `AMANSI_FIREBASE_CREDENTIALS_PATH` to its path (see `backend/.env.example`). Without it the backend logs that push is not configured and sends nothing.

Apps (each app, once per machine; these files are gitignored):
- `google-services.json`, `GoogleService-Info.plist` and `lib/firebase_options.dart` come from `flutterfire configure`.
- iOS: upload an APNs authentication key (.p8) to Firebase, Project settings, Cloud Messaging, **for each of the three Apple apps** (`com.amansi.user`, `com.amansi.rider`, `com.amansi.vendor`). The same key file serves all three, but Firebase asks for it per app; without it Firebase refuses the push and the backend logs `THIRD_PARTY_AUTH_ERROR`. Enable the Push Notifications capability for the app id in the Apple developer account. The project already declares the `aps-environment` entitlement and the `remote-notification` background mode.
- iOS simulators cannot get a Firebase token; test pushes on a real iPhone. Android emulators with Google Play services work.

## Customer delivery events

The customer is notified (in-app and by push) when a rider is assigned (by accepting an offer or by an admin assigning by hand), when the rider reaches the restaurant (`RIDER_AT_RESTAURANT`, 2026-12-27), when the order is picked up, when the rider has arrived at the customer, and when a refund has been sent. Delivered and cancelled orders were already covered by the order status notifications. A repeated or refused delivery step never notifies twice, and a refund is announced once even if both the provider call and its webhook confirm it. The lock-screen text for "rider arrived" does not contain the delivery code.

## Delivery offers ring (2026-12-27)

`NEW_DELIVERY_OFFER` carries `ringSeconds`, the time left on the offer, which is also the push lifetime. Android receives a high-priority data message and the rider app raises the alert itself (`ringInBackground` when the app is closed or behind another app): channel `amansi_offers`, ring sound repeated until the rider answers or the offer ends. An iPhone receives an alert with the bundled 27-second `offer_ring.caf`, marked time-sensitive (the entitlement for it is not added yet, so a Focus mode can still silence it). Accepting, declining or losing the offer in the open app stops the ring.

While the rider app is running, `OfferRinger` keeps the ring going: the notification cannot be swiped or tapped away, and the app raises it again when the rider comes back without having answered. It rings only while an offer is unanswered.

An older rider build does not show these data messages in the background on Android, so release the rider app before or together with this backend.

## Arrival at the customer (2026-12-27)

`RIDER_ARRIVED` carries `orderId`. The customer app raises the arrival alert itself while it follows the order, so it also works when no push comes, and a push for the same arrival is not shown twice. Tapping a delivery push opens the tracking of that order.

## The restaurant panel announces new orders (2026-12-27)

While a paid order waits for an answer, `NewOrderAlert` (every page of `web/vendor`) shows a bar, plays a chime and says in French "Vous avez une nouvelle commande de …" with the customer's name, again and again until the order is accepted or rejected. It checks every 5 seconds, also in a background tab, and only one open tab speaks. Browsers block sound until the person has clicked in the page; until then the bar offers "Enable sound". The voice is the one installed on the computer or in the browser. Only staff with `ORDER_READ` hear it.

## Who is told about what (2026-12-30)

Every line is an in-app notification and a push. The lock screen never shows a name, address, order reference, reason or amount; those are only in the app.

| Restaurant | Customer | Rider |
|---|---|---|
| New paid order (rings) | Order accepted, refused, preparing, ready, delivered, cancelled by the restaurant | New delivery offer (rings) |
| Order cancelled by the customer | Order cancelled because the restaurant never answered | Delivery cancelled, assigned by an admin, code unlocked |
| Order cancelled because nobody answered | Rider assigned, at the restaurant, order picked up, rider arrived | Earning added, tip received |
| Rider found, at the restaurant, order collected, order delivered | Rider gave the order up, another is being looked for | Withdrawal paid or refused |
| Rider gave the order up, no rider found | Refund sent | Application accepted or refused |
| Booking asked, changed or cancelled by the customer, or still waiting after one hour; confirmed by the customer, morning summary, one hour before, attendance to record | Booking accepted, declined, cancelled by the restaurant, or closed without an answer; given another table (`BOOKING_TABLE_CHANGED`); your table tomorrow | Account suspended, reactivated, deactivated |
| New order at a table (rings), cancelled by the customer, closed without an answer, wants to pay in cash (`TABLE_CASH_ASKED`), paid in the app at the end (`TABLE_BILL_PAID`), calls the waiter (`TABLE_WAITER_CALLED`, rings 60 seconds), someone asks to join (`TABLE_JOIN_ASKED`) | Order at the table accepted, served, refused, closed without an answer, refunded; someone asks to join, your request accepted or refused, the waiter is coming; a tap opens the table (`visitId`) | |
| Party asked (`PARTY_REQUESTED`), still waiting after one day (`PARTY_STILL_WAITING`), proposal accepted (`PARTY_ACCEPTED`), cancelled (`PARTY_CANCELLED`) | Party: proposal received, declined, closed without an answer (`PARTY_PROPOSED`, `PARTY_DECLINED`, `PARTY_UNANSWERED`); a table opened (`TABLE_OPENED`, not from 22:00 to 8:00) | |
| | Loyalty gift won (`LOYALTY_GIFT_WON`), ends in 7 days (`LOYALTY_GIFT_ENDS_SOON`) | |
| New review | Reply to a review; how was your visit (`VISIT_REVIEW_ASKED`, one hour after, not from 21:00 to 9:00, one reminder) | Help request dealt with |
| Subscription due soon, due, unpaid, paid | Invitation unlocked, joined, rewarded | Set offline |
| Application accepted or refused; restaurant suspended, reactivated, deactivated | Account blocked, unblocked; a promotion or a new restaurant near you | |
| Promotion or coupon paused by Naddina, with the reason (`OFFER_PAUSED`) | | |
| New message | New message, missed call | New message, missed call |

- Restaurant deliveries: `RestaurantDeliveryNotificationRecorder`. Account and offers: `RestaurantAccountNotificationRecorder`.
- Subscription: `SubscriptionReminderJob` tells a restaurant once, `amansi.subscription.reminder-days` (3, confirmed 2026-12-30) before the due date, and once when the payment is due. `V102` remembers which due date was announced, so two servers never remind twice. A suspended restaurant is not reminded.
- Promotions and openings (V118): `NewsJob` looks every 30 seconds (`amansi.news.scan-interval`) at the next 100 customers, each at most once an hour, and publishes `RestaurantNews`; `CustomerNotificationRecorder` writes `PROMOTION_NEARBY` or `RESTAURANT_OPENED_NEARBY`. At most two promotions and one opening in seven days, one a day, from 9:00 to 20:00 in Mali. The lock screen names no restaurant. A tap opens the restaurant. The switch is `GET` and `PUT /api/v1/customer/restaurant-news`.
- A message to a restaurant also reaches its phone when the web panel is open, because the panel being open does not mean that anybody is looking at it.
- Deliberately not sent: "the rider is at the customer's door" to the restaurant; a rider's own rating, which the rider app does not show.
- A blocked customer and a suspended rider are signed out by the server, but their phone still receives that last alert.

## Adding a push for a new event

Record a `Notification` through `NotificationPublisher` for the customer or rider and add its texts in `PushMessageCatalog`; the catalog switch is exhaustive, so a new `NotificationType` does not compile without them.

## Alerts while the app is open (2026-10-10)

Android never shows a Firebase notification while the app is in the foreground, so both mobile apps show one themselves. `PushListener` takes an `AlertPresenter` (production: `LocalAlertPresenter`, built on `flutter_local_notifications`, using the `amansi_alerts` channel and the `ic_stat_notification` icon). A push that arrives in the foreground is shown through it, and tapping that alert opens the same screen as tapping a push.

A chat message normally reaches an online user over the socket and the server sends no push, so `ChatConnectionScope` hands such a message to the app (`chatIncomingMessageHandlerProvider`), which raises a generic "New message" alert, unless that conversation is already open. The same rule hides a chat push whose conversation is open. The alert text stays generic, like the lock-screen push.

Both apps need core library desugaring (`isCoreLibraryDesugaringEnabled` in `app/build.gradle.kts`) for the plugin.

The backend now logs every push decision: `push <TYPE> to N device(s)`, `push <TYPE> to a <PLATFORM> device: <outcome>`, `push … recipient has no registered device`, and `chat push skipped …` with the reason (recipient connected, or already notified in the last 20 seconds).

## New orders ring at the restaurant (2026-12-29)

- `NEW_ORDER` carries `orderId` and `ringSeconds`, the time left to answer, which is also the push lifetime: an order that can no longer be answered is not announced late.
- `notifications.order_ring` (V101) keeps one row per waiting order. `OrderRingJob` looks every 10 seconds (`amansi.orders.ring-scan-interval`) and rings the restaurant's phones again every 2 minutes (`amansi.orders.ring-interval`). Before each ring it asks `UnansweredOrders` whether the order is still waiting; an answered, cancelled or expired order loses its row. A row is claimed with `skip locked`, so two servers never ring twice. Repeats reuse the first notification: nothing is added to the list, and an iPhone replaces the earlier alert (`apns-collapse-id`).
- Repeats go to phones only. The browser is alerted once and the open web panel has its own chime.
- While the restaurant app is open, `OrderRinger` rings without stopping until every waiting order is answered or out of time. When the app goes behind, it leaves the ringing to the server. Coming back, it reads the orders first, then rings only if one is still waiting.
- Android plays the 27-second `order_ring.wav` on the channel `naddina_orders` (`RingStyle.order`). An iPhone plays the same `offer_ring.caf` as the rider app, at most 27 seconds for each alert.
- `RepeatingAlert` in `packages/push_messaging` holds the ringing logic of both the rider and the restaurant app.
- When notifications are blocked on the phone, the orders page says so, because nothing can ring.
- The restaurant app needs its own Firebase registration (`flutterfire configure` in `apps/vendor`, ids `com.amansi.vendor`). Without the generated files it does not build.

## Notification settings in the customer app (2026-10-10)

Profile → My features → Notifications opens a screen with a push switch and the state of the phone permission. The switch is stored on the device (`amansi.push.enabled`, on by default). Turning it off unregisters this phone from the pushes and stops the foreground alerts; turning it on asks the phone for permission and registers again. The screen also says whether the phone allows notifications and, when it blocks them, explains that and opens the phone settings (Android needs this after the permission was refused). The same screen opens from Settings. Profile → My features → Language opens the language choice.

This replaces the earlier decision that users only switch notifications off in the phone settings. The rider app does not have the switch yet.
