# Rider online background location (RT-001)

Status: draft, awaiting Project Owner approval of this spec. The decisions below were approved in conversation on 2026-12-23.
Finding: `REVIEW.md` RT-001. Risk: `docs/RISK_REGISTER.md` 28.

## Problem

While a rider is online but not on a delivery, location is sent by a Dart timer that stops when the app is in the background or the screen is locked. After 90 seconds without a fix the position expires, the rider is no longer a dispatch candidate and the online session is closed, without the rider knowing.

## Decisions (approved 2026-12-23)

| # | Decision |
|---|---|
| 1 | The background location session runs for the whole online period, not only during a delivery. |
| 2 | Idle (online, no delivery): a fix is sent every 30 seconds, or sooner once the rider has moved 50 metres, at reduced accuracy. |
| 3 | On a delivery: unchanged, highest accuracy, every 4 seconds. |
| 4 | When the server closes a lapsed session, the rider receives a push: "Vous êtes hors ligne — ouvrez l'app pour recevoir des commandes." |
| 5 | A one-time battery screen, shown the first time the rider goes online on Android, explains why and opens the system battery settings. It does not request the battery-optimisation exemption permission. |
| 6 | Not included: automatic offline after a long idle time (not decided). |

## Behaviour

**Rider app**
- `LocationHeartbeat` starts the position stream with the background configuration whenever the rider is online. Idle uses medium accuracy and a 50 m distance filter; delivery uses best accuracy and the 4 s interval. Switching between the two restarts the stream with the new settings.
- Idle sending: the newest fix is sent when 30 s have passed since the last send, or immediately when the stream reports a move of 50 m or more. The existing `LatestFixSender` (one sender, bounded retry, newest only) and `LocationFixFilter` stay.
- Android: the existing geolocator foreground service (type `location`) runs while online, with a persistent notification. Idle text: "Vous êtes en ligne — vous recevrez les commandes". Delivery keeps its current text. Started from the Go online tap, while the app is visible, as Android 12+ requires.
- iOS: continuous updates with `allowBackgroundLocationUpdates` and the background indicator while online; `pauseLocationUpdatesAutomatically` stays false.
- Permissions unchanged: "while using the app" only, no `ACCESS_BACKGROUND_LOCATION`.
- The location disclosure text says the position is shared "while you are online", not only during deliveries. Riders who accepted the old text see the new one once.
- Battery screen (Android only, once per install, after the disclosure): short explanation, a button that opens the system battery settings for the app through the existing `external_actions`, and "Plus tard". The choice is stored on the device.

**Backend**
- `DriverPresenceService.closeLapsedSessions` publishes a `DriverSessionLapsed(driverId)` event for each session it closes.
- `notifications` records `NotificationType.DRIVER_SET_OFFLINE` for the rider from that event, with the French and English texts in `PushMessageCatalog`. The text names no person and no place. A tap opens the home tab.
- No change to the 90 s heartbeat timeout, the Redis position storage, dispatch rules or tracking.

## Out of scope

Auto-offline, the offer alert (RT-002/RT-003), push retry (NOTIF-001), Firebase project setup (done by the Project Owner if missing, per `docs/PUSH_NOTIFICATIONS.md`).

## Documents to update with the change

`LIVE_TRACKING.md` (decision 1 and client behaviour), `PRODUCT_REQUIREMENTS.md` (driver location reporting), `RIDER.md` (idle reporting), `PUSH_NOTIFICATIONS.md` (new type), `REVIEW.md` RT-001 status, risk 28.

## Tests (written first)

- Rider app: going online starts the background stream; going offline stops it; idle sends at 30 s and on a 50 m move, not more often; delivery switches to 4 s and back; the disclosure and battery screen show once; the battery screen is not shown on iOS.
- Backend: closing a lapsed session publishes `DriverSessionLapsed` once per session; the rider gets exactly one `DRIVER_SET_OFFLINE` notification; a rider still reporting is not closed; catalog texts exist in both languages.
- Real device (not automatable, risk 17): screen off for 10 minutes while idle on three Android makes common in Mali and one iPhone; the rider receives an offer and stays online.

## Size

About 350 changed lines across the rider app and two backend modules. If it grows past 400, the backend push (decision 4) ships as its own pull request.
