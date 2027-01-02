# Table orders: pay in the app or in cash

Status: approved by the Project Owner on 2027-01-01, with the four answers C1 to C4 at the end. Built, and
approved for release on 2027-01-01. Not released yet. It covers steps 3 and 4 of `2026-12-31-table-ordering-design.md`; where the two
differ, this one applies.

## Approved rules

1. An account is needed to order. The menu stays visible without one.
2. The customer pays in the app or chooses cash. An app order left unpaid closes after 15 minutes.
3. Dishes can be added at any time, even after paying. Each addition is a new order on the same visit.
4. The restaurant accepts or refuses each order. Refusing an order already paid in the app refunds it in full.
5. Cash: the restaurant accepts before cooking, then marks the money as received, with who and when. Owners and managers
   can, staff only if the owner allows it.
6. Cash never enters the Naddina balance. No fee, promotion or coupon at the table for now.
7. A customer who leaves without paying: the restaurant closes the visit as unpaid, with a reason.

## Customer

1. Scan, say how many people, see the menu. Dishes now have "Ajouter".
2. The table basket is separate from the delivery basket: neither changes the other.
3. "Commander" shows the dishes and the total, with two choices: "Payer maintenant" or "Payer en espèces". Without an
   account, sign-in comes here and the basket is kept.
4. The table page shows each order (waiting, accepted, in the kitchen, served, refused), what is paid, what is still due,
   and "Ajouter des plats". It stays reachable from the home screen until the visit ends.
5. The receipt lists restaurant, table, date, number, customer, dishes, options, prices, total and means of payment.

The choice is made per order. Turning a cash order into an app payment later is not in this version.

## Restaurant

1. "Commander à table" is a switch per address. It needs one table in use. **On by default** since the Project Owner's
   decision of 2027-01-02 (it was off at first); an owner or manager can switch it off, and that choice is kept.
2. Table orders arrive with the other orders, marked "Table 6" and "Payé" or "Espèces", with the same ring.
3. Steps: accept or refuse (with a reason), start cooking, served. No rider is called.
4. The room shows each table as free or open, with the amount due. A table opens to its orders and to "Encaisser".
5. "Encaisser" shows the exact amount due. Typing what the customer gives only calculates the change.
6. "Libérer la table" ends the visit. It is refused while an order waits or is cooking, or an app payment is under way.
   If cash is due, the restaurant collects it or chooses "Parti sans payer" with a reason.

## Order and visit

- An order is `DELIVERY` or `TABLE`, and is paid by `APP` or `CASH`. Existing orders become `DELIVERY` and `APP`.
- A table order has a visit and no address, distance, rider, delivery code or tip. The database enforces both shapes.
- A visit belongs to one table and one customer and starts with the first order. A table has one open visit at most,
  enforced by the database. Until friends can join (step 5), a second person who scans is told that the table is already
  in use and to order with that person or the waiter.
- A table order goes `PENDING_PAYMENT` (app only), `PLACED`, `ACCEPTED`, `PREPARING`, `SERVED`, or ends `REJECTED` or
  `CANCELLED`. `SERVED` is new; `READY_FOR_PICKUP` and `DELIVERED` are refused, so no delivery task can be created.
- A cash order starts at `PLACED` with no payment time. That time is set when the cash is received.
- An order not answered within 15 minutes closes by itself, as today; if paid in the app, it is refunded in full.
- Adding an order, collecting cash and freeing the table lock the visit, so two at once have one winner.
- A table with an open visit cannot be taken out of use. Replacing its QR code does not end the visit.
- Orders keep the restaurant and customer isolation rules (`business_id`, row-level security), as does the visit.

## Money

- The server computes the total: dishes and paid options at the menu price. Commission, delivery fee, rider fee and
  discount are 0. The app sends the total it showed; a different one is refused (`TOTAL_CHANGED`).
- **App:** the existing payment, 15-minute limit, signed webhook and refund are reused unchanged. The restaurant's balance
  grows by the full amount.
- **Cash:** one collection covers every accepted cash order still due on the visit. Each collection is a new row: amount,
  amount given, staff member, time. The server computes the amount due; a collection is refused if it changed meanwhile.
- A mistake is corrected by a reversal row with a reason, before the table is freed. Rows are never changed or deleted:
  the application role gets no `UPDATE` or `DELETE` on them (see FIN-007).
- **Balance:** every balance and payout query counts `APP` orders only. Cash sales appear apart as "Espèces encaissées".
  Regression tests cover each query before the first cash order can exist.
- "Parti sans payer" is never a sale. It is listed for the restaurant with the reason and who closed it.
- Placing an order, collecting and reversing carry a request id: a repeat returns the first result.
- Without the ledger (FIN-001), app orders enter the same computed balance as today. This work creates no second balance.

## Permissions and abuse

- New permission `CASH_COLLECT`: owner and manager always, staff through an owner-only switch "Le personnel peut encaisser".
  Accepting and serving use `ORDER_UPDATE`; the table switch and freeing as unpaid use `LOCATION_MANAGE`.
- The server checks the scanned code when the visit opens. A later order checks that the visit is the customer's own.
- Someone can order from a photo of a card. Nothing is cooked before the restaurant accepts, and an app order is paid
  first. At most three cash orders can wait for an answer on one visit.
- An account with an open visit cannot be deleted, nor a restaurant closed.

## Effects elsewhere

- Delivery order lists and endpoints keep returning `DELIVERY` only, so older app versions never meet an unknown status.
  Table orders have their own endpoints.
- Dispatch, tips, calls, order chat, the delivery lock-screen card and restaurant reviews ignore table orders.
- Alerts: the restaurant gets the new order; the customer gets accepted, refused, served and refunded.
- Admin panel: orders show their type and means of payment; cash is never in "to pay out".

## Tests written first

Balance and payouts without cash, in every query; two staff collecting at once; cash collected while an order is added;
a repeated request; refusal and no answer after an app payment, refunded once; payment arriving after expiry; no delivery
task for a table order; two customers opening one table at once; another restaurant or customer reading a visit; staff
with and without the switch; freeing a table with money due; changed prices.

## Build

Built on one new branch and delivered together: server (app payment, then cash), restaurant app, customer app, admin
panel. The server is deployed before the apps. The switch stays off, so nothing changes for a restaurant until it chooses.
The payment, permission and deletion changes are listed for the Project Owner's review before release.

Not included: friends joining, calling the waiter, asking for the bill, reviews after a visit (step 5), splitting a bill,
partial refunds, a tax invoice.

## Answers approved by the Project Owner (2027-01-01)

| # | Question | Answer |
|---|---|---|
| C1 | Delivery orders need at least 5 000 FCFA. Does this apply at the table? | No minimum: a customer can order one drink |
| C2 | Until when can the customer cancel a table order? | Until the restaurant accepts it |
| C3 | Do table orders unlock invitation rewards or count as a first order? | No: cash orders would be easy to fake |
| C4 | Can cash be corrected after the table is freed? | No: only before, so the day's total stays stable |
