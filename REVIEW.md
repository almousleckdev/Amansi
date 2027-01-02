x# Amansi — Production Readiness Audit

Audit date: 2026-10-24
Branch audited: `feat/live-rider-tracking` (working tree at audit time, which includes uncommitted changes to `notifications`, `web/amansi` and `apps/rider`)
Auditor: Claude (read-only audit; no application code was modified; this file is the only artifact written)
Status: **Living document. As of 2026-10-25 every finding below was Open, with the one exception of OPS-004 (documentation corrected). On 2026-12-22, DEP-001 and DEP-002 were fixed and verified, SEC-001 moved to In progress (driver-side fixed and verified, vendor-side and asset migration still open), and SEC-004 moved to In progress (per-IP/global/daily-ceiling limits fixed and verified, device attestation still open) — see their entries. On 2026-12-23, a new finding OPS-007 (cross-instance realtime relay could reorder events) was discovered, fixed and awaits CI re-verification — see its entry; all other findings remain Open and unchanged since the original audit.**

Document control:

- This file is the authoritative record of technical findings, their status and the approved remediation sequence (section 16). Rules for keeping it current are in `CLAUDE.md` ("Audit-Driven Workflow") and `docs/ENGINEERING_PROCESS.md`.
- `docs/RISK_REGISTER.md` gives each risk an owner and a next action and cites finding IDs from here. If the two disagree about severity or evidence, this file wins; about owner or next action, the register wins.
- A finding changes status only with evidence: files changed, the regression test, and the command and result. Statuses: Open, Blocked (waiting for a Project Owner decision), In progress, Fixed (verified), Accepted (with the Project Owner's written decision).
- Where this audit and `docs/DEPLOYMENT.md` disagree about what is deployed, `docs/DEPLOYMENT.md` wins and this file is corrected.

---

## 1. Executive Summary

**Decision: NOT READY FOR PRODUCTION with real money.** The system is in unusually good shape for its stage, and the core payment path is better engineered than most pre-launch marketplaces. It is "not ready" for a short list of specific reasons, none of which is a flaw in the code that exists. They are missing money-movement capabilities, missing operations, and a few concrete hardening items.

What is genuinely strong (verified in code and in tests):

- Payments: server-side pricing, integer minor units with deterministic half-up rounding, Stripe webhook signature verification, event de-duplication inside the same transaction as the state change, a reconciler that settles, cancels and refunds on a 10-second cycle, refund idempotency keys, and parallel-execution tests for duplicate webhooks, duplicate payment starts, stuck refunds and withdrawals.
- Tenant isolation: `FORCE ROW LEVEL SECURITY` on tenant-owned tables, transaction-local `set_config`, an aspect that fails closed without a tenant context, a separate `BYPASSRLS` role confined to audited admin paths, and tests that cover pooled-connection leakage.
- Real-time: one-time 30-second WebSocket tickets bound to the current session, deny-by-default destination authorization, per-socket subscription and frame limits.
- Authorization: vendor staff permissions and admin permissions are enforced in services through aspects. I mechanically cross-checked the service behind every admin controller and every `@TenantScoped` service. Every privileged method carries `@RequiresPermission` or `@RequiresVendorPermission`; the unannotated public methods are self-service (own profile, own password, own avatar), public read lookups (category trees) or submissions scoped to the caller (feedback, category requests).

What blocks launch (details in sections 5 to 7 and 16):

1. **There is no vendor settlement or payout at all, and no ledger** (FIN-001). The platform collects 100% of customer money and has no recorded obligation to vendors. This is documented as open, but it is a hard blocker for real money.
2. **Rider payouts are a manual admin flag** with no link to an actual money movement (FIN-002).
3. **KYC documents (national IDs, driving licences, insurance) are stored as publicly retrievable Cloudinary assets** (SEC-001). **In progress 2026-12-22:** both the driver-side and vendor-side upload and read paths now serve these through short-lived signed URLs; every document uploaded before this fix (driver or vendor) is still publicly retrievable until the separate asset-migration step (5b) runs.
4. ~~**The web apps run Next.js versions that `pnpm audit` flags with critical and high advisories**~~ (DEP-001). **Fixed 2026-12-22** — see its entry in section 13.
5. **No monitoring, alerting, backup or restore evidence** (OPS-001, OPS-002), and no dependency, secret or static-analysis scanning in CI (OPS-003).
6. **Chargebacks and disputes are not handled** (FIN-005).

No Critical finding was confirmed. I found no way for a client to set its own price, replay a payment, double-spend a rider balance, or read another tenant's rows through the code paths I traced.

Count of findings at the original audit (2026-10-24): Critical 0, High 4, Medium 13, Low 13, Informational 9. Several lower-severity items are marked "requires further investigation" because I could not verify them from the repository. **Updated 2026-12-22:** DEP-001 and DEP-002 (two of the four High findings) are Fixed and verified; one new Low/Informational finding, DEP-003, was opened. Current open count: Critical 0, High 2, Medium 13, Low 14, Informational 9.

## 2. System Architecture and Component Inventory

Verified against the repository, not the brief:

| Area | Actual state |
|---|---|
| Backend | Java 21, Spring Boot **4.1.1**, Spring Modulith, Maven. 21 module packages under `backend/src/main/java/com/amansi`, 476 main source files, 287 test files, 88 Flyway migrations (`V32` does not exist; the sequence jumps from V31 to V33). |
| Database | PostgreSQL with PostGIS. Two roles: `amansi_app` (RLS-restricted) and `amansi_admin` (`BYPASSRLS`), created by `backend/deploy/create-roles.sql`. Two connection pools. |
| Redis | Used for sessions, refresh tokens, OTP codes, rate limits, WebSocket tickets, rider live positions and cross-instance real-time relay. It is a hard dependency of authentication. |
| **Kafka** | **Not present.** No dependency in `pom.xml`, no code reference. Event delivery uses the Spring Modulith JPA event publication registry (at-least-once, in-process, re-submitted every minute by `platform/IncompleteEventResubmissionJob`). |
| WebSocket | STOMP over a simple in-memory broker (`/topic`), with a Redis relay for multi-instance fan-out (`platform/realtime`). |
| Payments | Stripe (`stripe-java` 33.4.2), PaymentIntents, XOF. Test mode only today. |
| Media | Cloudinary (`cloudinary-http5` 2.4.0). |
| Push | Firebase Cloud Messaging (`firebase-admin` 9.9.0). |
| SMS | Orange SMS API (OTP). |
| Maps | Google Maps SDK in apps and panels; routing via OSRM or Google Routes. |
| Customer app | `apps/user`, Flutter, Riverpod, Dio, `flutter_secure_storage`. |
| Rider app | `apps/rider`, Flutter, Riverpod, Dio, `flutter_secure_storage`. |
| Admin panel | `web/admin`, Next.js 16.3.5, BFF with httpOnly cookies. |
| Vendor panel | `web/vendor`, Next.js 16.3.5, same BFF pattern. |
| Marketing site | `web/amansi`, Next.js 16.4.0. |
| Deployment | **Railway** for backend, Postgres, Redis and all three web apps (per `docs/DEPLOYMENT.md`). **Vercel is not used.** GitHub Actions for CI and Android release. |

Module map (all under `com.amansi`): `customeridentity`, `driveridentity`, `identityinfrastructure`, `vendormanagement`, `platformadmin`, `catalog`, `storefront`, `cartordering`, `paymentscommission`, `promotions`, `referrals`, `deliverydispatch`, `chat`, `notifications`, `reviews`, `booking`, `wishlist`, `footprint`, `addressesgeo`, `platform`, `sharedkernel`.

Two statements in the brief do not match the repository: there is no Kafka, and there is no Vercel deployment. Findings in sections 12 and 13 are written against what exists.

## 3. Audit Scope and Methodology

**Reviewed in detail (read line by line):**

- Authentication and session: `SecurityConfig`, `ActorTypeAuthenticationFilter`, `TokenService`, `OtpService`, `RedisRateLimiter`, `ProductionSecretsGuard`, `AdminAuthenticationService`, `SuperAdminBootstrapRunner`, the customer password-login path.
- Authorization: `AdminAuthorizationFilter`, `PermissionCheckAspect`, `VendorTenantContextFilter`, `TenantScopedTransactionAspect`, `StorefrontReadTransactionAspect`, and a mechanical cross-check of `@RequiresPermission` / `@RequiresVendorPermission` coverage across every admin controller's service and every `@TenantScoped` service.
- Money: `PaymentService`, `PaymentCapture`, `PaymentSettlement`, `WebhookService`, `WebhookEventRepositoryImpl`, `StripeWebhookController`, `StripePaymentProvider`, `RefundService`, `PaymentReconciler`, `TipService`, `TipPolicy`, `DriverWithdrawalService`, `AdminWithdrawalService`, `DriverEarningsService`, `JdbcDriverBalanceRepository`, `JdbcDriverEarningRepository`, `JdbcDriverWithdrawalRepository`, `OrderService`, `OrderTransactions`, `OrderPricing`, `PricingConfiguration`, `OrderPaymentService`, `PromotionUsageService`, `PricingService`, `SubscriptionService.recordPayment`.
- Order lifecycle: `Order` cancel and vendor transitions, `VendorOrderService`, `VendorOrderController`.
- Real-time: `SocketAuthenticationInterceptor`, `SocketTicketService`, `WebSocketConfiguration`, `SocketDestinationAuthorizer`.
- Storage: `CloudinaryStorageService`, `ImageUpload`, and every `storage.upload(...)` caller's content-type check.
- Schema: `V2`, `V3`, `V40`, `V58`, `V65`, `V89`, and an enumeration of every `FORCE ROW LEVEL SECURITY` table.
- Web: `web/admin` proxy, session cookies, BFF structure, `next.config.ts`; `web/vendor` next config and session; dependency audit.
- Mobile: token storage, manifest flags, debug logging, certificate handling.
- CI and deployment: all four GitHub workflows, `backend/Dockerfile`, `backend/railway.json`, `docs/DEPLOYMENT.md`, `docs/RISK_REGISTER.md`.

**Reviewed by targeted search only (not read in full):** chat access policies (`ConversationAccessPolicy`), referral logic, booking, reviews, wishlist, footprint, account deletion and erasure, notifications content, dispatch offer selection, the 108 controllers beyond the ones named above, and the remaining Flutter feature code. These are listed again in section 15.

**Commands executed and their real results:** see section 14.

**Method notes.** For every finding I read the implementation. Where documentation and code disagreed I trusted the code. Where I could not verify behaviour (for example a third-party account setting) I say so and lower the confidence. I did not run anything against Stripe, Cloudinary, Firebase, Orange or any production system.

## 4. Overall Risk Assessment

| Dimension | Rating | Basis |
|---|---|---|
| Payment correctness (customer to platform) | **Low risk** | Webhook, reconciler, refund and idempotency design verified and heavily tested. |
| Money owed out (vendors, riders) | **High risk** | No vendor payout mechanism, no ledger, rider payout is a manual flag. |
| Tenant isolation | **Low risk** | Database-enforced, tested. One privileged-connection caveat (OPS-005). |
| Authentication | **Medium risk** | Sound token design; OTP abuse economics, enumeration, no admin MFA. |
| Authorization | **Low to Medium** | Strong service-level enforcement; fail-open routing default (SEC-003). |
| Data protection | **High risk** | Public KYC documents; no retention or backup evidence. |
| Supply chain | **High risk** | Flagged Next.js advisories, no scanning in CI. |
| Operations | **High risk** | No monitoring, alerting, backups or restore test; jobs not designed for more than one replica. |
| Test quality | **Low risk** | Strong on payments, RLS, dispatch. Gaps listed in section 14. |

## 5. Critical and High-Risk Findings

No Critical findings were confirmed. The four High findings are summarized here and detailed in the sections noted.

| ID | Severity | Title | Section |
|---|---|---|---|
| FIN-001 | High | No vendor settlement, no payout record, no ledger; platform holds all funds | 7 |
| FIN-002 | High | Rider payout "PAID" is a manual flag with no money-movement evidence | 7 |
| SEC-001 | High (In progress 2026-12-22 — driver-side and vendor-side fixed, asset migration still open) | KYC documents stored on Cloudinary as publicly retrievable assets | 6 |
| DEP-001 | High (Fixed 2026-12-22) | Next.js versions with critical/high advisories in all three web apps | 13 |

Severity reasoning. FIN-001 and FIN-002 are rated High because they block processing real money, not because a bug exists. SEC-001 is High because it concerns identity documents, but its confidence is Medium since the Cloudinary account configuration could not be verified. DEP-001 is High on advisory severity but its real exploitability is unconfirmed; I rated it High rather than Critical for that reason.

## 6. Security Findings

### SEC-001 — KYC documents are stored as public Cloudinary assets
- **Severity:** High. **Confidence:** Medium (code verified; Cloudinary account settings not verifiable here).
- **Status: In progress, 2026-12-22.** The Project Owner confirmed the sensitivity classification: driver `NATIONAL_ID_FRONT/BACK`, `LICENSE_FRONT/BACK`, `VEHICLE_REGISTRATION`, `COMMERCIAL_PERMIT`, `INSURANCE`, and vendor `OWNER_ID_FRONT/BACK`, `BUSINESS_CERTIFICATE` are sensitive; profile photos, business logos, cover images, chat images and review images stay public. This step was split into three PRs: **5a (driver-side) and 5a-ii (vendor-side) are both fixed and verified below.** 5b (migrating already-uploaded public assets to authenticated delivery) is not started. SEC-006 (magic-byte upload validation) is a separate, still-open finding.
- **Module and files (original evidence, now superseded for the driver path):** `identityinfrastructure/infrastructure/CloudinaryStorageService.java:44-52` (`upload`); callers `driveridentity/application/DriverDocumentsService.java:78`, `DriverProfileService.java:62`, `vendormanagement/application/VendorRegistrationService.java:85-96`, `VendorApplicationResubmissionService.java:109`.
- **Evidence (original finding):** The upload options were `folder`, `public_id` and `resource_type: auto`. There was no `type: "authenticated"` or `"private"`, so Cloudinary used its default `upload` type, which serves the asset to anyone with the URL. The returned `secure_url` was persisted and shown to admins. `public_id` is `docType_<epoch-millis>` inside `amansi/driver/<ownerUuid>`.
- **Failure sequence:** Any party that obtains a URL (browser history, a screenshot, an admin pasting a link, a proxy log, a leaked database backup) can open the identity document without authentication. The URL contains a UUID, which is not guessable, so this is a confidentiality-of-link weakness, not an enumeration vulnerability. **This still applies in full to the vendor-side documents (owner ID, business certificate) and to every document already uploaded before this fix, driver or vendor, until 5b migrates them.**
- **Impact:** Exposure of government ID and licence images of drivers and restaurant owners. Legal exposure under data-protection rules; reputational harm.
- **Fix applied (5a, driver-side only).** `DocumentStorageService` (`platform/storage/DocumentStorageService.java`) gained `uploadSensitive(ownerId, docType, file)` and `signedUrlFor(storedReference, ttl)` alongside the existing `upload`. `CloudinaryStorageService.uploadSensitive` uploads with `type: "authenticated"` and encodes the Cloudinary resource type, format and public ID into a small opaque reference (`identityinfrastructure/infrastructure/CloudinaryAuthenticatedReference.java`, format `cld-auth:<resourceType>:<format>:<publicId>`) stored in the same `text` column used today — no migration needed. `signedUrlFor` recognizes that prefix and, for a match, calls the real Cloudinary SDK's `Cloudinary.privateDownload(publicId, format, options)` with `expires_at` set from the given TTL; this call signs and builds the URL locally (confirmed by reading the SDK source — no network call), so it is both genuinely time-limited and safely unit-testable. Any value that is not the `cld-auth:` format (every existing stored URL, and every non-sensitive type) passes through `signedUrlFor` unchanged, which is what makes 5a safe to ship ahead of the 5b asset migration. `CloudinaryStorageService.remove()` was updated to recognize the new reference format first, so deletion/renewal of a sensitive document still actually destroys the Cloudinary asset (this protects the erasure guarantees in `docs/ACCOUNT_DELETION.md` — `DriverDocumentCleaner` and `JdbcDriverPersonalDataEraser` both call `remove()`). `DocumentType.sensitive()` (`driveridentity/domain/DocumentType.java`) returns true for every type except `PROFILE_PHOTO`. Call sites updated: `DriverDocumentsService.renew()` now calls `uploadSensitive` (every renewable type is sensitive); `DriverProfileService.uploadDocument()` branches on `type.sensitive()` and returns a signed URL in the immediate response; `DriverProfileService.viewOf()` and `DriverApplicationReviewService.detail()` (which gained a `DocumentStorageService` constructor dependency it did not have before) wrap every sensitive field with a 5-minute signed URL before returning it to the driver's own onboarding view or to an admin reviewing the application.
- **Regression tests (executed and passing):** `DocumentTypeTests` (2 tests, `sensitive()` for every type); `CloudinaryAuthenticatedReferenceTests` (2 tests, encode/parse round-trip including a `/` in the public ID, and `isReference` null/plain-URL/own-format discrimination); `DriverApplicationReviewIntegrationTests.sensitiveDocumentsAreServedAsShortLivedSignedUrlsNotTheirStoredReference` (new — proves the admin `detail()` endpoint turns a `cld-auth:` reference into a real signed `https://api.cloudinary.com/...` URL with `expires_at=` and `signature=`, using the real `CloudinaryStorageService` bean since this test does not fake it, with no network call); `DriverProfileControllerIntegrationTests` (new file, 4 tests — sensitive upload stores and returns a signed reference, `PROFILE_PHOTO` upload is untouched, `GET /api/v1/driver/profile` signs sensitive fields but not the photo, and the endpoint needs a driver token); updated `InMemoryDocumentStorageConfiguration` and the inline fakes in `CatalogIntegrationTests`, `CustomerProfileControllerIntegrationTests`, `AdminAdministrationIntegrationTests` and `VendorManagementIntegrationTests` to implement the expanded 3-method interface; updated one pre-existing assertion in `DriverDocumentsControllerIntegrationTests.renewingAnExpiredLicenceReplacesTheFileSetsTheNewExpiryAndTellsSupport` to expect the new `in-memory-sensitive://...` marker. Run: `./mvnw -o -Dtest='com.amansi.driveridentity.**,com.amansi.identityinfrastructure.**' test` → 200/200 passed; `./mvnw -o -Dtest='com.amansi.catalog.**,com.amansi.customeridentity.**,com.amansi.platformadmin.**,com.amansi.vendormanagement.**' test` → 487/487 passed. A one-off manual real-network test (not kept, see below) confirmed against the live dev Cloudinary account: a sensitive upload's raw delivery URL returns 401/404 and `signedUrlFor`'s URL returns 200/302; it was then deleted because every other third-party provider in this codebase is faked in tests (WireMock for Orange/Apple/Google, the in-memory fake above for Cloudinary) and a permanent test hitting the real account would be the only exception to that convention.
- **Addition (2026-12-29).** The new optional rider document `HEALTH_CERTIFICATE` is classified as sensitive in `DocumentType`, so it takes the same authenticated upload and short-lived signed URL path, and `JdbcDriverPersonalDataEraser` erases its file with the account. Date of birth, work type and gender are new personal data on the driver profile, visible to the rider and to admins who can open the application. Tests executed and passing: `./mvnw test -Dtest='com.amansi.driveridentity.**,*Modul*'` (exit 0), including `DocumentTypeTests` and `DriverApplicationReviewIntegrationTests`. This does not change the status of 5b.
- **Fix applied (5a-ii, vendor-side, 2026-12-22).** Same mechanism as 5a, applied to `vendormanagement`. `VendorDocumentType.sensitive()` returns true for `BUSINESS_CERTIFICATE`, `OWNER_ID_FRONT`, `OWNER_ID_BACK` and false for `BUSINESS_LOGO`, `BUSINESS_COVER_IMAGE`. `VendorRegistrationService.submitRegistration` now calls `uploadSensitive` for the certificate and both owner-ID files (the logo is unchanged, still `upload`). `VendorApplicationResubmissionService.replaceWhenProvided` branches on `type.sensitive()` so a resubmitted certificate or owner ID is also uploaded as authenticated, while a resubmitted logo stays public; its `viewOf()` (the owner's own self-view, `GET /api/v1/vendor/application`) wraps `certificateUrl`, `ownerIdFrontUrl` and `ownerIdBackUrl` with `signedUrlFor`, leaving `logoUrl` untouched. `VendorApplicationReviewService` gained the same `DocumentStorageService` constructor dependency `DriverApplicationReviewService` gained in 5a, and its `detail()` (the admin review endpoint) wraps the business certificate and the owner's ID front/back the same way.
- **Regression tests (executed and passing):** `VendorDocumentTypeTests` (2); `VendorApplicationReviewSignedDocumentIntegrationTests` (new — proves `detail()` returns a real signed Cloudinary download URL for both the certificate and the owner's ID front, using the real `CloudinaryStorageService` bean with no network call, the same technique as 5a's driver test, and confirms a plain non-`cld-auth:` URL — the owner's ID back in this test — passes through unchanged); `VendorApplicationResubmissionIntegrationTests` (7, including two assertions strengthened to check the signed-URL suffix explicitly, and one test's before/after comparison corrected to read the raw stored value from the repository instead of comparing it against the now-signed view value, which is the correct comparison once `viewOf()` signs); full `vendormanagement` suite (225/225) and a full `./mvnw -o verify` (2395/2395, BUILD SUCCESS, 2026-12-22) both green.
- **Remaining work (open):** 5b — migrate every already-uploaded sensitive document (driver and vendor) from public to authenticated Cloudinary delivery; until this runs, every document uploaded before 2026-12-22 is still publicly retrievable by URL regardless of this fix. SEC-006 — magic-byte validation, unchanged.
- **Priority:** P1 for 5b.

### SEC-002 — Platform admin has password-only authentication and no server-enforced forced password change
- **Severity:** Medium. **Confidence:** High.
- **Files:** `platformadmin/application/AdminAuthenticationService.java:41-73`, `platformadmin/infrastructure/AdminAuthorizationFilter.java`, `platformadmin/infrastructure/SuperAdminBootstrapRunner.java`.
- **Evidence:** Login is username and password only. The Super Admin is created from `AMANSI_SUPER_ADMIN_PASSWORD`. `mustChangePassword` is returned to the client in `AdminAuthenticationResult`, but `AdminAuthorizationFilter` does not consult it, so the bootstrap credential keeps full API access until the panel UI forces a change. The vendor equivalent is enforced server-side in `VendorTenantContextFilter:50-53`; the admin one is not.
- **Failure sequence:** An attacker with the bootstrap password (or any admin password with `mustChangePassword = true`) calls the API directly and skips the UI prompt.
- **Impact:** Admins can mark rider withdrawals paid, force-complete deliveries, change pricing and view customer data. A single stolen password is full control.
- **Decision status:** **Admin second-factor authentication is undecided.** The Project Owner has not chosen whether to require it, which method, or for which roles; nothing in this audit or in `CLAUDE.md` pre-empts that choice, and the authentication implementation is not to be changed until it is made.
- **Remediation (options, not decisions):** (a) Enforce `mustChangePassword` in the filter the way the vendor filter does; this needs its own spec and review because it changes authentication. (b) A second factor, for example TOTP for roles holding `PAYOUT_MANAGE`, `DELIVERY_MANAGE`, `PAYMENT_*` and `CUSTOMER_DELETE`, if the Project Owner decides to require one. (c) IP allow-listing the admin panel.
- **Regression tests:** An admin with `mustChangePassword` receives 403 on every endpoint except change-password and `me`; second-factor enrolment and challenge tests only if a second factor is chosen.
- **Priority:** P1 for the decision; the work is scheduled after the Project Owner decides.

### SEC-003 — Request authentication is a URL-prefix whitelist with a fail-open default
- **Severity:** Medium. **Confidence:** High.
- **Files:** `identityinfrastructure/infrastructure/SecurityConfig.java:26` (`anyRequest().permitAll()`); `ActorTypeAuthenticationFilter.java:107,134` (`return null` means "no authentication").
- **Evidence:** Spring Security authorizes nothing. All authentication is the custom filter, which requires a token only for paths under `/api/v1/customer/`, `/driver/`, `/vendor/` and `/admin/`. Any path outside those prefixes is public by default. Today that is four controllers (`/api/v1/payments/webhooks`, `/api/v1/public/contact-messages`, `/api/v1/categories`, `/api/v1/product-categories`) plus the Spring error and actuator endpoints, all intended to be public.
- **Failure sequence:** A future controller mapped under any other prefix (for example `/api/v2/...` or `/internal/...`) is silently unauthenticated. This is a latent defect, not a present exploit.
- **Remediation:** Invert the default: deny anything not on an explicit public allow-list, using `authorizeHttpRequests` plus the existing filter. Add an architecture test that enumerates every `@RequestMapping` and fails if one falls outside the known prefixes and allow-list.
- **Regression tests:** The enumeration test above; a test that an unknown path returns 401.
- **Priority:** P2.

### SEC-004 — OTP requests can be abused for SMS cost and the OTP space is small
- **Severity:** Medium. **Confidence:** High on code, Medium on business impact.
- **Status: In progress, 2026-12-22.** Per-IP and global sliding-window limits plus a daily spend ceiling with an admin alert are implemented and verified below. Device/app attestation (Play Integrity, App Attest) on the request endpoint is not started and remains open.
- **File (original evidence, now partly superseded):** `identityinfrastructure/application/OtpService.java`.
- **Evidence (original finding):** Requests were limited to 3 per 10 minutes **per phone number**, with no per-IP, per-device or global ceiling. Codes are 4 digits (`%04d`), a confirmed product decision recorded in project memory — unchanged, out of scope for this fix. Verification is limited to 5 failures per hour per phone and purpose, which keeps brute force at roughly 0.05% per hour per number — unchanged.
- **Failure sequence:** A script iterates over many different phone numbers and triggers 3 SMS each through the Orange API, which is billed. Separately, an attacker can deliberately burn the 5-failure budget for a victim's number and lock that victim out of OTP login for an hour (targeted denial of service, unaffected by this fix — still open).
- **Impact:** Uncapped SMS spend, SMS-pumping fraud, and user lockout.
- **Fix applied.** `OtpService.requestOtp` now enforces, in order, before any SMS is sent: (1) a genuine sliding-window log (Redis sorted set, trimmed by timestamp score on every call) capped at `amansi.otp.per-ip-limit` requests per `amansi.otp.per-ip-window` for the caller's IP, when one is supplied; (2) the same sliding-window mechanism keyed globally (`otp-rate:global`) capped at `amansi.otp.global-limit` per `amansi.otp.global-window`, applied to every request regardless of phone, purpose or IP; (3) a calendar-day counter (`otp-rate:daily:<date>`, UTC) capped at `amansi.otp.daily-send-ceiling` — the request that reaches the ceiling still succeeds and publishes an `OtpDailySendCeilingReached` domain event (consumed by the existing `notifications` module's `AdminNotificationRecorder`, which creates an `OTP_DAILY_CEILING_REACHED` notification for every active admin, the same in-app mechanism already used for `DELIVERY_CODE_LOCKED` and `DISPATCH_FAILED` — no new monitoring infrastructure was added, consistent with the separately-approved DevOps phase boundary in `CLAUDE.md`); every request after the ceiling is rejected until the next UTC day. Defaults (`application.yml`, all overridable by environment variable): `AMANSI_OTP_PER_IP_LIMIT=10`/`AMANSI_OTP_PER_IP_WINDOW=PT10M`, `AMANSI_OTP_GLOBAL_LIMIT=300`/`AMANSI_OTP_GLOBAL_WINDOW=PT10M`, `AMANSI_OTP_DAILY_SEND_CEILING=2000`, validated at startup by `OtpRateLimitProperties`. **These three numbers are my own conservative starting estimate, not a measured or Project-Owner-approved traffic figure; they should be revisited once real Orange SMS volume and cost are known.** The per-IP limit is applied to the three unauthenticated phone-OTP-request endpoints only — `POST /api/v1/customer/auth/otp/request`, `/api/v1/driver/auth/otp/request`, `/api/v1/vendor/auth/otp/request` — via `HttpServletRequest.getRemoteAddr()` in each controller, threaded through `CustomerAuthenticationService`/`DriverAuthenticationService`/`VendorStaffAuthenticationService`. This reuses the exact pattern already in place for `AdminAuthController`/`AdminAuthenticationService`'s audit-log IP capture, so it inherits the same known limitation: `getRemoteAddr()` is the TCP peer address, which behind Railway's edge may be the proxy rather than the true client IP unless the platform forwards and the app trusts a specific `X-Forwarded-For` hop — unverified here (see section 15's Railway items) and not changed by this fix, since trusting a client-supplied header without configuring which hop to trust is itself a spoofing risk. The two authenticated OTP paths (`CUSTOMER_LINK_PHONE`, `DRIVER_PAYOUT_ACCOUNT_CHANGE`) and `PayoutAccountChangeService` were deliberately left on the IP-less `requestOtp(phone, purpose)` overload for this change (smaller diff, and those paths already require a valid session token, a materially higher bar than the unauthenticated entry points this finding is about); they still get the global sliding window and the daily ceiling, since those apply unconditionally.
- **Regression tests (executed and passing):** `OtpRateLimitPropertiesTests` (3, validation); `OtpPerIpRateLimitIntegrationTests` (3 — a third request from the same IP within the window is rejected even across different phone numbers, a different IP does not share the limit, no IP means no per-IP check); `OtpGlobalRateLimitIntegrationTests` (1 — a third request across any phone, purpose or IP within the window is globally rejected); `OtpDailySendCeilingIntegrationTests` (1 — the request that reaches the ceiling still succeeds, the next is rejected, and exactly one `OTP_DAILY_CEILING_REACHED` notification is created for the admin, polled with the same `awaitCondition` pattern `AdminCodeLockedNotificationIntegrationTests` already uses for its own async `@ApplicationModuleListener`); the existing `OtpServiceIntegrationTests` (6, including the pre-existing per-phone limit test) unchanged and still passing. All call sites of `requestPhoneOtp`/`requestOtp` across `customeridentity`, `driveridentity`, `vendormanagement` and their tests were updated for the new signatures. Run: `./mvnw -o -Dtest='com.amansi.identityinfrastructure.**,com.amansi.notifications.**,com.amansi.customeridentity.**,com.amansi.driveridentity.**,com.amansi.vendormanagement.**' test` → 653/653 passed.
- **A bug found and fixed while building this:** the first version of the daily-ceiling alert published its event from a non-`@Transactional` method; Spring Modulith's `@ApplicationModuleListener` is an after-commit transactional listener, so with no transaction open the admin notification was silently never created (test failure caught this — `OtpDailySendCeilingIntegrationTests` failed until `@Transactional` was added to both `requestOtp` overloads).
- **Remaining work (open):** device/app attestation (Play Integrity, App Attest) on the request endpoint; tying the verification failure counter to the requesting device as well as the phone; per-IP limiting for the two authenticated OTP paths, if the Project Owner wants defense in depth there too; confirming the real client IP reaches the app correctly behind Railway's edge; tuning the three threshold numbers against real traffic once available.
- **Priority:** P1 (before Orange SMS is on a production account) for the remaining attestation work; the numeric thresholds should be reviewed by the Project Owner before that account is funded.

### SEC-005 — Account enumeration on password login and admin login
- **Severity:** Low. **Confidence:** High.
- **Files:** `customeridentity/application/CustomerAuthenticationService.java:193` (`AccountNotFoundException` versus `InvalidCredentialsException`); `platformadmin/application/AdminAuthenticationService.java:42-56`.
- **Evidence:** Customer password login returns a distinct "account not found" result, handled to a 404 `ACCOUNT_NOT_FOUND`, for unknown phone numbers and a 401 for wrong passwords. Admin login returns "account is locked" only for real usernames and skips the bcrypt comparison for unknown ones, which also produces a timing difference.
- **Impact:** An attacker can confirm which phone numbers have accounts, and which admin usernames exist.
- **Remediation:** The customer response is a deliberate UX choice (it routes the app to registration). If kept, rate-limit by IP so it cannot be used at scale. For admin login, return a uniform error and perform a dummy bcrypt comparison for unknown users.
- **Priority:** P3.

### SEC-006 — Upload validation trusts the client-supplied Content-Type
- **Severity:** Medium. **Confidence:** High.
- **Files:** `platform/storage/ImageUpload.java:16`; the same pattern repeated in `CustomerProfileService:100`, `ProductService:100`, `DriverSelfProfileService:72`, `DriverDocumentsService:74` (accepts `application/pdf`), `BusinessProfileService:84`, `AdminUserService:152`, `ChatImageService:70`, `ReviewImageUploadService:30`.
- **Evidence:** Every check compares `MultipartFile.getContentType()` to an allow-list. That value is chosen by the sender. No file signature (magic bytes) is inspected, and `resource_type: "auto"` lets Cloudinary accept whatever it receives. The 15 MB multipart limit is the only size guard.
- **Failure sequence:** A user uploads an HTML, SVG or other non-image file with `Content-Type: image/png`. It is stored and served from the Cloudinary domain. Because the host is not Amansi's, same-origin impact on the apps is limited, but stored-content abuse and malware hosting under the Amansi account are possible.
- **Remediation:** Validate magic bytes for JPEG, PNG, WebP and PDF; set Cloudinary `resource_type` explicitly per use; cap per-purpose sizes (an avatar does not need 15 MB); consider Cloudinary upload presets that enforce formats.
- **Regression tests:** Upload a payload whose bytes are not an image but whose header says `image/png` and expect rejection, per upload endpoint.
- **Priority:** P2.

### SEC-007 — Session and token design: long-lived access tokens, no refresh-reuse detection, outdated JOSE library
- **Severity:** Low. **Confidence:** High.
- **File:** `identityinfrastructure/application/TokenService.java:36-37,95`; `pom.xml` (`nimbus-jose-jwt` 9.37.3).
- **Evidence:** Access tokens live 24 hours and refresh tokens 30 days. Revocation works by replacing a single per-account session id in Redis, so a new login invalidates the old one, which is a good property. Refresh rotation uses `getAndDelete` so a refresh token is single-use, but a reused (stolen) token is indistinguishable from an invalid one and does not revoke the session family. Tokens are HS256 with one shared secret, no `iss` or `aud` claim.
- **Impact:** A stolen access token is usable for up to 24 hours unless the user logs in again. If Redis is flushed, all users are logged out.
- **Remediation:** Shorten access tokens to 15-60 minutes, add refresh-reuse detection that revokes the session, add `iss`/`aud`, upgrade `nimbus-jose-jwt` to a current release, and document the Redis persistence requirement.
- **Priority:** P2.

### SEC-008 — Security response headers absent on the admin and vendor panels
- **Severity:** Low. **Confidence:** High for admin, Medium for vendor (file read only up to its `headers()` block).
- **Files:** `web/admin/next.config.ts` (headers only for the service worker); `web/vendor/next.config.ts:7-11`.
- **Evidence:** No `Content-Security-Policy`, `X-Frame-Options` / `frame-ancestors`, `X-Content-Type-Options`, `Referrer-Policy` or HSTS is set by the apps. HSTS may be added by Railway's edge, which I could not verify.
- **Impact:** The admin panel can be framed (clickjacking against payout and delivery actions). No CSP weakens defence in depth.
- **Remediation:** Add the headers in `next.config.ts` with `frame-ancestors 'none'` and a CSP suited to the Maps and Firebase scripts in use.
- **Priority:** P2.

### SEC-009 — Cookie CSRF posture relies only on `SameSite=Lax`
- **Severity:** Low. **Confidence:** Medium.
- **Files:** `web/admin/lib/auth/session.ts:12-18`, `web/vendor/lib/auth/session.ts`.
- **Evidence:** Cookies are `httpOnly`, `secure` in production and `SameSite=Lax`, which is good. The BFF mutation routes (`web/admin/app/api/**`) do not check `Origin`. Panels live on sibling subdomains of one registrable domain (`admin.`, `vendor.`, apex), which Lax treats as same-site.
- **Impact:** An XSS or hostile content on any sibling subdomain (for example the marketing site) could issue authenticated state-changing requests to a panel.
- **Remediation:** Verify `Origin` / `Sec-Fetch-Site` in BFF mutation handlers, or use `SameSite=Strict` for the panel session cookie.
- **Priority:** P2.

### SEC-010 — Android auto-backup not disabled
- **Severity:** Low. **Confidence:** Medium.
- **Evidence:** `android:allowBackup` is not set in the main manifests of either app (the search returned nothing), so the Android default (enabled) applies. Tokens are in `flutter_secure_storage`, which makes the data hard to use elsewhere, but backups of app data are still taken.
- **Remediation:** Set `android:allowBackup="false"` or exclude the secure-storage files with a backup rules file.
- **Priority:** P3.

### Security controls verified as working (for balance)

- **SQL injection:** I searched for string concatenation in every JDBC and JPA query. All dynamic fragments (`order by`, `where` builders, table names in `UsageJdbcRepository`) are composed from fixed literals or enum-derived values; user input is bound as parameters. No injectable path found.
- **Stripe webhook:** raw body bounded to 64 KB, signature required and verified by `Webhook.constructEvent`, uniform error on failure, de-duplication by event id inside the same transaction as the effect.
- **WebSocket:** one-time ticket (30 s) bound to the current session id, re-checked on every frame; deny-by-default subscription authorization; 20 subscriptions and 16 KB frame cap; origins configurable.
- **Admin brute force:** lockout works. I initially suspected the failed-attempt counter was rolled back by the surrounding `@Transactional`; that is wrong because the admin repository uses the separate admin datasource and autocommits, and `PlatformAdminIntegrationTests` covers the lockout.
- **Production guards:** `ProductionSecretsGuard` refuses development secrets under the `prod` profile; the OTP logger is excluded from `prod`; error responses omit stack traces and messages.
- **Logging:** I searched for logging of phone numbers, tokens, passwords and codes. The only hit is the development `LoggingOtpSender`, which is not active under `prod`.
- **Mobile:** tokens are in `flutter_secure_storage`; cleartext traffic is enabled only in debug and profile manifests; no `badCertificateCallback` or certificate bypass found.

### SEC-011 — The limited access of a restaurant account outlived the account and the registration
- **Severity:** Low. **Confidence:** High (reproduced by tests).
- **Files:** `vendormanagement/application/VendorRegistrationService.java`, `VendorStaffAuthenticationService.java` (`setPassword`).
- **Evidence:** The access given after the SMS code lasts 24 hours and is not tied to a session. Registration and `password/set` did not check that the account still existed, and `password/set` accepted it after the restaurant was registered.
- **Impact:** A restaurant could be registered on a deleted account, or a password changed without the current one, by whoever held an access less than 24 hours old.
- **Status: resolved in the working tree on 2026-12-31, not released.** `UnregisteredVendorAccounts` locks the account and refuses a deleted one (401) or one with a restaurant (409 `ACCOUNT_ALREADY_REGISTERED`) for registration, `password/set` and deletion. Evidence: `UnregisteredVendorAccountDeletionIntegrationTests` (6 tests, including registering and deleting at the same moment).
- **Priority:** P3.

### SEC-012 — A registration that fails after its uploads leaves identity documents in storage
- **Severity:** Low. **Confidence:** Medium (read in the code, not reproduced).
- **Files:** `vendormanagement/application/VendorRegistrationService.java`.
- **Evidence:** The certificate and the identity documents are uploaded before the account is saved. If saving fails, or the account is deleted at that moment, nothing removes them. This existed before the deletion change.
- **Remediation:** Remove the uploaded files when the registration fails. Belongs with the sensitive document step (section 16, step 5).
- **Priority:** P3.

## 7. Financial Integrity and Accounting Findings

### What was verified (answers to the checklist in the brief)

| # | Requirement | Result | Evidence |
|---|---|---|---|
| 1 | Integer minor units, consistent currency | **Pass** | `Money` with `amountMinorUnits`, `CurrencyCode.XOF`; DB columns `bigint`; `Math.multiplyExact` in `PricingConfig.commissionOn`. |
| 2 | Totals computed by backend, not client | **Pass** | `OrderService.place` recomputes the quote and compares to `expectedTotal`; mismatch returns `TOTAL_CHANGED`. The client sends a total only as a stale-price guard. |
| 3 | Deterministic, correctly rounded commission | **Pass** | `Math.floorDiv(subtotal * bps + 5000, 10000)`, half-up. Unit tests in `OrderPricingTests`. |
| 4 | No double payment, refund or payout | **Pass** | See items 5, 8, 9. |
| 5 | Idempotency | **Pass** | Stripe idempotency keys `payment-<orderId>`, `tip-<tipId>`, per-refund keys; unique index on `payment.order_id` and `payment.provider_reference`; `parallelStartsCreateExactlyOnePayment` test. |
| 6 | State transitions validated | **Pass** | Domain methods on `Payment`, `Order`, `DriverWithdrawal`; optimistic `update(order, previous)`; status columns have check constraints. |
| 7 | Atomicity of related records | **Mostly** | See FIN-003. |
| 8 | Concurrency control | **Pass** | `SELECT ... FOR UPDATE` on payments and withdrawals; `pg_advisory_xact_lock` per driver for withdrawals; `twoWithdrawalsAtTheSameTimeCanNeverSpendMoreThanTheBalance`. |
| 9 | Webhooks authenticated and de-duplicated | **Pass** | `StripeWebhookController`, `WebhookService.apply`, `payment_webhook_event` primary key on event id; `parallelDuplicateWebhooksCaptureOnce`. |
| 10 | External failure cannot leave inconsistent records | **Mostly** | Stripe call happens outside the transaction with an idempotency key and a stuck-refund reclaimer; see FIN-003 for the one cross-pool gap. |
| 11 | Balances reconcile with transactions | **Pass for riders** | Rider balance is computed from `driver_earning`, `tip` and `driver_withdrawal` sums, never stored. **Not applicable for vendors** (FIN-001). |
| 12 | Refunds reverse commissions, earnings, discounts | **Partially applicable** | Refunds are full-only and only possible before pickup (confirmed rule), so no rider earning exists yet; discounts are released on cancel (`usage.release`). Tips and disputes are not covered (FIN-005). |
| 13 | Admin adjustments authorized and auditable | **Pass with caveat** | `@RequiresPermission` plus `recordAdminAction`; caveat in FIN-006. |
| 14 | Immutability, audit history, reconciliation | **Weak** | See FIN-002, FIN-004, FIN-007. |

### FIN-001 — No vendor settlement, no payout record and no ledger
- **Severity:** High (release blocker). **Confidence:** High.
- **Files:** `paymentscommission/application/VendorFinanceService.java`, `paymentscommission/infrastructure/JdbcPaymentLedger.java`, `docs/FINANCIAL_LEDGER.md` (status: "awaiting Project Owner approval; nothing implemented"), `docs/RISK_REGISTER.md` risk 6.
- **Evidence:** Vendor "balances" are computed at read time from order rows. There is no table recording what the platform owes each vendor, no payout object, no settlement run, and Stripe is used without Connect, so all customer money lands in the platform account. `docs/FINANCIAL_LEDGER.md` section 1 states this accurately. The restaurant payout owed at closure is explicitly unchecked (risk 6).
- **Failure sequence:** The platform takes real card payments and has no authoritative record of vendor entitlements, no way to prove what was paid out, and no reconciliation against the Stripe balance.
- **Impact:** Cannot settle vendors correctly or defensibly; accounting and tax reporting impossible; dispute resolution relies on recomputation from mutable rows.
- **Ledger recommendation (answering section 4 of the brief):** Yes, the project needs an append-only double-entry ledger, and the existing design in `FINANCIAL_LEDGER.md` is the right shape. Reasons grounded in the code: (a) three parties are owed money (vendor, rider, platform) from one customer payment; (b) rider balances already work because they are derived from immutable-ish rows, but vendor and platform revenue are recomputed from order columns on every read; (c) tips, subscriptions, referral rewards and platform-funded discounts are four additional money flows with no common record; (d) refunds and disputes need compensating entries rather than edits. The design's idempotency keys (`CAPTURE:<orderId>`, `REFUND:<paymentId>:<n>`) and per-order allocation snapshot fit the existing event flow (`OrderPaid`, `PaymentRefunded`, `DeliveryCompleted`).
- **Remediation:** Approve the design, then build it in the order: allocation snapshot at placement, ledger postings from the existing events, vendor payable and payout objects, settlement run, reconciliation against Stripe balance transactions.
- **Regression tests:** Every posting set balances to zero; replaying an event posts once; a refund produces exact compensating entries; vendor payable equals the sum of entries for any date range; a property test over random order and refund sequences.
- **Dependencies:** Project Owner approval of the ledger design and the payout rule (PRQ Q34). **Priority:** P1.
- **2027-01-01, table orders (not released):** orders at the table paid in the app enter the same computed balance as delivery orders; cash never does. Every balance, payout and platform report reads `payment_method = 'APP'` only (`JdbcOrderReports`, `PlatformOrderReportsImpl`). Since 2027-01-02 the sales a restaurant sees of itself also count recorded cash (`TenantSalesReportsImpl`); its balance does not. Covered by `TableMoneyIntegrationTests`. The finding stays open.

### FIN-002 — Rider withdrawal "PAID" is a manual flag with no evidence of money movement
- **Severity:** High (for real money). **Confidence:** High.
- **Files:** `paymentscommission/application/AdminWithdrawalService.java:46-52`, `paymentscommission/domain/DriverWithdrawal.java:84-90`, `V58__driver_earnings_and_payouts.sql`.
- **Evidence:** `markPaid(withdrawalId)` records the admin id and timestamp and nothing else: no transfer reference, no provider receipt, no amount confirmation. The payout provider check constraint allows only `STRIPE_TEST`. The balance is reduced by the withdrawal as soon as it is `REQUESTED`.
- **Failure sequence:** An admin marks a withdrawal paid without sending the money, or sends it and forgets to mark it. Nothing reconciles the two. A compromised admin account (SEC-002) can mark payouts without moving funds, or approve payouts to an account the rider recently changed (the cooldown only delays the rider's own request).
- **Impact:** Unreconcilable rider payouts, internal fraud exposure, rider disputes.
- **Remediation:** Record a payout reference and provider receipt on `markPaid`; require a second approver above a threshold; reconcile payouts against the mobile-money or bank statement; integrate a payout provider that supports Mali (the current Stripe flow is test-only). Make `driver_earning` and `driver_withdrawal` append-only at the database level (see FIN-007).
- **Regression tests:** `markPaid` without a reference is rejected; double-approval is rejected; a payout above the threshold needs two distinct admins.
- **Priority:** P1.

### FIN-003 — Payment capture spans two connection pools and is not atomic across them
- **Severity:** Medium. **Confidence:** Medium (logic traced; not reproduced).
- **Files:** `paymentscommission/application/WebhookService.java:57-60`, `paymentscommission/application/PaymentCapture.java:28-36`, `cartordering/application/OrderPaymentService.java:32-40`, `cartordering/infrastructure/OrderSystemRepositoryImpl.java:26`, `promotions/infrastructure/UsageJdbcRepository.java:23`.
- **Evidence:** `WebhookService.handle` runs inside `adminTransactionTemplate` (admin datasource). Inside it, `OrderPaymentService.markPaid` is `@Transactional` on the default (application) transaction manager. The order update uses the admin JDBC template and therefore joins the admin transaction, but `usage.consume(orderId)` and the Modulith event publication use the application datasource and commit when `markPaid` returns, before the outer admin transaction commits.
- **Failure sequence:** The admin transaction fails or the process dies after the inner commit. The coupon is already consumed and the `OrderPaid` event is already persisted, while the payment is still `PENDING` and the order still unpaid. Stripe redelivers the webhook, and the reconciler also settles unconfirmed payments, so state converges; the window can briefly show a vendor notification or referral trigger for an order that is not yet marked paid.
- **Impact:** Transient inconsistencies; a possible premature vendor notification or referral qualification event. Self-healing, not money-losing, which is why this is Medium and not High.
- **Remediation:** Use one transaction manager for the whole capture, or publish the event only after the admin transaction commits (an outbox written in the admin transaction). Add a failure-injection test that throws after `markPaid` and asserts that coupon usage and published events are consistent after redelivery.
- **2027-01-01:** table orders paid in the app reuse this same capture, so the same window exists for them. Not fixed by that work.
- **Priority:** P2.

### FIN-004 — Subscription payment recording is not idempotent
- **Severity:** Medium. **Confidence:** High.
- **Files:** `vendormanagement/application/SubscriptionService.java:92-117`, `V65__business_subscription.sql` (`reference text`, no unique constraint).
- **Evidence:** An admin records a payment as `(businessId, months, reference)`. The `reference` is free text of 1-120 characters with no uniqueness. Optimistic locking only prevents two simultaneous writes, not two sequential identical ones.
- **Failure sequence:** An admin clicks twice, a request is retried, or two admins record the same bank transfer. The subscription is extended twice and revenue is recorded twice.
- **Impact:** Incorrect revenue and free service periods; no automated billing exists, so this manual path is the only one.
- **Remediation:** Add a unique constraint on `(business_id, reference)` or on `reference`; add an idempotency key to the endpoint; show recent payments in the confirmation dialog.
- **Regression tests:** Recording the same reference twice returns a conflict and extends once.
- **Status: resolved in the working tree on 2026-12-30, not released.** The panel sends a `requestId`; the subscription row is locked, a repeated request returns the recorded payment, and a reference already used by the same restaurant is refused (`V103__repeated_money_requests.sql`, `SubscriptionService.recordPayment`, `record-payment-dialog.tsx`). Evidence: seven new tests in `SubscriptionServiceIntegrationTests` (repeat, same moment, other details, used reference, older rows, other restaurant) and three in `subscriptions-page.test.tsx`.
- **Priority:** P2.

### FIN-005 — Chargebacks, disputes, partial refunds and tip refunds are not handled
- **Severity:** Medium. **Confidence:** High.
- **Files:** `paymentscommission/infrastructure/StripePaymentProvider.java` (`toPaymentEvent` maps unknown types to `IGNORED`), `paymentscommission/application/RefundService.java`, `Payment.java`.
- **Evidence:** Only payment succeeded, failed, cancelled and refund succeeded or failed events are acted on. Dispute events are recorded as `IGNORED`. Refunds are always for the full payment amount (`new RefundRequest(..., payment.amount(), ...)`). Tips have no refund path.
- **Failure sequence:** A customer disputes a captured, delivered order with their card issuer. Stripe debits the platform; the system records nothing, the vendor and rider keep their entitlements, and nobody is alerted.
- **Impact:** Unrecorded losses, and no workflow to contest disputes within Stripe's deadlines.
- **Remediation:** Handle `charge.dispute.created/closed`, record a dispute state, notify finance, and define whose ledger absorbs a lost dispute (a Project Owner decision). Decide whether partial refunds (for example a missing item) are in scope.
- **2027-01-01:** a table order refused, cancelled or unanswered after an app payment is refunded in full through the existing path. Partial refunds at the table are not built.
- **Priority:** P1 for dispute visibility; P2 for partial refunds.

### FIN-006 — Admin audit entries are written on a different connection from the action
- **Severity:** Low. **Confidence:** High.
- **Files:** `platformadmin/application/AuditLogService.java:41-55` (admin datasource); the callers such as `AdminWithdrawalService.resolved`.
- **Evidence:** `recordAdminAction` writes through the admin pool and autocommits, while the business change runs in the application transaction. They are not atomic.
- **Impact:** If the business transaction fails to commit after the audit write, the audit log records an action that did not happen. The reverse (action committed, audit lost) cannot happen because the audit write throws first, which is the safer direction.
- **Remediation:** Write the audit row in the same transaction, or accept the current ordering and document it. Log the audit entry after commit with an outbox for failures.
- **Priority:** P3.

### FIN-007 — Financial history is mutable by the application role
- **Severity:** Low. **Confidence:** High.
- **File:** `V58__driver_earnings_and_payouts.sql` (`grant select, insert, update on paymentscommission.driver_earning, driver_payout_account, driver_withdrawal to amansi_app`).
- **Evidence:** `driver_earning` is conceptually append-only but `UPDATE` is granted. `payment` is correct (`select, insert` for the application role, `update` only for the admin role, no `DELETE` anywhere).
- **Remediation:** Revoke `UPDATE` on `driver_earning`; add a trigger that rejects `UPDATE` and `DELETE` on it and on any ledger table; keep `driver_withdrawal` update limited to the resolution columns.
- **2027-01-01:** the new cash tables (V121) follow this rule from the start: the application role has only `SELECT` and `INSERT` on `cash_collection`, `cash_collection_order` and `cash_reversal`. `driver_earning` is unchanged, so the finding stays open.
- **Priority:** P2.

### FIN-008 — Amount mismatch on a captured payment is silently ignored
- **Severity:** Low. **Confidence:** Medium.
- **Files:** `paymentscommission/application/PaymentCapture.java:26-29`, `PaymentSettlement.java`.
- **Evidence:** If the provider reports a succeeded payment whose amount or currency differs from the stored amount, the outcome is `REJECTED` and nothing else happens. The payment stays `PENDING`, the reconciler retries every 10 seconds with the same result, the order eventually expires, and the cancel-at-provider path cannot cancel an already-succeeded intent.
- **Impact:** Practically unreachable today because the intent is created from the stored total, but if it ever occurs the customer is charged with no order and no refund.
- **Remediation:** Treat a mismatch on a succeeded payment as a refund-and-alert event, and surface `REJECTED` outcomes in the admin payments view.
- **Priority:** P3.

### FIN-009 — Money-rule observations that are product decisions
- **Informational.** (a) A customer can cancel up to `READY_FOR_PICKUP` for a full refund (`OrderStatus.cancellableByCustomer`), so a restaurant can have cooked food with no compensation. This matches the confirmed rule "refund until pickup" but is a business exposure. (b) Stripe card payments in XOF are the only payment method; mobile money, the dominant method in Mali, is not offered. (c) `application.yml` still carries `commission-basis-points: 1500` as a charge added on top of the customer's food subtotal, while `FINANCIAL_LEDGER.md` section 2 describes the fee model history; confirm the live customer-facing fee wording matches the Owner's decision.

### FIN-010 — A repeated rider withdrawal request creates a second request
- **Severity:** Low. **Confidence:** High (read in the code on 2026-12-30, not reproduced by a test).
- **Files:** `paymentscommission/application/DriverWithdrawalService.java` (`request`), `V58__driver_earnings_and_payouts.sql` (`driver_withdrawal` has no unique rule besides its id).
- **Evidence:** The request carries only an amount. The rider's balance is locked and checked, so the total can never exceed the balance, but two identical requests are both accepted when it covers them.
- **Failure sequence:** A rider asks for 5,000 of 12,000, the reply is lost, the rider asks again. Two requests of 5,000 wait, and an admin may pay both.
- **Impact:** More is withdrawn than the rider meant to; no money beyond what the rider earned.
- **Remediation:** `docs/superpowers/specs/2026-12-30-idempotency-design.md` (approved 2026-12-30), which also covers FIN-004 and DISP-002.
- **Status: resolved in the working tree on 2026-12-30 for updated rider apps, not released.** The app sends a `requestId`, looked up under the rider's balance lock (`DriverWithdrawalService.request`). Rider apps not yet updated send none and stay exposed. The balance limit is unchanged and covered. Evidence: seven new tests in `DriverPayoutsControllerIntegrationTests` and two in `withdrawal_screen_test.dart`.
- **Priority:** P2.

## 8. Business Logic and Marketplace Findings

Implemented, verified in code: customer registration and account lifecycle, vendor registration and admin approval, suspension handling by `VendorTenantContextFilter`, menu management, cart pricing and order placement, vendor accept / reject / prepare / ready / cancel with optimistic concurrency, customer cancellation, automatic expiry of unpaid orders (15 min) and vendor non-response (15 min), delivery task creation, exclusive one-at-a-time rider offers, delivery code with 3-strike lock and admin unlock, promotions and coupons with usage limits, referrals, tips, reviews with moderation, table booking.

Partially implemented or manual: subscription billing (admin records offline payments, FIN-004), rider payouts (FIN-002), vendor finance (read-only computed view, FIN-001).

Planned or absent: partial refunds, dispute handling, vendor payouts, inventory (not implemented; availability is a product-level flag), automated subscription renewal.

### BL-001 — Delivery pin is client-supplied and drives the delivery fee
- **Severity:** Low. **Confidence:** Medium.
- **Files:** `cartordering/application/OrderService.java:145-170`.
- **Evidence:** The fee is computed server-side from the road distance between the restaurant and the delivery pin, but the pin comes from the client. A customer can place the pin nearer to the restaurant than their real address.
- **Impact:** Reduced delivery fee. Bounded by the arrival geofence (`amansi.dispatch.arrival-radius-meters`) and the delivery code, which require the rider to reach the pin.
- **Remediation:** Reject or reprice when the rider's completion location is far from the stated address; flag repeated pin-versus-address mismatches.
- **Priority:** P3.

### BL-002 — Promotion abuse resistance is account-based only
- **Severity:** Low. **Confidence:** Medium.
- **Files:** `cartordering/application/OrderService.java` (`newCustomer = !transactions.hasOrdered(customerId)`), `promotions/application/PromotionUsageService.java`.
- **Evidence:** Usage limits (per customer, total, budget) are enforced under a per-offer advisory lock and are race-safe. New-customer promotions key on the account having no orders. One device per account is a confirmed decision, but nothing prevents one person creating several accounts with several SIM cards.
- **Remediation:** Add device and payment-instrument signals to first-order eligibility; monitor first-order redemption rate per device.
- **2027-01-01:** table orders never count as a first order or for a referral (approved answer C3), so fake cash orders cannot unlock a reward.
- **Priority:** P3.

### BL-005 — A paused offer could be raised above the approval limits and resumed
- **Severity:** Medium. **Confidence:** High (reproduced through the API on 2026-12-31).
- **Files:** `promotions/domain/OfferLifecycle.java`, `Promotion.java`, `Coupon.java`.
- **Evidence:** A restaurant could publish a 10% offer, pause it, change it to 90% and resume it: it was live without approval. It could also resume an offer paused by an admin. The discount is paid by the restaurant, so no money of Naddina was directly at risk.
- **Status: resolved in the working tree on 2026-12-31, not released.** Resuming applies `ApprovalPolicy`, a change withdraws the approval, and `paused_by_platform` (V104) records who paused.
- **Tests:** five in `PromotionControllerIntegrationTests` that failed on the old code, and five in `OfferRulesTests`. Command: `./mvnw -o test`, Tests run: 2798, Failures: 0, Errors: 0; `web/vendor` 644 passed, typecheck, lint and build clean.
- **Left open:** offers already live above the limits are not found again by the fix, so an admin should look at them once. Offers paused by an admin before V104 are not marked. Two writes at the same instant (an admin and the restaurant both pausing) keep the last one.

- **Campaigns (2026-12-31, in the working tree, not released):** a restaurant could resume its own campaign after an admin paused it, which put all its offers back on. `Campaign` now records who paused it (V105) and refuses with `409 OFFER_PAUSED_BY_PLATFORM`; `PlatformPause` holds the rule for offers, coupons and campaigns. `aCampaignPausedByAnAdminIsOnlyResumedByAnAdmin` failed on the old code (200 instead of 409) and passes now. Command: `./mvnw -o test`, Tests run: 2799, Failures: 0, Errors: 0; `web/vendor` 645 passed, typecheck, lint and build clean.

- **Approval removed (2027-01-01, in the working tree, not released; decided by the Project Owner on 2026-12-31, and the built price and approval rules approved for release on 2027-01-01):** a restaurant publishes without approval, so `ApprovalPolicy` is deleted. What replaces it: at most 70% for one promotion and for the restaurant's discounts on one order (`RestaurantDiscountLimit`), no promotion on a dish whose price rose in the last 7 days and no price raise on a promoted dish, ownership of every chosen dish and group checked by the server, and an admin pause with a reason that only an admin can undo. V114 puts waiting requests back to draft. Tests: `OfferRulesTests`, `PricingEngineTests`, `DishPromotionPricingTests`, `PromotionHoursTests`, `DishPromotionControllerIntegrationTests`, `PromotionControllerIntegrationTests`, `PromotionCheckoutIntegrationTests`. Results on 2027-01-01: server suite 2987 passed; `web/admin` 454 and `web/vendor` 665 passed, lint and typecheck clean; `flutter test`: `apps/vendor` 514, `apps/user` 998, `apps/rider` 430, `packages/design_system` 400, `packages/application_form` 16 passed, `flutter analyze` clean in the five. Not run: V114 on staging, web production builds, real phones.
- **Promotions shown to customers (2027-01-01, in the working tree, not released):** three public, read-only routes were added (`/api/v1/customer/storefront/promotions`, `/new-restaurants`, `/campaigns`); they return only open, orderable restaurants that deliver to the point asked for, and a signed-in customer's own saved and ordered restaurants only change the order. Prices and savings come from the server. Changes to events, campaigns and the low price amount need `PROMOTION_MANAGE` and are audited; a restaurant can only read the event calendar. Found and fixed: editing in the restaurant web panel dropped the occasion and event of a promotion made in the app (`keeps the occasion and the event of a promotion made in the restaurant app` failed before, passes now). Results on 2027-01-01: server suite 3022 passed; `web/admin` 460 and `web/vendor` 666 passed, lint, typecheck and production build clean; `flutter test`: `apps/user` 1010, `apps/vendor` 517, `apps/rider` 430, `packages/design_system` 404, `packages/shared_kernel` 26 passed, `flutter analyze` clean in the five. Not run: V114 and V115 on staging, real phones, load of the nearby promotions route. Known: two older customer widgets (`amansi_category_tile`, `amansi_restaurant_card`) overflow by 3 to 5 pixels on a 320-pixel screen with text at 1.8 times.
- **Table QR codes (2027-01-01, in the working tree, not released):** one public, read-only route was added, `GET /api/v1/customer/storefront/tables/{code}` (`ActorTypeAuthenticationFilter`, approved for release by the Project Owner on 2027-01-01). It returns the table number, its seats and the restaurant that is already public; an unknown or replaced code, a table out of use and a restaurant that is not public give the same answer. Codes are 96 random bits, unique (V120), so they cannot be guessed; like the other public storefront routes it has no rate limit of its own. Adding tables and replacing a code need `LOCATION_MANAGE` and stay within the business (`TableCodesIntegrationTests`). Results on 2027-01-01: server suite 3,099 run, 4 errors from a test helper that added tables without a code; helper fixed, and the 87 test classes that use it plus the table tests passed; the full suite was not run again after that. `flutter test`: `apps/user` 1,084, `apps/vendor` 551, `apps/rider` 428, `packages/design_system` 409 and the nine packages that use it passed, `flutter analyze` clean in the apps, `design_system` and `application_form`; `web/amansi` 33 passed, lint, typecheck and production build clean. Not run: V120 on staging, real phones, a real printer, opening the app from the phone's camera. Known: while a deployment is under way, the previous server cannot add a table once V120 is applied.
- **Coupons given by Naddina (2027-01-01, in the working tree, approved for release by the Project Owner on 2027-01-01, not released):** two customer routes were added (`GET /api/v1/customer/coupons`, `POST /api/v1/customer/coupons/gift`); both use the signed-in account only, and another customer who types a personal code is told it does not exist. The budget is checked again under a lock before each gift: five simultaneous requests for the last of the budget give one coupon, and one customer asking five times at once receives one. Budget, rules and campaign coupons need `PROMOTION_MANAGE` and are audited. The rules are off until an admin switches them on. Found and fixed before release: reading a restaurant's campaigns failed because the restaurant database role cannot read the gift table; they are now counted from the coupons. Tests: `CouponGiftIntegrationTests`, `GiftRuleTests`, `BudgetMonthTests`, `PromotionCheckoutIntegrationTests`. Results on 2027-01-01: server suite 3041 passed; `web/admin` 464 passed, lint, typecheck and production build clean; `web/vendor` 666 passed, lint and typecheck clean; `flutter test`: `apps/user` 1026, `apps/vendor` 517, `apps/rider` 428, `packages/design_system` 407 passed. Not run: V114 to V116 on staging, real phones. Known: a deleted account that registers again can receive a second welcome coupon, within the budget (risk register 35).
- **One bought one free, set menus and promotion notifications (2027-01-01, in the working tree, not released):** the server computes both new discounts, each order line keeps one promotion, and the 70% limit still holds. A set menu must cost less than its dishes. The restaurant web panel now creates and edits every promotion through the same server checks, with a preview route that needs `PROMOTION_MANAGE`. Notifications go only to a customer's own account, name no restaurant on the lock screen, and are limited by stored history (two promotions and one opening in seven days, one a day, 9:00 to 20:00 in Mali); the history and the switch are erased with the account. Tests: `OfferRulesTests`, `PricingEngineTests`, `PromotionCheckoutIntegrationTests`, `NewsHistoryTests`, `RestaurantNewsIntegrationTests`. Results on 2027-01-01: server suite 3073 passed; `web/admin` 466 and `web/vendor` 673 passed, lint, typecheck and production build clean; `flutter test`: `apps/user` 1035, `apps/vendor` 522, `apps/rider` 428, `packages/design_system` 407, `packages/shared_kernel` 26 passed, `flutter analyze` clean in the five. Not run: V114 to V118 on staging, real phones, the panels in a browser, load of `NewsJob` with many customers.
- **Known limits:** the price of a paid option can still be raised; a dish moved into a promoted group later is not checked; a price raise and a publication at the same instant can both pass; coupons are not covered by the 7-day price rule; a restaurant can publish a copy of an offer an admin paused; `PROMOTION_APPROVE` no longer guards anything.

### BL-003 — Delivery code is 4 digits
- **Informational.** Confirmed product decision. Protection is the 3-strike lock (`DeliveryTask.complete`) with admin unlock, and the arrival geofence. The code is only shown to the customer once the order is out for delivery.

### BL-004 — Rider location visible to the vendor after pickup
- **Informational.** Already tracked as risk 18 and PRQ-58; confirm or limit.

## 9. Backend and Spring Modulith Findings

### ARCH-001 — Scheduled jobs have no distributed coordination
- **Severity:** Medium. **Confidence:** Medium. **Requires further investigation.**
- **Files:** `DispatchJob` (5 s), `PaymentReconcilerJob` (10 s), `OrderExpiryJob`, `VendorResponseTimeoutJob`, `SubscriptionEnforcementJob`, `ReferralMaintenanceJob`, `platform/IncompleteEventResubmissionJob`. No ShedLock or advisory lock around any `@Scheduled` method.
- **Evidence:** Each job runs on every replica. The payment reconciler is protected by row locks and idempotency keys (verified). I did not verify dispatch, expiry and the other jobs under concurrent execution, and `republish-outstanding-events-on-restart: true` together with a one-minute resubmission job can deliver the same event to two instances.
- **Impact:** Safe while exactly one backend replica runs. When a second replica is added for availability, duplicate offers, duplicate notifications or double-processing of events become possible.
- **Remediation:** Add a distributed lock (Postgres advisory lock or ShedLock) per job, make every `@ApplicationModuleListener` idempotent (the earnings listener already is, via `on conflict (delivery_task_id) do nothing`), and add a two-instance test.
- **2027-01-01:** one more job, `TableTimeoutJob`, closes unpaid and unanswered table orders and empty visits. It uses conditional updates and `for update skip locked`; it was not tested with two instances.
- **Priority:** P1 before scaling beyond one replica.

### ARCH-002 — Module boundaries are enforced and the modular monolith is justified
- **Informational.** `ModularityTests` verifies the module structure, cross-module calls use `@NamedInterface`, and admin cross-tenant reads go through the admin pool. Nothing in the code I read argues for splitting into services today. The real scale risks are the in-memory STOMP broker and Redis as a single point of failure, both addressed by configuration, not by microservices.

### ARCH-003 — Event delivery is at-least-once with no external outbox
- **Informational.** Events live in the Modulith `event_publication` table, re-submitted when incomplete. This is adequate for a single database. It is not an external message bus; if an external consumer is ever added, a transactional outbox with idempotent consumers will be needed. I did not verify whether completed publications are purged (table growth) and flag it as unverified.

### ARCH-004 — Standard API behaviour
- **Informational, positive.** Pagination uses a `PageRequest` with maximum page sizes (for example 50 on vendor orders), errors are normalized by `GlobalExceptionHandler` into problem+json with a `code`, and validation rejects malformed bodies uniformly.

### ARCH-005 — Adding a second product to a menu group that already has one failed with a unique-constraint violation
- **Severity:** Medium (vendor-facing functional bug, blocks legitimate menu editing). **Status: Fixed and verified 2026-12-22.**
- **Root cause:** `MenuGroupRepositoryImpl.save()` (`backend/src/main/java/com/amansi/catalog/infrastructure/MenuGroupRepositoryImpl.java`) cleared the entire `MenuGroupJpaEntity.products` collection (`cascade = CascadeType.ALL, orphanRemoval = true`) and re-added every product in the domain aggregate's `productIds()` as a brand-new `MenuGroupProductJpaEntity` with a freshly generated UUID, on every save — including products that were already persisted and unchanged. Under Hibernate's flush ordering, the INSERT of the new row for an already-existing `(menu_group_id, product_id)` pair was scheduled before the orphan-removal DELETE of the old row for that same pair, tripping the DB-level `menu_group_product_unique (menu_group_id, product_id)` constraint. In practice: any vendor adding a second product to a menu group that already had at least one product got a generic "the requested change conflicts with existing data" error (a `DataIntegrityViolationException`), even though the operation was perfectly valid.
- **How it was found:** reported by the Project Owner while testing the vendor panel's Menu Groups screen on 2026-12-22, after a duplicate "Dinner" menu group (created by hand while exploring the vendor panel, unrelated to this bug) was removed from the local dev database.
- **Fix:** `MenuGroupRepositoryImpl.save()` now diffs instead of clear-and-recreate: it calls a new `MenuGroupJpaEntity.retainProductsWithIds(Set<UUID>)` (removes only join rows for products no longer in the domain aggregate) and then adds a new `MenuGroupProductJpaEntity` only for product IDs not already present (via the new `MenuGroupJpaEntity.productIds()` getter). Already-persisted, unchanged product associations are never deleted and re-inserted.
- **Files changed:** `backend/src/main/java/com/amansi/catalog/infrastructure/MenuGroupRepositoryImpl.java`, `backend/src/main/java/com/amansi/catalog/infrastructure/MenuGroupJpaEntity.java`.
- **Regression test:** `CatalogIntegrationTests.addingASecondProductToAMenuGroupThatAlreadyHasOneDoesNotConflict` (`backend/src/test/java/com/amansi/catalog/application/CatalogIntegrationTests.java`) creates a menu group, adds one product, then adds a second product in a separate call (mirroring two separate HTTP requests), and asserts both product IDs are present with no exception.
- **Verification:** confirmed the test fails against the old code with `org.postgresql.util.PSQLException: ERROR: duplicate key value violates unique constraint "menu_group_product_unique"` (`./mvnw -o test -Dtest=CatalogIntegrationTests#addingASecondProductToAMenuGroupThatAlreadyHasOneDoesNotConflict`). After the fix: `./mvnw -o test -Dtest=CatalogIntegrationTests` — **12/12 passed**. Full backend suite re-run after the fix: `./mvnw -o test` — **2403/2403 passed, BUILD SUCCESS**, no regressions.
- **Related, separate gap (not fixed, needs its own decision):** there is no endpoint or vendor-panel action to delete a menu group entirely (`MenuGroupController` has create/rename/reorder/add-product/remove-product but no delete). This is a missing feature, not a regression from this fix, and needs its own small spec (e.g., what happens to products left only in that group — do they become uncategorized?) before it is built.
- **Priority:** Resolved (the conflict bug). The missing delete-group feature is open, no priority assigned pending Project Owner decision.

## 10. Flutter and Riverpod Findings

I reviewed token storage, manifests, logging and certificate handling, and ran static analysis. I did not review Riverpod provider lifecycles or the payment-screen double-submit behaviour in depth; see section 15.

- Tokens: `flutter_secure_storage` in `packages/network/lib/src/auth_token_store.dart`, used by the customer and rider apps. Pass.
- Selected address is also stored in secure storage (`secure_selected_address_store.dart`). Pass.
- Cleartext traffic allowed only in debug and profile manifests. Pass.
- No certificate bypass in Dart. Pass. No certificate pinning is implemented; with a single known API host it is a reasonable P3 hardening.
- FLT-001 (Low): `apps/user/lib/features/payment/data/stripe_card_payment_launcher.dart:34,40` call `debugPrint` unguarded by `kDebugMode`, so the Stripe error code and message reach device logs in release builds. They contain no card data, but the guard used elsewhere (`if (kDebugMode)`) should be applied consistently.
- FLT-002 (Low): see SEC-010 (backup).
- FLT-003 (Informational): the `X-Android-Cert` and `X-Android-Package` headers sent by the user app are for Google API key restriction, not backend attestation. There is no server-side app attestation, which matters for SEC-004.
- Duplicate submission: the backend makes order placement and payment start idempotent (cart lock and unique payment per order), so a double tap cannot create two charges. The client-side button handling was not reviewed.

## 11. Next.js Dashboard Findings

- Pattern is correct: httpOnly cookies, server-side `apiFetch`, normalized errors, and route protection by `proxy.ts` that is explicitly cosmetic. Real authorization is on the backend, which I verified, so a forged cookie yields 401 from the API.
- `web/admin/proxy.ts` checks only that the access-token cookie exists. This is acceptable because the backend validates it, but an expired or revoked token still renders the panel shell until the first API call fails. Informational.
- `dangerouslySetInnerHTML` occurs only in `web/amansi` for JSON-LD built with `JSON.stringify` of server-controlled data (`organization-json-ld.tsx`, `help/page.tsx`). Low risk; `</script>` in data would break out, so escape `<` if any field becomes user-supplied.
- SEC-008 and SEC-009 apply here.
- DEP-002 (Low, **Fixed 2026-12-22**): `shadcn` (a code-generation CLI) was listed under `dependencies` in both `web/admin/package.json` and `web/vendor/package.json`, pulling the MCP SDK, gRPC and other packages into the production audit surface. Moved to `devDependencies` in both files; see DEP-001 entry for verification evidence, which covers both fixes.
- DEP-003 (Low, Informational, found 2026-12-22 while re-auditing for DEP-001): `pnpm audit --prod` at the repository root, after the DEP-001/DEP-002 fix, still reports 1 critical and 12 high advisories, none in `next` or `shadcn`. They are transitive dependencies of `firebase` (`websocket-driver`, `@grpc/grpc-js`, `re2js`, reached through `@firebase/database` and `@firebase/firestore`), of `zod` (a memory-exhaustion advisory with no listed patched version at the time of this audit), and of `@hookform/resolvers` (`ajv` → `fast-uri`). None was introduced by this change; they predate it and are out of scope for step 1 (DEP-001/DEP-002 only). Needs its own spec: bump `firebase` and `zod` to patched releases once available, confirm `@hookform/resolvers`'s `ajv` picks up a patched `fast-uri`, and re-audit. **Priority:** P2, tracked as a new item for the P2/P3 tier below.
- Only `NEXT_PUBLIC_*` values appear in client code: API base URL, Maps key, Firebase web config, VAPID key. These are public by design; restrict the Maps and Firebase keys by HTTP referrer.

## 12. Database, Redis, Kafka, and WebSocket Findings

**Database.** RLS is enabled and forced on every tenant-owned table I enumerated (vendor, location, staff, catalog, cart, orders, payments, bookings, reviews, subscriptions, promotions, order discounts). Policies fail closed when `app.current_business_id` is empty. The admin role is `BYPASSRLS` and is used only by admin services and system jobs. Migrations are forward-only, consistent with the project rule.

- DB-001 (Low): `driver_earning` is mutable by the application role (FIN-007).
- DB-002 (Informational): tables that are not tenant-scoped (delivery, chat, driver and customer data) rely on application-level scoping and, for payments and orders, on customer-scoped RLS policies (`app.customer_id`). Tenant isolation tests cover the probe table and the pooled-connection case; I did not find a test that exercises RLS on every tenant table, only the probe and selected modules. Add a generated test that, for each table with `business_id`, proves that a second tenant sees zero rows.
- Database TLS: the documented JDBC URL uses Railway's private domain without an explicit `sslmode`. Within a private network this is typical, but confirm.

**Redis.** It holds sessions, refresh tokens, OTP codes, rate limits and WebSocket tickets, so Redis downtime means nobody can authenticate and a flush logs everyone out. Redis persistence, authentication and network exposure on Railway were not verifiable. Rate-limit increments use `INCR` then `EXPIRE` in two calls (`RedisRateLimiter`, `OtpService`); a crash between them leaves a key without a TTL until the next request repairs it in `OtpService`, but not in `RedisRateLimiter`, which only sets expiry when the counter equals 1. Low severity (RDS-001): a key created without a TTL permanently blocks that identity. Use a Lua script or `SET NX EX` plus `INCR`.

**Kafka.** Not present; nothing to review. If Kafka is planned, the points in ARCH-003 apply.

**WebSocket.** Authorization design is strong (section 6). Operational item WS-001 (Medium, requires verification on staging): the allowed origins default to `http://localhost:*` and `http://127.0.0.1:*` (`WebSocketConfiguration.ALLOWED_ORIGINS`). `docs/DEPLOYMENT.md` does not list `amansi.realtime.allowed-origin-patterns` in its backend variable table, only `docs/ARCHITECTURE.md`, `docs/CHAT.md` and `docs/LIVE_TRACKING.md` mention it. If it is not set on Railway, the browser panels (live rider map, chat) will have their WebSocket handshake rejected in production, while mobile apps (no Origin header) will work.

## 13. Infrastructure and Deployment Findings

### DEP-001 — Next.js versions have critical and high advisories
- **Severity:** High. **Status: Fixed and verified 2026-12-22.**
- **Original evidence (2026-10-24):** `pnpm audit --prod` reported 46 vulnerabilities: 8 critical, 15 high, 18 moderate, 5 low. Installed versions were `next` 16.3.5 (admin, vendor) and 16.4.0 (marketing site).
- **Why the originally-recommended versions (16.3.8 / 16.4.1) were not enough:** at the time of the fix (2026-12-22, two months after the original audit), re-running `pnpm audit --prod` surfaced two newer critical advisories disclosed after the original audit date — GHSA-2464-fhr4-w9xw (unauthenticated RCE in the Image Optimization API via SVG) and GHSA-673q-mjm6-r5xr (unauthenticated RCE in `use cache` functions returning typed arrays) — both affecting `next` `>=16.0.0 <=16.4.0`, fixed only at `>=16.4.1`. A further batch of High findings in `next` itself (denial of service, cache poisoning/disclosure, an SVG-rejection bypass, an HttpOnly cookie exposure) affected `>=16.2.0/16.3.0 <=16.4.4`, fixed only at `>=16.4.5`. The fix was adjusted in response to this to target the latest patch on the 16.4 line rather than the originally-specced versions.
- **Fix:** `next` and `eslint-config-next` upgraded to **16.4.6** in all three apps (`web/admin`, `web/vendor`, `web/amansi`), which were on 16.3.5/16.3.5/16.4.0 respectively.
- **Files changed:** `web/admin/package.json`, `web/vendor/package.json`, `web/amansi/package.json`, `pnpm-lock.yaml`, `web/amansi/pnpm-lock.yaml`.
- **Regression tests run and result:** per app, the same commands as `.github/workflows/web.yml` (`lint`, `next typegen`, `typecheck`/`tsc --noEmit`, `test`, `build`), run sequentially:
  - `web/admin`: lint, typegen, typecheck, build all clean; `vitest run` — **437/437 passed**.
  - `web/vendor`: lint, typegen, typecheck, build all clean; `vitest run` — **611/611 passed**.
  - `web/amansi`: lint, typegen, typecheck, build all clean; `vitest run` — **20/20 passed**.
  - All three commands were also run once with no other load on the machine; an earlier parallel run showed one `promotions.test.tsx` timeout in admin and vendor each, which did not reproduce when run alone, and is resource contention, not a regression.
- **Verification of the fix:** `pnpm audit --prod` at the repository root before the fix: 46 vulnerabilities (8 critical, 15 high, 18 moderate, 5 low). After: 19 vulnerabilities (1 critical, 12 high, 3 moderate, 3 low), with zero remaining findings against `next` or `shadcn` by package or by path. The remaining findings are unrelated pre-existing transitive dependencies of `firebase`, `zod` and `@hookform/resolvers`; see the new DEP-003 entry above.
- **Priority:** Resolved.

### OPS-001 — No monitoring, alerting or incident process
- **Severity:** Medium. **Confidence:** High. Already acknowledged as risk 9.
- **Evidence:** `management.endpoints.web.exposure.include` is `health,info`. No metrics endpoint, no tracing, no error reporting service. A correlation id filter exists (`CorrelationIdFilter`), which is a good base. No alert rules or runbooks exist in the repository.
- **Remediation:** Expose Micrometer metrics, add error monitoring, uptime checks on `/actuator/health/readiness`, and alerts for payment reconciler failures, `REJECTED` webhook outcomes, withdrawal queue age, dispatch failures and SMS spend.
- **Priority:** P1.

### OPS-002 — Backups and restore are not evidenced
- **Severity:** Medium (High for a system holding money). **Confidence:** High. Risk 9.
- **Evidence:** `docs/RISK_REGISTER.md` states Railway backups are neither configured nor restore-tested. Account deletion docs leave the retention period and backups open (risk 7).
- **Remediation:** Enable scheduled Postgres backups with a retention policy, perform a documented restore drill to a scratch database, and record the recovery time and point objectives.
- **Priority:** P1.

### OPS-003 — CI has no dependency, secret or static-analysis scanning
- **Severity:** Medium. **Confidence:** High.
- **Evidence:** Workflows are `backend.yml` (mvn verify and a Docker build), `flutter.yml`, `web.yml` and `android-release.yml`. There is no Dependabot configuration, CodeQL, secret scanning step or `pnpm audit` / OWASP dependency-check step. `main` branch protection is listed as not applied (risk 10). The Android release workflow handles signing keys through GitHub secrets correctly and decodes them to the runner temp directory.
- **Remediation:** Enable Dependabot, CodeQL for Java and TypeScript, a secret scanner, and `pnpm audit --prod` and an OWASP check as non-blocking gates that become blocking for critical findings.
- **Phase:** Belongs to the separately approved DevOps phase (`CLAUDE.md`, "DevOps and Observability"), together with branch protection, monitoring and backups. It is not part of the dependency remediation in step 1 and is not started inside feature or remediation work.
- **Priority:** P1 (a gate for any pilot), delivered by the DevOps phase.

### OPS-004 — Deployment documentation is stale
- **Informational.** `docs/DEPLOYMENT.md` says the `prod` profile has no OTP sender and recommends `otp-log`, but `OrangeOtpSender` and `SmsProviderGuard` exist now. The Orange variables (`AMANSI_ORANGE_*`, `AMANSI_SMS_PROVIDER`) are missing from its variable table. Update it so nobody ships `otp-log` to real users by following the doc.
- **Status (2026-10-25): documentation corrected, not independently verified.** `docs/DEPLOYMENT.md` now describes the Orange configuration and the WebSocket origins variable. The Orange variables are described in prose, not yet in the variable table. What staging actually runs remains unverified (section 15).

### OPS-005 — The running backend holds a database superuser credential
- **Severity:** Medium. **Confidence:** High.
- **Evidence:** `docs/DEPLOYMENT.md` sets `SPRING_FLYWAY_USER` to `${{postgres.PGUSER}}` and the password to `${{postgres.PGPASSWORD}}` on the same service that serves traffic. `application.yml` also configures Flyway with the `postgres` role by default. The `amansi_admin` `BYPASSRLS` credentials are also in the process (by design).
- **Failure sequence:** Any code-execution bug in the backend or a leaked environment dump yields full database control, bypassing RLS entirely.
- **Remediation:** Run migrations as a separate release step or job with a dedicated migration role, and give the long-running process only `amansi_app` and `amansi_admin`. Consider restricting `amansi_admin` to the specific tables it needs.
- **Priority:** P2.

### OPS-006 — Other infrastructure observations
- Graceful shutdown (`server.shutdown: graceful`, 30 s) and readiness probes are configured. Pass.
- Docker image runs as a non-root user with layered jars. Pass.
- Hikari pool size defaults to 10 for each of two pools (`AMANSI_DB_POOL_SIZE`); dispatch polling and location heartbeats were never load tested (risk 13, `docs/LOAD_TEST_PLAN.md`).
- Single Redis, single Postgres, single backend: no redundancy. Acceptable for staging; define availability targets before launch.
- Google Routes / OSRM outage: pricing falls back to straight-line distance from storefront data (`OrderService.deliveryDistance`), which is safe but undercharges long routes. Acceptable degradation; confirm that is intended.
- Stripe and Cloudinary outages: payment start and refund return `ProviderUnavailableException` (502) and are retried by the reconciler. Verified by tests.

### OPS-007 — Cross-instance realtime relay could deliver events out of order
- **Severity:** Medium. **Confidence:** High.
- **Evidence:** `RealtimeRelayConfiguration` built its `RedisMessageListenerContainer` without a `taskExecutor`. Spring Data Redis then defaults to a `SimpleAsyncTaskExecutor`, which runs every incoming pub/sub message on a brand-new thread. Two events published back-to-back for the same delivery (`TrackingBroadcaster.statusChanged` publishes `STATUS: DELIVERED` immediately followed by `ENDED`, both inside the same `afterCommit` callback) can therefore race each other through the relay and reach STOMP subscribers in the wrong order. This affects every consumer of the shared `platform.realtime` module: live rider tracking (`docs/LIVE_TRACKING.md`) and chat (`docs/CHAT.md`), not just delivery dispatch.
- **How it surfaced:** `DeliveryTrackingIntegrationTests.theDeliveryStepsAndTheEndAreAnnouncedInOrder` failed intermittently in CI (`backend / verify`, run 51332778885, 2026-12-23): the customer socket observed `[ARRIVED_AT_VENDOR, PICKED_UP, EN_ROUTE_TO_CUSTOMER, ARRIVED_AT_CUSTOMER]` then `ENDED`, missing the `DELIVERED` status event — it had been reordered after `ENDED` instead of before it. The same branch's backend job had passed on an earlier run (51330676973) against the same code, confirming a race rather than a deterministic bug.
- **Fix:** `RealtimeRelayConfiguration` now sets `container.setTaskExecutor(new SyncTaskExecutor())`, so relay dispatch to STOMP runs synchronously, in the order Redis delivered the messages, instead of on a new thread per message.
- **Trade-off accepted:** this serializes relay dispatch for every realtime event system-wide (deliveries and chat share one Redis channel) onto a single thread. Acceptable at current scale; revisit under `docs/LOAD_TEST_PLAN.md` if load testing shows relay latency becoming a bottleneck — the fix would then be a small pool of executors keyed by delivery/thread id rather than reverting to unordered dispatch.
- **Files changed:** `backend/src/main/java/com/amansi/platform/realtime/RealtimeRelayConfiguration.java`.
- **Verification:** Not yet independently verified — no Docker/Testcontainers available in this environment to re-run `DeliveryTrackingIntegrationTests` locally. The fix is mechanically sound (Spring's `SyncTaskExecutor` runs the listener on the calling thread, preserving per-channel delivery order) but needs the `backend / verify` CI job to pass, and ideally several repeated CI runs given the bug was timing-dependent, before this is marked Resolved.
- **Second cause, 2026-12-29:** the same test failed again in CI (run 52478162180). The Redis side was in order, but Spring handed the messages to each socket through a pool of threads, which could swap two messages sent back to back. `WebSocketConfiguration` now sets `setPreservePublishOrder(true)`, which keeps the order per connection. Regression test: `DeliveryTrackingIntegrationTests.eventsSentBackToBackArriveInTheOrderTheyWereSent` (500 messages), which fails without the setting and passes with it. Status: fixed in the working tree, waiting for the CI result.
- **Priority:** P2 (correctness bug in shipped, approved functionality — not a release blocker by itself, but should not be left as "usually fine").

## 14. Testing and Verification Results

All commands were run from the repository on 2026-10-24 on the audit machine. Results are reported exactly as observed.

| Command | Working directory | Result |
|---|---|---|
| `pnpm exec vitest run` | `web/admin` | **Passed**: 68 test files, 437 tests. |
| `pnpm exec vitest run` | `web/vendor` | **Passed**: 88 test files, 611 tests. |
| `pnpm run typecheck` (`tsc --noEmit`) | `web/admin` | **Passed**, no output. |
| `flutter analyze` | `apps/user` | **Passed**: "No issues found!" |
| `flutter analyze` | `apps/rider` | **Passed**: "No issues found!" |
| `pnpm audit --prod` | repository root | **46 vulnerabilities**: 8 critical, 15 high, 18 moderate, 5 low (DEP-001, DEP-002). **Re-run 2026-12-22 after the DEP-001/DEP-002 fix: 19 vulnerabilities, 1 critical, 12 high, 3 moderate, 3 low — none against `next` or `shadcn` (DEP-003).** |
| `./mvnw -B verify` (Testcontainers on local Docker) | `backend` | **Passed**: BUILD SUCCESS, 2,374 tests, 0 failures, 0 errors, 0 skipped (log kept outside the repository; the working tree contained uncommitted changes at the time). |

Not run: Flutter unit and widget tests (`flutter test`), `web/vendor` typecheck and lint, `web/amansi` tests, `next build`, ESLint, any load or failure-injection test, any test against Stripe, Cloudinary, Firebase or Orange.

### Coverage assessment against the requested priority list

| Scenario | Existing coverage | Gap |
|---|---|---|
| SQL injection and authorization bypass | Admin permission tests exist per controller (for example `payoutAdministrationNeedsItsPermissionsAndAnAdminToken`); no dynamic SQL is injectable by inspection | No generic test that all admin endpoints reject a role without permission; no test that unknown paths are not public (SEC-003) |
| Cross-vendor and cross-role access | `TenantIsolationIntegrationTests`, `ActorTypeAuthenticationFilterIntegrationTests`, vendor order controller tests | RLS is tested on the probe table and selected modules, not generated across every tenant table |
| Duplicate payment requests and webhooks | **Strong**: `parallelStartsCreateExactlyOnePayment`, `aDuplicateWebhookIsAppliedOnce`, `parallelDuplicateWebhooksCaptureOnce`, refund replay and idempotency-key tests | None significant |
| Concurrent order placement and payment | Cart lock and conversion tests, `PaymentFlowIntegrationTests` | No concurrent double-place from two devices test was located |
| Commission and refund calculations | `OrderPricingTests`, refund suite in `PaymentFlowIntegrationTests` | No property-based rounding test; no partial refund (not implemented) |
| Promotion abuse and subscription entitlement | `PromotionCheckoutIntegrationTests`, `OfferRulesTests`, `PricingEngineTests` | No concurrent coupon-redemption test located |
| Duplicate rider assignment and invalid transitions | `DispatchFlowIntegrationTests` (39 tests with concurrency helper), `DeliveryTaskTests`, `CustomerCancellationVersusPickupIntegrationTests` | None significant |
| Transaction rollback and external failures | `aFailureWhilePlacingTheOrderRollsTheWholeWebhookBack`, provider-outage tests | Cross-pool commit failure not covered (FIN-003) |
| Redis and Kafka failures | `RedisDriverLocationStoreIntegrationTests` | No test for Redis unavailability on login or OTP; Kafka not applicable |
| Event redelivery | `IncompleteEventResubmissionIntegrationTests`, earnings idempotency test | No two-instance job test (ARCH-001) |
| WebSocket access control | `SocketAuthenticationInterceptorTests`, `SocketTicketServiceTests`, `ChatAuthorizationIntegrationTests`, `DeliveryTrackingIntegrationTests` | Strong |
| Migration and tenant isolation | `ModuleSchemaMigrationTests`, `TenantIsolationIntegrationTests` | No upgrade-from-previous-version migration test |

Observation on test quality: test names describe behaviours and failure modes (not just happy paths), which is the project's stated standard. The principal weaknesses are the absence of tests that would detect the fail-open routing default and the lack of tests that start two application instances.

## 15. Missing Controls and Unverified Areas

**Staging and deployment verification record (2026-10-25).** Only evidence that could be checked from the repository or by read-only requests is recorded as verified.

| Item | Status | Evidence |
|---|---|---|
| Backend reachable at `https://api.naddinaexpress.com` | Verified | `GET /actuator/health` returned HTTP 200. This is a health check, not proof of which profile or configuration is running. |
| Admin panel, vendor panel and website respond | Verified | `HEAD` requests to `admin.`, `vendor.` and the apex `naddinaexpress.com` returned HTTP 307 (a redirect, so a server answers). Login and function were not exercised. |
| Whether staging and production are separate deployments | Unverified | One backend address exists in `docs/DEPLOYMENT.md`; the GitHub `staging` and `production` environments were not inspected. |
| Orange SMS sender active, `otp-log` absent | **Unverified, needs the Project Owner** | Backend environment variables are not readable from the repository. Code and tests exist (merged in #20). |
| `AMANSI_REALTIME_ALLOWED_ORIGIN_PATTERNS` set | **Unverified, needs the Project Owner** | Not visible from outside; a browser WebSocket test from each panel would show it. |
| Stripe key mode and webhook endpoint address | Unverified | Secrets and the Stripe dashboard are not inspected. |
| Railway backups, Redis persistence, database TLS | Unverified | No access to the Railway project. |


**Unverified, needs further investigation (listed so nothing is assumed secure):**

1. Cloudinary account settings: access control mode, strict transformations, delivery restrictions (affects SEC-001 and SEC-006 severity).
2. Railway: Redis persistence and authentication, Postgres TLS, backup schedule, network exposure of Postgres/Redis public URLs, HSTS at the edge, replica count, environment-variable values (I did not and should not read secrets).
3. Whether `amansi.realtime.allowed-origin-patterns` is set in staging (WS-001).
4. ~~Next.js advisory reachability (DEP-001)~~ — moot: DEP-001 was fixed by upgrading past the vulnerable range rather than by confirming non-reachability. DEP-003 (the newly surfaced transitive advisories in `firebase`, `zod`, `@hookform/resolvers`) is now the open item in this area.
5. Chat authorization (`ConversationAccessPolicy`, `SupportInboxService`), account deletion and erasure completeness, referral reward abuse, booking capacity races, review moderation, wishlist and footprint: read only by name and by their integration test names, not audited.
6. Customer-side double-submit behaviour in Flutter payment and order screens, Riverpod provider disposal on logout, and stale cross-account cache (the `ref.invalidate` on sign-out path).
7. Modulith event publication table retention and growth.
8. Behaviour of dispatch, expiry and timeout jobs when two replicas run (ARCH-001).
9. iOS: never built (risk 12); nothing about iOS security configuration (ATS, keychain accessibility) was reviewable.
10. Real-device behaviour of payments, push, background location (risks 1, 4, 14, 17).
11. Full OWASP dependency check of the Java dependency tree: no scanner is installed, and I did not guess at CVEs from version numbers. `nimbus-jose-jwt` 9.37.3 and `wiremock-standalone` 3.9.2 are old enough to warrant a scan.
12. Customer token invalidation after account deletion or block mid-session (admin and vendor paths re-check account status on every request; I did not confirm the same for customers and riders).

**Missing controls (confirmed absent):** vendor payout and ledger (FIN-001), dispute handling (FIN-005), admin MFA (SEC-002), OTP device/app attestation (SEC-004 — the per-IP/global/daily-ceiling part was fixed 2026-12-22), security response headers (SEC-008), monitoring and alerting (OPS-001), tested backups (OPS-002), dependency and secret scanning (OPS-003), distributed job locking (ARCH-001), branch protection on `main` (risk 10).

## 16. Prioritized Remediation Roadmap

### Approved remediation sequence (Project Owner, 2026-10-25)

Work proceeds in this order. Each step still follows the normal process: a short spec the Project Owner approves, a branch of about 400 changed lines or less, tests first, evidence recorded here. Nothing starts without that approval, and a step that touches money, authentication or permissions is listed for line-by-line human review.

| Step | Scope | Findings | Needs from the Project Owner before code |
|---|---|---|---|
| 1 | **Done 2026-12-22 for the Next.js/shadcn part.** Patch the dependency vulnerabilities already found: upgrade Next.js in all three web apps, move `shadcn` to dev dependencies, re-run `pnpm audit --prod`, and run a one-off manual scan of the Java tree (no scanner is installed; this is not a CI job) | DEP-001 (Fixed), DEP-002 (Fixed), DEP-003 (new, open), SEC-007 (library part, not yet done) | Approval of the spec only |
| 2 | **Blocked.** Financial ledger design: close the open questions in `docs/FINANCIAL_LEDGER.md` and approve it. This step produces an approved design, not code | FIN-001 | The Project Owner's decisions on `docs/FINANCIAL_LEDGER.md` section 12 and on vendor payout rule Q34. Until both are approved, no ledger implementation starts |
| 3 | **Blocked by step 2.** Rider payouts: payout reference and receipt, approval rule, real payout provider for Mali, append-only earnings | FIN-002, FIN-007 | Step 2 approved; the payout provider; the approval threshold |
| 4 | **Blocked by step 2.** Chargebacks and disputes: record dispute events, notify finance, post to the ledger | FIN-005 | Step 2 approved; who bears a lost dispute |
| 5 | Sensitive document security: authenticated delivery and signed URLs for identity documents, migration of existing assets, magic-byte validation. **5a (driver-side) and 5a-ii (vendor-side) done 2026-12-22; 5b (asset migration) not started.** | SEC-001, SEC-006 | The list of sensitive document types — **received 2026-12-22** |

After step 5, in this order unless the Project Owner changes it: the admin authentication decision (SEC-002, second factor undecided, see that finding); OTP abuse limits (SEC-004, before a funded production SMS account); job coordination (ARCH-001, before a second backend instance); then the P2 and P3 items below.

Separate DevOps phase, planned and approved on its own and not part of these steps: automated CI dependency, secret and static-analysis scanning and branch protection (OPS-003), monitoring and alerting (OPS-001), and backups with a tested restore (OPS-002). The one-off manual audit in step 1 does not replace the CI scanning.

Step 1 is the only step that may start once its spec is approved; steps 2 to 4 are held by the decisions named in the table.

Dependencies that cannot be reordered: step 3 and step 4 need the posting rules from step 2; the ledger build itself (FIN-001 implementation) follows step 2 and is scheduled by the Project Owner as its own spec.

### Tiered roadmap (original audit order)

Ordered by dependency. Items inside a tier can run in parallel unless a dependency is stated. Where this list and the approved sequence above differ, the approved sequence wins.

**P0 — Containment (before any real card or real personal data is accepted)**

1. Keep Stripe in test mode and keep production data out until the P1 items below are done. No code change; a gate.
2. Rotate and verify that no development default survives in staging or production (`ProductionSecretsGuard` already enforces this under `prod`; verify staging runs with `prod`).

**P1 — Required before processing real money or real identity documents**

Order matters:

1. ~~**DEP-001 / DEP-002** — upgrade Next.js to a patched release in all three apps, move `shadcn` to dev dependencies, re-audit.~~ **Fixed 2026-12-22.**
2. **OPS-003** — Dependabot, CodeQL, secret scanning and audit gates in CI, and branch protection on `main`. Moved to the separately approved DevOps phase; see the approved sequence above.
3. **SEC-001** — move sensitive documents to authenticated Cloudinary delivery with signed URLs and migrate existing assets. **Driver-side (5a) done 2026-12-22; vendor-side (5a-ii) and asset migration (5b) remain.**
4. **SEC-002** — enforce `mustChangePassword` server-side; admin second factor is undecided (see the finding). The decision should precede FIN-002 because it protects the payout approval path.
5. **SEC-004** — per-IP, global and spend-ceiling limits on OTP requests (**done 2026-12-22**), plus app attestation (**still open**), before the production Orange account is funded.
6. **FIN-001** — Owner approves `FINANCIAL_LEDGER.md` and the vendor payout rule (open question Q34), then build allocation snapshot, ledger postings, vendor payable and settlement. This is the largest item and gates launch.
7. **FIN-002** — record payout references, add two-person approval, choose a real payout provider for Mali. Depends on item 6 for where payouts are posted and on the Owner's provider choice.
8. **FIN-005** — handle dispute events and define loss ownership. Depends on item 6 for the posting rules.
9. **OPS-001 and OPS-002** — monitoring, alerting, backups and a restore drill. Required before launch regardless of the order above.
10. **ARCH-001** — distributed job locks and a two-instance test, before running more than one backend replica.

**P2 — Important near-term**

- SEC-003 (invert the routing default and add the mapping enumeration test), SEC-006 (magic-byte validation), SEC-007 (shorter access tokens, refresh-reuse detection, library upgrade), SEC-008 (security headers), SEC-009 (Origin checks), FIN-003 (single transaction or outbox for capture), FIN-004 (unique subscription payment reference), FIN-007 (append-only enforcement), OPS-005 (separate the migration credential), WS-001 verification, partial refund decision.

**P3 — Longer-term hardening**

- SEC-005 (enumeration), SEC-010 (backup flag), FIN-006 (audit atomicity), FIN-008 (mismatch handling), BL-001/BL-002 (pin and promotion abuse signals), certificate pinning, Redis `INCR`/`EXPIRE` atomicity (RDS-001), generated RLS test for every tenant table, upgrade-path migration tests, load test execution.

## 17. Production Readiness Assessment

**Decision: NOT READY FOR PRODUCTION.**

Evidence for the decision:

- The platform can accept money (customer to Stripe) correctly and recoverably, and that part is ready by engineering standards. But it cannot yet pay anyone out in an auditable way: vendors have no payout mechanism at all (FIN-001) and riders are paid by an unverifiable manual flag (FIN-002). A marketplace that holds funds without a ledger or settlement cannot be run with real money.
- Identity documents are publicly retrievable by URL (SEC-001). ~~The internet-facing web apps run versions with open critical and high advisories (DEP-001)~~ — **fixed 2026-12-22**; see its entry in section 13.
- There is no way to know when something breaks (OPS-001) or to recover if data is lost (OPS-002), and nothing in CI would catch a vulnerable dependency or a leaked secret (OPS-003).
- Several launch conditions were already recorded by the Project Owner in `docs/RISK_REGISTER.md` (risks 1, 3, 4, 6, 9, 10, 12, 13, 14, 17). My findings agree with that register and add FIN-002, FIN-004, FIN-005, SEC-001, SEC-002, SEC-004, DEP-001 and OPS-005 to it.

**Upgrading the decision.** The status moves to **Conditionally Ready** (for a limited, closed pilot with capped volumes) when: ~~DEP-001,~~ SEC-001 (driver-side done 2026-12-22; vendor-side and asset migration still needed), SEC-004 (rate limits done 2026-12-22; device attestation still needed), OPS-001, OPS-002 and OPS-003 (the last three delivered by the DevOps phase) are done, SEC-002 has been decided and its outcome implemented, and the Owner has explicitly approved a manual, documented settlement process for vendors and riders during the pilot, with daily Stripe reconciliation performed by a named person. It moves to **Ready for Production** when FIN-001, FIN-002 and FIN-005 are implemented and tested, the risk-register items for real-device testing, load testing and the security review by a second person (risk 3) are closed, and a restore drill has passed.

**What was verified and how.** Section 14 lists every command and its result. Code claims in sections 6 to 13 were verified by reading the cited files.
**What was not verified.** Section 15.
**What was assumed.** That the repository state is what runs on Railway; that the Orange, Firebase and Cloudinary integrations behave as their SDK code suggests; that the deployed Railway configuration follows `docs/DEPLOYMENT.md`.

This audit does not replace the independent human security review already listed as risk 3; it is a preparation for it.

---

## 18. Real-time Dispatch, Tracking, Chat and Push Audit (2026-12-23)

Scope: a targeted follow-up audit, requested by the Project Owner on 2026-12-23, of rider dispatch, live tracking, chat, push notifications and the rider offer alert, from the Flutter apps to the backend and the database. Branch: `feat/customer-storefront-visual-redesign`, working tree with uncommitted changes. Read-only: no application code was changed. Findings that the original audit already covers (SEC-001 to SEC-010, ARCH-001, OPS-*) are not repeated here.

### What was verified as working (for balance)

- **Exactly one rider per delivery** is enforced by the database, not only by code: `delivery_offer_one_pending_per_task_idx`, `delivery_task_one_active_per_driver_idx` and `delivery_assignment_one_open_per_task_idx` (`V55__delivery_dispatch.sql`), together with `select ... for update` on the offer and the task in `DispatchService.acceptOffer`.
- **Offer expiry is enforced by the backend.** `DeliveryOffer.requireOpen` compares the server clock with `expiresAt`; an expired offer cannot be accepted whatever the app's timer shows.
- **Events are delivered after commit.** Cross-module listeners are `@ApplicationModuleListener` (after commit, async), stored in the Modulith publication registry and resubmitted by `platform/IncompleteEventResubmissionJob`. Tracking status events use `AfterCommit`.
- **Tracking ordering and duplicates**: the Redis compare-and-set script in `RedisDriverLocationStore` refuses a fix that is not newer than the stored one; `LocationFixPolicy` refuses mocked and clock-skewed fixes. The customer app drops a `POSITION` that is not newer (`live_rider_provider.dart`).
- **Tracking isolation**: every `SUBSCRIBE` to `/topic/tracking.delivery.{id}` is checked against the database (`TrackingSocketAuthorizer`, `TrackingAccessService`, `TrackingVisibility`); tickets are single-use, 30 seconds, scoped to `tracking`.
- **Object-level authorization on dispatch endpoints**: `CustomerDeliveryService.trackingOf` filters by customer, `DriverDeliveryService.ownTask` and `DispatchService.ownOffer` by driver, notifications by recipient.
- **Chat server**: idempotent send on `(conversation_id, sender_role, sender_id, client_message_id)`, gapless `sequence` allocated under a row lock on the conversation (`MessageService.persist`), participant check on every call, paged catch-up after reconnect (`conversation_controller.dart` `_catchUp`).
- Concurrency tests exist for two riders accepting at once (`DispatchFlowIntegrationTests.twoSimultaneousAcceptsOfTheSameOfferHaveExactlyOneWinner`, `aDriverCanNeverHoldTwoDeliveriesEvenWhenTwoOffersAreAcceptedAtOnce`) and for concurrent fixes (`RedisDriverLocationStoreIntegrationTests.concurrentFixesLeaveTheNewestOneWithItsOwnPosition`); all three were executed and passed (see "Tests executed").

### RT-001 — An online rider whose app is in the background or whose screen is locked drops out of dispatch
- **Severity:** High. **Confidence:** High for iOS, Medium for Android (OEM and Doze behaviour not observed on a device).
- **Files:** `apps/rider/lib/features/dispatch/presentation/providers/location_heartbeat.dart` (`_schedule`: the position stream and its foreground service start only when `availability == onDelivery`; idle uses `Timer.periodic` plus a one-shot `currentPosition()`); `apps/rider/lib/core/location/geolocator_location_settings.dart` (the foreground notification config is only applied with a `backgroundNotice`); `backend/.../deliverydispatch/application/DriverPresenceService.java` `closeLapsedSessions`; `DispatchService.nextCandidate` (candidates come only from the Redis geo set, whose entries expire after the 90-second heartbeat timeout).
- **Evidence:** While idle, location is reported by a Dart timer. iOS suspends the app shortly after it leaves the foreground because no continuous location updates are running; Android stops Dart timers under Doze and OEM battery savers. With no fix for 90 seconds the position expires, the rider is no longer a dispatch candidate, and `closeLapsedSessions` closes the online session. The design is documented (`LIVE_TRACKING.md`: foreground service "only while a delivery is active").
- **Impact:** A rider who goes online and puts the phone in a pocket never receives an offer, so the "alert like an incoming call while the app is closed" requirement cannot be met by any notification work alone. Dispatch also fails sooner (at most 3 offers, PRQ confirmed 2026-09-25) because fewer riders are eligible.
- **Remediation (needs a Project Owner decision):** keep a low-rate location session running for the whole online period, not only during a delivery: an Android foreground service of type `location` with a persistent "You are online" notification and a relaxed idle cadence (for example 30 seconds or 50 metres), and iOS continuous updates with `allowBackgroundLocationUpdates` at reduced accuracy while idle. This changes confirmed decisions (`LIVE_TRACKING.md` decision 1 and client behaviour, `PRODUCT_REQUIREMENTS.md` driver location reporting), the rider disclosure text, battery use and the Play Console foreground-service declaration.
- **Regression tests:** rider app: going online starts the background session and going offline stops it; a fake clock proves idle fixes keep flowing while the app is reported paused. Real device: the tracking items of the `ENGINEERING_PROCESS.md` checklist with the screen off for 10 minutes on three Android makes common in Mali and one iPhone (risk 17).
- **Priority:** P1, before any work on the rider alert (RT-002).
- **Status: In progress, 2026-12-23.** Spec approved by the Project Owner (`docs/superpowers/specs/2026-12-23-rider-online-background-location-design.md`). Implemented on branch `feat/rider-online-background-location` (worktree `../amansi-rt001`) and copied on 2026-12-27 into the main working tree, not committed or merged: the background stream runs for the whole online period (idle: high accuracy, 50 m filter, 30 s beat or immediate send after a 50 m move; delivery unchanged); `DriverPresenceService.closeLapsedSessions` is now transactional and publishes `DriverSessionLapsed` only when a session was actually closed; `DRIVER_SET_OFFLINE` notification and push; one-time Android battery advice dialog. Tests executed and passing: `DriverSessionLapsedNotificationIntegrationTests` (3, confirmed failing without the listener), `PushMessageCatalogTests` (40), `ModularityTests` (2), `DriverDaySummaryIntegrationTests` (7), `DispatchFlowIntegrationTests` (39); full `com.amansi.deliverydispatch.**`, `com.amansi.notifications.**` and `ModularityTests` 333/333, BUILD SUCCESS; rider app `flutter analyze` clean and `flutter test` 344/344. Still open: real-device verification (risk 17), which is the only way to close this finding.

### RT-002 — The delivery offer is delivered as an ordinary notification, not as an urgent alert
- **Severity:** High (product-critical). **Confidence:** High.
- **Files:** `backend/.../notifications/infrastructure/FirebasePushSender.java` `toMobile` (every mobile push uses the shared `amansi_alerts` channel, `sound: default`, a `notification` block that the OS renders itself while the app is in the background, no iOS `interruption-level`); `notifications/application/PushMessageCatalog.java` (offer data carries only `type` and `notificationId`, not the offer id or its expiry); `packages/push_messaging/lib/src/local_alert_presenter.dart` (one channel, `Importance.high`); `apps/rider/android/app/src/main/AndroidManifest.xml` (no dedicated offer channel or sound).
- **Evidence:** An offer sounds exactly like a review or an earning notification, plays the default sound once, and opens the home tab on tap.
- **Impact:** Offers are easy to miss; the requirement of a call-like audible alert is not met.
- **Platform constraints (must shape the fix):** Android: a dedicated high-importance channel with its own sound is the supported mechanism; the user can change it. Full-screen intents on Android 14+ (`USE_FULL_SCREEN_INTENT`) are granted by default by Google Play only to calling and alarm apps; other apps must ask the user to allow it in settings, so it can only be an optional extra. iOS: the `time-sensitive` interruption level needs the Time Sensitive Notifications capability and can be turned off by the user; Critical Alerts need a special Apple entitlement intended for health, safety and security use and should not be assumed; VoIP push with CallKit is reserved for real calls and must not be used. No mechanism guarantees a sound in Do Not Disturb or with the volume off. These constraints should be confirmed against the current Google Play and App Store policies when the spec is written.
- **Remediation:** a dedicated `amansi_offers` channel with a distinct offer sound in both apps' manifests and resources; for `NEW_DELIVERY_OFFER` set that channel, the iOS `interruption-level: time-sensitive` and a bundled sound in `aps`, `apns-push-type: alert`, and put `offerId` and `expiresAt` in the data so a tap opens the offer screen directly; derive the push TTL from `expiresAt` (see RT-003). Depends on RT-001.
- **Status: Open, 2026-12-24.** Spec drafted, awaiting approval: `docs/superpowers/specs/2026-12-24-rider-offer-ringing-design.md`. Observed the same day in the backend log: Firebase refuses every iOS push with `THIRD_PARTY_AUTH_ERROR` (invalid APNs credential), so no iPhone receives any push until the key in Firebase is replaced (risk 14).
- **Update, 2026-12-27:** ringing implemented in the working tree after the Project Owner repeated the requirement (`FirebaseMessageFactory.java`, `packages/push_messaging/lib/src/alert_details.dart`, `ring_in_background.dart`; tests `FirebaseMessageFactoryTests`, `ringing_alert_test.dart`, `dispatch_actions_test.dart`, `rider_shell_push_test.dart`). The Project Owner approved the ring sound the same day. Open: real-device checks, the APNs key and the time-sensitive entitlement.
- **Update, 2026-12-27 (second):** the ring now continues until the rider answers or the offer ends (`offer_ringer.dart`, tests in `rider_shell_ringing_test.dart`): it is raised again when the rider returns to the app, stops with the offer even without network, and rings again when an answer never reached the server. Not checked on a real phone.
- **Regression tests:** unit tests on the built `Message` for an offer (channel, sound, interruption level, TTL from `expiresAt`, no customer data); rider app test that tapping an offer push opens the offer screen; real-device checks with the app in foreground, background and terminated, screen locked.
- **Priority:** P1, after RT-001.

### RT-003 — Riders are not told when an offer is gone; the offer push lifetime is a second copy of the offer lifetime
- **Severity:** Medium. **Confidence:** High.
- **Files:** `DispatchService` (`expireOffers`, `withdrawDeliveryOf` and `acceptOffer` → `offers.withdrawOthers` publish no event for the rider who loses the offer); `notifications/application/DriverNotificationRecorder.java` (no listener); `PushMessageCatalog.OFFER_TIME_TO_LIVE_SECONDS = 30` versus `amansi.dispatch.offer-lifetime` in `DispatchConfiguration`.
- **Evidence:** When an offer expires or the order is cancelled during the offer, the lock-screen notification stays until it is tapped. Changing `amansi.dispatch.offer-lifetime` (for example to the 45 seconds now requested) would leave pushes expiring after 30 seconds. `DeliveryOfferMade` already carries `expiresAt`.
- **Update, 2026-12-27:** the push lifetime now comes from the offer. The rider app shows "Oups ! Vous avez manqué une commande." for an unanswered offer (`missed_offer_controller.dart`, tests in `rider_shell_push_test.dart`). The `OfferClosed` message is not built: an order cancelled during an offer lets the phone ring until the offer ends unless the app is open.
- **Remediation:** publish an `OfferClosed` event (expired, withdrawn, order cancelled); the rider gets a data message that removes the offer notification and, where the product wants it, a short visible message such as "Oops ! Vous avez manqué une commande." Compute the push TTL from `expiresAt`. In the current sequential model only one rider holds an offer at a time, so "another rider accepted it" cannot happen (see DISP-003).
- **Priority:** P2 (with RT-002).

### LOC-001 — The customer app showed the saved home address when the phone position was slow or unavailable
- **Severity:** High (wrong restaurants and distances). **Confidence:** High on code.
- **Evidence:** `browsingLocationProvider` treated a failed position the same as a refused permission and used the saved address; the Home header showed that address while the position was still loading.
- **Status: Fixed in the working tree, 2026-12-27.** Failure and refusal are separate (`location_unavailable.dart`, `browsing_source.dart`), network position and a position under 5 minutes old are tried before giving up, then every 15 seconds. Tests: `browsing_location_provider_test.dart`, `geolocator_location_service_test.dart`, `home_screen_test.dart`, `cart_screen_test.dart`. Not checked on a real phone.

### RT-004 — The rider marker moves in straight lines between fixes and does not turn
- **Severity:** Medium (product quality). **Confidence:** High.
- **Files:** `apps/user/lib/features/orders/presentation/map/google_tracking_map.dart` (`SmoothPositionController` glides 4.2 s between consecutive positions; no `rotation`); the route polyline is already fetched from `GET /api/v1/customer/orders/{orderId}/delivery`.
- **Evidence:** At 4-second fixes and urban speeds the marker cuts corners and points the same way at all times.
- **Remediation:** client-only, no new dependency: project each fix onto the route polyline the app already holds, animate along the polyline between the two projected points, rotate the marker by the bearing of the current segment, and fall back to a straight glide when the fix is more than a set distance from the route (rider off route). Server-side map matching (for example the OSRM `match` service, already the routing provider) is a later option if the projection is not good enough.
- **Regression tests:** pure Dart unit tests for projection, path between two projections, off-route fallback and bearing; widget test of the marker path.
- **Status: Fixed in both apps in the working tree, 2026-12-27** (`packages/design_system/lib/src/map/road_position_controller.dart`, `road_path.dart`, `moving_rider_marker.dart`; tests `road_path_test.dart`, `road_position_controller_test.dart`, `moving_rider_marker_test.dart`). The restaurant panel map (`live-rider-map.tsx`) still glides straight. Not checked on a real phone.
- **Priority:** P2.

### DISP-001 — Lock-order inversion between accepting an offer and cancelling the order can deadlock
- **Severity:** Medium. **Confidence:** High on code, not reproduced.
- **Files:** `backend/.../deliverydispatch/application/DispatchService.java`: `acceptOffer` and `declineOffer` lock the offer row (`ownOffer` → `findByIdForUpdate`) and then the task row; `withdrawDeliveryOf` locks the task row and then updates every offer row of the task (`offers.withdrawAll`). `platform/api/GlobalExceptionHandler.java` has no mapping for a deadlock or lock failure.
- **Failure sequence:** a rider accepts while the customer cancels. Each transaction holds one lock and waits for the other; PostgreSQL aborts one with `40P01`. Data stays consistent because the loser rolls back, but the rider or the customer gets a 500, and the cancel may need a retry.
- **Remediation:** lock in one order everywhere: in `acceptOffer` and `declineOffer` read the offer without a lock to find its task, lock the task, then lock the offer and re-check that it belongs to the driver. Add an integration test that runs accept and cancel concurrently many times and expects only `200`/`409` and a consistent final state.
- **Priority:** P2. Small and contained; a good first change once its spec is approved.

### DISP-002 — A retried accept by the winning rider answers "no longer available"
- **Severity:** Low. **Confidence:** High.
- **Files:** `DeliveryOffer.accept` → `requireOpen` throws `OFFER_NO_LONGER_AVAILABLE` for an offer already `ACCEPTED`; `apps/rider/.../dispatch_actions.dart` invalidates the offer on error but not the current delivery.
- **Failure sequence:** the accept succeeds, the response is lost on a weak network, the app retries and receives `409`, and the rider briefly sees the offer as missed until the delivery refresh picks up the assignment.
- **Remediation:** when the offer is already `ACCEPTED` by the same driver, return the existing delivery (idempotent accept); in the app, refresh the current delivery on a `409` too.
- **Status: resolved in the working tree on 2026-12-31, not released.** A repeated accept, step or completion returns the delivery (`DispatchService.acceptOffer`, `DriverDeliveryService`, `ArrivalProofService`). The rider app reloads the delivery after any failed accept, and keeps it on screen when the answer to a completion was lost; before, it announced the delivery as cancelled. Evidence: new tests in `DispatchFlowIntegrationTests`, `ArrivalGeofenceIntegrationTests`, `dispatch_actions_test.dart` and `current_delivery_controller_test.dart`, which failed before the change.
- **Priority:** P3.

### DISP-003 — The requested dispatch model differs from the confirmed one (decision needed, not a defect)
- **Informational.** Confirmed decisions (`PRODUCT_REQUIREMENTS.md`, dispatch offer model, 2026-09-25, and question 22): one rider at a time, nearest first, 30 seconds per offer, at most 3 offers, then `DISPATCH_FAILED` and an admin alert. The 2026-12-23 brief asks for 45 seconds, an offer to several eligible riders at once, first accept wins and a "missed" notification for the others. The database constraints above already guarantee one winner if offers become parallel, but `delivery_offer_one_pending_per_task_idx` (one pending offer per task) would have to change, along with the offer count rule and candidate selection. The offer lifetime alone is a configuration value (`amansi.dispatch.offer-lifetime`).

### DISP-004 — The rider's countdown uses the phone clock
- **Severity:** Low. **Files:** `apps/rider/.../offer_countdown_header.dart:28`, `offer_dto.dart` `remainingAt`. A phone clock off by several seconds shows the wrong time left; the backend still decides. **Remediation:** send the seconds remaining (or the server time) with the offer and count down from the moment it was received. **Priority:** P3.

### RT-005 — Per-fix and per-scan costs grow linearly with online riders
- **Severity:** Low today, Medium at scale. **Confidence:** High on code, not measured.
- **Files:** `DriverPresenceService.reportLocation` (one `findInProgressByDriver` database query for every accepted fix); `DriverPresenceService.closeLapsedSessions` (every 5 seconds, all open sessions are loaded and one Redis `GET` is made per driver).
- **Impact:** about one query per rider on delivery every 4 seconds, plus a full scan of open sessions every 5 seconds. Fine for hundreds of riders; to be checked with `docs/LOAD_TEST_PLAN.md` before thousands.
- **Remediation (only after measurement):** keep the active delivery id next to the position in Redis, and use a pipelined or `MGET` check in the session sweep.
- **Priority:** P3, tied to risk 13.

### NOTIF-001 — Push failures are dropped: no retry, no delivery record, shared unbounded executor
- **Severity:** Medium. **Confidence:** High.
- **Files:** `notifications/application/PushDispatcher.java` (a `FAILED` outcome is only logged); `FirebasePushSender.send` (transient errors such as `UNAVAILABLE`, `INTERNAL` and `QUOTA_EXCEEDED` become `FAILED`); `NotificationPublisher.publish` (the push runs synchronously in `afterCommit` of the listener transaction, on the async executor shared by the 63 `@ApplicationModuleListener` methods; no dedicated executor is configured in `application*.yml`).
- **Impact:** a transient Firebase error loses the push (the stored notification remains); there is no way to know whether an offer push was delivered; a burst of notifications queues behind slow network calls and delays offers. A resubmitted event can record and push the same notification twice, because each listener run creates a new notification id (relates to ARCH-001).
- **Remediation:** a bounded retry with backoff for transient codes, capped by the offer's `expiresAt` for offers; record the outcome per notification and device; a dedicated, bounded executor for push; an idempotency key on notifications derived from the source event.
- **Priority:** P2.

### CHAT-001 — Unsent chat messages live only in memory
- **Severity:** Low. **Confidence:** High.
- **Files:** `packages/chat/lib/src/state/conversation_controller.dart` (`_pending`, `_append`, `retry`).
- **Evidence:** a message typed while offline is shown as pending, then failed, and needs a manual retry; if the app is killed it is gone. Sent messages are never lost (server-side persistence and catch-up are sound).
- **Remediation:** persist pending messages per account with their `clientMessageId` and resend them automatically on reconnect (the server is already idempotent); clear them on sign-out.
- **Priority:** P3.

### BOOK-001 — An accepted booking only blocks its first hour

- **Severity:** Medium. **Status:** resolved on 2026-12-31 and merged (PR 56 and 57), not released. Evidence: four integration tests failed on the old code and pass now (`theSeatsOfAVisitStayTakenUntilItEnds`, `acceptingIsRefusedWhenAnEarlierVisitStillHoldsTheSeats`, `twoAcceptancesForOverlappingVisitsAtTheSameMomentOnlyOneWins`, `aVisitTakesItsSeatsFromEveryStartItOverlaps`), plus `SeatOccupancyTests`. Whole server suite on the final code: 2832 tests, 0 failures, 0 skipped.
- **Evidence (before the fix):** `BookingCapacityReaderImpl.acceptedGuestsBySlot` counted the guests of the slot in which a booking starts, and `BookingSlot` lasted one hour. Nothing stored how long a table is kept, and accepting locked one hour only.
- **Impact:** a restaurant that is full from 19:00 is offered as free at 20:00, so two groups can be promised the same seats.
- **Fix:** `duration_minutes` on the booking (V107), `SeatOccupancy` counts the guests present at the same moment, and accepting locks the location.
- **Left open:** bookings accepted before the release for overlapping times stay accepted, so a restaurant may already be overbooked.

### BOOK-002 — A deleted customer account made the restaurant's bookings unreadable

- **Severity:** Medium. **Status:** resolved on 2026-12-31 and merged (PR 56 and 57), not released. Evidence: `theHistoryStaysReadableAfterACustomerDeletesTheirAccount` fails on the old code ("phone number must be in E.164 format") and passes now.
- **Evidence (before the fix):** `JdbcBookingCustomerDataEraser` emptied `contact_phone`, and `BookingRepositoryImpl` refuses to read an empty number, so every page of the restaurant's list holding that booking failed.
- **Fix:** the erased number is `PhoneNumber.erasedFor`, as in the other modules. V110 repairs rows already emptied.

### BOOK-003 — A restaurant that entered its tables was shown as not taking bookings

- **Severity:** High for the feature (no customer could book), no data or money at risk. **Status:** resolved in the working tree on 2026-12-31, not released. Reported by the Project Owner on a real phone.
- **Evidence (before the fix):** `StorefrontLocationQueryService.viewOf` answered `acceptsBookings` from the old number of guests only, while booking itself used the tables and the booking switch. `aRestaurantThatEnteredItsTablesTakesBookingsWithoutANumberOfGuests` and `aRestaurantWhoseTablesAreAllSwitchedOffTakesNoBookings` failed on the old code.
- **Fix:** both now use `BookableLocation.takesBookings`, loaded for a whole page in three queries (`BookableLocations`). The second copy of the rule in `Location` is removed.
- **Verified:** full server suite on 2026-12-31, 3,128 tests, 0 failures. Not tried on a phone: the server has to be deployed first.

### Booking chat and table numbers (2027-01-01, in the working tree, not released)

Access that became wider, approved for release by the Project Owner on 2027-01-01. No finding was opened.

- The permanent customer and restaurant thread can also be written in while the customer has an open booking there (`BookingChatQuery`, `POST /chat/conversations/bookings`). The server checks that the caller is the customer or the restaurant of that booking; a stranger gets `404`.
- A customer reads the table numbers of their own accepted booking only.
- V119 grants the read-only right on `vendormanagement.dining_table` to `amansi_admin`, the connection used for reads that are not tied to one restaurant. Only table numbers of the given ids are read (`JdbcDiningTableNumberReader`).
- Evidence: `ChatBookingIntegrationTests`, `BookingTablesIntegrationTests`.

### Orders and cash at the table (2027-01-01, in the working tree, not released)

Rules approved by the Project Owner on 2027-01-01. No finding was opened. Payment, cash permission and deletion rules approved for release by the Project Owner on 2027-01-01.

- **Payment:** `OrderPaymentQuery`, `OrderPaymentService` and `OrderSystemRepositoryImpl` now serve both kinds of order. The signed webhook, the 15-minute limit and the refund are reused. The server computes the total and refuses a different one.
- **Permission:** `CASH_COLLECT` is new. Staff get it only through the owner's switch, resolved by `VendorTenantContextFilter` on each request (`CashPolicyService`).
- **Deletion:** an account with an open table, or a restaurant with one, cannot be deleted until the table is freed.
- **Isolation:** visits and cash rows carry `business_id` under row-level security; another restaurant sees nothing.
- Evidence: `TableOrderingIntegrationTests`, `TableMoneyIntegrationTests`, `TableCashIntegrationTests`, `TableEffectsIntegrationTests`.
- **Verified on 2027-01-01:** full server suite 3,165 tests, 0 failures; customer app 1,105, restaurant app 585, rider app 427, admin panel 472 and restaurant panel 678 tests passed; both panels build; `flutter analyze` without issues.
- Limits: cash is declared by the restaurant and cannot be checked (`docs/RISK_REGISTER.md`, 37). Not tried on real phones or with real payments.

### Paying at the end of a table visit (2027-01-02, in the working tree, not released)

Rules approved by the Project Owner on 2027-01-02. No finding was opened. Payment files approved for release by the Project Owner on 2027-01-02.

- **Never paid twice:** one open payment per visit (partial unique index, V122), the visit is locked when a payment starts or cash is recorded, recording cash first cancels the payment at the provider (`CashDeskService`, `TablePaymentStopperImpl`), and a late success is refunded in full (`PaymentSystemRepositoryImpl`, `PaymentReconciler`).
- **Amount:** computed by the server; a different total sent by the app is refused (`TOTAL_CHANGED`).
- **Isolation:** the customer reaches only their own visit; another restaurant sees nothing.
- **Clearing notifications:** `DELETE` on the restaurant and rider notification lists removes only the caller's own; the restaurant's list is shared by its team.
- Evidence: `TableBillPaymentIntegrationTests`, `TableMoneyIntegrationTests`, `VendorNotificationIntegrationTests`, `DriverNotificationsIntegrationTests`.
- **Verified on 2027-01-02:** full server suite 3,188 tests (one new test failed on its own test data, was corrected, and its class then passed 16 of 16); customer app 1,120, restaurant app 598, rider app 428 and restaurant panel 680 tests passed; all packages passed; `flutter analyze` without issues.
- **"Commander à table" on by default** (Project Owner, 2027-01-02): an address with a table in use that never touched the switch now takes orders, existing restaurants included; a saved "off" is kept (`TableServiceRepositoryImpl`, `TableOrderingSettingsService`). Evidence: `TableOrderingIntegrationTests`.
- Limits: not tried on real phones or with a real payment provider; the tests use a fake provider.

### Friends at a table, calling the waiter, reviews after a visit (2027-01-02, in the working tree, not released)

Rules approved by the Project Owner on 2027-01-02. No finding was opened. The payment, permission and deletion files below were approved for release by the Project Owner on 2027-01-02.

- **Payment:** a payment covers the payer's own orders or everything due; one open payment per visit, enforced by the database (V122), and only unpaid orders enter it. The server computes both amounts. Files: `TableBillPaymentService`, `TableBillPaymentTransactions`, `TableBill`, `TableBillPaymentRepositoryImpl`, `CashDeskService`, `TableCashService`, `TableVisitRepositoryImpl`.
- **Permission:** a customer reaches a visit only as a person of it; someone refused, or gone without ordering, reads nothing of it. Accepting, removing and answering a call need `ORDER_UPDATE`. Phone numbers are never sent to friends. Files: `TableJoinService`, `TableJoinTransactions`, `VendorTableCompanyService`, `TableCompanyController`, `VendorTableCompanyController`.
- **Deletion:** refused while the person is at an open table; afterwards their name leaves the visit and the visits to review. Files: `JdbcOrderCustomerActivityReader`, `JdbcReviewCustomerDataEraser`.
- **Isolation:** the new tables carry `business_id` under row-level security.
- **Abuse:** requests close after 5 minutes and stop after two refusals, calls need a first order and wait 2 minutes after an answer.
- **Verified on 2027-01-02:** full server suite 3,234 tests, 0 failures; customer app 1,151, restaurant app 610, rider app 428, admin panel 473 and restaurant panel 683 tests passed; all shared packages passed; both panels build; `flutter analyze` without issues. Evidence includes `VisitReviewIntegrationTests`, `TableBillPaymentIntegrationTests`, `table_friends_test.dart`, `booked_arrival_test.dart` and `table_company_test.dart`.
- Limits: not tried on real phones or with a real payment provider; the tests use a fake provider. `VisitReviewRequestJob` was not tested with two instances running.

### Table alerts, parties, loyalty card, regular customers and figures (2027-01-02, in the working tree, not released)

Rules approved by the Project Owner on 2027-01-02 (G1 to G8). No finding was opened. The payment, permission and deletion files below were approved for release by the Project Owner on 2027-01-02.

- **Payment:** a loyalty gift is a discount line priced by the one pricing engine, paid by the restaurant, never with a coupon, within the 70% limit, commission on the price before discount. A gift is locked when used, so two orders cannot use it. Files: the pricing engine and its services in `promotions`, `OrderService`, `OrderSystemRepositoryImpl`, `RefundedStampListener`, `V127`. Extras and the price of a party are information only and enter no account.
- **Permission:** `CUSTOMER_READ` for owners and managers. First name, photo and figures of one restaurant; never phone, address or last name. Files: `VendorPermission`, `CustomerProfileService.facesOf`, module `regulars`, and `ActorTypeAuthenticationFilter`, which lets anyone read the booking terms of a public address (extras and group limits) without an account, like its menu and booking times.
- **Deletion:** an open party blocks it like an open booking. Alerts, cards, stamps and gifts are deleted, the phone and message of a party are erased, and the person leaves every restaurant's list at once. Files: `JdbcBookingCustomerDataEraser`, `JdbcBookingCustomerActivityReader`, `JdbcBookingBusinessActivityReader`, `LoyaltyErasureListener`, `JdbcOrderCustomerDataEraser`, `V128`.
- **Isolation:** the new tenant tables carry `business_id` under forced row-level security.
- **Deployment order:** the restaurant app's sales page needs the new server answer, so the server is deployed before the apps.
- **Verified on 2027-01-02:** full server suite 3,306 tests; one, `LiveKitVoiceRoomsTests.aRoomIsCreatedForTwoPeople`, timed out on the overloaded machine and passed when run again alone. Customer app 1,188, restaurant app 639, rider app 428 and restaurant panel 689 tests passed. Admin panel 473: one test failed in the first, overloaded run and the whole suite passed in the second. All shared packages passed, both panels build, `flutter analyze` without issues.
- Limits: not tried on real phones or with a real payment provider. The follow-up jobs were not tested with two instances running. The web panel shows extras, the sales split and the party notifications, but parties, the card and the customer list exist only in the restaurant app.

### CHAT-002 — Unread numbers stayed after the messages were read
- **Severity:** Low. **Confidence:** High (reproduced by tests).
- **Files:** `packages/chat/lib/src/state/chat_unread_controller.dart`, `chat_list_controller.dart`, `conversation_controller.dart`.
- **Evidence:** A push reloads the unread counter. Its `_disposed` flag stayed set after the reload, so every later refresh was ignored until the app restarted. A chat list being loaded while a chat was read also brought the old number back. Affects the three apps.
- **Status: resolved in the working tree on 2026-12-31, not released.** Evidence: three new tests in `chat_unread_controller_test.dart` and `chat_list_controller_test.dart`, failing before the fix and passing after; `flutter test` in `packages/chat`, 149 passed.
- **Priority:** P3.

### Not covered by this pass

The Next.js panels beyond what section 11 already records; a full IDOR sweep of vendor and admin endpoints (section 6 covers authorization); Flutter rebuild performance and memory; WebSocket behaviour with thousands of connections; notification behaviour on real devices (risk 14); background location on real devices (risk 17).

### Tests executed (2026-12-23)

| Command | Result |
|---|---|
| `cd backend && ./mvnw -o -q -Dtest='com.amansi.deliverydispatch.domain.**,com.amansi.chat.domain.**' -Dsurefire.failIfNoSpecifiedTests=false test` | 89 tests, 0 failures, 0 errors (surefire reports) |
| `cd apps/rider && flutter test test/features/dispatch` | 119 passed |
| `cd packages/chat && flutter test` | 103 passed |
| `cd apps/user && flutter test test/features/orders` | 130 passed |
| `cd backend && ./mvnw -o -Dtest='com.amansi.deliverydispatch.**,com.amansi.chat.**,com.amansi.notifications.**,com.amansi.platform.**' -Dsurefire.failIfNoSpecifiedTests=false test` (run later the same day, once Docker was available) | 547 tests, 0 failures, 0 errors, 0 skipped, BUILD SUCCESS; includes `twoSimultaneousAcceptsOfTheSameOfferHaveExactlyOneWinner`, `aDriverCanNeverHoldTwoDeliveriesEvenWhenTwoOffersAreAcceptedAtOnce` and `concurrentFixesLeaveTheNewestOneWithItsOwnPosition` |

Not executed: the backend suites of the other modules, and anything on a real device. No test covers DISP-001 (accept racing a cancel). All runs used the working tree with its uncommitted changes.

### Proposed order (for the Project Owner to place against section 16)

1. Decide RT-001 (background session while online) and DISP-003 (dispatch model, offer lifetime). Both change confirmed decisions.
2. DISP-001 (lock order): small backend change, no product decision. DISP-002 (idempotent accept) is done, 2026-12-31.
3. RT-002 and RT-003 (urgent offer alert, offer closed signal), after RT-001.
4. NOTIF-001 (push retry and delivery record).
5. RT-004 (road-following marker).
6. CHAT-001, DISP-004, RT-005.

### Voice messages and order alerts (2026-12-27)

Spec: `docs/superpowers/specs/2026-12-27-order-alerts-and-voice-messages-design.md`. New surface: audio uploads in chat (`ChatVoiceService.java`, `V90__chat_voice_messages.sql`), the French new-order announcement in `web/vendor`, the arrival alert in `apps/user`.

- **Controls:** participant check and 10 uploads per minute shared with images (`ChatUploadGate.java`), 5 MB, type checked against the file's bytes, single-use `voiceId` bound to conversation and uploader, files erased with the account. Tests: `ChatVoiceIntegrationTests`, `CustomerAccountErasureIntegrationTests`.
- **Residual risk:** like chat images, a voice file is served from a public address that cannot be guessed but does not expire. Anyone given the address can listen.
- **Residual risk:** the duration is declared by the sender's app; it is only displayed.
- **Limits:** a browser stays silent until the person has clicked once in the page, and the French voice depends on the voices installed. Speech on an iPad is not verified.
- **Found in review and fixed before delivery:** a change to the delivery milestone event that did not compile (hidden by stale compiled files), a ring that could outlast its offer without network, a double tap that sent a recording twice, a stuck browser voice that silenced later announcements.

### Customer and rider phone numbers (2026-12-28)

| ID | Severity | Defect | Planned fix | Status |
|---|---|---|---|---|
| PRIV-101 | Medium | The assigned rider receives the recipient's full phone number (`DropoffResponse.recipientPhone`) and the customer receives the rider's (`DriverSummaryResponse.phoneNumber`); both apps open the phone dialer or SMS with it | Masked numbers and in-app calls: `docs/superpowers/specs/2026-12-28-in-app-voice-calls-design.md` | **Open**: built 2026-12-28 behind `AMANSI_HIDE_PHONE_NUMBERS`, off by default. Closed only when it is on in production |

Found by reading the code, not by a test. An offer that is not accepted yet does not carry the number (`DropoffResponse.coarseFrom`).

### Voice calls, part 1: backend rules (2026-12-28)

The `calls` module exists and is switched off (`amansi.calls.enabled=false`). PRIV-101 stays open. Checks run: the full backend test suite in three parallel groups, 2499 passed, 0 failed; `./mvnw verify -DskipTests` succeeded. Not verified: sound, ringing and phones (later parts).

Known limits: a call started in the same milliseconds as the delivery can ring for up to 45 seconds, but it can never be answered. After the first stored call, the backend must not be rolled back to a version that does not know `CALL` messages.

### Voice calls, part 2: LiveKit rooms (2026-12-28)

Rooms, join keys, signed LiveKit events and closing on time exist and are switched off. PRIV-101 stays open. Checks run: all 2555 backend tests passed in groups (767, 935 and 853); the group of 853 was run again after one new test failed because its own 0.3 second time limit was too short on a busy machine, and only that test was changed. `./mvnw verify -DskipTests` succeeded. An independent review found no critical problem; its important finding and three smaller ones are fixed (`CallRoomJobTests`, `VoiceCallTests`, `CallJoinIntegrationTests`). Not verified: the real LiveKit service, its webhook, sound and phones.

Known limits: the 180 seconds start when the second person reaches the room, a moment before sound; a lost "left" event leaves a silent call open until the limit; if LiveKit is down, an account deletion can forget a room that still has to be closed; a call hung up in its first 20 seconds after a lost event is shown as failed. If the webhook address is wrong in LiveKit, every call shows "connecting" for 20 seconds, so its delivery must be checked in the real trial.

### Voice calls, part 3: ringing (2026-12-28)

The backend can ring the other phone (Firebase for Android, Apple VoIP push for iPhone), stop the ringing and send live call updates. Still switched off. PRIV-101 stays open. An independent review found no critical problem. Its four important findings are fixed: a slow Redis delayed the end of other calls, call events were stored and could be repeated later, a phone whose sign-in was replaced kept ringing, and Firebase had no time limit. Three smaller ones are fixed too. With the old faults put back, 13 tests fail (`CallAnnouncerTests`, `CallRingingIntegrationTests`, `CallPushServiceTests`, `ApplePushClientTests`, `PushConfigurationTests`, `CallDeviceEndpointsIntegrationTests`, `RedisTimeoutTests`). Checks run on the final code: all 2611 backend tests passed in three groups (877, 799 and 935); `./mvnw verify -DskipTests` succeeded.

Changed for the whole backend: a Redis command now fails after 3 seconds (before: 60), and a Firebase connection or read after 5 seconds (before: no limit).

Not verified: a real push to Apple or Firebase, and phones. Known limits: two accounts that register the same phone token at the same instant can give one of them a `409`; Android counts as able to ring even when Firebase is not configured on the server; a sign-out without internet does not reach the backend, so the app must cancel its own registration (part 4).

### Voice calls, part 4: the apps (2026-12-28)

Call button, call history, call screens and native ringing exist in the customer and rider apps (`packages/calls`). Still switched off by the backend. PRIV-101 stays open: the phone and SMS buttons are removed in the last part.

An independent review found one critical and five important problems, all changed: the iPhone sound system was used before it existed, so every iPhone call would have failed; a mute pressed while connecting was lost; two people calling at once lost the call; the microphone question could come too late on a locked phone; one failed request at start left a phone without calls; a call taken up after a restart had no sound on iPhone. Regression tests failed first and pass now (`room_call_audio_test.dart`, `call_controller_test.dart`, `call_scope_test.dart`, `call_registration_test.dart`, `call_permission_prompt_test.dart`). The first one is only proven for the order of the steps; the real iPhone sound needs a phone.

Changed outside calls, for human review:
- **Login storage on iPhone** (`packages/network/lib/src/auth_token_store.dart`, both apps): tokens are readable after the first unlock since a restart instead of only while unlocked, so a call can be answered on a locked phone. An older login is moved once; signing out deletes both kinds (`auth_token_store_test.dart`).
- **iPhone start** (`AppDelegate.swift`, `SceneDelegate.swift`): the Flutter engine starts at launch, also without a window. Maps, payment return links and social sign-in must be tried again on an iPhone.
- **Permissions:** background modes `voip` and `audio` on iPhone; phone-call and microphone services and full-screen calls on Android.

Checks run: `flutter test` in `packages/calls` 68, `packages/chat` 129, `packages/push_messaging` 28, `packages/realtime` 13, `packages/design_system` 321, `apps/user` 1027, `apps/rider` 386, all passed; analyzers clean in `calls`, `design_system` and both apps; the Swift code type-checks; the Android manifests merge with the call library. Not verified: an app build, real phones, real sound, real pushes, GitHub CI.

Known limits: with the Android app closed, a push that arrives late can ring up to 45 s; a login that expires during a call leaves the other person waiting up to 20 s (45 s while ringing); Bluetooth headsets on Android 12 and later may not be used; the login storage change is written in both apps because they share no storage package; CI does not run the tests of `calls` and `realtime`.

### Voice calls, part 5: hidden numbers (2026-12-28)

With `AMANSI_HIDE_PHONE_NUMBERS=true` the rider and the customer no longer receive each other's number (PRIV-101). `HiddenPhoneNumbersIntegrationTests` checks every step of a delivery, the history, the tracking and the admin answer; it failed while hiding was deliberately disabled. The admin panel has its own response type (`AdminDropoffResponse`). The apps call inside Naddina from the order screens; the SMS code is removed; a hidden number is never handed to the phone dialer (`order_call_test.dart`).

Known limits: numbers stay visible until the switch is on; numbers already stored on a phone or typed into a chat or a delivery note are not hidden; a person with notifications off can neither be called nor call in the app, so once numbers are hidden that person can only write; the call rings the account that ordered, not another recipient.

An independent review found no path that leaks or dials a hidden number. Its three important findings are fixed with tests that failed first: a slow network could keep the call screen open without end (now 10 seconds, then the ordinary call is offered), an unreadable server answer did the same (now closed and reported), and a person who refused the microphone was not offered an ordinary call.

Open minors: support is offered after an unanswered or failed call, not when the call cannot start; with the person's own notifications off and numbers hidden, the message does not say why; nothing warns at startup when numbers are hidden while calls are off; a foreign number shows one digit of its country code; no test pins the default of the switch, nor the call choice on the rider's navigation screen.

Checks run on 2026-12-28: `packages/calls` 85, `apps/user` 1,027, `apps/rider` 390, `design_system` 321, `chat` 129, `push_messaging` 28, `realtime` 13, analyzers clean; backend 2,617 (`./mvnw test`, all passed). Not verified: app builds, real phones, GitHub CI.

### Rider position and call button (2026-12-28)

| ID | Severity | Defect | Fix | Regression test |
|---|---|---|---|---|
| RT-006 | High | The rider's position could stay on the idle settings (a fix every 30 s or 50 m) during a delivery, or run without the Android background service. The location plugin keeps one stream for the whole app and ignores the settings of every later request; the rider's map held that stream open | One owner of the phone's stream, where background tracking always decides the settings and the maps only listen (`shared_position_stream.dart`) | `shared_position_stream_test.dart` |
| CALL-101 | Medium | With calls switched off, or not yet known to be on, the call button opened the phone dialer without asking | The app asks the server again when the button is pressed, and the phone opens only after the person confirms (`order_call.dart`) | `order_call_test.dart`, `active_delivery_screen_test.dart`, `order_tracking_screen_test.dart` |

Checks run: `flutter test` in `packages/calls`, `apps/rider` (396) and `apps/user` (1,027), all passed; analyzers clean. Not verified: real phones, a real call, the production switches. Calls in the app still need `AMANSI_CALLS_ENABLED=true` on the backend.

### Calls, map movement, address search and notifications (2026-12-28, second pass)

| ID | Severity | Defect | Fix | Regression test |
|---|---|---|---|---|
| CALL-102 | High | A person could stay unreachable (`CALL_NOT_SUPPORTED`): the phone was registered once and not again after a new sign-in or a refused registration, and the server log did not say why | The app registers the phone again each time it is opened (`call_registration.dart`); the server logs the reason, without the token (`CallPushService`) | `call_registration_test.dart`, `CallPushServiceTests` |
| CALL-103 | High | The caller heard nothing while the other phone rang, and Android depended on the phone's own default ringtone | A ringback tone for the caller (`device_call_tone.dart`, `RingbackTone.swift`) and a bundled ringtone (`res/raw/call_ring.wav`) | `call_controller_test.dart` (ringback only) |
| CALL-104 | High | An answered call could wait up to 20 seconds to be marked connected when the LiveKit webhook did not arrive | Connecting calls are checked with LiveKit every second (`JdbcCallRepository.idsToCheck`), and the app reads the call every second while connecting | `JdbcCallRepositoryIntegrationTests`, `CallRoomJobTests`, `CallTimeoutSchedulingTests` |
| RT-007 | Medium | The rider icon shook, jumped and flipped, and followed a straight line when no road was known | Small position noise is ignored, a refreshed road no longer moves the icon, the road ends on the exact pin, and the camera moves only when needed (`road_position_controller.dart`, `rider_camera.dart`) | `road_position_controller_test.dart`, `moving_rider_marker_test.dart`, `rider_camera_test.dart` |
| ADDR-101 | High | An app built without `PLACES_API_KEY` shipped with a dead address search | Release builds stop without the key (`apps/user/tool/require_places_key.sh`, called by Gradle and Xcode), and so does the release workflow | None automated; the script and both release builds were run by hand with and without the key |
| ADDR-102 | Medium | **Open.** The Places key answers requests that carry no app identity, so a copied key could be used at our cost | Restrict the key in Google Cloud, or move the search behind the backend | None |

After a delivery the server ends a live call and refuses new calls and messages (`CallEndingIntegrationTests`, `CallAuthorizationIntegrationTests`, `ChatLifecycleIntegrationTests`) and stops tracking (`DeliveryTrackingIntegrationTests`). No defect was found there.

"Clear all" in the customer notifications hides them (`cleared_at`, migration V96). The application role keeps no right to delete rows of that table, and deleting the account still erases them.

Not verified: real phones, a real call, the sound of the tones, and the production settings (Apple push keys, LiveKit webhook, road provider).

### Calls, icon number, Android navigation bar and three screens (2026-12-29)

| ID | Severity | Defect | Fix | Regression test |
|---|---|---|---|---|
| MAP-101 | High | **Open.** The map is blank in the Android customer app: Google refuses the Android maps key for `com.amansi.user` and accepts it for `com.amansi.rider`, with the same signing certificate | Add `com.amansi.user` with its SHA-1 to the key in Google Cloud (Project Owner) | None: a setting outside the code |
| CALL-105 | High | **Open.** iPhones receive no calls. The code path and the push key in the local configuration are accepted by Apple; the likely cause is that production has no Apple push settings, which was not verified | Set `AMANSI_APNS_KEY`, `AMANSI_APNS_KEY_ID` and `AMANSI_APNS_TEAM_ID` on production (Project Owner). The backend now warns at startup when they are missing (`ApplePushConfiguration`) | None for the setting |
| CALL-106 | Medium | An answered call took long to connect: the caller began to join only after the answer | The caller waits in the room with a closed microphone while it rings (`CallRoomService`, `room_call_audio.dart`). Only the caller gets a key before the answer, and the room is closed after every call | `CallJoinIntegrationTests`, `VoiceCallTests`, `CallPresenceIntegrationTests`, `room_call_audio_test.dart`, `call_controller_test.dart` |
| CALL-107 | Medium | A missed call left no alert, and only some unanswered calls could be called back | `MISSED_CALL` push, and every unanswered call in the conversation can be tapped | `ConversationCallLogIntegrationTests`, `chat_call_test.dart`, `app_shell_test.dart`, `rider_shell_push_test.dart` |
| NOTIF-101 | Low | The iPhone app icon showed no unread number | The push and the app set it (`UnreadCounter`, `UnreadOnAppIcon`) | `PushDispatcherTests`, `FirebaseMessageFactoryTests`, `unread_on_app_icon_test.dart` |
| FLT-009 | Medium | On Android the system navigation bar covered buttons at the bottom of some screens | One inset around every screen of both apps (`amansi_system_bar_inset.dart`) | `amansi_system_bar_inset_test.dart` |

The address form is shorter, the add button of a product stays in view, and Explore shows a ranking and a photo wall made only from the restaurants the backend returns.

Accepted effect: the caller now also uses LiveKit minutes while the phone rings, at most 45 seconds per call.

Not verified: app builds, real phones, a real call, the time a call takes to connect, and the production settings.

### Scheduled jobs share one thread (2026-12-28)

| ID | Severity | Defect | Planned fix | Status |
|---|---|---|---|---|
| ARCH-101 | Medium | Every `@Scheduled` job runs on one thread, because the two real-time schedulers stop Spring Boot from creating its own pool. `PaymentReconcilerJob` calls Stripe on that thread without a timeout of ours, so a slow Stripe answer delays offer expiry, order timeouts and event resubmission | A separate pool for the jobs, and a Stripe timeout | **Open** for the existing jobs. The voice call job has its own scheduler (`CallSchedulingConfiguration`, test `CallTimeoutSchedulingTests`) |

Found by an independent review of the voice call code, by reading the code and the Spring sources.

### Sign-in, delivery area and messages (2026-12-28)

| ID | Severity | Defect | Fix | Regression test |
|---|---|---|---|---|
| AUTH-101 | High | Apple sign-in could not work: the app lacked the entitlement and the production backend has no Apple client ID (`POST /api/v1/customer/auth/apple` answers 500, checked 2026-12-28) | Entitlement added. **Open:** `AMANSI_APPLE_CLIENT_ID` and the App ID capability, both set by the Project Owner | None: needs a real device |
| AUTH-102 | Medium | A plain release build had no Google Web client ID, and every Google or Apple failure showed the same message | Default client ID (`env_config.dart`), one message per cause (`auth_notifier.dart`). **Open:** the Android OAuth client for the signing certificate | `social_sign_in_flow_test.dart` |
| AUTH-103 | Medium | A Google or Apple customer whose phone already had an account got a conflict error and could not sign in | The identity joins the existing account (`CustomerAuthenticationService.joinExistingAccount`) | `CustomerAuthenticationServiceIntegrationTests` |
| ORD-101 | High | Listed restaurants refused orders beyond their own 3 or 4 km radius | The platform radius decides (`StorefrontLocationQueryService`) | `StorefrontDeliveryAreaPolicyTests`, `StorefrontLocationQueryIntegrationTests`, `OrderServiceIntegrationTests` |
| FLT-009 | Medium | The iPhone number keypad could not be closed | Touching outside a field closes it (`amansi_input.dart`) | `keyboard_dismissal_test.dart` |

- **Controls when accounts join:** the SMS code is checked first; only an account without a verified phone can be absorbed; a blocked account and an account with a different Google or Apple identity are refused.
- **Residual risk:** whoever receives the SMS code of a number can link their Google or Apple account to it and keep access later. The same code already opened the account before this change. The owner is not notified of the link.
- **Checks run on 2026-12-28:** backend `./mvnw test` 2435 passed; `flutter test` in `apps/rider` 378, `packages/design_system` 321, `packages/chat` 118, `packages/env_config` 8, all passed; `apps/user` 1016 passed and 3 new tests failed on a wrong wait in the test, corrected and passing in a rerun of `test/features/user_auth` (41); analyzers clean. No real Google or Apple sign-in, no iOS build and no real phone.
- **Restaurant delivery radius removed (2026-12-28):** gone from the API, the vendor panel, the admin panel and the website. The unused column `vendormanagement.location.delivery_radius_meters` stays with a default (`V91`) so a rollback is safe. Deploy the backend before the web apps: the old backend refuses a location without a radius. Checks: `web/vendor` 633, `web/admin` 444 and `web/amansi` 20 tests passed, `tsc` and `eslint` clean; backend `./mvnw test` 2435 passed; no web production build was run.

### Mobile interface pass (2026-12-24)

Found and fixed in the working tree. Each has a regression test that failed before the fix. Not checked on a real device.

| ID | Severity | Defect | Fix | Regression test |
|---|---|---|---|---|
| FLT-004 | Medium | A second tap on "order again" while the first was still running filled the cart twice | One reorder at a time (`reorder_action.dart`, `reordering_order_id_provider.dart`) | `orders_screen_test.dart` |
| FLT-005 | Medium | One failed poll replaced the customer's order tracking with an error and stopped the updates | The last state stays on screen and temporary failures are retried after 5 s (`order_tracking_provider.dart`) | `order_tracking_screen_test.dart` |
| FLT-006 | Medium | After a wrong delivery code or a refused release, a later customer cancellation left the rider on an empty screen | The flag is reset on failure and every page above the delivery is closed (`active_delivery_screen.dart`) | `active_delivery_screen_test.dart` |
| FLT-007 | Low | On iOS the title of the hidden Orders tab flew into the header when leaving another page | `transitionBetweenRoutes: false` (`amansi_app_bar.dart`) | `amansi_app_bar_transition_test.dart` |
| FLT-008 | Low | A failed "mark all read" raised an unhandled error in both apps | The failure is caught and the notifications stay unread | `notifications_screen_test.dart` in both apps |
| FLT-010 | Low | In a conversation, the day and order labels were drawn below the message they introduce | They are drawn above it, with the new unread line | `chat_unread_marks_test.dart` (failed before the fix) |

Checks run on 2026-12-27 after LOC-001, RT-001 to RT-004 and the 10 km limit: backend `./mvnw test` 2413 passed; `flutter test` in `apps/user` 1005, `apps/rider` 365, `packages/design_system` 301, `packages/chat` 103, `packages/push_messaging` 26, all passed; `web/vendor` `vitest run` 611 passed; analyzers and `tsc` clean; `flutter build apk --debug` of the rider app succeeded with the ring sound packaged. No iOS build and no real phone.

Rider application and customer screens (2026-12-29, in the working tree):

- No finding is closed. SEC-001 is unchanged: fewer identity documents are asked for (no licence back, health certificate, or motorbike registration and insurance), and files already uploaded are kept.
- New endpoint `/api/v1/driver/profile/push-token` accepts the onboarding token, so an applicant can hear the decision. The push carries no refusal reason (`DriverApplicationDecisionNotificationIntegrationTests`).
- The public restaurant list now includes up to three dishes per restaurant, read in one query limited to the businesses of the page, under the storefront row-level policies. Tests cover inactive dishes and two restaurants side by side (`StorefrontControllerIntegrationTests`).
- Release the backend before the rider app: the new app sends no province, which the old backend refuses.
- Checks run: `flutter test` in `apps/user` 1054, `apps/rider` 427, `packages/design_system` 345, `packages/chat` 142, `packages/push_messaging` 30, all passed; `web/admin` 448 passed with `tsc` clean; `flutter analyze` clean in `apps/user` and `packages/design_system`. Backend `./mvnw verify` 2657 passed. Not checked on a real phone.

Arrival with proof, unfinished applications and duplicate numbers (2026-12-29, in the working tree, spec `docs/superpowers/specs/2026-12-29-arrival-proof-and-applications-design.md`):

- BL-001 and BL-003 lose part of the protection they relied on: a rider whose arrival is refused by the 200 m check can now finish with a photo and the customer's code. The code keeps its 3-strike lock, shared by both ways of finishing, and the photo and the distance the phone reported are kept for the admin. A rider and a customer acting together can finish a delivery away from the pin; the distance makes it visible, and nothing flags it automatically.
- SEC-001: the arrival photo is a new sensitive file. It is uploaded as an authenticated asset, read through a 5-minute link by admins with `DELIVERY_READ`, and erased with the customer's account. No other retention limit is decided (question 40 in `docs/PRODUCT_REQUIREMENTS.md`).
- Fixed: riders who had only verified a phone number were listed as applications, and a rider whose submission failed after choosing a password saw the waiting screen although nothing had been sent (`DriverApplicationReviewIntegrationTests`, `password_sign_in_destination_test.dart`).
- Fixed: a restaurant registration with an empty document was accepted (`VendorApplicationResubmissionIntegrationTests`).
- A restaurant phone, a rider's ID number and a plate number can be used by one applicant only. The check runs under a transaction lock and compares ID and plate numbers without spaces, dashes or case. Duplicates that already exist are not changed. The refusal tells an applicant that a number is already registered.
- The restaurant-arrival check has the same 200 m limit and no proof option.
- Release the backend before the rider app: the proof button needs the new endpoint. Migration V98.
- App icon number: read alerts stayed in the notification tray and kept the number. Both apps now remove them, mark an opened push as read, and refresh the chat number (`clear_alerts_test.dart`, `unread_on_app_icon_test.dart`, `chat_unread_controller_test.dart`).
- A chosen delivery address now decides the restaurants shown, also far from the phone (`browsing_location_provider_test.dart`). The backend still checks the delivery area when the order is placed.
- Checks run on 2026-12-29: backend `./mvnw verify` 2682 passed; `flutter test` in `apps/user` 1066, `apps/rider` 436, `packages/design_system` 345, `packages/chat` 144, `packages/push_messaging` 34, all passed; `web/admin` 450 passed with `tsc` and `eslint` clean. Not checked: a real phone, a real push, the camera, CI.

Order tracking notification (2026-12-29, in the working tree, spec `docs/superpowers/specs/2026-12-29-order-tracking-notification-design.md`):

- New endpoints under `/api/v1/customer/order-progress` read a card and store Apple Live Activity tokens. Another customer's order answers 404 for both, and a request without a sign-in 401 (`OrderProgressIntegrationTests`). Tokens must be hexadecimal, so they cannot change the address called at Apple.
- The restaurant name is now readable on a locked phone, approved by the Project Owner. The delivery code is never in the card (same test class).
- Tokens are erased on sign-out and account deletion, and a new sign-in never updates the previous phone.
- The push runs after the order change is saved and a failure is only logged, so it cannot block an order or a delivery.
- Checks run on 2026-12-29: backend `./mvnw verify` 2694 passed; `flutter test` in `apps/user` 1077, `apps/rider` 436, `packages/calls` 99, `packages/order_progress` 5, all passed with clean analysis. The Kotlin, Android resources and Swift were compiled outside the app build, and the iPhone card was rendered in light and dark. Not checked: a full Android or iPhone build, a real phone, a real push, CI. CI does not run `packages/order_progress` or `packages/calls`: they are missing from the matrix in `.github/workflows/flutter.yml`.

Restaurant menu layout (2026-12-29, in the working tree): presentation only, no price, cart, order or permission rule changed. `flutter test` passed in `apps/user` 1085, `apps/rider` 436 and `packages/design_system` 349, and `flutter analyze` was clean in `apps/user` and `packages/design_system`. The screen was rendered from a widget test for Android and iPhone. Not checked: a real phone, CI.

Vendor mobile app, project setup (2026-12-29, in the working tree): theme, French and English, four empty tabs. No login, no network call and no stored data yet. `flutter test` in `apps/vendor` 6 passed, `flutter analyze` clean. Not checked: a build, a real phone. Open: `.github/workflows/flutter.yml` does not run `apps/vendor`, `packages/calls`, `packages/order_progress`, `packages/crash_reporting` or `packages/realtime`, so CI cannot catch a failure there; release builds of `apps/vendor` are still signed with the debug key and must not be published. Plan: `docs/superpowers/specs/2026-12-29-vendor-mobile-app-design.md`.

Shared network and alert code (2026-12-29, in the working tree, needs the Project Owner's review before release because it carries the sign-in of both apps): the API client, session refresh, token storage and API errors of `apps/user` and `apps/rider` now live once in `packages/network`; the alert providers, the push token API and the notification preference live in `packages/push_messaging`. Storage key names, API paths and error messages are unchanged and pinned by tests (`auth_token_store_test.dart`, `auth_interceptor_test.dart`, `api_error_localizer_test.dart`, `push_preference_test.dart`). Two differences in the rider app: several requests refused together now end the session once instead of once each, and a refresh answer that cannot be read keeps the session and fails the request. Checks run: `flutter test` in `packages/network` 54, `packages/push_messaging` 37, `packages/calls` 99, `packages/chat` 144, `apps/user` 1070, `apps/rider` 423, `apps/vendor` 6, all passed; `flutter analyze` clean in `packages/network`, `packages/push_messaging`, `packages/calls`, `apps/user` and `apps/rider`. The app totals are lower because their network tests moved to the package. Not checked: a build, updating a signed-in phone, CI. `.github/workflows/flutter.yml` does not run `packages/network` yet.

Vendor app login (2026-12-29, in the working tree, needs the Project Owner's review before release because it touches the sign-in screens of all three apps and one backend answer):

- `apps/vendor` signs in with a code or a password, forces a temporary password to be replaced, and shows a waiting, refused, suspended, deactivated or removed restaurant instead of its tabs. The state is read again each time the app returns to the front. These screens are for clarity only: `VendorTenantContextFilter` remains what refuses the requests. A number without a restaurant gets no session on the phone and its onboarding token is discarded.
- The phone, code, password, new-password and help screens of `apps/user` and `apps/rider` moved to `packages/sign_in`; links moved to `packages/external_links`; common API error texts moved to `packages/network`. Two visible differences: the rider app's ended-session message uses the customer app's wording, and the login help now says so when the phone dialer cannot be opened.
- Fixed: `POST /api/v1/vendor/staff/me/password` answered 401 to a wrong current password, which the app's session refresh reads as an ended session, so a typing mistake would have logged the person out. It now answers 422 `PASSWORD_CONFIRMATION_FAILED`, like account deletion (`VendorStaffService.changeOwnPassword`). The attempt limit is unchanged. The regression assertion in `VendorManagementIntegrationTests` failed before the fix and passes after it.
- Checks run: `flutter test` in `apps/vendor` 36, `packages/sign_in` 11, `packages/external_links` 4, `packages/network` 57, `packages/design_system` 352, `packages/env_config` 8, `packages/push_messaging` 37, `apps/user` 1069, `apps/rider` 422, all passed; `flutter analyze` clean in the apps and in the packages changed here; backend `vendormanagement` tests and `ModularityTests` passed. Not checked: the full backend suite, a build, a real phone, a real login against a server, CI.
- Open: `.github/workflows/flutter.yml` does not run `apps/vendor`, `packages/sign_in` or `packages/external_links`.

Restaurant accounts on one phone and one browser (2026-12-29, in the working tree, needs the Project Owner's review before release because it changes sessions; related: SEC-007, which stays open):

- A restaurant account has two session slots, `MAIN` (the browser) and `PHONE`; every other account keeps one, enforced in `TokenService.openSession`. A login replaces only the session in its own slot. The login says `device: PHONE`; without it the login counts as the browser, so the web panel and its open sessions are unchanged.
- Logging out ends the calling device only. Deleting an account still ends both.
- Confirmed by the Project Owner on 2026-12-30: changing a restaurant password ends the other device (`VendorStaffService.changeOwnPassword`). Without it, a second session opened with the old password would survive the change.
- A socket ticket is now bound to the session that asked for it, not to the account's latest one.
- Alerts: `V100` keeps one phone and one browser per account in `notifications.device_token`, with the login each was registered with. A device whose login ended is no longer alerted. If Redis cannot answer, the alert is still sent, so an order is not missed. Customers, riders and admins still have one device.
- Evidence: `PhoneAndBrowserSessionsIntegrationTests` 11 tests, 9 failed before the change and all pass after it. Full backend `./mvnw verify`: 2712 tests, 0 failed, 0 skipped. `apps/vendor` `flutter test` 36 passed, `flutter analyze` clean. Not checked: two real devices, a real push, the migration on staging, CI.
- Deployment: after `V100` the previous backend version cannot register an alert device (its upsert targets the old key), so expect failed registrations during the switch and do not roll back the code alone.

Vendor app orders (2026-12-29, in the working tree, no backend change; needs the Project Owner's review because refusing and cancelling refund the customer):

- `apps/vendor` lists, accepts, refuses, prepares, marks ready and cancels orders through the existing `/api/v1/vendor/orders`. Every rule stays on the server: a status that has changed answers 409, and the app then reloads the order and says so. Buttons follow the `ORDER_UPDATE` permission of `staff/me`.
- Open orders are read every 5 seconds while the app is in front, all pages, with a 20-second limit. When reading fails, the last orders stay visible under a red notice, so a restaurant does not take an old list for a quiet evening. An older list that arrives after an answer is dropped (`OrderBoardController`).
- Since 2026-12-31 the app shows the customer's name, picture and delivery address on an order; see "Customer details on restaurant orders" below. Losing the session or a suspension closes any open order page.
- Money, clock, countdown and periodic refresh moved from `apps/user` and `apps/rider` to `packages/shared_kernel`; the reason sheet and the empty state moved to the design system. The rider app still prints the currency code (`formatWithCode`).
- Checks run: `flutter test` in `apps/vendor` 83, `apps/user` 1062, `apps/rider` 419, `packages/design_system` 368, `packages/shared_kernel` 12, all passed; `flutter analyze` clean in the five. The totals of `apps/user` and `apps/rider` fell because their money and countdown tests moved to `packages/shared_kernel`. Not checked: a build, a real phone, a real order against a server, a real refund, CI.
- `.github/workflows/flutter.yml` runs `apps/vendor` and every shared package since 2026-12-30 (not yet run on GitHub).

Customer details on restaurant orders (2026-12-31, in the working tree, no backend change; needs the Project Owner's review because it shows personal data; related: PRIV-101):

- `apps/vendor` shows the name, picture, address and, while the order is open, message and call buttons (`OrderCustomerCard`). The server already sent this data to the restaurant. The phone number itself is not displayed; calling opens the phone's own dialer, which does show it. It is not offered once the order is closed.
- An order whose customer deleted the account shows no name.
- Sales on the Ready tab come from the existing sales endpoint and are asked only with `FINANCE_READ`; a test covers staff without it.
- Remaining: the server still sends the recipient's phone for closed orders, so hiding it there is display only.
- Checks run: `flutter test` in `apps/vendor` 435, `packages/design_system` 387, `packages/sign_in` 26, all passed, `flutter analyze` clean. Not checked: a build, a real phone, CI.

New orders ring at the restaurant (2026-12-29, in the working tree; related: NOTIF-001, which stays open):

- An unanswered paid order rings the restaurant's phones on arrival, then every 2 minutes until it is answered or its answer time ends (`OrderRingService`, `V101`). The open app rings without stopping (`OrderRinger`). Order states, refunds and the 15-minute limit are unchanged.
- This softens NOTIF-001 for new orders only: a lost push is followed by another one 2 minutes later. Other pushes are still sent once.
- The rider app's offer ring now runs on the shared `RepeatingAlert`, with the same behaviour (`rider_shell_ringing_test.dart` passes unchanged).
- Evidence: `OrderRingIntegrationTests` 8 tests (repeat, answered, refused, cancelled, out of time, two servers, closed restaurant), `order_alerts_test.dart` 13 tests, `repeating_alert_test.dart` 4 tests. Full backend `./mvnw verify`, run as two halves in clean copies: 2721 tests, 0 failed (an earlier run in the project folder had 2 load errors because the VS Code Java extension rewrote test classes while it ran). `flutter test`: `apps/vendor` 100 (including the new logout button of the Restaurant tab), `apps/rider` 419, `packages/push_messaging` 45, all passed; `apps/user` `test/app` and `test/core` 79 passed; `flutter analyze` clean in vendor, rider and push_messaging, vendor with a temporary Firebase options file.
- Not checked: a build, a real phone, a real push, the sound on a locked or silent phone, the migration on staging, CI.
- Limits: an iPhone in silent or Focus mode may stay silent, because the time-sensitive entitlement is not added. The app cannot be built before `flutterfire configure` has been run in `apps/vendor`.

Restaurant app: registration, rider map and online button (2026-12-30, in the working tree; the Project Owner approved the registration for release on 2026-12-30, real-phone checks still to do; related: SEC-001, SEC-006 and SEC-007, which stay open):

- Defect fixed: a registration always opened the browser session, so a restaurant registered on a phone lost that session at its first web login and could not keep its place as the phone. `POST /api/v1/vendor/registration` now takes an optional `device` (`VendorRegistrationController`, `VendorRegistrationService`). Without it nothing changes for the web panel.
- Identity documents go through the existing sensitive upload (SEC-001). The app sends them once, keeps no copy of its own and logs nothing. Photos are reduced to 2400 pixels before sending, for riders too.
- Every registration rule is still enforced by the server. The app requires the terms to be ticked, but the server does not record that acceptance for restaurants, on the web or in the app.
- The online button calls the existing open and close endpoints and follows `LOCATION_MANAGE`. The rider map uses the existing tracking ticket; the customer's position is never sent to it.
- Sign-in, help and website links, the rider's password step, registration form, address map and live tracking now exist once, in shared packages.
- Evidence: `VendorRegistrationDeviceIntegrationTests` 4 tests, 3 failed before the fix, all pass after. Full backend `./mvnw test`, two halves in clean copies: 2725 tests, 0 failed. `flutter test`: `apps/user` 1001, `apps/rider` 419, `apps/vendor` 142, `packages/design_system` 372, `network` 57, `live_tracking` 34, `location_picker` 30, `sign_in` 12, `shared_kernel` 12, `application_form` 7, `external_links` 4, all passed. `flutter analyze` clean in all of them.
- Not checked: a build with Google Maps, a real phone, a real upload to the document storage, a real rider moving, CI.

Restaurant app: menu (2026-12-30, in the working tree, needs the Project Owner's review before release because it changes a permission):

- Permission: staff may now mark a dish sold out or available, and nothing else in the menu (decision 3 of the restaurant app plan). New `MENU_AVAILABILITY` in `VendorPermission`, given to `STAFF` in `VendorStaffRole` and required by `ProductService.activate` and `deactivate`. Owners and managers keep both. Tests prove that staff cannot change a price or an option, and that another restaurant's dish stays out of reach.
- Defect fixed: every change to a dish rewrites the whole dish, so a "sold out" tap made while a price was being saved could put the old price back. Changes now lock the dish first (`ProductRepository.findByIdForUpdate`); reads do not.
- The app sends whole franc amounts only, and the server still validates every rule. It cannot delete a dish: the server has no endpoint for it.
- Release order: the server first. An app talking to an older server gets no `MENU_AVAILABILITY`, so its sold-out switch stays disabled, for the owner too.
- Evidence: 4 new tests in `CatalogIntegrationTests` and the changed staff test in `VendorStaffRoleTests`; 3 of these 5 failed before the change, all pass after. Full backend `./mvnw test`, two halves in clean copies: 2729 tests, 0 failed. `flutter test`: `apps/user` 1001, `apps/rider` 419, `apps/vendor` 183, `packages/design_system` 373, `application_form` 7, all passed. `flutter analyze` clean in all of them. `web/vendor` typecheck clean.
- Not checked: a build, a real phone, a real photo upload to the image storage, CI.

Restaurant app: Restaurant tab (2026-12-30, in the working tree, no backend change; approved for release by the Project Owner on 2026-12-30, real-phone checks still to do):

- `apps/vendor` shows today's figures, pauses, opens and closes a location, and changes opening hours, the profile and the team through existing `/api/v1/vendor` endpoints. Every rule stays on the server; the app only hides what the account may not do (`VendorPermission`, `TeamAuthority`).
- Team: removing, deactivating and changing a role are confirmed first. A temporary password is typed by the owner or manager and is neither stored nor logged by the app.
- A number that already has a restaurant account is refused by the server with 422, and the app says so. An owner or manager can therefore learn that a number has a restaurant account, as on the web panel already.
- Evidence: `flutter test` in `apps/vendor` 226, `apps/user` 1001, `packages/design_system` 375, all passed; `flutter analyze` clean in the three.
- Not checked: a build, a real phone, a real photo upload, the real server, CI.

Menu by category, option dialog, dish page and several photos (2026-12-30, in the working tree; no price, cart, permission or order rule changed):

- Defect fixed: a restaurant that never made menu sections saw all its dishes under "Autres", in the customer and restaurant apps, although each dish has a category. Both now group them by category through one shared function (`arrangeMenu` in `packages/shared_kernel`). `StorefrontMenuQueryService` returns those dishes in the platform's category order; without that deploy the grouping works, in the server's older order.
- Registration closing the restaurant app: probable cause, not reproduced on a phone. The app had no Google Maps key on the build machine, and the iOS map library stops an app that opens a map without one. A missing key now gives a blank map and a warning (`AppDelegate.swift`, `build.gradle.kts` of `apps/vendor`). Open until a phone confirms it.
- The choices of a dish are checked by `ItemSelection` in one place for the dialog and the dish page, and the server still computes the price.
- Evidence: the new test in `StorefrontMenuQueryIntegrationTests` failed on the old code and passes now. Full backend `./mvnw test`, two halves in clean copies: 2730 tests, 0 failed. `flutter test`: `apps/user` 990, `apps/vendor` 229, `apps/rider` 419, `packages/design_system` 377, `shared_kernel` 16, `application_form` 9, all passed. `flutter analyze` clean in all of them.
- Not checked: an iOS or Android build of these changes, a real phone, the real server, CI.

Missing notifications for restaurants, customers and riders (2026-12-30, in the working tree; related: NOTIF-001, which stays open: a lost push is still not sent again):

- 26 new notification types; the full list is in `docs/PUSH_NOTIFICATIONS.md`. No price, order, payment, subscription or account rule changed: the notifications only follow events. `V102` adds two columns that remember which due date was announced, so that a restaurant is reminded once.
- The lock screen shows no name, address, order reference, reason or amount (`theLockScreenNeverShowsNamesAddressesReasonsOrAmounts`).
- A message to a restaurant now reaches its phones even when its web panel is open.
- For human review before release, because they touch account decisions and offers: `CustomerAdminService`, `DriverApplicationReviewService`, `AdminPromotionService`, `AdminCouponService` (each now also publishes an event). Risk: an event published for a decision that was not saved; the publication is in the same transaction as the decision.
- Evidence: full backend `./mvnw test`, two halves in clean copies: 2770 tests, 0 failed. `flutter test`: `apps/user` 992, `apps/vendor` 240, `apps/rider` 420, `packages/design_system` 378, `push_messaging` 48, `chat` 144, all passed. `flutter analyze` clean in the three apps, `design_system` and `push_messaging`. `web/vendor`: typecheck and lint clean, tests passed.
- Not checked: a push on a real phone, a build, the real server, CI.

Six fixes after the restaurant app test (2026-12-30, in the working tree; the Project Owner approved the access change for restaurants that are not active on 2026-12-30, real-phone checks still to do; related: NOTIF-001, which stays open):

- Cause: `VendorTenantContextFilter` answered 403 to a pending restaurant on `GET /api/v1/vendor/locations` and `PUT /api/v1/vendor/devices/push-token`. The app showed an error on the password screen, the address was not saved, and the phone never heard of the approval.
- Reviewed and approved: `VendorTenantContextFilter`. A pending restaurant may now also read its own locations. Any restaurant account may register or remove its own phone whatever the status. Everything else stays refused. Risk: a suspended or refused restaurant keeps a registered phone and can receive its own alerts.
- `PushRegistration` listens for a late token, so an iPhone without a token at the first start registers when it arrives.
- Android signing fingerprint code moved from `apps/user` to `packages/location_picker` as a plugin, used by the place search of both apps.
- No price, order or payment rule changed. The dish page, options dialog, address search and categories are presentation only.
- Evidence: `aNewRestaurantSavesItsAddressAndHearsOnItsPhoneThatItWasAccepted` and two tests in `VendorTenantContextFilterTests` failed before the change and pass after. Full backend, two halves in clean copies: 2773 tests, 0 failed. `flutter test`: `apps/user` 999, `apps/vendor` 244, `apps/rider` 420, `packages/location_picker` 31, `push_messaging` 49, all passed; `flutter analyze` clean in the five. The Kotlin plugin was type-checked with the compiler, not built.
- Not checked: a build, a real phone, a real push, a real Google place search, the real server, CI.

Restaurant app: messages (2026-12-30, in the working tree, no backend change; related: NOTIF-001 and SEC-001, which stay open):

- The app uses `packages/chat` through `/api/v1/vendor/chat`. Who may read or write a chat is decided by the server on every call, as before.
- The chat setup, repeated in `apps/user` and `apps/rider`, is now one function (`chatOverrides`). The rider's message button moved to `packages/design_system` (`AmansiContactButton`).
- The unread number is dropped when nobody shows it any more (`chatUnreadProvider`), so a second account on the same phone never starts with the first one's number.
- With the web panel open, the server also pushes to the phone, so an open app would have alerted twice for one message. `VendorPushReactions.shouldDisplay` shows one (`a connected phone is alerted once, though the server also pushes` failed before, passes after).
- New phone permission: microphone, for voice messages.
- Evidence: `flutter test`: `apps/vendor` 259, `apps/user` 999, `apps/rider` 420, `packages/chat` 147, `packages/design_system` 378, `packages/push_messaging` 49, all passed; `flutter analyze` clean in the six.
- Not checked: a build, a real phone, a real message through the server, a recording, CI.

Emails that cannot be sent held up notifications (2026-12-30, in the working tree; related: NOTIF-001, which stays open):

- Seen in production: every restaurant email fails with `Connect timed out` to `smtp.gmail.com:587`. Railway closes the SMTP ports below its Pro plan. The hosting plan is the Project Owner's decision.
- Consequence in the code: each email waited 10 seconds on a background worker shared with orders, deliveries and notifications, inside a database transaction, and was tried again every minute. Enough waiting emails stop every notification.
- Fix: `VendorEmailListener` runs on its own two workers (`emailTaskExecutor`) and holds no transaction. A failed email is still kept and tried again every minute.
- Evidence: `StuckEmailIntegrationTests` failed before and passes after. Full backend suite: 2,774 passed.
- Seen in the production log of 2026-12-30 15:40: the failing emails now run on `email-1` and `email-2`. The emails themselves still fail, and will until the hosting plan opens SMTP or the backend sends them through an HTTPS email service (decision open).
- Not known: whether this explains the restaurant notifications reported missing the same day. That needs the `push` lines of the production log.

Registration forms of restaurants and riders (2026-12-30, in the working tree):

- Address search failed in the restaurant app because its two environment files held no Google Places key. The key was added; both files stay out of git.
- **Open, Google Places key not restricted by app (Medium).** The key answers requests that name an unknown app and requests that name none, so anyone who extracts it from an app can use it at the Project Owner's cost. Fix: restrict it in Google Cloud to the three apps and to the APIs used, with a daily quota. The reverse geocoding call sends no app identity, so it must be checked before the restriction is switched on.
- Missing or wrong details are now marked on the form in both apps (`packages/application_form`). These checks help the person; they are not a security control. The server accepts a blank restaurant name at registration, and does not check the format of a rider's emergency number, identity number or plate. An administrator reviews every application.

| Command | Result |
|---|---|
| `cd packages/application_form && flutter test` | 16 passed |
| `cd packages/location_picker && flutter test` | 31 passed |
| `cd apps/vendor && flutter test` | 264 passed |
| `cd apps/rider && flutter test` | 424 passed |
| `cd apps/user && flutter test` | 999 passed |
| `flutter analyze` in the five | no issues |

Restaurant app: bookings and reviews (2026-12-30, in the working tree, no backend change):

- The app only hides what a role may not do; the server keeps deciding (`BOOKING_READ`, `BOOKING_UPDATE`, `REVIEW_READ`, `REVIEW_RESPOND`), including seats left, past bookings and hidden reviews.
- Two apps now share the booking and review models and cards (`packages/bookings`, `packages/reviews`), so the customer app no longer has its own copy.
- Evidence: `flutter test`: `apps/vendor` 304, `apps/user` 981, `packages/design_system` 381, `packages/bookings` 10, `packages/reviews` 16, `packages/shared_kernel` 20, all passed; `flutter analyze` clean in the six. `apps/rider` 424 passed, `flutter analyze` clean.
- Not verified: real phones, and a booking or review notification touched on a locked phone.

Restaurant app: promotions (2026-12-31, in the working tree; related: BL-005):

- Offers, coupons and campaigns are listed, created, published, paused, resumed and ended through the existing `/api/v1/vendor` endpoints. The app calculates no discount and sends no price; the server decides what needs approval (`PROMOTION_READ`, `PROMOTION_MANAGE`).
- The percentage text is now one shared copy (`percentLabel` in `packages/shared_kernel`) used by the customer and restaurant apps. In French the customer app now writes 12,5 % instead of 12.5 %.
- Evidence: `flutter test`: `apps/vendor` 392, `apps/user` 981, `packages/shared_kernel` 26, all passed; `flutter analyze` clean in the three.
- Not verified: real phones, V105 on staging or production data. `apps/rider` was not run again: it does not use the new helper.

Restaurant app: deliveries, addresses and settings (2026-12-30, in the working tree, no backend change; related: NOTIF-001, which stays open):

- The app only hides what a role may not do; the server keeps deciding (`ORDER_READ`, `LOCATION_READ`, `LOCATION_MANAGE`).
- Fixed in the three apps: a phone kept receiving notifications in the old language after a language change, until the app was restarted. `PushListener` now registers again; its test failed on the old code.
- A restaurant can now turn notifications off on a phone. Risk: missed orders while the app is closed. The screen says so, and orders still ring while the app is open.
- The password screen uses the existing server call, which ends the other device's session.
- Language choice, notification settings and distance text are now one shared copy (`packages/shared_kernel`, `packages/sign_in`, `packages/push_messaging`).
- Gap closed on 2026-12-31: the restaurant app now has in-app account deletion (see the entry below).
- Evidence: `flutter test`: `apps/vendor` 361, `apps/user` 981, `apps/rider` 427, `packages/shared_kernel` 25, `packages/sign_in` 21, `packages/push_messaging` 50, `packages/bookings` 10, `packages/live_tracking` 34, `packages/calls` 99, `packages/chat` 146, all passed; `flutter analyze` clean in the three apps and in `shared_kernel`, `sign_in`, `push_messaging`, `bookings`, `live_tracking`.
- Not verified: real phones, including the map, the phone's notification settings and a language change with a real push.

Repeated money requests, change A (2026-12-30, in the working tree; touches money, needs the Project Owner's review before release):

- FIN-004 and FIN-010 above. DISP-002 and order placement are change B, built on 2026-12-31 (entry below).
- The migration only adds nullable columns and unique indexes; no recorded payment or withdrawal is changed.
- `RequestIdGenerator` moved from `packages/chat` to `packages/network`, so chat, calls and the rider app share one generator.
- Evidence: `./mvnw -o test` 2,788 tests, 0 failures; `flutter test`: `apps/rider` 427, `apps/user` 981, `apps/vendor` 326, `packages/chat` 146, `packages/calls` 99, `packages/network` 62, all passed, `flutter analyze` clean in the six; `web/admin` 453 tests passed, typecheck and lint clean.
- Not verified: the migration on staging or production data, and real phones on a weak network.

Repeated orders and delivery steps, change B (2026-12-31, in the working tree; touches orders, delivery and rider earnings, needs the Project Owner's review before release):

- An order carries an optional `requestId`, unique per customer (`V106__repeated_orders.sql`, a nullable column and a unique index). A retry returns the first order; another total or address is refused with `REQUEST_ALREADY_USED`; another customer never reads it. Customer apps not yet updated send none and behave as before.
- DISP-002 above: a repeated accept, step or completion returns the delivery, with one earning, one photo and one notification.
- Three existing tests expected a refusal of a repeated accept or step and now expect the same delivery, as the approved spec says.
- Evidence: the full backend suite, run in two halves (1,403 and 1,413 tests), 0 failures; `flutter test`: `apps/user` 985, `apps/rider` 430, all passed, `flutter analyze` clean.
- Not verified: V106 on staging or production data, and real phones on a weak network.

Account deletion in the restaurant app (2026-12-31, in the working tree; touches deletion and authentication, needs the Project Owner's review before release):

- The button and the password dialog are one shared copy for the three apps (`packages/sign_in`). The rider app now also ends the session with the shared `endSession`.
- An owner is told that the restaurant closes with every team account; an open order or booking is refused with its reason.
- A person who never registered a restaurant can delete the account too (`docs/superpowers/specs/2026-12-31-unregistered-restaurant-account-deletion-design.md`), which needs the new server call; see SEC-011 and SEC-012. The restaurant, its owner and its categories are now saved in one transaction.
- Evidence: the full backend suite, 2,816 tests, 0 failures; `flutter test`: `apps/vendor` 414, `packages/sign_in` 26, `packages/application_form` 16, `apps/user` 985, `apps/rider` 430, all passed; `flutter analyze` clean in the five.
- Not verified: real phones.

Restaurant app: money (2026-12-30, in the working tree, no backend change; related: FIN-004):

- Four read-only screens (sales, earnings, payments, subscription) show amounts computed by the server. The app calculates only the percentage of change and the size of the bars, never a balance.
- The tiles, the subscription notification and the button of a suspended restaurant need `FINANCE_READ`; the server keeps enforcing it.
- The rider's transaction row and the restaurant's payment row are now one shared widget (`AmansiAmountTile`). `AmansiFactRow` no longer overflows with a long label on a small screen (`amansi_fact_row_test.dart`, which failed before the fix).
- Evidence: `flutter test`: `apps/vendor` 326, `apps/user` 981, `apps/rider` 424, `packages/design_system` 387, all passed; `flutter analyze` clean in the four.
- Not verified: real phones, and the figures against real production orders.

Logging out, shared by the three apps (2026-12-30, in the working tree):

- Each app had its own version, with no time limit. A push or network call that never answered kept the person signed in, and in the restaurant app a failed push step skipped the server logout.
- Fix: `endSession` in `packages/network` gives each step 5 seconds, always tells the server, and always clears the phone. `SignOutButton` and `confirmSignOut` in `packages/sign_in` replace the copies.
- If the server cannot be reached, the phone forgets the session but the server keeps it until it expires, as before.
- Evidence: `end_session_test.dart` and `sign_out_button_test.dart`, with the suites of the three apps.

An expired session still replaces the customer's lists with the way to log in again (`async_value_when_keeping_data.dart`).

Open: the customer's order history loads only the 50 latest orders (`order_history_provider.dart`), with no way to reach older ones.

| Command | Result |
|---|---|
| `cd apps/user && flutter test` | 996 passed |
| `cd apps/rider && flutter test` | 351 passed |
| `cd packages/chat && flutter test` | 103 passed |
| `cd packages/design_system && flutter test` | 291 passed |
| `flutter analyze` in the same four folders | no issues |
