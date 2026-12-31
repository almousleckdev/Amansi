# Repeated requests (idempotency)

Status: **approved by the Project Owner on 2026-12-30**. Change A (subscription payment, rider withdrawal) is merged. Change B (orders, delivery steps) was built on 2026-12-31 and awaits review before release.

## Goal

A request that arrives twice (double tap, lost reply, retry) acts once, and the second one gets the result of the first.

## Today

| Action | If the request is repeated | Finding |
|---|---|---|
| Admin records a restaurant subscription payment | Two payments, the subscription is extended twice | FIN-004 |
| Rider asks for a withdrawal | Two requests, when the balance covers both | FIN-010 |
| Customer places an order | No second order, but the retry says the cart is empty | none |
| Rider accepts, advances or completes a delivery | Nothing happens twice, but the retry shows an error | DISP-002 |

Already protected and not changed: order payments, tips, refunds, Stripe webhooks, rider earnings, chat messages, calls.

## How it works

1. The app or the admin panel creates a random `requestId` (UUID) when the person starts the action. It keeps the same one for every retry, and makes a new one only after a success or when the person starts again.
2. The server stores it on the row it creates (payment, withdrawal, order), in the same transaction, with a unique index per owner of the action.
3. If the `requestId` already exists, the server returns the stored result: no new row, event, notification or audit entry.
4. The same `requestId` with different content (another amount, for example) is refused with `409 REQUEST_ALREADY_USED`, and the app refreshes to show what was recorded.
5. A refused request stores nothing, so the person can correct it and send it again.

This is the pattern chat already uses (`clientMessageId`).

**Change to a governing document.** `docs/IMPLEMENTATION_BLUEPRINT.md` §5.2 plans an `Idempotency-Key` header with replies kept in Redis for 24 hours. It was never built. This spec replaces it: the identifier is saved together with the money row, never expires, and does not depend on Redis. §5.2 says so since 2026-12-30.

## Rules

### 1. Subscription payment (`SubscriptionService.recordPayment`)

- `requestId` is unique per restaurant.
- A reference already used by the same restaurant is refused with `409 PAYMENT_REFERENCE_USED`, even with a new `requestId`. This covers two admins recording the same transfer. Capitals and spaces are ignored when comparing.
- Payments already recorded are never changed. If old duplicates exist, the migration still succeeds, because the unique rule covers new payments only and the server also compares with the old ones.
- The admin sees the date and amount of the payment that already has this reference.

### 2. Rider withdrawal (`DriverWithdrawalService.request`)

- One identifier per visit of the withdrawal screen. When the rider leaves it, the balance and the history are read again, so a request whose reply was lost is visible before asking again.
- `requestId` is unique per rider. It is looked up after the rider's balance is locked and before the balance is checked, so a retry succeeds even when the first request used the whole balance.
- **A rider can never ask for more than they have** (confirmed by the Project Owner on 2026-12-30, already enforced by the server). What they have is earnings and tips, minus what was paid out, minus the requests still waiting. Two requests at the same moment cannot pass it together.
- Several waiting requests stay allowed, as today. Minimum amount, balance and waiting time after an account change do not change.

### 3. Placing an order (`OrderService.place`)

- `requestId` is unique per customer. It is looked up before the cart is priced, so a retry returns the existing order and the app continues to payment.
- Prices, coupons, the total check and the 15-minute payment window do not change.
- The content compared is the total and the delivery address.
- The app keeps the identifier as long as the cart on the phone does not change.

### 4. Rider delivery steps

No `requestId`: the delivery itself says what was done.

- Accepting an offer this rider already accepted returns the delivery, if it is still theirs.
- Advancing a step this rider just did returns the delivery. Only the step directly before the current one counts; anything else stays refused.
- Completing a delivery this rider already completed returns it as completed. It does not check the code again, pay again, or replace the photo.
- Another rider still gets the refusal of today.

## Apps already installed

`requestId` is optional at first, so older apps keep working without the new protection. Making it required is a later decision, once old versions are no longer in use. The backend is deployed before the apps and the admin panel.

## Steps

| Change | Content | Database |
|---|---|---|
| A | Subscription payment and rider withdrawal: backend, admin panel, rider app | One new migration: nullable columns and unique indexes, no old row changed |
| B | Order placement and delivery steps: backend, customer app, rider app | One new migration for orders |

Each change is its own pull request.

## Tests, written first

- The same request twice in a row, and at the same moment, creates one row and gives the same answer (payment, withdrawal, order).
- A repeated payment extends the subscription once and records one notification and one audit entry.
- A used reference is refused for the same restaurant, in other capitals too, and accepted for another restaurant.
- A withdrawal above the available balance is refused, also with a new `requestId`, and with another request already waiting.
- A withdrawal of the whole balance can be retried; the same identifier with another amount is refused.
- One rider, customer or restaurant can never read a result through another's identifier.
- A request without `requestId` works as today.
- A repeated accept, advance or completion returns the delivery and creates one earning; another rider is refused.
- The admin panel and the apps keep the identifier on a retry and change it after a success.

## Risk

- Touches money (`SubscriptionService`, `DriverWithdrawalService`), orders (`OrderService`, `OrderTransactions`) and delivery (`DispatchService`, `DriverDeliveryService`, `ArrivalProofService`). Needs the Project Owner's review before release.
- Rolling back the backend is safe: the new columns are nullable and older code ignores them.

## Not included

- Paying riders, the ledger and chargebacks: blocked until their own decisions.
- Sending failed requests again automatically: the person still taps.

## Decisions of the Project Owner (approved 2026-12-30)

1. **Same payment reference.** Refused for the same restaurant only. Consequence: each payment needs its own reference, "cash January 2027" and not "cash" every month.
2. **Several withdrawal requests waiting at once.** Still allowed.
3. **Database instead of the planned Redis key.** Yes, as explained above.
