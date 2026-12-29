# Amansi Driver App

> **Status note (2026-10-25).** There is no Kafka in the system. Wherever this document says "Kafka", read "the backend domain event bus" (Spring Modulith, in-process, persisted in `event_publication`; see `docs/ARCHITECTURE.md`). The rule that the app never connects to the event layer directly still holds. Real-time delivery to the app is described in `docs/LIVE_TRACKING.md` and `docs/CHAT.md`.

## 1. Purpose

The Amansi Driver App is the operational mobile application used by approved drivers to receive, accept, and complete delivery tasks.

Driver onboarding and registration are already implemented.

This specification covers the **post-registration driver experience**.

The app must be designed as a professional, production-ready delivery application for long-term use and scale.

The primary driver workflow is:

```text
Go Online
    ↓
Receive Delivery Request
    ↓
Accept Delivery
    ↓
Navigate to Restaurant
    ↓
Arrive at Restaurant
    ↓
Pick Up Order
    ↓
Navigate to Customer
    ↓
Arrive at Customer
    ↓
Complete Delivery
    ↓
Return to Available
```

---

# 2. Technology

Use the existing Amansi mobile stack:

* Flutter
* Dart
* Riverpod
* Existing Amansi design system
* Google Maps
* WebSocket/STOMP for real-time updates where already supported

Follow the existing repository architecture and conventions.

Do not introduce another state-management or UI framework.

---

# 3. Platform-Adaptive UI

This is mandatory.

### iOS

Use native iOS/Cupertino patterns where appropriate.

### Android

Use Material patterns where appropriate.

Never use Android Material UI on iOS.

Never use Cupertino UI on Android where a native Android pattern is expected.

Shared business logic and design tokens are allowed, but platform-specific interaction and components must remain adaptive.

---

# 4. Main Navigation

The primary navigation should remain simple:

```text
Home
Deliveries
Earnings
Notifications
Profile
```

Do not create unnecessary navigation sections.

The driver app is an operational application, not an analytics-heavy administration system.

---

# 5. Home

The Home screen is the driver's primary operational screen.

It should immediately answer:

* Am I online?
* Am I available?
* Do I have a delivery?
* Where do I need to go?
* What is the current delivery status?
* How much have I earned today?

### When Offline

Display:

* Driver status: Offline
* Clear Online toggle/action
* Today's earnings
* Today's completed deliveries
* Recent activity where useful

Primary CTA:

```text
Go Online
```

### When Online

Display:

* Driver status: Online
* Current availability
* Today's earnings
* Today's completed deliveries
* Incoming delivery requests
* Current active delivery if one exists

The online/offline state must be synchronized with the backend.

Do not simulate driver availability locally.

---

# 6. Delivery Requests

When the platform assigns/offers a delivery task, display a clear delivery request.

Show:

* Restaurant/vendor name
* Pickup location
* Customer destination
* Distance
* Estimated duration
* Estimated driver earnings
* Order reference
* Relevant delivery information

Actions:

```text
Accept
Decline
```

A request is an offer that expires after 30 seconds (the value is configurable in the backend, so
the app shows the expiry the backend provides). The request must show a clear countdown and a
clear expired state. A request is only shown for a task within the driver's dispatch radius.

If another driver claims the task first, or the offer is withdrawn, the request becomes
unavailable and accepting it fails. Show this clearly as "no longer available". Two drivers can
never hold the same delivery.

Do not invent delivery requests or earnings.

All request data must come from the backend.

---

# 7. Active Delivery

Once a driver accepts a delivery, the active delivery becomes the primary experience.

Use a clear delivery state machine.

```text
ASSIGNED
    ↓
EN_ROUTE_TO_VENDOR
    ↓
ARRIVED_AT_VENDOR
    ↓
PICKED_UP
    ↓
EN_ROUTE_TO_CUSTOMER
    ↓
ARRIVED_AT_CUSTOMER
    ↓
DELIVERED
```

These states are the `DeliveryTask` states in `docs/DOMAIN_MODEL.md` §11, which is authoritative.
The terminology is "vendor" (not "restaurant" or "pickup") to match the domain model.

Do not create a conflicting frontend state machine.

---

# 8. Pickup Experience

### En Route to Vendor

Display:

* Restaurant name
* Restaurant address
* Map
* Navigation action
* Distance
* ETA
* Order reference

Primary action:

```text
I've Arrived
```

The action must only be available when permitted by the backend/business rules.

### Arrived at Vendor

Display:

* Restaurant information
* Order information
* Pickup instructions
* Contact/support options where permitted

Primary action, which moves the task to `PICKED_UP`:

```text
Order Picked Up
```

Do not allow the driver to falsely complete pickup if backend validation prevents it.

---

# 9. Customer Delivery

After pickup:

Display:

* Customer destination
* Map
* Navigation
* Distance
* ETA
* Delivery instructions
* Safe contact options where permitted

Primary action, shown while the task is `EN_ROUTE_TO_CUSTOMER`, which moves it to
`ARRIVED_AT_CUSTOMER`:

```text
I've Arrived
```

After arrival, the driver completes the delivery with the customer's OTP:

```text
Complete Delivery
```

Proof of delivery is the customer's OTP: the customer reads a short code to the driver, and the
backend validates it before the task becomes `DELIVERED` (confirmed 2026-09-24). Do not add other
proof mechanisms, such as a signature, unless the backend supports them.

Arrival with proof (confirmed 2026-12-29): when the arrival at the customer is refused because the
phone's position is too far away or missing, the app offers "Arrived, confirm with proof". The rider
takes a photo with the camera and enters the customer's code. The right code marks the delivery
arrived and delivered in one step. See
`docs/superpowers/specs/2026-12-29-arrival-proof-and-applications-design.md`.

---

# 10. Maps & Navigation

Use Google Maps according to the existing Amansi map architecture.

The driver should be able to:

* View pickup location
* View customer location
* See route
* See distance
* See ETA
* Open navigation

The app must handle:

* GPS permission
* Location unavailable
* GPS errors
* Permission denied
* Poor location accuracy

Do not continuously make unnecessary map/API requests.

---

# 11. Real-Time Delivery Updates

Delivery operations are real-time.

Use WebSocket/STOMP where supported by the backend.

Examples:

```text
New Delivery Request
Delivery Assignment Updated
Order Status Updated
Delivery Cancelled
Customer/Vendor Update
Platform Operational Alert
```

Do not connect the mobile application directly to Kafka.

Kafka remains a backend event backbone.

The mobile application communicates through the appropriate backend APIs and real-time channels.

---

# 12. Earnings

Provide a simple earnings overview.

### Today

* Total earnings
* Completed deliveries
* Bonuses/incentives if applicable

### History

Allow filtering by:

* Today
* This week
* This month
* Custom period if supported

Display individual delivery earnings.

Do not calculate financial amounts independently if the backend provides authoritative values.

Backend financial data is the source of truth.

---

# 13. Wallet & Payouts

Provide:

* Available balance
* Pending balance
* Payout history
* Payout status
* Payment method

Payment providers:

* Development and testing use Stripe Test Mode.
* Orange Money and Moov Money are the intended production providers. They are planned and not yet
  integrated or available, so the app must not present them as working.

The UI must be provider-agnostic and follow the backend payment/commission module. Driver
earnings, balances and payouts come from the backend and are never calculated in the app.

Never expose sensitive payment information unnecessarily.

---

# 14. Delivery History

Display completed delivery tasks.

Each item can show:

* Order reference
* Restaurant
* Customer destination
* Date/time
* Delivery status
* Earnings

Support:

* Completed
* Cancelled
* Failed

Use server-side pagination where applicable.

Do not load unlimited history into the mobile device.

---

# 15. Notifications

Notifications should include relevant driver events.

Examples:

```text
NEW_DELIVERY_REQUEST
DELIVERY_ASSIGNED
DELIVERY_CANCELLED
DELIVERY_UPDATED

PAYMENT_RECEIVED
PAYOUT_COMPLETED
PAYOUT_FAILED

DOCUMENT_APPROVED
DOCUMENT_REJECTED
DOCUMENT_EXPIRING

ACCOUNT_VERIFIED
SECURITY_ALERT
PLATFORM_ANNOUNCEMENT
```

The final notification types must follow the backend notification domain.

Use push notifications for appropriate background events.

Use in-app notifications for events visible while the driver is using the application.

---

# 16. Profile

Display:

* Profile photo
* Driver name
* Phone number
* Verification status
* Vehicle information
* Driver documents
* Account information

Driver documents should show:

* Document type
* Status
* Expiration where applicable
* Review status

Sensitive document information must only be accessible according to backend authorization.

---

# 17. Driver Availability

Availability is separate from the driver's account status. The values are:

```text
OFFLINE
ONLINE_AVAILABLE
ON_DELIVERY
```

The driver can switch between `OFFLINE` and `ONLINE_AVAILABLE`. `ON_DELIVERY` is set by the
backend when the driver claims a delivery and is never a driver-controlled switch. Only an
approved driver can go online.

The backend is authoritative. If the location heartbeat stops for longer than the backend timeout,
the backend treats the driver as unavailable for new deliveries, and the app must show that
clearly rather than appearing online.

If an admin suspends the account while a delivery is in progress, the suspension normally takes
effect after that delivery finishes. Show that clearly. An admin can force an immediate
suspension.

Handle:

* Going online
* Going offline
* Network failure
* Session expiration
* Driver suspension
* Driver account restrictions

If the driver cannot go online, explain the reason clearly.

Examples:

```text
Your account is currently under review.

Your documents require attention.

You must complete the required verification before going online.
```

Do not expose internal backend errors.

---

# 18. Support

Provide a dedicated support area.

Examples:

```text
Delivery Issue
Payment Issue
Account Issue
Document Issue
Technical Issue
Other
```

Support may include:

* Help center
* FAQ
* Contact support
* Chat with support

If chat is implemented, use the existing Amansi Chat architecture.

Do not implement chat as part of Notifications.

---

# 19. Settings

Settings should include:

* Language
* Notification preferences
* Navigation preferences where supported
* Privacy
* Security
* Account information
* Logout

Languages:

* French
* English

Do not hard-code user-facing strings.

---

# 20. Logout

Logout must use the shared platform confirmation dialog.

Example:

```text
Are you sure you want to log out?

Cancel
Logout
```

Use platform-adaptive confirmation UI:

* Cupertino-style interaction on iOS
* Material-style interaction on Android

After successful logout:

```text
Driver Login
```

Do not leave authenticated screens accessible after logout.

---

# 21. Loading & Shimmer

Every asynchronous screen must have proper loading states.

Use shimmer/skeleton loading where appropriate.

Examples:

```text
Home
→ Earnings skeleton
→ Delivery skeleton

Delivery History
→ List skeleton

Earnings
→ Summary skeleton
→ Transaction skeleton

Profile
→ Profile skeleton
```

Do not rely on generic full-screen spinners for normal content loading.

Skeleton dimensions should match the final UI.

---

# 22. Empty States

Differentiate between:

### No delivery requests

```text
No delivery requests yet.
Stay online to receive new deliveries.
```

### No delivery history

```text
No completed deliveries yet.
```

### No notifications

```text
You're all caught up.
```

### No earnings

```text
No earnings yet.
Complete your first delivery to start earning.
```

Do not use fake data.

---

# 23. Error Handling

Handle:

* Network failures
* API errors
* Session expiration
* Permission errors
* Location errors
* WebSocket disconnection
* Delivery state conflicts

Display safe user-facing messages.

Never expose:

* Stack traces
* SQL errors
* Internal exceptions
* Backend implementation details

Preserve trace/correlation IDs where appropriate for support/debugging.

---

# 24. Security

The backend is the security boundary.

The mobile application must never assume that hiding a button provides authorization.

Every sensitive action must be validated by the backend.

Protect:

* Authentication tokens
* Personal information
* Customer information
* Delivery information
* Payment information
* Driver documents
* Location data

Do not log sensitive information.

Do not expose secrets in the mobile application.

---

# 25. Location & Privacy

Driver location is operationally sensitive.

Follow the backend location/privacy rules.

Only collect location when required: only while the driver is online, every 4 seconds during a
delivery and every 30 seconds (or after a 50 metre move) while idle. Background location runs for the
whole online period (revised 2026-12-23, `REVIEW.md` RT-001): an Android foreground service with a
persistent notification and the iOS background location mode run from going online until going
offline, after an explanation screen that precedes the system permission prompt. The app sends accuracy, fix time and the mock flag with every position, drops poor
fixes, retries a failed send and keeps only the newest unsent one (`LIVE_TRACKING.md`).

Handle:

* Foreground location
* Background location where required by delivery operations
* Permission states
* Location disabled
* Location accuracy
* Session/delivery lifecycle

Do not continuously collect or transmit location unnecessarily.

---

# 26. Performance

The application must work reliably on real devices and mobile networks.

Prioritize:

* Efficient API requests
* Request deduplication
* Appropriate caching
* Pagination
* Efficient WebSocket subscriptions
* Image optimization
* Minimal unnecessary rebuilds
* Riverpod best practices
* Efficient map usage
* Offline/error recovery where appropriate

Do not over-engineer local persistence without a real requirement.

---

# 27. Architecture

Follow the existing Amansi Flutter architecture.

Keep clear separation between:

```text
Presentation
    ↓
Application / State
    ↓
Domain
    ↓
Infrastructure / Data
```

Use Riverpod for state management according to the existing project conventions.

Do not put business logic directly into widgets.

Do not put API calls directly into presentation widgets.

Repositories belong in the appropriate data/repository layer.

Keep widgets small and reusable.

Do not create giant screens/files.

---

# 28. Backend Domain Boundaries

Respect existing backend bounded contexts.

The Driver App consumes backend capabilities but does not redefine them.

Relevant domains include:

* Driver Identity
* Delivery Dispatch
* Orders
* Payments/Commission
* Notifications
* Chat
* Addresses/Geo

Do not duplicate backend business rules inside Flutter.

The backend remains the source of truth for:

* Delivery state
* Assignment
* Earnings
* Payments
* Driver status
* Authorization
* Verification

---

# 29. Navigation Rules

The app must protect navigation based on driver state.

Examples:

```text
Authenticated + Approved
        ↓
Home

Authenticated + Restricted
        ↓
Restriction/Required Action

Unauthenticated
        ↓
Driver Login
```

An active delivery should remain recoverable after:

* App restart
* Temporary network loss
* Background/foreground transition

Do not lose an active delivery because the application was restarted.

Restore the authoritative state from the backend.

---

# 30. Driver Experience Priority

The application should prioritize:

1. Active delivery
2. New delivery requests
3. Driver availability
4. Navigation
5. Earnings
6. Delivery history
7. Notifications
8. Profile/settings

Do not overload the driver with unnecessary analytics or administration features.

The driver should be able to understand the current task immediately.

---

# 31. Non-Negotiable Principles

1. Driver onboarding/registration is already implemented. Do not rewrite it unless required by an existing backend contract.
2. The driver app is an operational delivery application.
3. Keep the main navigation simple.
4. Active delivery always takes priority.
5. Backend delivery state is authoritative.
6. Backend financial data is authoritative.
7. Do not invent delivery states.
8. Do not invent financial calculations.
9. Do not use fake/mock production data.
10. Use WebSocket/STOMP for supported real-time operations.
11. Never connect the mobile app directly to Kafka.
12. Use platform-adaptive iOS and Android UI.
13. Never use Android Material widgets on iOS.
14. Never use iOS Cupertino widgets on Android where Android-native UI is expected.
15. Every asynchronous screen needs proper loading/shimmer states.
16. Handle empty and error states properly.
17. Protect driver, customer, payment, and location data.
18. Do not put business logic inside widgets.
19. Do not duplicate backend business rules.
20. Keep the application maintainable, scalable, and production-ready.
21. Never add unnecessary features simply to make the application look larger.
22. Before implementing anything, inspect the existing Driver App, backend contracts, docs, and architecture and follow what already exists.

---

# 32. Implementation status (2026-10-05)

Built on the Delivery & Dispatch, payouts, notifications and support backend slices, against the design in
`apps/ui-design/rider/img.png`: Home, Delivery Offer, Active Delivery, Navigation, Orders, Earnings,
Withdrawal, Payout account, Profile, Notifications, Support (with issue reports), FAQ, Terms, Language and
Emergency.

* French is the default language, English the second. There is no Chinese. The choice is remembered.
* Offers are polled every few seconds while online, and the driver location is sent about every 30 seconds
  (8 seconds during a delivery) while the app is open. Background location and push are not built yet.
* Amounts (earning, fee, balance) come from the backend and not from the design's sample numbers.

Where the design and the backend differ, the app follows the backend:

* The offer shows the restaurant name and addresses only. The design's cuisine type, rating and photo are
  not provided by the backend yet.
* The route on the maps is a straight line, not a road route.
* The Chat button of the design is left out until the chat decisions are made.
* "Abandonner la livraison" on the active delivery is offered only before pickup. "Signaler un problème" is
  always offered (2026-12-29): before pickup it lists the restaurant problem, after pickup the customer
  problems, and always the accident and support entries. A report is text only and starts with the name of
  the problem; it does not change the delivery.
* The Earnings screen has no bonus line and the profile has no "work preferences" line (no model).
* The payout account is a free-text account reference for Stripe in test mode only.
* The FAQ and the terms are draft texts; the support and emergency numbers come from configuration.
* The vehicle and documents rows of the profile are information only (no detail screens yet).

Open questions are numbered 38 to 49 in `PRODUCT_REQUIREMENTS.md`.

## Guest preview (confirmed 2026-10-10)

The rider app opens on a guest preview instead of the sign-in screen. Home explains how to become a rider, Orders and Earnings ask to sign in, and Profile offers language, terms and "Sign in or apply". No private call is made and no push, chat or location reporting starts until the rider is signed in. "Sign in or apply" opens the existing onboarding flow, and a finished sign-in replaces the preview with the real app.

## Editing the profile (confirmed 2026-10-10)

An approved rider edits their profile from Profile → Edit my profile. They can change the profile photo, city, vehicle colour and emergency contact directly (`GET/PUT /api/v1/driver/me/profile`, `POST /api/v1/driver/me/profile/photo`, rider access token). The name, ID number, vehicle type, plate number and the identity, licence, registration and insurance documents were vetted, so they are read-only and a rider changes them with the "Request a change" button, which sends a support request for an admin to check. The old `/api/v1/driver/profile` endpoints stay onboarding-only. A replaced photo is deleted from storage afterwards.

## Sign-up form (confirmed 2026-12-29)

After the phone code, one form holds the personal details, the vehicle, the emergency contact and the
documents; the password and consents follow on a second step. The same form is used to correct a rejected
application.

| Rule | Decision |
|---|---|
| Vehicles | Motorbike, bicycle or car |
| Minimum age | 18 for every vehicle; the date of birth is required to submit (`DRIVER_UNDER_AGE`) |
| Identity card | Front and back, two separate documents, always required |
| Driving licence | One picture, no back; required for a motorbike or a car, not asked for a bicycle |
| Vehicle registration | Required for a car only |
| Plate and colour | Required for a motorbike or a car |
| Insurance | Asked for a car only, optional |
| Health certificate | No longer asked |
| Province | No longer asked; the city stays |
| Work type | Full-time or part-time, optional, information for the team only; it does not affect dispatch |
| Gender | Female or male, optional |

Files sent before this change (licence back, motorbike registration and insurance, health certificate) are kept.
A chosen picture is shown in its card at once; a PDF shows a document icon.

### Decision on the application (2026-12-29)

Approving or refusing an application records a notification for the rider and sends a push
(`DRIVER_APPLICATION_APPROVED`, `DRIVER_APPLICATION_REJECTED`). The push never contains the reason; the app
shows it. The waiting screen shows the progress of the application and refreshes by button, by pulling down,
when the app comes back to the front, and when the push arrives. An approved rider is asked to sign in.

The required documents are decided in one backend place, `DocumentType.requiredFor`. A deposit, photo proof
and a selfie check are not built and wait for the Project Owner's rules. Spec:
`docs/superpowers/specs/2026-12-29-rider-sign-up-redesign-design.md`.
