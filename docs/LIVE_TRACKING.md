# Live rider tracking

How the rider's position travels from the rider app to the customer app and the vendor panel while a delivery is in progress. Approved by the Project Owner on 2026-10-18. Companion documents: `ARCHITECTURE.md` §4a (real-time infrastructure), `CHAT.md` (the other user of the same sockets), `DOMAIN_MODEL.md` §6 and §11 (driver, delivery and dispatch), `MULTI_TENANCY.md`.

## Decisions (confirmed 2026-10-18)

| # | Decision |
|---|---|
| 1 | While a delivery is active the rider app reports a position **every 4 seconds**. While online and idle it reports every 30 seconds, or at once after a move of 50 metres. Revised 2026-12-23 (`REVIEW.md` RT-001): the background location session runs for the whole online period, not only during a delivery, so a rider with the screen off stays a dispatch candidate. |
| 2 | **Only the current position is kept**, in Redis, with a time to live (the heartbeat timeout). No location history is written anywhere: not in Postgres, not in Redis, not in logs. |
| 3 | The customer app shows the rider on the map with the existing delivery scooter picture, moving smoothly to the restaurant and then to the customer. |
| 4 | The vendor panel shows a live map inside each active order with the same rider movement. The map closes by itself when the delivery ends. |
| 5 | The WebSocket infrastructure moves out of `chat` into the `platform` module (`com.amansi.platform.realtime`) so tracking is not coupled to chat. |
| 6 | The rider uplink stays REST (`PUT /api/v1/driver/presence/location`). The downlink to customers and vendors is STOMP over WebSocket. |

## Problems this fixes

| Problem | Cause (found by reading the code, 2026-10-17) | Fix |
|---|---|---|
| The rider stops moving on the map when the phone is locked or the app is in the background | No background location permission, no Android foreground service, no iOS `location` background mode; Dart timers and the position stream stop with the app | Background location with a foreground service on Android and the background location mode on iOS, only while a delivery is active |
| Inaccurate points | Accuracy was never read or sent; `getCurrentPosition()` with default settings in the timer path; no server checks | The app reads accuracy, speed, heading, mock flag and the fix time, drops poor fixes, and the server validates them |
| Gaps after a weak connection | A failed request was dropped silently | A single sender with a bounded retry that keeps only the newest unsent fix |
| The marker jumps backwards | Two concurrent senders; the server stamped its own time and overwrote unconditionally | One sender, a device fix time, and a server compare-and-set that refuses an older fix |
| The customer sees the rider 8 to 11 seconds late and every poll recomputes the route | The customer app polls every 4 seconds | Positions are pushed over WebSocket; the route and arrival window are fetched separately and less often |

## Rider uplink

`PUT /api/v1/driver/presence/location`, only while the driver is online.

Request body (all fields required unless marked optional):

| Field | Meaning |
|---|---|
| `latitude`, `longitude` | The fix, in range |
| `accuracyMeters` | Horizontal accuracy reported by the operating system, greater than 0 |
| `recordedAt` | The time of the fix on the device (ISO instant). This is the ordering key |
| `speedMetersPerSecond` (optional) | Speed, 0 or more |
| `headingDegrees` (optional) | Direction of travel, 0 up to 360 |
| `mocked` | True when the operating system says the fix comes from a mock location provider |

Server rules, in this order. The rules live in the domain type `LocationFixPolicy` and are unit tested without a framework.

1. A mocked fix is refused with `422 LOCATION_MOCKED`.
2. A fix whose `recordedAt` is more than 120 seconds away from the server clock is refused with `422 LOCATION_CLOCK_SKEW`. The rider app tells the rider to check the phone date and time.
3. A fix with `accuracyMeters` above 100 is ignored (the answer is `200` and the stored position is unchanged). The app already drops fixes above 50 metres, except when nothing better went out for 45 seconds.
4. A fix not strictly newer than the stored one (`recordedAt`), or less than 1 second after it, is ignored. This is what removes out-of-order and duplicate requests. The check and the write are one atomic Redis script, so two concurrent requests cannot both win.

The same rules apply to `POST /api/v1/driver/presence/online`, which takes the same body, so the first position of a session carries the same guarantees. A speed plausibility rule (refusing a fix that implies an impossible speed) was considered and left out: it can leave a rider stuck after a real jump (a tunnel, a lost fix), and the accuracy rule already removes the glitch fixes it would target. Beyond the mock flag, defence against deliberate spoofing is out of scope.

An ignored fix is not an error: the answer is `200` with the current presence, so a retried request is harmless. Every ignore is counted by reason in the metrics (`dispatch.location.ignored`, tag `reason`); coordinates are never logged.

Storage: `dispatch:driver-position:{driverId}` holds `latitude,longitude,recordedAtMillis` with the heartbeat timeout (90 seconds) as TTL, and the geo set `dispatch:driver-locations` keeps the position for nearest-driver search. Going offline removes both. Accuracy, speed and heading are not stored: they travel only in the published event. There is no history.

## Downlink

After a fix is accepted, if the driver has a delivery in progress, the backend publishes one event to the destination `/topic/tracking.delivery.{deliveryId}`. `deliveryId` is the `DeliveryTask` id. Events travel through Redis pub/sub (`dispatch:tracking-events`) so every backend instance delivers to its own connections. Pub/sub is fire and forget: nothing is stored.

Event bodies (JSON). Every event has `type` and `deliveryId`:

| `type` | Extra fields | Sent when |
|---|---|---|
| `POSITION` | `latitude`, `longitude`, `accuracyMeters`, `headingDegrees` (when known), `speedMetersPerSecond` (when known), `recordedAt` | An accepted fix while the delivery is in progress |
| `STATUS` | `status` (a `DeliveryStatus`), `occurredAt` | The delivery moves to another step, including back to `UNASSIGNED` when the rider gives it up |
| `ENDED` | `reason`: `DELIVERED` or `CANCELLED`, `occurredAt` | The delivery ended; the client closes the map. `ENDED` always follows the `STATUS` event of the same move |

A client ignores a `POSITION` whose `recordedAt` is not newer than the one it already shows (the fix time is the rider's phone clock, so it is only compared with other positions, never with `occurredAt`).

`POSITION` carries no route and no arrival time. The customer app keeps using `GET /api/v1/customer/orders/{orderId}/delivery` for the road route, the remaining leg and the arrival window, and refreshes it when a `STATUS` or `ENDED` event arrives and every 20 seconds while the socket is up; while the socket is down it polls every 5 seconds, so the screen still works without it. The vendor panel never receives a route, an arrival time or the customer's pin.

### Who sees what, and when

| Viewer | Sees the rider | Does not see |
|---|---|---|
| Customer of the order | From `ASSIGNED` until `DELIVERED` (in progress statuses only) | Other customers' deliveries |
| Vendor staff of the business that owns the order | From `ASSIGNED` until `DELIVERED`, with the restaurant pin | The customer's pin, route, arrival window, delivery code |
| Everyone else | Nothing | |

**Assumption to confirm (PRQ-58):** the vendor keeps seeing the rider after pickup until the delivery ends, as requested ("the same real-time rider movement as customers", "hide once delivered"). Seeing the rider near the customer's home reveals roughly where the customer lives; the vendor already sees the delivery address text. If the Project Owner prefers, the vendor view can end at `PICKED_UP`: the change is one rule in `TrackingVisibility`.

## Real-time authorization

1. **Ticket.** The client asks for a single-use ticket valid for 30 seconds with its normal login:
   - customer: `POST /api/v1/customer/delivery-tracking/ws-ticket`
   - vendor staff: `POST /api/v1/vendor/delivery-tracking/ws-ticket` (needs the `ORDER_READ` permission, tenant scoped)
   The ticket is bound to the login session and to the scope `tracking`. A ticket issued for chat cannot subscribe to a tracking destination and the reverse.
2. **Connect.** STOMP `CONNECT` with the header `ticket` on `/ws`. A new login elsewhere ends the socket (checked on every frame and every 30 seconds).
3. **Subscribe.** The destination `/topic/tracking.delivery.{deliveryId}` is authorised **on every `SUBSCRIBE`**, against the database:
   - the delivery exists, has a driver and is in progress;
   - customer: `delivery.customer_id` equals the identity's customer;
   - vendor: `delivery.business_id` equals the identity's business (tenant isolation);
   - anything else ends the connection, with the same answer whether the delivery does not exist or belongs to someone else, so ids cannot be probed.
4. **Send.** A client cannot send anything on a tracking destination. Tracking has no application destination.
5. **After the delivery.** No `POSITION` is published once the delivery left the in-progress statuses; the `ENDED` event is the last one. A new subscribe to an ended delivery is refused.

Limits: at most 20 subscriptions per socket session and 16 KB per frame (already configured). Production uses `wss` and the allowed origins of the panels (`amansi.realtime.allowed-origin-patterns`).

## Client behaviour

**Rider app.** One notifier owns capture and upload. The phone gives the app a single position stream, so `SharedPositionStream` owns it: the tracking settings always win and the maps only listen. It listens to a position stream with high accuracy and a 5 metre distance filter, drops fixes with accuracy above 50 metres (a fix up to 100 metres is let through when nothing better went out for 45 seconds, so a rider in a poor-signal place does not vanish from the map), and sends at most one fix every 4 seconds during a delivery. While idle the stream uses high (not best) accuracy and a 50 metre distance filter; a fix is sent every 30 seconds, or at once when the rider has moved 50 metres since the last accepted fix. A failed send is retried with backoff; only the newest unsent fix is kept. While the rider is online the app runs an Android foreground service (type `location`) with a persistent notification ("Vous êtes en ligne" while idle, "Livraison en cours" during a delivery), and on iOS the `location` background mode with the system indicator; both stop when the rider goes offline. Switching between idle and delivery restarts the stream with the new settings only while the app is in the foreground; in the background the running stream is kept and is switched when the app returns. Neither needs the "always" location permission: Android lets a foreground service started while the app is visible keep reading location, and iOS keeps updating in the background under "while using the app" with the background indicator. The app therefore declares `FOREGROUND_SERVICE` and `FOREGROUND_SERVICE_LOCATION` but not `ACCESS_BACKGROUND_LOCATION` (which would add a store review). A foreground service cannot be started from the background on Android 12 and later; because the service already runs from the moment the rider goes online, a delivery that begins in the background keeps reporting through it. If the phone kills the app anyway, the server closes the online session after the 90-second heartbeat timeout and the rider receives the push `DRIVER_SET_OFFLINE` ("Vous êtes hors ligne"). The first time a rider goes online on Android, a one-time dialog explains how to exclude Naddina from battery optimisation and opens the app settings. Before the first time a rider goes online, a one-time disclosure dialog explains that the position is shared during deliveries, including when the screen is off.

**Customer app.** Fetch `GET .../delivery` once, open the tracking socket, subscribe, and move the scooter along the received positions with a glide sized to the real interval (4 seconds). If the socket drops it reconnects with a new ticket and fetches the delivery again; while it is down the app falls back to polling the delivery every 5 seconds. `ENDED` makes the app refresh the order so it shows the delivered or cancelled state.

**Vendor panel.** A live map opens inside the order sheet of an order that is ready for pickup and has a rider, from `ASSIGNED`: restaurant pin, rider marker, the rider's first name and the delivery step. The browser gets its ticket through the panel's server route (the access token stays in the httpOnly cookie). On `ENDED` (delivered or cancelled) the map closes by itself and the orders list is refreshed. While the socket is down the panel asks the server for the rider's position every 20 seconds. The map uses the panel's Google Maps key and the Map ID in `NEXT_PUBLIC_GOOGLE_MAP_ID` (needed for the rider marker; Google's demo Map ID is used when it is not set, so create a real one before release).

**Restaurant app.** The same map opens in the details of a ready order that has a rider, with the restaurant pin and the rider, never the customer's position. It shares the socket, parsing and map code with the customer app through `packages/live_tracking`. It also asks the server every 20 seconds, and `ENDED` closes the map and refreshes the orders.

## Failure behaviour

| Situation | Behaviour |
|---|---|
| The position moves by less than 5 m, or slightly backwards on the road | Both apps keep the icon still: it is noise, not movement |
| No road is known | The straight line is only a hint; the icon follows the rider's real positions |
| No fix for 90 seconds | The Redis position expires; the driver is unavailable for new dispatches (existing rule); the customer and the vendor keep seeing the last marker, and after 20 seconds without a new position (counted on the viewer's own clock from the moment the last one arrived) both apps show "the rider's position is not updating at the moment" |
| Redis down | The rider's request fails with the existing `503`; the app retries; no event is published |
| Socket drops | Client reconnects with a new ticket and refetches state; positions received while disconnected are lost by design |
| Two backend instances | Both receive the pub/sub event and deliver to their own sockets |
| Rider phone clock wrong by more than 2 minutes | `LOCATION_CLOCK_SKEW`; the rider is told to fix the phone clock |

## Privacy

The rider's position is personal data. It is shown only to the customer and the vendor of the same delivery while it is in progress, it is never stored as history, and it is never written to logs. The rider is told that location is shared during deliveries (consent screen and the persistent notification). Account deletion needs no new erasure: nothing is kept (`ACCOUNT_DELETION.md`).

## Testing

| Level | What |
|---|---|
| Domain | `LocationFixPolicy` (mock, clock skew, accuracy), `TrackingVisibility` |
| Backend integration (Postgres and Redis containers) | The compare-and-set refuses older and concurrent fixes; presence rules; the customer receives `POSITION`, `STATUS`, `ENDED`; another customer, another business, a rider and an anonymous client are refused on subscribe; a chat ticket cannot subscribe to tracking; subscribe before assignment and after the end is refused; a second login ends the socket; no history key exists in Redis after many fixes |
| Architecture | `ModularityTests` still pass; `chat` and `deliverydispatch` both depend on `platform.realtime`, never on each other's sockets |
| Rider app | Scripted noisy fixes (accuracy, out of order), one sender, retry keeps only the newest, permission flow, foreground service start and stop |
| Customer app | Fake socket: receive, drop, reconnect, catch-up, fallback polling, `ENDED` |
| Vendor panel | Unit tests for the socket hook and the map component states; end-to-end against a real backend |
| Real device | The tracking items in the checklist of `ENGINEERING_PROCESS.md` |

## Out of scope

Location history and route replay, a STOMP uplink for the rider, surge or batching of several orders, push-to-talk, the admin Live deliveries board (it keeps polling `GET /api/v1/admin/deliveries`).
