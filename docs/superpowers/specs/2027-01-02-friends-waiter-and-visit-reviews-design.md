# Friends at a table, calling the waiter, reviews after a visit

Status: approved by the Project Owner on 2027-01-02, with the answers F1 to F6 as proposed. It is step 5 of
`2026-12-31-table-ordering-design.md` and completes `2027-01-01-table-orders-and-cash-design.md` and
`2027-01-02-paying-at-the-end-of-a-table-design.md`.

Built on 2027-01-02 on the server, in the customer and restaurant apps, and (alerts and reviews) in the web panels. Not
tried on real phones or with a real payment provider.

## 1. Friends join a table

1. Someone scans a table that is in use and sees "Rejoindre la table". An account is needed. They see only the restaurant
   and the table number until they are accepted.
2. Anyone already at the table, or the restaurant, accepts or refuses. A request closes by itself after 5 minutes. After
   two refusals the same person cannot ask again during that visit.
3. Everyone at the table sees the first names and the dishes of the others. Phone numbers are never shown.
4. Each person orders for themselves, in the app or in cash, with their own basket. Only they can cancel their order.
5. The limit of three cash orders waiting for an answer stays for the whole table.
6. Someone who owes nothing and has nothing in the kitchen can leave. The restaurant can remove such a person.
7. A person is at one table at a time in a restaurant, as today. A table has 20 people at most.

### Paying

1. Each person pays what they ordered, or pays **everything still due at the table**. The app shows both amounts.
2. One payment is under way at a time per table, as today. The others see "{name} est en train de payer".
3. Paying the whole table waits until every accepted dish is served. Paying one's own waits only for one's own dishes.
4. A paid order belongs to the person who ordered it; the receipt of the payer lists what they paid. A refund returns to
   the means of payment that paid.
5. The restaurant collects cash for one person or for the whole table.
6. The table is freed when nothing is due from anyone. "Parti sans payer" stays the restaurant's decision, with a reason.
7. The server computes every amount; a total different from the one shown is refused. Nothing changes in commissions, fees,
   promotions or the balance. An order is never in two payments: the database enforces it.

## 2. Calling the waiter

1. "Appeler le serveur" is on the table page, with a reason: "Une question", "De l'eau ou des couverts",
   "Un problème avec un plat", "Autre chose". No free text. Paying has its own button.
2. It is possible as soon as a visit is open, so after a first order. A photo of a card cannot ring a restaurant.
3. The restaurant gets an alert that rings, and the table rises in "Salle". A tap on "J'y vais" tells the customer
   "Le serveur arrive".
4. One call is open per table. After an answer, a new call is possible after 2 minutes. An unanswered call closes when the
   table is freed.

## 3. A booked customer who scans

1. Scanning the booked table during the arrival window already in place marks the customer as arrived.
2. The dishes chosen with the booking are put in the basket at today's price. Nothing is sent before the customer orders.
   Dishes no longer sold are left out and named.
3. Scanning another table says "Votre table est la 4" and marks nothing. The customer can still continue at that table; the
   restaurant decides, as today.

## 4. Reviews after a visit

1. Who: each person with a dish served at a table, and the customer of a booking marked as arrived. Never after "Parti sans
   payer". One review per person and per visit, even when a booking and a table order belong together.
2. What: one overall note from 1 to 5, required. Food, service and atmosphere from 1 to 5, a comment and up to 4 photos,
   all optional.
3. The overall note counts in the restaurant's score exactly like a delivery review. Each review shows "Sur place" or
   "Livraison".
4. Until when: 14 days after the visit. Delivery reviews keep their present rules.
5. The request arrives one hour after the visit ends and never between 21:00 and 9:00: then it waits until 9:00. One
   reminder two days later, then nothing. Both follow the customer's existing notification switch.
6. Replies, reports, hiding by an admin and deletion of an account work as for delivery reviews.
7. The restaurant is already reminded to record arrivals (`BOOKING_ATTENDANCE_DUE`). No new reminder is added.

## Safety and data

- New tables carry `business_id` with row-level security: people of a visit, join requests, calls. Everything is a new
  migration.
- A customer reaches a visit only as a person of it. Someone refused, or gone without having ordered, reads nothing of it.
  Someone gone after ordering keeps reading their own orders and receipt, and nothing of the others.
- Accepting a request, ordering, paying, leaving and freeing lock the visit, so two at once have one winner.
- Deleting an account is refused while the person is at an open table. Afterwards their name disappears from the visit.
- Requests and calls are limited per person, so nobody can make a table or a restaurant ring without end.
- An older customer app keeps working for its own table and still says that a table is in use.

## Tests written first

A stranger reading a visit before and after refusal; two people accepting one request at once; joining while the table is
freed; two people paying the whole table at once; one paying their own while another pays everything; cash recorded during
both; an order added during a payment; a refund to the right payer; leaving with money due; a 21st person; a call repeated;
a call on another restaurant; scanning a booked table too early, on time, and the wrong table; a review after an unpaid
visit, after 14 days, twice, by a friend who ordered nothing, and by someone else; the night hours; account deletion.

## Build

All on `feat/table-ordering-on-by-default`, in four parts that each pass every check (friends and paying, waiter, booked
customer, reviews), delivered as the one commit the Project Owner asked for. Payment, deletion and permission files are
listed for review before release.

Not included: splitting one dish between people, paying a free amount, tips at the table, free text to the waiter.

## Choices made while building

- The review request follows the existing switch "Rappels de réservation" of the customer, whose text now says so.
- A visit closed as "Parti sans payer" gives no review to anyone who was at that table.

## Answers approved by the Project Owner (2027-01-02)

| # | Question | Answer |
|---|---|---|
| F1 | Who lets a friend in? | Anyone already at the table, or the restaurant |
| F2 | Do friends see each other's dishes and amounts? | Yes, with first names only |
| F3 | How can they pay? | Their own dishes, or everything left at the table. Never a free amount |
| F4 | When can the waiter be called? | After the first order, so a photo of a card cannot ring the restaurant |
| F5 | Does a visit review count in the same score as delivery? | Yes, one score, with the tag "Sur place" |
| F6 | Does someone who left without paying review? | No |
