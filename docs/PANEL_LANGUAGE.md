# French by default in the admin and vendor panels

Status: proposed, waiting for Project Owner approval. Nothing is built.

## Finding

`web/admin` and `web/vendor` have no translation system. Every label, message and validation text is written in English directly in the components, and both root layouts say `<html lang="en">`. There is no language switch. "Default French" therefore means translating the whole interface, not changing a setting.

Size (measured by search, so approximate): about 215 source files in the two panels contain user-facing English text, and about 155 test files assert on that text. The website (`web/amansi`) already defaults to French. The customer app and the rider app already default to French (the rider app showed the device language for the first frame while the saved choice loaded; fixed).

## Proposal

1. One small translation layer shared by both panels: a French and an English dictionary per panel, a `t(key)` lookup, the language stored in a cookie, French when no cookie exists, and a language switch in the panel header. Server components read the cookie; client components get the dictionary from a provider.
2. `<html lang>` follows the chosen language.
3. Dates, money and numbers use the chosen language (`fr-FR` formatting, FCFA).
4. Translate by area, one pull request each, in this order:
   1. Foundation, sign-in and the application shell (menu, header, errors) for the vendor panel.
   2. Vendor orders and the live rider map.
   3. Vendor menu, restaurant, staff, deliveries, reviews, promotions, bookings, chat.
   4. The same foundation, sign-in and shell for the admin panel.
   5. Admin areas in order of daily use: vendors, drivers, orders, deliveries, support, catalog, administration.
5. Existing tests keep asserting English by pinning the English dictionary in the test setup; each translated area also gets French tests (the default, a switch to English, and a missing key failing the build).
6. A check in CI fails when the French and English dictionaries have different keys.

## Rules

- A string is never half translated: an area ships fully French or not at all.
- Words with a business meaning (order statuses, payout, commission) use one French term everywhere. The glossary is agreed with the Project Owner first. This is an open question because it touches orders and money wording.
- Backend error messages stay as they are; the panels show a French message chosen by the error `code`.

## Open questions

- Which French terms for order statuses, payouts and commission? (Needs the Project Owner.)
- Should the panels remember the language per signed-in user on the server, or only per browser?
- Is English still needed in the admin panel, or French only?
