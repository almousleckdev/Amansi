# Arrival with proof, unfinished applications and duplicate numbers

Approved by the Project Owner on 2026-12-29.

## Unfinished applications

- An application reaches the admin only after the rider or the restaurant owner has provided every required document and pressed submit.
- A rider who only verified a phone number is not in the admin list. A rejected rider who is correcting the application stays in it.
- A rider who signs in before submitting goes back to the form, not to the waiting screen, whether they use a code or a password.
- A restaurant is created only when its registration is submitted. An empty certificate or identity file is refused.

## Duplicates

Checked when an application is submitted, sent again, or when a restaurant changes its phone number.

| Value | Rule | Code |
|---|---|---|
| Sign-in phone | One rider account and one restaurant account per number (database constraint, already in place) | |
| Restaurant phone | One restaurant per number, deleted restaurants excluded | `BUSINESS_PHONE_TAKEN` |
| Rider national ID number | One submitted rider per number | `DRIVER_NATIONAL_ID_TAKEN` |
| Rider plate number | One submitted rider per plate, bicycles excluded | `DRIVER_PLATE_TAKEN` |

ID and plate numbers are compared without spaces, dashes or letter case. A draft never blocks another applicant. Existing duplicates are not changed.

## Arrival with proof

- The normal arrival keeps its 200 m check.
- When it is refused because the rider is too far or has no position, the app offers "confirm with proof" for the customer stop only.
- The rider takes a photo with the camera and types the customer's 4-digit code. Both are required.
- The right code marks the order arrived and delivered in one step, and the earning is recorded as in a normal delivery.
- Wrong codes count towards the same limit of 3. After that the code is locked and only an admin can unlock it or complete the delivery.
- The photo is stored as a sensitive file with the distance the phone reported. Admins with `DELIVERY_READ` see it through a link that lasts 5 minutes. The restaurant and the customer do not see it.
- The photo is erased when the customer deletes their account. Any other retention limit is an open question.
