# Paying at the end of a table visit

Status: approved by the Project Owner on 2027-01-02, with the answers E1 to E3 as proposed. Built the same day, not released. It completes
`2027-01-01-table-orders-and-cash-design.md`, which said that a cash order cannot become an app payment.

## Rules

1. A customer who chose cash can still pay in the app, until the restaurant records the cash.
2. "Payer" appears on the table page when an accepted order is unpaid and everything accepted is served. It shows the whole
   amount due and two choices: in the app, or in cash.
3. **In the app:** one payment for the whole amount due. When it succeeds, those orders are paid and the restaurant sees it.
4. **In cash:** the restaurant is alerted that the table wants to pay. The customer never marks the cash as paid: only the
   restaurant records money it has received. The customer can still change to the app.
5. The restaurant can record the cash at any moment, asked or not, with "Encaisser en espèces", as today.
6. Dishes can still be added after asking to pay or after paying. They are a new order, due separately.
7. The restaurant frees the table once nothing is due, as today.

## Never paid twice

- Starting an app payment locks the visit and fixes the orders and the amount it covers. One can be under way per visit.
- Recording cash while one is under way first cancels it with the payment provider. If it has already succeeded, the cash is
  refused and the restaurant sees that the table is paid.
- A payment that succeeds after being cancelled is refunded in full and pays no order.
- An abandoned payment closes after 15 minutes and the amount is due again. The customer can also cancel it.
- The table cannot be freed, or closed as unpaid, while a payment is under way.
- The server computes the amount; the app sends the total it showed and a different one is refused.

## Money and data

- A bill payment is a new row with its visit, orders, amount and state. Its orders become app orders only when it succeeds,
  so the restaurant's balance grows once, by the same amount, through the existing calculation. Cash totals never include it.
- Requiring every dish to be served means that no order inside a paid bill can be cancelled, so no partial refund exists.
- The existing payment, signed webhook, reconciliation and full refund are reused. New migration V122; no applied one is edited.
- Commission, fees, promotions and coupons at the table stay at zero.
- The ledger findings (FIN-001) are unchanged: no second balance is created.

## Tests written first

Cash recorded while the payment succeeds; payment arriving after cancellation; two starts at once; a repeated webhook; an order
added during the payment; an unserved dish; changed total; another customer's visit; another restaurant; balance and cash totals;
freeing during a payment; account deletion during a payment.

## Answers approved by the Project Owner (2027-01-02)

| # | Question | Answer |
|---|---|---|
| E1 | Can the customer mark cash as paid alone? | No: they ask, the restaurant confirms |
| E2 | Can they pay before all dishes are served? | No, as a cash order; paying now when ordering stays possible |
| E3 | Can they pay only a part? | No: the whole amount due |
