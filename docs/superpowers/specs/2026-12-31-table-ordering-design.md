# Ordering at the table with a QR code: design

Status: screens and proposals approved by the Project Owner on 2026-12-31. Nothing is built. T3 is still open. It creates a new kind of order and the first cash
payments of the platform, so each part gets its detailed section reviewed
before code. No cash order exists before the balance excludes cash.

Screens: page "Commander à table, à valider" of the design canvas (approved).

## What the Project Owner asked for (2026-12-31)

A restaurant prints a QR code for each table. A customer scans it, the app opens that exact restaurant, the customer
says how many people they are, sees the menu, orders, sees the receipt, and pays in the app or in cash. The restaurant
marks the cash as paid.

## How it works

1. The restaurant creates its tables (number, places, area) and prints one card per table.
2. The customer scans. The app opens the restaurant with the table known, and asks for the number of people.
3. The menu shows what the restaurant sells, without delivery fee, address or rider.
4. The customer sends the order and chooses to pay now in the app, or at the end in cash.
5. Paid now: the kitchen gets the order once the payment succeeds. Cash: the restaurant confirms first, then cooks.
6. The customer follows sent, in the kitchen, served; can add dishes, call the waiter, or ask for the bill.
7. Cash: the restaurant sees the amount and the change to give, and confirms. The customer gets the receipt at once.
8. The restaurant frees the table. The next customer starts with an empty bill.

## Rules proposed

- A table visit groups one or more orders, the people at the table and one bill. A table has one open visit at a time.
- Friends who scan the same code join the open visit after someone already at the table, or the restaurant, accepts.
- The card holds a random code and no table number, price or restaurant data. The restaurant can replace a code; the old
  one stops working. A photo of a card is therefore not enough forever, but it does work until the code is replaced.
- An unpaid order never reaches the kitchen without the restaurant's confirmation. This is the protection against orders
  sent from outside with a photo of the card.
- The server computes every amount. The restaurant confirms "cash received" for the exact amount due, it cannot type
  another total. The amount given by the customer only serves to show the change and is not an accounting figure.
- Confirming cash is done once (`Idempotency-Key`), needs its own permission, and records who and when. A mistake is
  corrected by a recorded reversal, never by deleting.
- The same amount cannot be paid twice: a payment in the app under way blocks the cash confirmation, and the reverse.
- Table data and visits carry `business_id` and follow the tenant rules.
- No rider, delivery task, delivery code or tip is created for a table order.

## What exists already

- The camera scanner and the QR drawing (`mobile_scanner`, `qr_flutter`) are in the customer app for invitations.
- The menu, options, cart pricing, order acceptance, preparation time, chat and push alerts can be reused.
- Not there: tables, order type, cash, table bills, printing, and links that open the app from the phone's own camera.

## Risks found in the code

1. **Vendor balance.** It is computed as the sum of paid orders minus refunds (`FINANCIAL_LEDGER.md` section 1). Cash is
   already in the restaurant's hands, so a cash order counted there would be paid a second time. Cash must be excluded
   from that balance and shown apart, with a regression test, before the first cash order exists.
2. **Platform fee on cash.** The platform cannot hold back 750 FCFA from money it never receives. Charging it means a debt
   of the restaurant, which belongs to the ledger that is not approved yet (`FINANCIAL_LEDGER.md` section 12, Q34).
3. **An order always has a delivery address today** (`Order`), and `READY_FOR_PICKUP` triggers the search for a rider.
   Table orders need their own type through ordering, dispatch, pricing, notifications, reviews and the panels.
4. **Printed links cannot change.** The address inside the QR code must be on a domain the platform keeps for good, chosen
   before the first card is printed. The same link opens the app, or a page to install it.

## Build order, each part on its own branch

1. Tables and cards: tables, codes, replace a code, printable PDF. Shared with table bookings.
2. Scan and menu: open the restaurant from the card, number of people, menu for the table. No order yet.
3. Table order paid in the app: visit, bill, adding dishes, the room screen for the restaurant.
4. Cash: confirmation, change, receipt, separate totals, exclusion from the balance.
5. Group and service: friends joining, call the waiter, ask for the bill, review after the visit.

## Questions and answers

The approval of 2026-12-31 accepted the proposals. T3 needs an answer only if a fee is ever charged on cash. T7 was
answered on 2026-12-31: `https://naddinaexpress.com`. Before the first card is printed, the domain must serve the page
that opens the app and the two files iPhone and Android need to trust the link.

| # | Question | Accepted proposal |
|---|---|---|
| T1 | Does a table order carry the 750 FCFA service fee? The screens show none. | No fee at the table at first |
| T2 | Cash first, or payment in the app first? | App first; cash once T1 and T3 are settled |
| T3 | If there is a fee on cash orders, how does the restaurant pay it? | Decide with the ledger |
| T4 | Must a customer have an account to order at the table? | Yes, as today; the menu is visible without one |
| T5 | Who may confirm cash? | Owner and manager, staff if the owner allows it |
| T6 | Do promotions and coupons apply at the table? | Not in the first version |
| T7 | Which permanent domain goes in the printed codes? | `https://naddinaexpress.com` |
| T8 | What happens when a customer leaves without paying cash? | The restaurant closes the visit as unpaid, with a reason |
| T9 | Can friends split the bill? | Not in the first version |

## Not in this design

Splitting a bill, a till or fiscal receipt, printing in the kitchen, ordering from a web page without the app.
