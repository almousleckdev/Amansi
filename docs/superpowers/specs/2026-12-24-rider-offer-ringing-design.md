# Rider phone rings for a delivery offer (RT-002, RT-003)

Status: **ringing built in the working tree on 2026-12-27** after the Project Owner repeated the requirement, with the recommended Q1. Not built: the `OfferClosed` stop message and the time-sensitive entitlement. Q3 was decided by the Project Owner on 2026-12-27 as a toast in the app, "Oups ! Vous avez manqué une commande.", shown at once or when the rider comes back to the app (`missed_offer_controller.dart`, `missed_offer_toast.dart`). The sound (Q2, `offer_ring`) was approved by the Project Owner on 2026-12-27.
On 2026-12-27 the Project Owner also asked that the ring never stops before the rider answers: see `2026-12-27-order-alerts-and-voice-messages-design.md`.
Findings: `REVIEW.md` RT-002, RT-003. Risk: `docs/RISK_REGISTER.md` 29.

## Requirement (Project Owner, 2026-12-24)

When an order is offered to a rider, the rider's phone rings, even when the phone is locked or the app is not open, as long as the rider is online.

## What happens today

An offer uses the same notification channel and the same short sound as every other message. It sounds once and stays on the lock screen after the offer is gone.

## Depends on

1. `feat/rider-online-background-location` (RT-001). Without it a rider with a locked phone goes offline after 90 seconds and is never offered an order.
2. A valid APNs key in Firebase. On 2026-12-24 Firebase refused iOS pushes with `THIRD_PARTY_AUTH_ERROR`, so no iPhone can ring until the key is replaced.

## Behaviour

| Situation | Android | iPhone |
|---|---|---|
| Offer arrives, phone locked or app closed | Rings and vibrates repeatedly until the offer is answered or expires | One ring sound of up to 29 seconds, shown as a time-sensitive notification |
| Offer arrives, app open | Same ring, with the offer screen | Same ring, with the offer screen |
| Rider accepts or declines | Ringing stops at once | Ringing stops at once |
| Offer expires or the order is cancelled | Ringing stops, the notification is removed, the rider sees "Vous avez manqué une commande" | Same, when iOS lets the app run; otherwise the sound ends by itself |
| Rider is offline | Never rings | Never rings |
| Tap on the notification | Opens the offer | Opens the offer |

The ring lasts as long as the offer. The offer lifetime (30 seconds), one rider at a time and at most 3 offers are unchanged; DISP-003 stays a separate decision.

## Limits no app can remove

- iPhone: a notification sound must be shorter than 30 seconds, so it cannot repeat endlessly. The rider can turn time-sensitive alerts off. Critical Alerts need a special Apple approval and are not used. CallKit is for real calls and is not used.
- Android: the rider can lower or silence the channel. The full-screen call view is granted automatically only to calling and alarm apps, so it is not part of this spec.
- Either: a phone that is off, without network, muted, or an app the user force-stopped does not ring.

## Technical design

**Backend**
- `PushMessage` gains an alert kind (`STANDARD`, `OFFER`) and an expiry. For `NEW_DELIVERY_OFFER` the data carries `offerId` and `expiresAt`, and the push lifetime is computed from `expiresAt`, replacing the second copy of the 30 seconds in `PushMessageCatalog`.
- Android offers are sent as high-priority data messages so that the app raises the ringing notification itself. iOS offers are sent as alerts with the bundled sound and the time-sensitive level.
- A new `OfferClosed(offerId, driverId, reason)` event (expired, withdrawn, order cancelled) sends a silent message that stops the ringing. `expireOffers` must return the closed offers, not only a count.
- No customer name, address or amount in any push.

**Rider app and `packages/push_messaging`**
- A second Android channel, `amansi_offers`, with its own ring sound and vibration. The ringing notification repeats its sound and removes itself at `expiresAt`.
- A background message handler raises and cancels it when the app is not open.
- iOS: bundled ring sound under 30 seconds and the Time Sensitive Notifications capability.

## Tests (written first)

- Backend: the built message for an offer on Android and iOS (channel or sound, level, lifetime from `expiresAt`, no personal data); other notifications are unchanged; an offer that expires, is withdrawn or whose order is cancelled sends exactly one stop message; an accepted offer does not send "missed".
- Rider app: an offer rings; accept, decline, expiry and the stop message end the ring; an offer already expired on arrival does not ring; a tap opens the offer.
- Real devices (cannot be automated): locked, in background and closed, on at least three Android makes common in Mali and one iPhone.

## Delivery

1. Merge RT-001.
2. Backend: offer push, `OfferClosed`.
3. Rider app: ring, stop, tap.

Each step is its own pull request of at most about 400 lines.

## Decisions for the Project Owner

| # | Question | Recommendation |
|---|---|---|
| Q1 | How long does it ring? | The whole 30-second offer |
| Q2 | Ring sound | A new licence-free sound, different from normal notifications; the Project Owner approves it |
| Q3 | Message after a missed offer | Yes, one silent line: "Vous avez manqué une commande" |
