# Table bookings: detailed rules (part 3)

Status: approved by the Project Owner on 2026-12-31, with every proposal in the questions below. Steps 3.1a to
3.4 are merged. Steps 3.5 (web panel) and 3.6 (bookings added by the restaurant, in the app and on the web) are built on
`feat/bookings-web-and-reminders`, not released.

Screens: approved on 2026-12-31 (`BookingsStart`, `BookingSetup`, `BookingsDay`, `BookingRequest`).
Parent: `2026-12-31-phone-feedback-design.md`. Today's rules: `docs/DOMAIN_MODEL.md` section 23.

## What is wrong today

1. **A booking only blocks its first hour.** Capacity counts the guests of the starting hour. A table taken at 19:00 for
   two hours can be given to someone else at 20:00.
2. The restaurant enters one number of guests, not its tables. Ten free seats may be five tables for two, which does not
   seat a party of eight.
3. A booking starts on the hour only, a day cannot be closed, and nobody records whether the customer came.
4. A request nobody answers stays open until its time passes.

## Rules

### Tables

- A table belongs to one location and has a number, a number of seats (1 to 20) and an optional area ("terrasse").
  Two active tables of a location never share a number.
- The guided start asks how many tables of 2, 4 and 8 seats, and creates them numbered. Each can then be changed.
- A table that has served is switched off, never deleted, so past bookings keep their table.
- Switching off a table with coming bookings is refused, with the list of those bookings.
- The same tables carry the QR codes of `2026-12-31-table-ordering-design.md`. There is one list of tables.

### Settings of a location

| Setting | Default | Limits |
|---|---|---|
| Accept bookings | Off until there is a table | |
| How long a table is kept | 2 h | 1 h to 4 h, by half hours |
| Book at the latest | 2 h before | 2 h to 48 h |
| Largest group | 20 | 1 to 20 |
| Days without bookings | None | Dates from today to one year ahead |

- A booking can be made up to 60 days ahead, as today.
- Turning bookings off, or closing a day, blocks new requests only. Bookings already accepted stay, and the restaurant
  is shown them so it can cancel them itself with a reason.

### Time

- A booking starts on the hour or the half hour, inside the opening hours, and at least one hour before closing.
- Its end is saved when it is made. A later change of the duration does not move bookings already made.

### Which times are free

- A time is free when one free table is large enough. A group larger than every table can use several tables, if the free
  ones have enough seats together.
- A table is free when no accepted booking uses it at any moment of the wanted period. A booking that ends at 21:00
  does not block one that starts at 21:00.
- Requests not answered yet do not block a table, as today.

### Accepting

- The app proposes the smallest free table that fits. The restaurant can choose others.
- The server checks again when the restaurant accepts, one acceptance at a time per location, and the database itself
  refuses two accepted bookings on one table at the same time.
- The restaurant can move an accepted booking to another free table. The customer is told (see "The customer and the
  restaurant talk", approved 2027-01-01; before that date they were not).

### Arrived, did not come

- From one hour before the start, the restaurant can mark "Arrivé". From 15 minutes after the start, "Pas venu".
- "Pas venu" frees the table. Nothing is automatic, and it has no consequence for the customer.
- "Libérer la table" ends the visit early and frees the table.
- A mistake can be corrected until the end of the day. Who marked it and when is saved.

### A request nobody answers

- It closes 24 hours after it was made, or one hour before the booked time, whichever comes first.
- The restaurant is reminded once, one hour after the request. The customer is told when it closes, and can choose
  another time.

### Cancelling

- The customer can cancel until the start, with a reason, as today. The restaurant is told and the table is free again.
- A customer who changes an accepted booking gives the table back until the restaurant accepts again, as today.

### A booking added by the restaurant

- For a customer who phones or walks in: name, phone number, day, time, number of people, table. It is accepted at once
  and follows the same rules for tables. The minimum notice does not apply.
- It has no customer account: no message, reminder or review. The name and phone number are only visible to the
  restaurant and are erased 30 days after the booking.

## Data and security

- New tables, all with `business_id`, row-level security forced and the tenant policy: `vendormanagement` dining table,
  booking settings and closed date; `booking` assignment of tables to a booking.
- Two accepted bookings on one table at the same time are refused by an exclusion constraint. It needs the PostgreSQL
  extension `btree_gist`; its availability is checked on staging before release.
- The bookings module reads tables and settings through a published interface of `vendormanagement`, as it does today.
- Settings and tables need `LOCATION_MANAGE`. The agenda needs `BOOKING_READ`; accepting, tables of a booking, arrived
  and did not come need `BOOKING_UPDATE`. No new permission.
- A customer sees the table of their own accepted booking. They never see other bookings, or the number of free seats of another booking.
- Account deletion keeps erasing the phone number and note. The account of a customer with a coming booking follows the
  existing rule.

## Installed apps keep working

- The apps fail on a booking status they do not know. The status keeps its four values. Arrived and did not come are a
  separate field, and a request that expired is `DECLINED` with a separate cause.
- A location that has not entered its tables keeps its number of guests, now counted over the whole duration. It moves
  to tables the first time it saves them.
- Bookings made before the change get an end two hours after their start.

## Build order

Each step is its own branch and pull request, tests first.

| Step | Content |
|---|---|
| 3.1a | Server: a booking blocks its whole visit of 2 hours. Fixes the main fault alone |
| 3.1b | Server: the settings of a location, half hours, closed days |
| 3.2 | Server: tables, free times by table, choosing the table when accepting |
| 3.3 | Server: arrived, did not come, free the table, expired requests |
| 3.4 | Restaurant app: guided start, tables and rules, agenda of the day |
| 3.5 | Restaurant web panel: the same settings, replacing the number of guests |
| 3.6 | Bookings added by the restaurant, server and app |

Parts 3b (reminders), 4 (parties) and 6 (customer app) follow.

## Simpler screens in the restaurant app

Approved by the Project Owner on 2026-12-31 (design canvas, page "Réservations plus simples"), after the first screens were
found confusing on a phone. No rule above changes.

- **The day** is the first screen: whether customers can book and why not, the requests to answer, the days, the bookings.
  Requests and history are lists of their own.
- **Settings** is one page: bookings open or closed, "Voir comme un client", tables, opening hours, rules.
- **Each change is saved at once.** If the server refuses, the former value comes back with the reason.
- **Tables** are grouped by size, one square each. "+" adds the next number with that size. Unused tables are apart.
- **Rules** are questions with an example. A value saved before that is not in the short list stays shown and kept.
- **"Voir comme un client"** reads the same public list of free times as the customer app, so the two cannot differ.

## The customer and the restaurant talk

Approved by the Project Owner on 2027-01-01 with the screens of the design canvas, page "Réservations et messages".

- **Table.** Once a booking is accepted, the customer sees their table number and its area. Before that they see none.
- **Table changed.** When the restaurant gives other tables, the customer gets a notification, a notice on the booking and
  a line in the chat. The restaurant may add a word (200 characters at most), which is sent as a message. Saving the same
  tables again tells nobody.
- **Chat.** The permanent thread between a customer and a restaurant can be written in while there is a running paid order,
  as today, or an open booking. A booking is open from the request until the visit ends: the customer left, did not
  come, the booking was declined or cancelled, or its time is over. After that the thread is read-only. Either side opens
  it from the booking, and the next open booking is shown at the top of the chat.
- **Booking added by the restaurant.** No chat and no message, because there is no customer account.
- **Visits.** The restaurant sees how many times this customer already came to one of its tables.
- **Dishes.** The customer chooses several dishes in one go. A dish with a compulsory choice says so and opens its choices.
  Nothing is paid in advance.

## Tests that must exist

- 19:00 for two hours refuses the same table at 20:00 and 20:30, and allows 21:00.
- Two acceptances at the same moment for one table: one succeeds, the other is refused.
- A group of 8 is refused with only separate tables for 2 that are not free together, and accepted when they are.
- A restaurant that closes after midnight, a closed day, and the last hour before closing.
- A restaurant never reads or changes the tables, settings or bookings of another one.
- An expired request closes once, even with two servers running.
- An older app reads a list that contains an arrived and an expired booking.

## Questions, answered by the Project Owner

| # | Question | Decision |
|---|---|---|
| B1 | Consequence of not coming | None for now; only recorded |
| B2 | When an unanswered request closes | 24 hours, or one hour before the booked time |
| B3 | Cancelling late | Allowed until the start, no penalty |
| B4 | Bookings added by the restaurant | Yes, name and phone erased after 30 days |
| B5 | Last booking of the evening | One hour before closing |
