# Orders, tracking card, table bookings and restaurant tools: design

Status: **the restaurant screens and the lock-screen card were approved by the Project Owner on
2026-12-31, and later the same day the customer screens (part 6) and the booking reminders (part 3b).**
Parts marked "server" still need their detailed section reviewed before code.

Drawings: https://claude.ai/artifact/AEMAxpGvij2knpcbV8zYkC, page "Approuvé le 31 décembre"
and page "Client, à valider" (part 6 and the reminders), both approved.

## Decisions (Project Owner, 2026-12-31)

| Topic | Decision |
|---|---|
| How long a table is kept | 2 hours by default; each restaurant can change it. |
| Deposit for a table or a party | None. It waits for the payment custody decision. |
| Restaurant contacting the customer | Message first. A phone call only while the order is active. |

## Build order

Each part is its own branch and pull request. A part marked "server" changes the backend and needs
its own detailed section, reviewed before code.

| Part | Content | Server |
|---|---|---|
| 1 | Customer details on orders, the Ready tab, bell on Orders, sign-out on Restaurant | No |
| 2 | Lock-screen card: map rider picture, rider → restaurant → home, chef animation | To check |
| 3 | Bookings: guided start, tables, duration, closed days, agenda, arrived and no-show, in `2026-12-31-table-bookings-design.md` | Yes |
| 3b | Booking reminders and booking card on the lock screen, after parts 2 and 3 | Yes |
| 4 | Parties: occasion details, requests above the online limit | Yes |
| 5 | Restaurant tab: busy mode, closed days, customers | Yes |
| QR | Ordering at the table, in `2026-12-31-table-ordering-design.md` | Yes |
| 6 | Customer app: all my bookings, find a table, day-of answer, order for later, preferences | Yes |

## Part 1: orders

**Data.** The server already sends `customer {name, avatarUrl}` and `delivery` (recipient name,
phone, label, street, landmark, neighborhood, city, building details, note) to a restaurant that may
read the order (`docs/DOMAIN_MODEL.md`, vendor order handling). Only the app changes.

**Order details.** A customer card shows the photo, the account name, the recipient when it is another
person, the address and its landmark, a Message button and a Call button. Both buttons exist only
while the order is open. When the order is closed the phone number is not shown. The call opens the
phone's dialer: in-app calls exist between a customer and a rider only.

**Tickets.** Every ticket names the customer. A customer whose account is deleted shows no name.

**Ready tab.** A ready order shows the number of dishes, the customer, and the rider: nobody yet, on
the way, or waiting in the restaurant with the bag number to check. The dishes stay in the details.
A card sums up the day: delivered orders, average preparation time, and the sales for staff who may
read them. The sales figure is the existing one of the Restaurant tab, never a second calculation.
Delivered orders name the customer.

**Bell and sign-out.** The bell and its count move to Orders, next to the history. The Restaurant tab
gets the shared sign-out with its confirmation.

**Not in part 1**, because the server does not provide it: the customer's number of orders, the
rider's minutes and distance to the restaurant, and printing.

## Part 2: lock-screen card

An assigned rider changes the row from restaurant → home to rider → restaurant → home. The rider is
the picture used on the map. The card never shows a person's name, an address or an amount.
Apple limits each animation of a Live Activity to two seconds and runs none on an always-on display,
so on iPhone the chef moves when the order changes; on Android the animation repeats. While cooking the
card gives the promised time, from the preparation time the restaurant announced.

Status: built on 2026-12-31, not yet tried on a phone.

## Part 3b: booking reminders

Asked by the Project Owner on 2026-12-31. Status: built on `feat/bookings-web-and-reminders`, not released, not yet tried
on a phone. Two details were chosen while building: the morning summary is sent at 08:00 per location with bookings that
day, and "Je viens" and "Modifier" are on the booking the alert opens, not inside the notification.

**Customer**, for an accepted booking only:

| When | What |
|---|---|
| The day before at 18:00 | An alert, with "Je viens" and "Modifier". Skipped when the booking was accepted less than 24 hours before |
| 2 hours before | A card on the lock screen with a countdown |
| 30 minutes before | The card says it is time to leave, with a sound |
| At the time | The card says the table is ready |
| 30 minutes after, or when the restaurant marks "arrived" | The card disappears |

**Restaurant:** a summary in the morning, one hour before each booking, when a customer confirms or cancels, and 15
minutes after the time to mark "arrived" or "did not come".

Rules:

- Reminders use the restaurant's own time. A booking changed or cancelled updates or removes its reminders and its card.
- Each reminder is sent once, even with several servers or after a restart. A reminder that is late by more than its
  usefulness is dropped, never sent after the booking has started.
- The booking module decides when a reminder is due and says so with an event; the notifications module sends it.
- The lock-screen card is the one of orders, extended to bookings, on Android and iPhone. No second widget is written.
- The countdown runs on the phone, so the server does not send a message every minute.
- iPhone keeps a card active at most eight hours, which is why it starts two hours before and not in the morning. A
  phone that cannot show the card gets a normal alert instead.
- The card shows the restaurant, the time and the number of people. Never a person's name, a phone number, or the
  occasion. An order in progress and a booking each keep their own card.
- A customer can switch booking reminders off. The alerts about acceptance and cancellation stay.

## Open questions

1. A no-show: how long to wait before the table is released, and whether it has a consequence.
2. How late a customer may cancel a booking.
3. Whether a request nobody answers expires, and when.
4. Order for later (part 6): when the card is charged, how early the kitchen and the rider are
   warned, and until when it can be cancelled. It touches payment, so nothing is built before an answer.
5. Allergies (part 6) are health data: whether they are saved in the account or typed each time, and
   how they are erased.
6. Restaurant customer list (part 5): which customer data a restaurant may see after the order.
7. Booking reminders (part 3b): answered by the approval. The times stand, and a customer who does not answer the
   day-before reminder keeps the table.
