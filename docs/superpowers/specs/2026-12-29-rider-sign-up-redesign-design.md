# Rider sign-up redesign, offer, delivery and problem menu

Status: **approved by the Project Owner on 2026-12-29** (layout and the rules below). The security deposit is **not** approved and is not built. Documents, province and gender were revised by the Project Owner later the same day; the table below is the revised version.

## Rules (Project Owner, 2026-12-29)

| Topic | Rule |
|---|---|
| Vehicles | Motorbike, bicycle or car |
| Driving licence | Motorbike and car: required, one picture, no back. Bicycle: not asked |
| Identity card | Front and back as two separate documents |
| Vehicle registration | Car only |
| Plate, colour | Motorbike and car |
| Insurance | Car only, optional |
| Health certificate | No longer asked. Files already sent are kept |
| Province | No longer asked |
| Minimum age | 18 for every vehicle, checked by the backend from the date of birth |
| Work type | Full-time or part-time. For the team only: it changes neither offers nor pay |
| Gender | Female or male, optional |

A date of birth is required to send a new or corrected application. Applications already sent and riders already approved are not asked again.

## Screens

- Sign-up is one page with two folding sections, basic information and documents. Documents follow the chosen vehicle. The same form is used to correct a refused application, so the two never drift apart. The password and consents step follows it.
- A rider who leaves the page finds the documents already sent when they come back. The text fields are saved when the page is sent.
- New offer: the rider's own earning is the largest text, Accept is one full-width button, Decline is below it.
- Delivery: "Report a problem" opens from the delivery itself.
- Problem menu: customer unreachable, wrong address, cannot enter, damaged order, restaurant problem, accident, support. Each report carries the delivery and names the problem. Reports are text only.
- Colours come only from `AmansiColors`.

## Data

`driver_profile` gains `date_of_birth`, `work_type`, `gender` and `health_certificate_url`. They are visible to the rider and to an admin with `DRIVER_READ`. The health certificate is a sensitive document: authenticated storage, signed links, removed with the account.

## Open questions

1. Security deposit: amount, payment, refund, who holds it. It is rider money, so it waits for the financial ledger decisions.
2. Photo proof for a wrong address or a blocked entrance: who sees it and how long it is kept.
3. Selfie check before going online.
