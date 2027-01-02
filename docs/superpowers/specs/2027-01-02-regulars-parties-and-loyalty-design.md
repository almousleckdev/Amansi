# Table alerts, parties, booking again, loyalty card, regulars and statistics

Status: approved by the Project Owner on 2027-01-02, with the answers G1 to G8 as proposed. It is group 2, after
`2027-01-02-friends-waiter-and-visit-reviews-design.md`. It is part 4 (parties) and a part of part 5 (customers of a
restaurant) of `2026-12-31-phone-feedback-design.md`.

## 1. Tell me if a table opens

1. When a customer finds no time on a day, or not the time they want, they can ask to be told. They choose the day, the
   number of people and the hours that suit them. An account is needed.
2. The alert is sent when a table is really free for that number of people in those hours: a booking cancelled, moved,
   declined or marked as not come, or a table added. The server reads the same free times as the booking page.
3. Everyone who waits is told at the same time. Nothing is reserved: the first who books has the table. The message says so.
4. One alert per opening. After it, the person is told again only if the table was taken and another one opens, and three
   times at most for one request.
5. No alert between 22:00 and 8:00, and none once it is too late to book.
6. A customer has five requests at most, one per restaurant address and day. A request ends by itself when the day is over,
   when the customer books that restaurant for that day, or when they remove it.
7. A closed day, or a restaurant that stopped taking bookings, cannot be waited for.
8. The restaurant sees how many people wait for a day, never who.

## 2. Birthdays and parties

### Extras on a booking

1. A restaurant can list what it offers for an occasion, ten at most: a name ("Gâteau d'anniversaire"), a price or "offert",
   and how many days ahead it must be asked for (0 to 14).
2. The customer ticks them while booking, for any occasion. Name and price are saved with the booking, so a later change of
   price does not touch it.
3. They are paid at the restaurant, with the meal. Nothing is paid in advance and no amount enters Naddina's accounts.
4. The restaurant answers the booking as a whole, as today.

### A group too large for online booking

1. Above the largest group of the address, and up to 200 people, the customer sends a **party request**: day, hour, number of
   people, occasion, extras and a message of 500 characters. At least 2 days and at most 180 days ahead.
2. The restaurant answers with a **proposal**: the hour, what is included (500 characters), a price per person for
   information, and the tables kept or the whole address. Or it declines with a reason.
3. The customer accepts or declines the proposal. Before they accept, nothing is kept. A proposal is valid for 3 days, and
   never after the day before the party.
4. When the customer accepts, the server checks again that the tables are free, then the party becomes an accepted booking
   with its tables. Two bookings can never hold one table: the database already refuses it.
5. Keeping the whole address is refused while another accepted booking is there at the same time.
6. Reminders, chat, arrival, cancellation and review work as for a booking. No deposit, as already decided.
7. A request without an answer closes after 3 days. The restaurant is reminded once, after one day.
8. Three open party requests at most per customer.
9. Accepting, declining and proposing need `BOOKING_UPDATE`. The list of extras needs `LOCATION_MANAGE`.

## 3. Book again and order again

1. A past booking, and a table visit, have "Réserver à nouveau": the same restaurant, number of people, occasion and dishes.
   The customer only chooses the day and the hour. Dishes no longer sold are left out and named.
2. "Commander à nouveau" exists on past deliveries. It now also appears on the home page for the last three restaurants
   that are open and deliver to the chosen address, and on the receipt of a table visit.
3. Today, ordering again empties the basket without asking. It will ask first when the basket is not empty.
4. Prices are today's. The server computes them, as today.

## 4. Loyalty card

1. Each restaurant decides to have a card or not. It chooses how many visits are needed (5 to 20), the smallest amount for a
   visit to count, and **one dish of its menu** as the gift.
2. A visit counts when it is paid and finished: a delivered order, or a table visit with the customer's own dishes paid, in
   the app or in cash. One stamp a day at most in one restaurant. A booking alone gives none.
3. The amount that counts is the food really paid, after discounts, without delivery, service fee and tip.
4. The card starts by itself at the first visit that counts. There is nothing to install, print or type.
5. When the card is full, the gift is ready and a new card starts at zero. The gift is valid for 60 days. One reminder is sent
   7 days before its end.
6. **Used in a delivery order:** the chosen dish is free when it is added to the basket. Its paid options stay paid. The rule
   of 70% at most stays, so the other dishes must be worth enough. One gift per order, and not with a coupon.
7. **Used at the table:** the customer shows the gift, the waiter taps "Offrir" and brings the dish. It is never put on the
   bill, so no amount changes in the payment at the table.
8. The gift is paid by the restaurant only. Naddina's 15% is calculated as for every promotion, on the price before discount.
9. A cancelled or refunded order takes its stamp back. If the gift was already used, nothing is asked from the customer. A
   gift used in a cancelled order comes back.
10. The restaurant can change or stop the card. Gifts already won are honoured. A card already started keeps its number of
    visits and its dish until it is full, or for 90 days after the card is stopped.
11. If the dish is no longer sold, the restaurant must choose another one of the same price or more before removing it.
12. Creating or changing a card needs `PROMOTION_MANAGE`; "Offrir" needs `ORDER_UPDATE`.

## 5. The restaurant's regular customers

1. A list for the owner and the managers, with a new permission `CUSTOMER_READ`. Employees do not have it.
2. It shows first name, photo, visits (deliveries and at a table), last visit, bookings not honoured and favourite dish. All of it is
   about this restaurant only, over the last 12 months.
3. **Never shown:** phone number, address, last name, orders in other restaurants. There is no export and no free note.
4. "Habitué" means three paid visits in the last 90 days.
5. The restaurant cannot write to a customer from this list. The chat rules do not change. Offers stay in
   "Promotions".
6. A deleted account disappears from the list at once.

## 6. Statistics

1. The sales page already has best dishes and busy hours. They stay there, and nothing is calculated twice.
2. Added to it: delivery and at the table side by side, and new and returning customers.
3. New page "Réservations": people received, bookings kept, cancelled and not honoured, busiest days, and how full the
   room was. The same periods as the sales page.
4. Amounts need `FINANCE_READ`, as today. Booking figures need `BOOKING_READ`.

## Safety and data

- New tables carry `business_id` with row-level security forced: waiting requests, extras, party requests, loyalty programme,
  cards, stamps and gifts. Everything is a new migration, from V125.
- A stamp is unique per order or visit, and per customer, restaurant and day: an event received twice gives one stamp.
- Using a gift locks it, so two orders at once cannot both use it.
- A customer reads only their own requests, parties and cards.
- Deleting an account removes its waiting requests, cards and gifts. An accepted party follows the rule of bookings.
- An older app ignores the new fields and keeps working.
- Payment and permission files are listed for review before release.

## Tests written first

An alert after a cancellation, for a group too large for the free table, at night, and with two servers; a customer who has
booked meanwhile; two parties accepted at once on one table; the whole address with a booking already there; an expired
proposal; a price of an extra changed after the booking; ordering again with a full basket and with a dish no longer sold; two
visits the same day; the same event twice; an amount just under the minimum; a refund before and after the gift is used; one
gift in two orders at once; a gift with a coupon; the 70% limit; a card stopped or changed halfway; a restaurant reading the
customers, cards or parties of another one; an employee opening the list; a deleted account.

## Build order

One branch, `feat/regulars-parties-and-loyalty`. Each part passes every check before the next one.

| Part | Content |
|---|---|
| 1 | Alerts when a table opens, booking and ordering again |
| 2 | Extras and parties |
| 3 | Loyalty card |
| 4 | Regular customers and statistics |

Not included: deposits, a birthday saved in the account, a birthday coupon, points, a card shared by several restaurants,
messages to all customers, a gift deducted from a table bill.

## Answers approved by the Project Owner (2027-01-02)

| # | Question | Answer |
|---|---|---|
| G1 | Who is told when a table opens? | Everyone who waits, at the same time; the first who books has it |
| G2 | How is a party paid? | At the restaurant. The price in the app is for information, no deposit |
| G3 | What is the gift of the loyalty card? | One dish chosen by the restaurant, paid by the restaurant |
| G4 | Which visits count? | Deliveries and paid tables, cash included, one a day |
| G5 | How is the gift used at the table? | The waiter brings it and taps "Offrir"; the bill does not change |
| G6 | Can a gift and a coupon be used in the same order? | No |
| G7 | What may a restaurant see of its customers? | First name, photo, visits, missed bookings, favourite dish. Never phone or address |
| G8 | Who sees this list? | The owner and the managers only |
