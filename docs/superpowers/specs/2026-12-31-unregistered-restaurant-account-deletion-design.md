# Deleting a restaurant account that never registered a restaurant

Status: **approved by the Project Owner on 2026-12-31, with the three recommendations**. Built the same day, awaits review before release. Touches deletion and authentication.

## Problem

Entering the SMS code creates an account, even when the person only tried to sign in. Until a restaurant is registered, the server gives that person a limited 24-hour access that opens the registration only. Deletion needs a full session, so they cannot delete the account. Their phone number stays stored with no way to remove it, and Apple requires deletion in an app that creates accounts.

Riders already have this: a rider who is not approved yet deletes with the limited access (`POST /api/v1/driver/auth/account/delete`).

## What the person sees

1. A red "Supprimer le compte" button on the "Aucun restaurant pour ce numéro" screen, and at the end of the registration form.
2. A confirmation: the phone number is erased and what was typed in the form is lost.
3. Back to the first screen of the app, with a message that the account is deleted.

The button disappears from the form once the restaurant is registered. From then on, deletion follows the usual rules.

## Rules

- New server call `POST /api/v1/vendor/auth/account/delete`, accepted only with the limited access of a restaurant account.
- **Only an account without a restaurant.** If a restaurant is linked to it, the call is refused with `409 ACCOUNT_ALREADY_REGISTERED` and nothing is deleted. This call can never close a restaurant.
- **No password.** These accounts have none: the password is chosen when the registration is sent. If one exists anyway, the server still asks for it, as it does everywhere else.
- Same erasure as today for a staff account (`VendorAccountDeletionService`): the phone number is replaced and can be used again at once, and the notifications module erases its data.
- **The limited access stops working after deletion.** Today it stays valid for up to 24 hours, and neither the registration nor `password/set` checks that the account still exists. Without this rule, an old access could register a restaurant on a deleted account. Both calls will refuse a deleted account with `401`.
- Registering and deleting at the same moment: only one succeeds. Both lock the account first (`UnregisteredVendorAccounts`). The files of the registration are uploaded before the lock, so a registration that loses leaves its files in storage; see `REVIEW.md` SEC-012.
- No database migration.

## Shared code

- Server: the existing deletion service and eraser. Nothing copied.
- Apps: `DeleteAccountButton` (`packages/sign_in`) learns to confirm without a password. The customer app already has its own version of that confirmation, for customers without a password. It moves to the shared one.

## Related gap found while reading

`POST /api/v1/vendor/auth/password/set` accepts the limited access even after the restaurant is registered. For up to 24 hours, whoever holds that old access can change the password without knowing the current one. Low risk: the access is given only after the SMS code or the password. None of our apps or web panels calls it for a restaurant account. It is now refused once a restaurant is linked, with `ACCOUNT_ALREADY_REGISTERED`.

## Tests first

- Deletes with the limited access; the number can then register again as a new account.
- Refused: a linked owner (the restaurant stays open), a linked staff member, a full session, a rider's or customer's access, no access.
- After deletion, the same limited access can neither register, set a password nor delete again.
- Registration and deletion at the same moment: one result, never a restaurant owned by a deleted account.
- App, on Android and iPhone: the button on both screens, cancel deletes nothing, success returns to the start, a network error keeps the person on the screen with a message, no button once registered.
- Customer app: deletion without a password works as before.

## Risk

- Files for review before release: `VendorAccountDeletionService`, `VendorAccountDeletionController`, `VendorRegistrationService`, `VendorStaffAuthenticationService`, `ActorTypeAuthenticationFilter`.
- Deploy the server before the app. Older apps are not affected.

## Not included

- Deleting unused accounts automatically after some time. That is a retention rule and needs its own decision.
- Creating the account only when the registration is sent. Cleaner, but it changes how signing in works.

## Decisions of the Project Owner (approved 2026-12-31)

1. **Confirmation without a password.** Yes, because these accounts have none.
2. **Restaurant web panel.** Not now, mobile app only. The person can delete from the app with the same number.
3. **Close the `password/set` gap in the same change.** Yes.
