# Promotions, Coupons and Referrals — Design

Status: **approved by the Project Owner on 2026-10-06. Promotions, coupons and campaigns are implemented
(phases 1 to 4 and the three UIs of §13); referrals (phase 5) are implemented as described in "Referrals as
built" below, which overrides §3.5 and §9 wherever they differ.** The defaults of §15 stand as written until
the Owner says otherwise.

Promotions by occasion, dish and category, published without admin approval, follow
`superpowers/specs/2026-12-31-occasion-promotions-design.md` (approved 2026-12-31). Its steps P-1 to P-8 are
built (V114 to V118). Naddina gives personal coupons (welcome, return, campaign) within a monthly budget kept in the admin panel, see "Coupons from Naddina" there. Admins keep the event calendar, the customer title of a campaign and the "low prices" amount;
the home banner shows only while such a campaign is live and a nearby restaurant has a promotion for its event. Where this document still describes approval (`PENDING_APPROVAL`, approve, reject), that one wins.

## Referrals as built (2026-10-08)

Confirmed by the Project Owner and implemented in the module `referrals` (it depends on `cartordering`,
`promotions` and `customeridentity`; `promotions` does not depend on it).

| Rule | As built |
|---|---|
| Invitation validity | **15 days** (`amansi.referral.invitation-validity`) |
| Friends per invitation | **5** different customers (`max-referrals`) |
| Creating an invitation | once per **15 days** (`invitation-cooldown`), and only after the customer has had **one order delivered**; the customer is told by push (`REFERRAL_UNLOCKED`) when that happens |
| Token | stateless, HMAC-signed with a server secret (`token-secret`); carries no customer id; the link is `<link-base-url>/<token>`; the QR encodes the link |
| Invitation states | `ACTIVE`, `EXHAUSTED`, `EXPIRED`, `REVOKED` |
| Referral states | `PENDING` (attached, waiting for the first order) → `REGISTERED` (a paid order is in progress) → `QUALIFIED` (the earliest **DELIVERED** paid order) → `REWARDED`; also `REJECTED` (admin) and `EXPIRED` |
| Qualification | decided again from the orders' facts on `OrderPaid`, on `OrderStatusChanged` and by a maintenance job every 5 minutes, so it is idempotent; cancelled, failed or refunded orders never qualify; qualification window `qualification-window` (assumed **30 days**, to be confirmed) |
| Reward | a personal coupon (`source = REFERRAL`, `holder_customer_id`, `referral_id`, platform-funded, single use, not listed); unique per referral and side; created only on qualification, never on scan |
| Reward terms | versioned `RewardPolicy` per side (`INVITER`, `INVITEE`) edited by an admin; **no reward is issued until both sides are configured** (a side can be configured as off); no amount is invented in code |
| Pricing | only the holder can use the code (others get `UNKNOWN_CODE`); a referral coupon and a promotion do not stack: the bigger saving wins and a tie keeps the promotion |
| Abuse | one referral per referred customer ever, no self-referral, attach rate-limited (10 per hour), every refusal has a `REFERRAL_*` code, every step is in `referrals.event`, admin may reject a referral or revoke an invitation with a reason |
| Notifications | `REFERRAL_UNLOCKED`, `REFERRAL_JOINED` (inviter), `REFERRAL_REWARDED` |
| Customer app | Profile → Invite Friends (generate, red Amansi QR card, share as image/link, countdown, slots, history, rewards) and a "+" scan button next to the notifications button on Home; a friend can also type the code |
| Admin panel | Growth → Referrals: reward editor per side, referral list with status filter, history, reject, revoke (`REFERRAL_READ`, `REFERRAL_MANAGE`) |

Not built: opening the link from outside the app (universal/deep link); friends scan inside the app or
paste the code.

What differs from the design as written, so nothing is silently different:

- **Scope of an offer** is the whole food subtotal. Limiting a discount to named products or categories
  (`ITEMS`, `CATEGORIES`) is not built; `PLATFORM_WIDE`, `BUSINESS` and `LOCATIONS` are.
- **Funding.** A restaurant's offers are always funded by the restaurant. An offer from Amansi is funded by
  Amansi; making Amansi's offer charge a restaurant (`VENDOR` or `SPLIT`) needs the `VendorConsent` record,
  which is not built, so the API refuses it. The engine itself already splits `SPLIT` exactly.
- **Stacking.** One promotion per target (food, delivery fee, commission), plus at most one coupon, and a
  promotion and a coupon combine. The rules are in code, not yet an editable `StackingPolicy`.
- **Permissions.** Three admin permissions instead of the fourteen of §5.1: `PROMOTION_READ`,
  `PROMOTION_MANAGE` and `PROMOTION_APPROVE`. Vendors have `PROMOTION_READ` (all staff) and `PROMOTION_MANAGE`
  (owner and manager).
- **The "service fee" target is the 15% Amansi commission** (the flat 750 XOF fee was retired, Q1).
- **Reservation** uses a Postgres advisory lock per offer inside the placement transaction, so two orders
  cannot both take the last use; the limits are re-checked under that lock.
- **Vendor-funded discounts reduce what a restaurant earns** in the admin payout balances
  (`subtotal - vendor_funded_discount`). Sales reports still show the customer's food spend gross.
- Not built: referrals, the customer coupon wallet, the performance report page, versioned reward and
  stacking policies, and a "you saved X" line (the discount lines are shown on the receipt and the invoice).
Source of the rules: the Project Owner's written answer of 2026-10-06. Where this design chooses a
default the Owner did not state, it is marked **[DEFAULT]** and listed in §15 for confirmation.
Where it conflicts with an existing governing document, it says so in §14.

This document supersedes `DOMAIN_MODEL.md` §12 (which described a Coupon as "a redeemable code
instance of a Promotion"). The Owner asked for three separate concepts; §14 lists the edits to make
in the other documents once this design is approved.

---

## 1. Principles

1. **Three concepts, never one generic "discount" entity.** A *Promotion* is automatic, a *Coupon*
   is a code or a personal entitlement, a *Referral* is a relationship that produces coupons. They
   share a value object (`DiscountTerms`, §3.1) and nothing else.
2. **The backend is the only place a discount is calculated.** Flutter and Next.js display what the
   API returns. No client ever sends a discount amount.
3. **Every discount has an explicit funding party** (`PLATFORM`, `VENDOR`, `SPLIT`) and the funding
   allocation is stored with the order, immutably, so the money is auditable.
4. **Money is integer minor units (XOF).** No floating point anywhere in pricing. Percentages are
   stored as basis points and rounded half up, once, at a defined step (§6).
5. **Discounts apply to the food subtotal only**, unless a campaign explicitly targets the delivery
   fee or the service fee. Driver pay never changes because of a discount.
6. **Stacking is configuration, enforced in one place.** Nothing is assumed to combine.
7. **A QR code never grants anything.** It carries an opaque token; the backend decides.

---

## 2. Bounded context and module boundaries

A new Modulith module `promotions` (the scaffold package already exists) owns promotions, coupons,
referrals and the **pricing engine**. It depends on nothing outside its published interfaces.

| Concern | Owner | Notes |
|---|---|---|
| Promotion, Coupon, Campaign, Referral, reward policy, stacking policy | `promotions` | New |
| Final price calculation for a cart/order | `promotions` → `PricingService` (`@NamedInterface`) | Called by `cartordering` at quote and at placement |
| Order snapshot of discounts | `cartordering` | `order_discount` rows, written at placement |
| Financial allocation of the funding split | `paymentscommission` | Reads the order snapshot (see `FINANCIAL_LEDGER.md`) |
| Customer identity, "is this customer new" | `customeridentity` | Via a published query |
| Notifications of rewards | `notifications` | Via domain events |

Dependency direction: `cartordering → promotions` (to price) and `promotions ← events` from
`cartordering` (order paid, delivered, cancelled, refunded). `promotions` never reads
`cartordering` tables directly; it receives what it needs in the `PricingContext` and in events.

---

## 3. Domain model

### 3.1 `DiscountTerms` (value object, shared)

| Field | Meaning |
|---|---|
| `target` | `FOOD`, `DELIVERY_FEE`, `SERVICE_FEE` — the amount the discount reduces |
| `kind` | `PERCENTAGE` (basis points) or `FIXED` (minor units) |
| `value` | basis points (1–10000) or minor units (> 0) |
| `maxDiscount` | optional cap in minor units (mainly for percentages) |
| `minimumOrder` | optional minimum **food subtotal** for the discount to apply |
| `scope` | what the discount reads: `ORDER` (whole food subtotal), `ITEMS` (named products), `CATEGORIES` (named categories) |
| `freeDelivery` | shorthand: `target = DELIVERY_FEE`, `kind = PERCENTAGE`, `value = 10000` |

Invariants: a discount never exceeds the amount of its target; `target = DELIVERY_FEE` or
`SERVICE_FEE` is only allowed on a campaign created by Platform Admin (§5); a `FIXED` discount that
exceeds the target is capped at the target, never rejected at checkout.

### 3.2 `Promotion` — automatic discount

An order qualifies automatically when its conditions match; the customer enters nothing.

| Field | Notes |
|---|---|
| `id`, `name`, `description` | Shown to the customer (translated, §12) |
| `owner` | `PLATFORM` or `VENDOR`; **immutable** |
| `businessId` | required when `owner = VENDOR` (database check), null for platform-wide |
| `scope` | `PLATFORM_WIDE`, `BUSINESS`, `LOCATIONS` (list), `FIRST_ORDER` (audience, §3.5) |
| `terms` | a `DiscountTerms` |
| `funding` | `PLATFORM`, `VENDOR`, `SPLIT` |
| `platformShareBasisPoints` | required iff `funding = SPLIT` (1–9999); the vendor share is the remainder |
| `audience` | `EVERYONE` or `NEW_CUSTOMERS` (no earlier paid order) |
| `perCustomerLimit` | uses per customer, null = unlimited |
| `totalUsageLimit`, `totalBudget` | optional global caps (count and money) |
| `validFrom`, `validUntil` | window, evaluated in the order's placement instant |
| `stackingGroup`, `priority` | §8 |
| `campaignId` | optional grouping (§3.4) |
| `status` | `DRAFT → PENDING_APPROVAL → ACTIVE ⇄ PAUSED → ENDED`; `REJECTED`; `EXPIRED` (derived when the window ends) |
| `createdBy`, `approvedBy`, `approvedAt`, `rejectionReason` | audit |

**Funding rule (the rule the Owner asked to be explicit):**

| Owner | Allowed funding |
|---|---|
| `VENDOR` | **`VENDOR` only.** A vendor cannot make Amansi pay. |
| `PLATFORM` | `PLATFORM`, `VENDOR` (restaurant-specific co-promotion, only with that vendor's recorded consent), or `SPLIT` (also needs consent for the vendor share) |

A platform promotion that charges a vendor part of the discount requires a `VendorConsent` record
(business, promotion, who accepted, when). Without it the promotion cannot become `ACTIVE`.

### 3.3 `Coupon` — code or personal entitlement

| Field | Notes |
|---|---|
| `id` | |
| `code` | nullable. Unique, case-insensitive, stored normalised (`AMANSI1000`). Null for a personal entitlement with no code |
| `source` | `MANUAL`, `CAMPAIGN`, `REFERRAL` |
| `owner`, `businessId` | same rule as Promotion: `VENDOR` ⇒ `businessId` required and funding `VENDOR` |
| `holderCustomerId` | null = anyone with the code may redeem; set = personal entitlement, only that customer |
| `terms` | a `DiscountTerms` |
| `funding`, `platformShareBasisPoints` | same constraints as Promotion |
| `validFrom`, `validUntil` | |
| `usageLimitTotal` | how many times the coupon can be redeemed in total (a personal entitlement is 1) |
| `usageLimitPerCustomer` | |
| `status` | `DRAFT → PENDING_APPROVAL → ACTIVE ⇄ PAUSED`; `REDEEMED` (limit reached), `EXPIRED`, `REVOKED` |
| `referralId` | set when `source = REFERRAL` |
| `campaignId` | optional |

A coupon is **not** a subtype of Promotion. It carries its own `DiscountTerms`, because the Owner
wants a coupon to be an entitlement in its own right (a referral reward has no promotion behind it).

### 3.4 `Campaign` — marketing grouping

A Campaign has a name, objective, owner, window, an optional **budget** (minor units, platform- or
vendor-funded portion tracked separately) and a status. Promotions and coupons may reference one. It
carries no discount logic; it exists for reporting ("Free Delivery Weekend: 412 uses, 380,000 XOF
absorbed by Amansi") and to pause a whole campaign at once. Admin creates platform campaigns; a
vendor creates campaigns for their own business only.

### 3.5 Referral

Two aggregates and one policy. **A Referral is not a coupon.**

**`ReferralInvitation`** — what the inviter shares.

| Field | Notes |
|---|---|
| `id`, `inviterCustomerId` | |
| `tokenHash` | SHA-256 of the secret token; the token itself is shown once in the link/QR and never stored |
| `createdAt`, `expiresAt` | validity **30 days** |
| `maxReferrals` | **3** different new customers |
| `status` | `ACTIVE`, `EXHAUSTED` (3 referred), `EXPIRED`, `REVOKED` |

Rule: **a customer may create one invitation per 30 days.** While one is `ACTIVE` the app shows the
same one again; after it expires or is exhausted, a new one can be created only once 30 days have
passed since the *previous invitation was created*. **[DEFAULT]** An exhausted invitation does not
reset the 30 days (stops farming).

**`Referral`** — one invited customer.

| Field | Notes |
|---|---|
| `id`, `invitationId`, `inviterCustomerId`, `referredCustomerId` | `referredCustomerId` is **unique across the whole table** (a customer can be referred once, ever) |
| `status` | `PENDING` (registered with the token) → `QUALIFIED` (first qualifying order done) ; `REJECTED` (abuse check failed, order refunded/cancelled before qualifying); `EXPIRED` (invitation expired before qualifying) |
| `qualifyingOrderId`, `qualifiedAt`, `rejectionReason` | |
| `attachedAt` | when the referred customer used the token |

**`ReferralRewardPolicy`** (configuration, admin-editable, versioned): for each side (`INVITER`,
`INVITEE`) the coupon template to issue: discount amount, minimum order, validity in days, per-customer
limit, funding. **[DEFAULT]** funding `PLATFORM`. Rewards are **normal coupons** with
`source = REFERRAL`, issued by the coupon system when a Referral becomes `QUALIFIED`. The policy is
read at issue time and the issued coupon is a snapshot; later policy changes never alter coupons
already issued. Nothing about the reward is encoded in the QR or the token.

### 3.6 Application records (what actually happened)

**`CouponRedemption`** — `id, couponId, customerId, orderId, status (RESERVED | CONSUMED | RELEASED),
discountAmount, reservedAt, consumedAt, releasedAt`. `(orderId, couponId)` is unique.
A coupon is **reserved** when the order is placed (so two orders cannot spend the same entitlement),
**consumed** when the payment is captured, and **released** when the order expires, is cancelled
unpaid, or is refunded before delivery. A released personal entitlement becomes usable again if still
within its validity.

**`PromotionApplication`** — the same for promotions (`RESERVED/CONSUMED/RELEASED`), so per-customer
and global usage limits are counted from one place.

**`OrderDiscount`** (owned by `cartordering`, written at placement, immutable) — see §6.4.

---

## 4. Data model (PostgreSQL, schema `promotions`)

Conventions: UUID primary keys, `bigint` minor units, `text` enums with check constraints,
`created_at/updated_at timestamptz`, optimistic `version` where updated concurrently. **Never edit an
applied migration**; these are new migrations.

```
promotions.campaign (
  id, owner, business_id, name, objective, budget_minor_units, valid_from, valid_until, status, created_by, ...,
  check (owner = 'PLATFORM' or business_id is not null))

promotions.promotion (
  id, owner, business_id, campaign_id, name, description, scope, audience,
  target, kind, value, max_discount_minor_units, minimum_order_minor_units, item_scope,
  funding, platform_share_basis_points, per_customer_limit, total_usage_limit, total_budget_minor_units,
  valid_from, valid_until, stacking_group, priority, status,
  created_by, approved_by, approved_at, rejection_reason, version, ...,
  check (owner = 'PLATFORM' or business_id is not null),
  check (owner <> 'VENDOR' or funding = 'VENDOR'),
  check (funding <> 'SPLIT' or platform_share_basis_points between 1 and 9999),
  check (target = 'FOOD' or owner = 'PLATFORM'))
promotions.promotion_location (promotion_id, location_id)
promotions.promotion_product  (promotion_id, product_id)
promotions.promotion_category (promotion_id, category_id)
promotions.vendor_consent (id, promotion_id, business_id, accepted_by, accepted_at)

promotions.coupon (
  id, code (unique on lower(code) where not null), source, owner, business_id, holder_customer_id, referral_id,
  campaign_id, target, kind, value, max_discount_minor_units, minimum_order_minor_units, item_scope,
  funding, platform_share_basis_points, valid_from, valid_until,
  usage_limit_total, usage_limit_per_customer, status, version, ..., (same owner/funding checks))
promotions.coupon_product / coupon_category (...)

promotions.promotion_application (id, promotion_id, customer_id, order_id, status, amounts, ..., unique(order_id, promotion_id))
promotions.coupon_redemption     (id, coupon_id,    customer_id, order_id, status, amounts, ..., unique(order_id, coupon_id))

promotions.referral_invitation (id, inviter_customer_id, token_hash unique, created_at, expires_at, max_referrals, status)
promotions.referral (id, invitation_id, inviter_customer_id, referred_customer_id unique,
                     status, qualifying_order_id, attached_at, qualified_at, rejection_reason)
promotions.referral_reward (id, referral_id, beneficiary ('INVITER'|'INVITEE'), coupon_id, issued_at,
                            unique(referral_id, beneficiary))                -- reward issued once
promotions.referral_reward_policy (id, version, side, amount, minimum_order, valid_days, per_customer_limit,
                                   funding, active_from, created_by)
promotions.stacking_policy (id, version, active_from, rules jsonb, created_by)
```

In `cartordering` (new migration): `cartordering.order_discount` —

```
order_discount (
  id, order_id, business_id,                         -- tenant-owned: explicit business_id, RLS on business_id
  source_type ('PROMOTION'|'COUPON'), source_id, source_label,  -- label snapshotted for the receipt
  target ('FOOD'|'DELIVERY_FEE'|'SERVICE_FEE'),
  amount_minor_units, platform_funded_minor_units, vendor_funded_minor_units,
  check (amount = platform_funded + vendor_funded))
```
and on `orders`: `food_discount_minor_units`, `delivery_discount_minor_units`,
`service_discount_minor_units`, `platform_funded_discount_minor_units`,
`vendor_funded_discount_minor_units` (denormalised sums for fast reads; `order_discount` is the
source of truth). `total = subtotal − foodDiscount + (deliveryFee − deliveryDiscount) + (serviceFee − serviceDiscount)`.

**Tenancy.** `promotion`, `coupon`, `campaign` rows with `owner = 'VENDOR'` are tenant-owned: they
carry `business_id` and are protected by RLS on `business_id` exactly like other tenant tables.
`owner = 'PLATFORM'` rows have no business and are not tenant-owned; they are read by vendors only
through a read-only view of *their own* applications and by the platform through the admin pool. The
database check `owner = 'PLATFORM' or business_id is not null` is what makes the explicit `business_id`
rule hold for every tenant-owned row.

---

## 5. Authorization

### 5.1 Platform Admin (new permissions)

`PROMOTION_READ`, `PROMOTION_CREATE`, `PROMOTION_UPDATE`, `PROMOTION_APPROVE` (approve/reject vendor
promotions), `PROMOTION_ACTIVATE` (activate/pause/end), `COUPON_READ`, `COUPON_CREATE`, `COUPON_UPDATE`,
`COUPON_REVOKE`, `CAMPAIGN_MANAGE`, `REFERRAL_READ`, `REFERRAL_CONFIGURE` (reward policy), `STACKING_CONFIGURE`,
`PROMOTION_REPORT_READ`. Super Admin gets them at startup (as `FINANCE_READ` does today). Every state
change writes an audit log entry.

Platform Admin may: create platform-wide, restaurant-specific, first-order, free-delivery and referral
campaigns and platform coupons; approve, reject, activate, deactivate and configure **vendor**
promotions; they may **not** edit a vendor promotion's terms (they approve or reject it as submitted,
or pause it).

### 5.2 Vendor (new `VendorPermission`s)

`PROMOTION_READ` (Owner, Manager, Staff), `PROMOTION_MANAGE` (Owner, Manager). A vendor can:

- create/edit/pause/end promotions, coupons and campaigns **for its own business** (and optionally
  limited to some of its own locations), `target = FOOD` only, `funding = VENDOR` only;
- never create platform-wide scope, never `DELIVERY_FEE`/`SERVICE_FEE` targets, never choose another
  funding, never modify a promotion with `owner = PLATFORM`.

Vendor promotions and coupons need **no approval** (Project Owner, 2026-12-31). They are live once published, or at
their start date. Instead:

- A restaurant's discount is at most 70%, for each promotion (`422 DISCOUNT_TOO_HIGH`) and for one whole order.
- A dish whose price was raised in the last 7 days cannot enter a new promotion, and the price of a promoted dish
  cannot be raised.
- An admin can pause any offer with a reason, which the restaurant receives (`OFFER_PAUSED`).
- An offer paused by an admin (`paused_by_platform`, V104) can only be resumed by an admin
  (`409 OFFER_PAUSED_BY_PLATFORM`). The restaurant may still edit or end it.
- The same holds for a campaign paused by an admin (V105): the restaurant may end it, not resume it.

### 5.3 Customer

Customers only call: validate/apply a coupon code at checkout, list their wallet of coupons, create
and read their own referral invitation, attach a referral token at registration. Tenant isolation:
all vendor-side reads use `@TenantScoped` + RLS; cross-tenant reads (admin reports) use the admin pool.

---

## 6. The pricing engine

`PricingService.price(PricingContext) → PricedOrder`, a pure function over its inputs plus the
promotion/coupon repositories. It lives in the domain/application layers of `promotions` and is
unit-testable without a database (rule evaluation takes already-loaded candidate lists).

### 6.1 Input — `PricingContext`

`customerId`, `isNewCustomer`, `businessId`, `locationId`, `lines[] { productId, categoryId, unitPrice, quantity }`,
`foodSubtotal`, `deliveryFee`, `serviceFee`, `couponCodes[]`, `now`, plus the customer's usage counts
(loaded by the caller from `PromotionApplication`/`CouponRedemption`). All amounts are integer minor units.

### 6.2 Algorithm

1. **Collect candidates**: active promotions whose window, scope (platform/business/location),
   audience, minimum order and usage limits match; coupons named in `couponCodes` plus the customer's
   personal entitlements that the customer chose or that are `autoApply` **[DEFAULT: personal
   entitlements are not applied unless selected]**. Reject a code with a precise reason
   (`EXPIRED`, `NOT_YET_VALID`, `MIN_ORDER_NOT_MET`, `USAGE_LIMIT_REACHED`, `NOT_FOR_THIS_RESTAURANT`,
   `NOT_YOUR_COUPON`, `CANNOT_COMBINE`, `UNKNOWN_CODE`), never a generic failure.
2. **Resolve stacking** (§8) to a final, ordered list of applicable discounts.
3. **Apply in order** — food discounts first, each on the *remaining* food amount, then delivery,
   then service fee. Each discount is computed as:
   `amount = min(remainingTarget, maxDiscount ?? ∞, kind == PERCENTAGE ? roundHalfUp(base × bp / 10000) : value)`
   where `base` is the eligible part of the food subtotal (whole order, or only the matching lines).
   Percentages round **half up, once per discount**.
4. **Funding allocation** per discount: `PLATFORM` → all platform; `VENDOR` → all vendor; `SPLIT` →
   `platform = roundHalfUp(amount × platformShareBasisPoints / 10000)`, `vendor = amount − platform`
   (so the two always sum exactly to the amount; no rounding leak).
5. **Totals**: `customerTotal = foodSubtotal − foodDiscount + (deliveryFee − deliveryDiscount) + (serviceFee − serviceDiscount)`;
   never below zero; a fully discounted order is allowed (total may be 0 — see open question Q7).

### 6.3 Output — `PricedOrder`

`lines`, `discounts[]` (each with source, target, amount, platformFunded, vendorFunded, label),
`foodDiscount`, `deliveryDiscount`, `serviceDiscount`, `platformFundedTotal`, `vendorFundedTotal`,
`customerTotal`, and `rejectedCodes[] { code, reason }`. The customer app renders exactly these
numbers.

### 6.4 When it runs

- **Quote** (cart screen, coupon entry): `price()` with no side effect.
- **Placement**: `price()` again inside the placement transaction (never trust the earlier quote),
  then `order_discount` rows are written and usage is **reserved** (`RESERVED`) in the same
  transaction; usage limits are checked with row locks on the coupon/promotion usage counters so two
  concurrent orders cannot exceed a limit.
- **Payment captured** → `CONSUMED`. **Order expired / cancelled unpaid / refunded** → `RELEASED`.

### 6.5 What discounts never touch

Driver earnings (the delivery fee less the driver fee) are computed from the **undiscounted** delivery
fee. A free-delivery campaign makes the customer pay 0 for delivery while the driver is still owed the
same amount; the difference is a **platform-funded delivery discount** recorded in `order_discount`
(target `DELIVERY_FEE`, `platform_funded = amount`) and shows in the ledger as a platform promotion
expense (`FINANCIAL_LEDGER.md`).

---

## 7. Worked examples (all integer XOF)

Food 10,000; delivery fee 1,140; service fee 750 (the retired flat fee, kept here only because the arithmetic of the examples below uses it; since 2026-10-06 the customer instead pays a 15% commission of 1,500 on top, and every funding split works the same way: the discount only ever reduces the food, the delivery fee or the commission as the campaign states).

| Case | Discount | Customer pays | Platform funds | Vendor funds | Vendor earns | Notes |
|---|---|---|---|---|---|---|
| None | — | 11,890 | 0 | 0 | 10,000 | |
| Platform coupon 1,000 off food | food 1,000 | 10,890 | 1,000 | 0 | 10,000 | Amansi absorbs |
| Vendor promotion 1,000 off food | food 1,000 | 10,890 | 0 | 1,000 | 9,000 | deducted from vendor |
| Split 1,000, platform 600 | food 1,000 | 10,890 | 600 | 400 | 9,600 | 600 + 400 = 1,000 |
| 20% off food (vendor) | food 2,000 | 9,890 | 0 | 2,000 | 8,000 | |
| Free delivery (platform) | delivery 1,140 | 10,750 | 1,140 | 0 | 10,000 | driver still owed delivery fee − 150 |
| Fixed 20,000 off, food 10,000 | food 10,000 (capped) | 1,890 | per funding | per funding | | never exceeds target |

---

## 8. Stacking rules

A single **`StackingPolicy`** (versioned configuration, edited by `STACKING_CONFIGURE`) decides what
combines. It is evaluated only in `PricingService`; no screen and no other service re-implements it.

Rules, each independently switchable, with the **[DEFAULT]** the Owner should confirm:

| Rule | Default |
|---|---|
| A promotion and a coupon on the same order | **Allowed** |
| More than one promotion on the same order | **Not allowed** — only the single best (largest customer saving, then highest `priority`) among promotions of the same `stackingGroup` applies; promotions in different groups may combine only if the policy lists the pair |
| More than one coupon on the same order | **Not allowed** |
| A referral coupon (`source = REFERRAL`) with a promotion | **Not allowed** |
| A delivery-target discount with a food-target discount | **Allowed** (different targets) |
| A loyalty gift with a coupon | **Not allowed** (approved 2027-01-02, G6) |
| Total discount cap per order | **None** [DEFAULT]; configurable as a % of the food subtotal |

Resolution is deterministic: candidates are sorted by (customer saving desc, priority desc, id asc)
and added while the policy allows; everything excluded is reported back as `CANNOT_COMBINE` for a
coupon the customer entered, so the customer is told why.

---

## 9. Referral flow and abuse protection

### 9.1 Flow

1. **Customer A** opens Profile → *Invite a Friend*. The backend returns A's active invitation (or
   creates one if A is allowed to, §3.5). The app shows a QR code and a share link:
   `https://naddinaexpress.com/r/<token>` (and the short code for manual entry). The token is a 256-bit
   random value shown only in the link; the database holds only its hash.
2. **Customer B** opens the link/scans the QR. Before B has an account the app stores the token; at
   registration (or at first sign-in if B has no earlier paid order) the app calls
   `POST /customer/referrals/attach { token }`. The backend validates the token (exists, not expired,
   not exhausted, not revoked), runs the eligibility checks (§9.2) and creates a `Referral` as
   `PENDING`. **No coupon exists yet.** The `PENDING` state is shown to both customers.
3. B places their first order. When an order **qualifies** (§9.3) the `Referral` becomes `QUALIFIED`
   inside one transaction, which issues the two reward coupons through the coupon system
   (`source = REFERRAL`, snapshot of the policy), creates the two `referral_reward` rows (unique per
   referral and beneficiary) and publishes `ReferralQualified` for notifications.

### 9.2 Eligibility ("genuinely new")

B qualifies to be referred only if all hold: B's account was created **after** the invitation was
created; B has no earlier order (paid or not-yet-paid but placed) and no earlier redeemed referral;
B is not A; B's verified phone number is different and not previously attached to any referral (phone
numbers are normalised to E.164 before comparison); the invitation has a free slot; A is `ACTIVE`.

### 9.3 Qualifying order

**[DEFAULT]** The first order of B that reaches **`DELIVERED`**, paid, with a food subtotal at or
above `referral.minimumQualifyingOrder` (configuration). Qualifying at `DELIVERED` rather than at
payment closes the refund/cancellation loophole the Owner named: a cancelled, failed or refunded order
never qualifies. If B's first order is cancelled/refunded, the referral stays `PENDING` and B's *next*
order may still qualify, until the invitation expires. (Open question Q4: qualify at `DELIVERED`, or
earlier at payment captured?)

### 9.4 Abuse protection (each one is a rule in code and a test)

| Threat | Protection |
|---|---|
| Self-referral | `referredCustomerId ≠ inviterCustomerId` and identical verified phone rejected |
| Same customer using several codes | `referred_customer_id` unique in `referral`; a second attach returns `ALREADY_REFERRED` |
| Duplicate accounts | phone number uniqueness per account (already enforced); attach rejected if B's phone or device-bound identifiers match an existing customer or a referral already attached **[DEFAULT: phone only; device signal is Q9]** |
| Repeated rewards | `referral_reward (referral_id, beneficiary)` unique; qualification is idempotent and runs once per referral |
| Cancelled/failed/refunded qualifying orders | qualification only at `DELIVERED`; a refund *after* qualification does not revoke issued coupons **[DEFAULT]**, but the coupons' own usage rules still apply (Q5) |
| Usage limits | invitation `maxReferrals = 3`, row-locked when attaching; invitation 30-day validity |
| Token guessing / leakage | 256-bit random, hash stored, constant-time compare, rate-limited attach endpoint, token revoked by the inviter or by admin |
| Farming new invitations | one invitation per inviter per 30 days |

QR scanning only opens the app/link. Granting is the backend deciding, at qualification, from its own
state.

---

## 10. Services (application layer, module `promotions`)

| Service | Responsibility |
|---|---|
| `PricingService` (`@NamedInterface`) | The engine (§6). Read-only apart from reserving usage at placement through `PromotionUsageService` |
| `PromotionAdminService` | Platform CRUD, approve/reject/activate/pause/end, vendor consent |
| `VendorPromotionService` (`@TenantScoped`) | Vendor CRUD for own business, submit for approval |
| `CouponService` | Create/revoke, code validation, wallet, issue referral coupons |
| `PromotionUsageService` | Reserve/consume/release; counters; the only writer of usage rows |
| `CampaignService` | Campaign CRUD and budget tracking |
| `ReferralService` | Create invitation, attach, qualify, reject, expire |
| `ReferralRewardPolicyService`, `StackingPolicyService` | Versioned configuration |
| `PromotionReportService` | Read models for dashboards (§11) |
| Event handlers | `OrderPaid → consume`, `OrderDelivered → qualify referral`, `OrderCancelled/Expired/Refunded → release`, `InvitationExpiryJob`, `PromotionExpiryJob` |

All scheduled jobs are idempotent and safe to run on several instances (state transition guards).

---

## 11. APIs

Prefix `/api/v1`. Errors use the platform's `ProblemDetail` shape with stable `code`s.

**Customer**
```
GET    /customer/coupons                           wallet: usable, used, expired (with reasons)
POST   /customer/cart/coupons/validate  {code}     dry-run, returns PricedOrder or the rejection reason
GET    /customer/promotions/active?locationId=     promotions shown on a restaurant page / banners
POST   /customer/checkout                          existing; now accepts couponCodes[] and returns the priced breakdown
GET    /customer/referrals/invitation              active invitation + QR payload + slots used, or "can create on <date>"
POST   /customer/referrals/invitation              create (enforces one per 30 days)
POST   /customer/referrals/attach  {token}         at registration/first sign-in
GET    /customer/referrals                         my referrals and their status
```
**Vendor** (tenant-scoped)
```
GET/POST        /vendor/promotions                  list / create (own business only)
GET/PUT/DELETE  /vendor/promotions/{id}             edit while DRAFT/PAUSED; DELETE only when finished:
                                                    it leaves the restaurant's list, admins and reports keep it
POST            /vendor/promotions/{id}/submit | pause | resume | end
GET/POST        /vendor/coupons ... same shape
GET/POST        /vendor/campaigns ...
GET             /vendor/promotions/report?from=&to= usage, discount given, vendor-funded amount, orders
```
**Admin**
```
GET/POST        /admin/promotions ; /admin/promotions/{id} ; POST .../approve | reject | activate | pause | end
GET/POST        /admin/coupons ; POST /admin/coupons/{id}/revoke ; POST /admin/coupons/bulk (campaign codes)
GET/POST        /admin/campaigns
GET             /admin/referrals?status=&inviter=&from=&to=     invitations, referrals, rewards
POST            /admin/referrals/{id}/reject                    manual abuse decision with reason
POST            /admin/referral-invitations/{id}/revoke
GET/PUT         /admin/referral-reward-policy ; /admin/stacking-policy
GET             /admin/promotions/report?from=&to=              usage, redemptions, discount total, platform- vs vendor-funded,
                                                                referral funnel (invited → registered → qualified), per-campaign performance
```
Every admin write returns the new state and is audited. Every list is paged and filterable with the
same filter bar as the rest of the admin panel.

---

## 12. Frontend flows

**Customer app (Flutter, adaptive iOS/Android)**
- *Cart/checkout*: a "Promo code" row opens a field; the app calls `validate`; the order summary shows
  each discount line (label, amount), the delivery fee struck through when discounted, and the total
  from the API. A rejected code shows the precise reason in plain French/English.
- *Restaurant page*: automatic promotions appear as a banner/badge from `promotions/active`.
- *Profile → Coupons* (wallet) and *Profile → Invite a Friend*: QR + link + copy/share, slots used
  (`1 of 3`), expiry date, "You can create a new invitation on …" when not allowed, and a list of
  referral statuses (`Pending`, `Rewarded`).
- *Registration*: opening a referral link before sign-up stores the token and attaches it after
  sign-up (or shows a clear message when the account is not eligible).
- Order receipt and invoice list each discount and who funds nothing (customers never see funding).

**Vendor panel** — `/promotions/campaigns`, `/promotions/coupons`, plus a Promotions list: forms for
terms, scope (whole menu / products / categories / locations), limits, validity; preview of the
customer-visible text; status chips; "submitted for approval" state with the admin's rejection reason;
a report card (uses, discount given, what the vendor funded).

**Admin panel** — `/growth/promotions` (all promotions, approval queue, filters by owner, funding,
status, window), `/growth/campaigns`, a Coupons area, a **Referrals** area (invitations, referral
funnel, rewards, abuse flags, manual reject/revoke), the reward policy and stacking policy editors, and
the performance report (usage, redemptions, discount total, platform- vs vendor-funded, campaign
performance). Filtering uses the shared filter bar.

**Localization**: promotion names/descriptions are free text entered by the creator in one language
plus an optional second (fr/en); system messages are translated.

---

## 13. Delivery plan and tests

No phase starts until this document is approved (§15). Each phase is shippable and tested.

1. **Foundations**: module scaffold, `DiscountTerms`, enums, migrations, permissions, audit events.
2. **Pricing engine** (pure domain): every rule in §6 and §8 with table-driven unit tests; property
   tests that `sum(platform) + sum(vendor) = discount`, discount ≤ target, total ≥ 0, no floating point.
3. **Promotions & coupons (admin, then vendor)**: CRUD, approval, lifecycle, usage reservation with
   concurrency tests (two orders racing for the last use).
4. **Checkout integration**: `cartordering` calls `PricingService`; `order_discount`; order receipt;
   release/consume on payment events; refund of the *discounted* amount actually paid.
5. **Referrals**: invitation, attach, qualification, rewards via coupons, abuse tests for every row of §9.4.
6. **Dashboards and reports**; customer wallet and invite screens; vendor and admin UIs.

Quality gates: money rules get the highest test rigor (CLAUDE.md); module boundary test stays green;
RLS tests prove a vendor cannot read or edit another business's promotions or the platform's.

---

## 14. Conflicts with, and edits to, existing documents (to apply after approval)

1. `DOMAIN_MODEL.md` §12 — replace "Coupon is a redeemable code instance of a Promotion" with this
   document's three separate concepts.
2. `DOMAIN_MODEL.md` §10 and `PRODUCT_REQUIREMENTS.md` decision 24 — the open note "how promotions
   affect the fees" is answered by §6 here (food only by default; delivery/service only through an
   explicit platform campaign; platform-funded delivery discounts leave driver pay unchanged).
3. `DOMAIN_MODEL.md` §10 "A paid order that is cancelled is refunded in full" — with discounts the
   refund is the amount the customer **actually paid**; funding allocations are reversed in the ledger.
4. `DOMAIN_MODEL.md` §20 invariants — add: discounts are computed only by the backend; funding
   allocations sum to the discount; usage is reserved at placement and released on expiry/cancel.
5. The Owner's payment note refers to a **15% commission**; the documents record that the percentage
   commission was retired on 2026-10-05 in favour of a flat 750 XOF service fee. This affects the
   "vendor earnings" column of §7 and is raised in `FINANCIAL_LEDGER.md` §2 and as Q1 below. The
   promotion design is independent of which fee model is chosen: the engine treats the service fee as
   an input.

---

## 15. Open questions for the Project Owner

| # | Question | Default used in this design |
|---|---|---|
| Q1 | Fee model: flat 750 XOF service fee + 150 XOF driver fee (documented 2026-10-05) **or** 15% commission (your 2026-10-06 example)? | Engine takes fees as inputs; works with either. See `FINANCIAL_LEDGER.md` §2 |
| Q2 | Default stacking rules (§8): promotion + coupon allowed; one promotion; one coupon; referral coupon not with a promotion | As listed |
| Q3 | Vendor promotion approval thresholds (30%, 5,000 XOF, no per-customer limit, > 20 products) | As listed; configurable |
| Q4 | Qualify a referral at `DELIVERED` (safe) or earlier at payment captured? | `DELIVERED` |
| Q5 | If B's qualifying order is refunded **after** rewards were issued, are the reward coupons revoked? | Not revoked |
| Q6 | Referral reward amounts, minimum order and validity (per side) | No amount invented; admin must set the policy before referrals can qualify |
| Q7 | May an order total be 0 XOF (fully discounted)? Today a payment of 0 cannot go through the card provider | Not allowed: a discount can never bring the total below 1 XOF **[DEFAULT]** |
| Q8 | Invitation lifecycle: exhausted invitation (3 used) does not reset the 30-day wait | As stated |
| Q9 | Extra duplicate-account signals (device id, payment card fingerprint) beyond the phone number | Phone number only |
| Q10 | May a coupon be redeemed on an order that is later refunded in part (partial refunds are not built, PRQ-6)? | Not applicable until partial refunds exist |
| Q11 | Do customers see a "you saved X" total on receipts and the invoice? | Yes |
