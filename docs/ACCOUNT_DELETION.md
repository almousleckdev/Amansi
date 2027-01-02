# Account deletion and personal data erasure

Confirmed by the Project Owner (2026-10-10). Customers, riders and restaurant staff can delete their own account from the customer app, the rider app, the vendor panel and, since 2026-12-31, the restaurant app. Deletion erases personal data and keeps anonymous money records.

## Decisions

| Decision | Rule |
|---|---|
| What "deleted completely" means | Personal data is erased permanently. Orders, payments, refunds, deliveries, driver earnings, withdrawal amounts and the ledger rows stay, because accounting and disputes need them, but they point to an anonymous deleted account. |
| Password confirmation | The deletion request carries the account password. A wrong or missing password is refused with `PASSWORD_CONFIRMATION_FAILED` (422) before anything is erased, and attempts are rate limited (5 per 10 minutes). An account that has no password (customer signed in only with OTP, Google or Apple) is not asked for one: the open session is the proof. See open question 7. |
| Open work blocks deletion | The request is refused with a clear reason while work is open (see Blockers). Nothing is erased in that case. |
| Vendor accounts | A manager or staff member erases only their own account. When the Owner deletes their account the business is closed: it is delisted (`DELETED`), every staff account is removed and the business contact data is erased. |

## How it works

1. The application service publishes a synchronous `…DeletionRequested` event. Guards in the modules that own the open work throw `ConflictException` with code `ACCOUNT_DELETION_BLOCKED_<REASON>`, which rolls the request back.
2. The identity module then tombstones the account in the same transaction: status `DELETED`, phone replaced by a reserved `+999…` number derived from the account id (so the real number can register again), password, name, email, avatar and sign-in subjects cleared, sessions revoked.
3. It publishes a durable `…Deleted` event (Spring Modulith event publication registry). Each module erases its own data in an `@ApplicationModuleListener`. The registry retries until the listener succeeds, so every eraser is idempotent. Files in Cloudinary are removed through `StoredFileRemover`.
4. The erasers use the admin JDBC pool. Migration `V86__account_erasure_grants.sql` grants exactly the privileges they need to `amansi_admin`.

No module reads another module's tables: each listener lives in the module that owns the data.

## Endpoints

| Actor | Endpoint |
|---|---|
| Customer | `POST /api/v1/customer/account/delete` |
| Rider (approved) | `POST /api/v1/driver/account/delete` |
| Rider (pending, rejected, onboarding token) | `POST /api/v1/driver/auth/account/delete` |
| Restaurant staff | `POST /api/v1/vendor/staff/me/delete` (allowed whatever the business status) |
| Restaurant account that never registered a restaurant (limited access) | `POST /api/v1/vendor/auth/account/delete`, restaurant app only; refused with `ACCOUNT_ALREADY_REGISTERED` once a restaurant is linked |

## Blockers

| Code | When |
|---|---|
| `ACCOUNT_DELETION_BLOCKED_ACTIVE_ORDERS` | A customer has an order that is not delivered, rejected or cancelled. |
| `ACCOUNT_DELETION_BLOCKED_OPEN_BOOKINGS` | A customer has a pending or accepted booking in the future, or an open party request. |
| `ACCOUNT_DELETION_BLOCKED_ACTIVE_DELIVERY` | A rider has a delivery between `ASSIGNED` and `ARRIVED_AT_CUSTOMER`. |
| `ACCOUNT_DELETION_BLOCKED_UNPAID_EARNINGS` | A rider has a withdrawal waiting to be paid, or an available balance at or above the minimum withdrawal. |
| `ACCOUNT_DELETION_BLOCKED_BUSINESS_ACTIVE_ORDERS` | The business of a deleting Owner has an order in progress. |
| `ACCOUNT_DELETION_BLOCKED_BUSINESS_OPEN_BOOKINGS` | The business of a deleting Owner has a pending or accepted booking in the future, or an open party request. |

## Erased

- **Customer:** account identity, saved addresses, cart, wishlist, footprint (recently viewed restaurants), the promotions and openings announced to them and the switch for it, notifications and device tokens, chat conversations with their images and voice messages, review text, images and reviewer name (the rating stays), platform feedback, visits to a restaurant not yet reviewed, requests to be told about a free table, loyalty cards, stamps and gifts, booking phone and note, the phone and message of a party request, the delivery recipient, address and coordinates stored on past orders and delivery tasks, arrival proofs and their photos, open referral invitations (revoked), avatar file.
- **Rider:** account identity, the whole profile (identity, date of birth, work type, gender, licence, vehicle, insurance, health certificate, emergency contact) and its files, support requests, payout account, the payout number on past withdrawals, chats, notifications and device tokens, platform feedback, live location.
- **Restaurant staff:** the account identity, owner name and identity documents. For an Owner closing the business: business phone, email, certificate, logo, cover and description, all staff accounts, business chats, notifications, device tokens, wishlist and footprint entries and platform feedback.

## Kept

A deleted customer leaves the list of customers of every restaurant at once (`cartordering.forgotten_customer`, which holds only the anonymous account id).

Orders and their lines, tips paid to riders (the amount, the order reference and the business name, pointing to the anonymous accounts), payments and refund records, delivery tasks and earnings, withdrawal amounts and status, the ledger, coupons given to a customer (they point to the anonymous account only; an unused one expires and returns to the budget), the business legal name and display name (they appear on past orders), and reviews without text.

## Open questions

These affect money, orders or retention. None is decided.

1. **Retention period.** How many years the anonymous financial records are kept. The public privacy policy says "as long as accounting and tax rules require" without a number.
2. **Rider balance below the minimum withdrawal.** A balance smaller than the minimum cannot be withdrawn, so it does not block deletion today and is forfeited. Confirm that, or define a rule.
3. **Restaurant payout owed at closure.** Payouts to restaurants are settled outside the system and nothing records them as paid, so closing a business never checks what is still owed. The business legal name and display name are kept so that payouts remain traceable, but the business phone and email are erased.
4. **Admin deletion.** `CustomerAdminService.delete` and the driver and vendor admin deletions still only change the status and keep the data (the customer phone stays reserved to prevent re-registering). Decide whether admin deletion must also erase personal data.
5. **Backups.** Erased data can remain in database backups until they rotate. The retention of backups depends on the hosting plan.
6. **Public legal pages.** The texts describe what the platform does today. They have not been reviewed by a lawyer, and they set no governing law or jurisdiction.
7. **Customers without a password.** They delete after the in-app confirmation only. Decide whether they must first set a password or confirm with a fresh code.
