# Checkout Abandonment and Payment Failure — Spec

Status: **draft, awaiting Project Owner approval**. No code has been changed for this spec. It
exists because a customer reported stopping at checkout before paying and the order never
appearing in "Commandes" → "À évaluer", and asked that it appear there with a 15-minute window to
complete payment, that insufficient funds be handled, and that the restaurant never see an unpaid
order.

## 1. What already exists today (verified by reading the code)

More of this is already built than the original report assumed. Before deciding anything new,
here is the current, real behaviour:

| Behaviour | Where | Evidence |
|---|---|---|
| An order row is created the instant checkout is submitted, in status `PENDING_PAYMENT`, **before** payment is confirmed | `Order.place()` | `backend/.../cartordering/domain/Order.java:83-87` |
| A 15-minute payment window already exists and is configurable | `OrderExpiryService` | `amansi.orders.payment-expiry-minutes:15` (default **15**, matches the request exactly) |
| A scheduled job cancels any order still `PENDING_PAYMENT` after that window, every 60s | `OrderExpiryJob` | `@Scheduled(fixedDelayString = "${amansi.orders.expiry-scan-interval:PT60S}")` |
| An expired order's SQL transition | `OrderSystemRepositoryImpl.expireUnpaid` | sets `status = CANCELLED`, `cancel_reason = 'PAYMENT_EXPIRED'` |
| A used promo/referral coupon on an abandoned order is released, not burned | `OrderExpiryService.expireUnpaid()` → `PromotionUsageService.release` | same file |
| The restaurant never sees the order while it is `PENDING_PAYMENT` | `VendorOrderRepositoryImpl` / vendor order queries only select orders from `PLACED` onward | confirms the customer's own stated rule is already true |
| A **second**, related timeout already exists: if the restaurant never responds to a **paid** (`PLACED`) order, it auto-cancels too | `VendorResponseTimeoutService` → `expireUnansweredPaid`, `cancel_reason = 'VENDOR_NO_RESPONSE'` | protects the customer from a restaurant that simply never answers |
| Insufficient funds / a declined card | Stripe's own payment sheet, synchronously, inside checkout | `StripeCardPaymentLauncher.pay()` catches `StripeException` and returns `CardPaymentOutcome.failed` with Stripe's own message **immediately** — this is not the 15-minute path at all, the customer sees it instantly in the payment sheet |
| A machine-readable reason is already sent to the client | `OrderDto.statusReason` (e.g. `PAYMENT_EXPIRED`, `VENDOR_NO_RESPONSE`) | `apps/user/lib/features/orders/data/order_dto.dart:89` |
| Both have integration tests today | `OrderExpiryIntegrationTests`, `VendorResponseTimeoutIntegrationTests` | not re-run as part of this spec; cited as existing evidence only |

So: the money-safety half of the request — a time-boxed window, no restaurant visibility before
payment, no coupon leakage, graceful insufficient-funds handling — is already built, already
tested, and already running. Nothing here needs new backend work **unless** the decisions in §3
change the 15-minute number, the cancel semantics, or what counts as "abandoned."

## 2. The actual gap

The customer-facing app currently shows **nothing** about a `PENDING_PAYMENT` order:

- `OrderHistoryList` (the "Toutes les commandes" tab) explicitly filters out any order whose
  status is `pendingPayment`:
  `apps/user/lib/features/orders/presentation/widgets/order_history_list.dart` —
  `page.items.where((order) => order.status != OrderStatus.pendingPayment)`.
- There is no screen or banner that lets the customer resume/retry payment on an order they
  already started.
- Once the 15-minute job cancels it, the order becomes `CANCELLED` — at that point the existing
  filter no longer hides it, so it **will** appear in "Toutes les commandes" retroactively, labelled
  as a cancelled order, with `statusReason: PAYMENT_EXPIRED`. It will **not** appear in
  "Remboursements", because that tab additionally requires `order.paidAt != null`
  (`refund_orders_provider.dart`), and an order that never completed payment has no `paidAt`. There
  is nothing to refund, so this is correct, not a bug.
- "À évaluer" is specifically "delivered orders I have not reviewed yet"
  (`OrdersToReviewList` filters on `order.status == delivered`). An order that was never even
  paid has nothing to review. Putting it there would be the first thing a reviewer of this spec
  should reject — it would confuse "I owe this restaurant a rating" with "I almost ordered and
  didn't."

## 3. Open questions for the Project Owner

These are genuinely product decisions, not implementation details, and are listed here instead of
being assumed, per the project's standing rule that an order-state/money rule is never defaulted.

| # | Question | Options |
|---|---|---|
| Q1 | Where should an in-progress (`PENDING_PAYMENT`) order be visible to the customer, if at all, during its 15-minute window? | (a) Nowhere, exactly as today — the customer just retries from the same checkout screen if they haven't left it. (b) A small persistent "Finish your payment" banner/chip, similar to the existing `ActiveOrderBanner`, that lets them jump back into the Stripe payment sheet. (c) Shown in "Toutes les commandes" as a distinct "Payment pending — Xm left" card (requires removing the current `!= pendingPayment` filter and adding a new visual state). |
| Q2 | Once the 15 minutes lapse and the order auto-cancels, should the customer be told at all (push/toast), or is silently seeing it later in "Toutes les commandes" (as confirmed in §2) enough? | (a) Silent, as today. (b) A push notification ("Your order at X was cancelled — payment wasn't completed in time"). |
| Q3 | Is 15 minutes still the right number? | Keep the current default, or change `amansi.orders.payment-expiry-minutes`. |
| Q4 | Should a customer be able to resume the **same** order (same cart, same reserved coupon) after closing the payment sheet, or must they always start a new checkout if they come back later (even within the 15 minutes)? | (a) Resume same order via option (b)/(c) above. (b) Always start over; the old `PENDING_PAYMENT` row just expires unused. |
| Q5 | Should "the restaurant did not accept" (a **paid**, `PLACED` order where the restaurant hasn't acted) get any customer-facing timer/messaging, given `VendorResponseTimeoutService` already force-cancels those automatically too? | Out of scope for this spec unless the Project Owner wants it folded in here — flagged for visibility since it's adjacent and already partly built. |

## 4. What this spec does **not** cover

- Changing the 15-minute default, the cancel SQL, or the promotion-release logic — all already
  built and already match the request; no change proposed unless Q3 says otherwise.
- Admin-side visibility/reporting of abandoned checkouts — not raised by the original report.
- Any change to how Stripe reports a decline — already instant and already correct.

## 5. Next step

Once the Project Owner answers Q1–Q5, this becomes a normal small-change spec (client-only,
since the backend already does the hard part) and implementation proceeds with TDD per the usual
process — no code before that approval.
