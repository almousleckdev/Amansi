# Push notifications

Status: customer and rider apps, and the vendor and admin web panels (confirmed 2026-10-08).

## How it works

1. The app asks for notification permission after login, gets its Firebase token and registers it:
   `PUT /api/v1/customer/devices/push-token` or `PUT /api/v1/driver/devices/push-token` with `{token, platform, locale}`.
2. The backend keeps one token per account in `notifications.device_token` (V80). A new registration replaces the old one, and a token that moves to another account is removed from the first. Logging out calls `DELETE` on the same path.
3. Every notification recorded for a customer or rider (`NotificationPublisher`) is also sent through Firebase after the transaction commits. A token Firebase reports as unregistered is deleted. A push failure never affects the stored notification.
4. The text comes from `PushMessageCatalog` in French or English by the device locale (French by default). It never contains names, addresses, references, reasons or amounts. The data payload carries only `type` and `notificationId`.
5. A tap opens the notifications screen, or the home tab for a delivery offer. A push received while the app is open refreshes the unread count and the lists.

## Web panels (vendor and admin)

- A staff member or admin turns alerts on from a small banner in the dashboard ("Turn on alerts"). The browser permission is asked only after that click. Once allowed, the browser registers itself again on every visit. "Not now" hides the banner for the visit.
- Token registration goes through the panel's BFF route `/api/push-token` to `PUT` or `DELETE /api/v1/vendor/devices/push-token` or `/api/v1/admin/devices/push-token` with platform `WEB`.
- Vendor notifications are stored per business, so a restaurant push goes to **every logged-in staff member's browser of that business** (`device_token.business_id`). Admin notifications go to each admin who registered a browser. One browser per account: a new login replaces the previous one.
- Web pushes are data-only. The service worker `public/firebase-messaging-sw.js` shows the system notification when no tab of the panel is focused. When a tab is focused it only tells the page, which refreshes its data and shows an in-app toast. Clicking a notification focuses or opens the panel on the page named by the `path` the backend sent (`/orders/active`, `/delivery/live`, ...). Paths are checked to start with a single `/`.
- Events pushed today: vendor new paid order, customer cancellation, table request, new review, subscription changes; admin delivery code locked and dispatch failed (no rider found).
- Logging out calls the backend to remove the browser token, then deletes the Firebase token.
- Configuration lives in each panel's `.env.local` (gitignored, see `.env.example`): `NEXT_PUBLIC_FIREBASE_API_KEY`, `..._AUTH_DOMAIN`, `..._PROJECT_ID`, `..._STORAGE_BUCKET`, `..._MESSAGING_SENDER_ID`, `..._APP_ID` and `NEXT_PUBLIC_FIREBASE_VAPID_KEY` (Firebase console, Project settings, Cloud Messaging, Web Push certificates). Use the vendor web app id for the vendor panel and the admin web app id for the admin panel. Without them the panel shows no banner and registers nothing.
- Browsers only allow push on HTTPS or `localhost`.

## Setup you must do once

Backend:
- Firebase console, Project settings, Service accounts, Generate new private key. Save the JSON outside the repository.
- Set `AMANSI_FIREBASE_CREDENTIALS_PATH` to its path (see `backend/.env.example`). Without it the backend logs that push is not configured and sends nothing.

Apps (each app, once per machine; these files are gitignored):
- `google-services.json`, `GoogleService-Info.plist` and `lib/firebase_options.dart` come from `flutterfire configure`.
- iOS: upload an APNs authentication key (.p8) to Firebase, Project settings, Cloud Messaging. Enable the Push Notifications capability for the app id in the Apple developer account. The project already declares the `aps-environment` entitlement and the `remote-notification` background mode.
- iOS simulators cannot get a Firebase token; test pushes on a real iPhone. Android emulators with Google Play services work.

## Customer delivery events

The customer is notified (in-app and by push) when a rider is assigned (by accepting an offer or by an admin assigning by hand), when the order is picked up, when the rider has arrived at the customer, and when a refund has been sent. Delivered and cancelled orders were already covered by the order status notifications. A repeated or refused delivery step never notifies twice, and a refund is announced once even if both the provider call and its webhook confirm it. The lock-screen text for "rider arrived" does not contain the delivery code.

## Adding a push for a new event

Record a `Notification` through `NotificationPublisher` for the customer or rider and add its texts in `PushMessageCatalog`; the catalog switch is exhaustive, so a new `NotificationType` does not compile without them.

## Alerts while the app is open (2026-10-10)

Android never shows a Firebase notification while the app is in the foreground, so both mobile apps show one themselves. `PushListener` takes an `AlertPresenter` (production: `LocalAlertPresenter`, built on `flutter_local_notifications`, using the `amansi_alerts` channel and the `ic_stat_notification` icon). A push that arrives in the foreground is shown through it, and tapping that alert opens the same screen as tapping a push.

A chat message normally reaches an online user over the socket and the server sends no push, so `ChatConnectionScope` hands such a message to the app (`chatIncomingMessageHandlerProvider`), which raises a generic "New message" alert, unless that conversation is already open. The same rule hides a chat push whose conversation is open. The alert text stays generic, like the lock-screen push.

Both apps need core library desugaring (`isCoreLibraryDesugaringEnabled` in `app/build.gradle.kts`) for the plugin.

The backend now logs every push decision: `push <TYPE> to N device(s)`, `push <TYPE> to a <PLATFORM> device: <outcome>`, `push … recipient has no registered device`, and `chat push skipped …` with the reason (recipient connected, or already notified in the last 20 seconds).

## Notification settings in the customer app (2026-10-10)

Profile → My features → Notifications opens a screen with a push switch and the state of the phone permission. The switch is stored on the device (`amansi.push.enabled`, on by default). Turning it off unregisters this phone from the pushes and stops the foreground alerts; turning it on asks the phone for permission and registers again. The screen also says whether the phone allows notifications and, when it blocks them, explains that and opens the phone settings (Android needs this after the permission was refused). The same screen opens from Settings. Profile → My features → Language opens the language choice.

This replaces the earlier decision that users only switch notifications off in the phone settings. The rider app does not have the switch yet.
