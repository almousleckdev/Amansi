# Order tracking notification on the lock screen

Status: approved by the Project Owner on 2026-12-29 and built in the working tree. Not yet tried on a real phone. How it works: `docs/PUSH_NOTIFICATIONS.md`, "Order tracking on the lock screen".

## Goal

From the moment the restaurant cooks until the order is delivered, the customer sees one notification on the lock screen that changes with the order, on iPhone and Android.

## Stages

| Order stage | Title | Second line | Picture |
|---|---|---|---|
| `preparing` | Le chef de {restaurant} cuisine | None: no arrival window exists before a rider is assigned | Chef stirring a pot |
| `findingRider` | Votre commande est prête | Nous cherchons un livreur | Restaurant highlighted, no bike yet |
| `riderToRestaurant`, `riderAtRestaurant` | Le livreur va au restaurant / est au restaurant | {restaurant} | Bike before the middle |
| `riderOnTheWay` | Votre commande arrive | Arrival window | Bike after the middle |
| `riderArrived` | Le livreur est arrivé | Donnez-lui votre code de livraison | Bike at the home |
| delivered, cancelled, rejected | The notification is removed | | |

The delivery code itself is never shown. A tap opens the order tracking screen. The arrival window is the one the tracking screen already shows; without one, the line is left out. Colours come from `AmansiColors`, the bike from `AmansiIcons.bicycle`. The chef is our own drawing.

## Android

- One silent ongoing notification per order, on its own channel, so that clearing read alerts leaves it.
- The chef moves continuously.
- It is updated from a data push, also while the app is closed.

## iPhone

- A Live Activity, on iOS 16.2 or later. Older iPhones keep today's notifications.
- Apple does not allow an endless animation there: the chef and the bike move only when the order changes.
- It needs a new widget extension in the Xcode project, signed by the Project Owner's team.
- From iOS 17.2 it can start while the app is closed. On 16.2 to 17.1 it starts when the app is open.
- The backend updates it directly through Apple, with the APNs key already used for calls.

## Backend

- Registers the phone tokens of an activity, scoped to the customer and the order, erased with the account and when the order closes.
- Sends an update after each stage change. Duplicate and late events must not move the notification backwards.

## Decisions of the Project Owner (both approved 2026-12-29)

1. The restaurant name on the lock screen. Today push texts never contain names; this request changes that for this notification only.
2. The design.

## Order of work

1. Backend tokens and updates. 2. Android. 3. iPhone. Each step is shippable alone.
