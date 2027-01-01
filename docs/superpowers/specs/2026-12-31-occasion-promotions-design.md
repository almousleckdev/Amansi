# Promotions by occasion, dish and category: detailed rules

Status: approved by the Project Owner on 2026-12-31, with every proposal in the questions below. Steps P-1, P-2 and P-3 are built on `feat/occasion-promotions` (2027-01-01), not released; P-4 to P-8 are not started.

Screens: approved on 2026-12-31, canvas page "Promotions", with the categories above the campaign banner.
Extends `docs/PROMOTIONS_REFERRALS.md`. Where they differ, this document wins once approved.

## Confirmed by the Project Owner on 2026-12-31

- A restaurant can promote dishes, categories or its whole menu, and publishes without an admin's approval.
- Admins control Naddina's own promotions, and can pause a restaurant's promotion.
- A restaurant's discount is at most 70%.
- Naddina pays for the pop-up coupons, within a monthly budget the Project Owner sets.
- Two restaurant discounts on one dish: the customer gets the better one.
- No paid placement for now.

## Rules

### Occasion

- Every new promotion has an occasion: opening, new dish, new address, anniversary, a feast, quiet hours, match night,
  festival, or other with a title. It chooses the icon, a proposed title and proposed dates. It never changes a price.
- Feasts come from a calendar kept by admins. Ramadan, Korité, Tabaski and Maouloud have no date until an admin
  confirms it. No date is written in the code.

### What is discounted

- The whole menu, one or more menu groups, or named dishes, at all or some of the restaurant's locations.
- A group is read when the order is priced: a dish added to the group later is included.
- Types: percentage, fixed amount off a dish, one bought one free, set menu at one price.
- The discount applies to the dish with its paid options.
- Days and hours can be limited (quiet hours), in the restaurant's time zone. The moment that counts is when the order
  is placed.

### How the price is calculated

Only the server calculates, in the existing pricing engine.

1. For each dish, find the best live dish discount.
2. Add them up, and compare with the best discount on the whole order, as calculated today.
3. The larger saving is applied, never both. A customer therefore never pays more than under today's rule.
4. One coupon can be added, as today. A referral coupon still does not combine with a promotion.
5. Discounts paid by the restaurant, coupon included, never exceed 70% of the food of one order.

- Amounts are whole FCFA. Rounding is done once per dish line.
- Each discounted line saves its amount and its promotion. The lines always add up to the order's discount.
- The minimum order counts the food before discount, as today.
- Naddina's 15% stays calculated on the food before discount, as today (question P1).
- Refunds are for the whole order, as today, so no discount is ever split between dishes.
- Limits per customer and in total count orders, not dishes, and keep today's protection against two orders taking the
  last use.

### Publishing without approval

- A promotion or coupon of a restaurant is live as soon as it is published, or at its start date.
- The restaurant first sees, for a real dish: what the customer pays, the discount it pays, and what it receives.
- Refused by the server: more than 70%, an end before the start, no dish chosen.
- An admin can still pause it, with a reason, and only an admin can then resume it, as today.
- Requests waiting for approval on the day of release go back to draft. The restaurant publishes them itself.
- A dish whose price was raised in the last 7 days cannot enter a new promotion, and the price of a promoted dish cannot
  be raised. This stops false discounts (question P2).

### New restaurants, dishes and addresses

- "Nouveau" lasts 30 days from the restaurant's approval, is free and automatic. The approval date is not stored today
  and will be saved from then on; existing restaurants are not new.
- A dish is new for 14 days after its first publication. Hiding and showing it again does not restart the period.

### Recommendations to customers

- Only restaurants that are open, accept orders and deliver to the customer's address.
- Order: restaurants saved or already ordered from, then largest saving, then distance. No more than two dishes from one
  restaurant in a block.
- The reason shown is always true. A customer who is not signed in sees nearby promotions only.
- "Petits prix" shows discounted dishes at or below an amount set by the admins.
- Notifications: at most two promotions a week and one opening a week, off with one switch, never at night.

### Coupons from Naddina

- Given for a welcome, a return after a period without orders, or a campaign. The coupon is personal and used once.
- A coupon is counted against the budget when it is given, and returned if it expires unused. When the budget is used up,
  nobody receives a new one, and every coupon already given is honoured.
- The pop-up shows at most once a day, never during a checkout, and only for a coupon really added to the account. Its
  end date is the coupon's.
- A birthday coupon waits: Naddina does not store birthdays, and asking for one needs its own decision.

## Installed apps keep working

- An installed app would show a dish promotion as a promotion on the whole menu. The new kinds are therefore sent in a
  separate field that it ignores. The price it shows and charges is right, because the server sends it.
- The web panel lists the new promotions but edits them only once it is updated.

## Data and security

- New restaurant tables carry `business_id`, with row-level security forced. A promotion can only name dishes, groups and
  locations of its own business; the server checks each one.
- `promotions` does not read the menu tables. The order sends the dishes, their groups and their amounts.
- Every admin action on a promotion, campaign, budget or feast date is written to the audit log.
- Removing approval reopens the risk closed by `REVIEW.md` BL-005. The 70% limit, the price rule and the admin pause
  replace it. This change needs the Project Owner's approval before release.

## Build order

Each step is its own branch and pull request, tests first.

| Step | Content |
|---|---|
| P-1 | Server: publish without approval, 70% limit, waiting requests back to draft |
| P-2 | Server: percentage and fixed amount on dishes and groups, days and hours, discount saved per line |
| P-3 | Restaurant app: occasion, dishes, discount, results |
| P-4 | Server and customer app: new restaurants, nearby promotions, promoted prices on the menu |
| P-5 | Admin: feast calendar, campaigns, banner |
| P-6 | Coupons with a budget, pop-up, "Mes coupons" |
| P-7 | One bought one free, set menu |
| P-8 | Restaurant web panel, promotion notifications |

## Tests that must exist

- Lines add up to the order's discount, for every type, quantity and rounding.
- The larger of dish discounts and order discount wins; never both; never more than today's price.
- Promotion and restaurant coupon together stop at 70%.
- A restaurant cannot promote another restaurant's dish.
- The last use, and the last of a budget, go to one of two simultaneous orders.
- Quiet hours at their first and last minute, and across midnight.
- A price changed, or a promotion paused, between the cart and the order.
- A cancelled order gives back its use.
- An older app reads a restaurant that has dish promotions.

## Questions, answered by the Project Owner

| # | Question | Decision |
|---|---|---|
| P1 | Naddina's 15% on a discounted dish | Keep it on the price before discount, as today |
| P2 | Stop a restaurant from raising a price just before a promotion | Yes, 7 days |
| P3 | Monthly budget for Naddina's coupons | The Project Owner gives the amount before step P-6 |
| P4 | Return coupon: after how long without orders, and how much | 30 days; the amount is set in the admin panel |
