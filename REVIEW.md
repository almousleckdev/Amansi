# Amansi — Production Readiness Audit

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
- **Priority:** P2.

### FIN-004 — Subscription payment recording is not idempotent
- **Severity:** Medium. **Confidence:** High.
- **Files:** `vendormanagement/application/SubscriptionService.java:92-117`, `V65__business_subscription.sql` (`reference text`, no unique constraint).
- **Evidence:** An admin records a payment as `(businessId, months, reference)`. The `reference` is free text of 1-120 characters with no uniqueness. Optimistic locking only prevents two simultaneous writes, not two sequential identical ones.
- **Failure sequence:** An admin clicks twice, a request is retried, or two admins record the same bank transfer. The subscription is extended twice and revenue is recorded twice.
- **Impact:** Incorrect revenue and free service periods; no automated billing exists, so this manual path is the only one.
- **Remediation:** Add a unique constraint on `(business_id, reference)` or on `reference`; add an idempotency key to the endpoint; show recent payments in the confirmation dialog.
- **Regression tests:** Recording the same reference twice returns a conflict and extends once.
- **Priority:** P2.

### FIN-005 — Chargebacks, disputes, partial refunds and tip refunds are not handled
- **Severity:** Medium. **Confidence:** High.
- **Files:** `paymentscommission/infrastructure/StripePaymentProvider.java` (`toPaymentEvent` maps unknown types to `IGNORED`), `paymentscommission/application/RefundService.java`, `Payment.java`.
- **Evidence:** Only payment succeeded, failed, cancelled and refund succeeded or failed events are acted on. Dispute events are recorded as `IGNORED`. Refunds are always for the full payment amount (`new RefundRequest(..., payment.amount(), ...)`). Tips have no refund path.
- **Failure sequence:** A customer disputes a captured, delivered order with their card issuer. Stripe debits the platform; the system records nothing, the vendor and rider keep their entitlements, and nobody is alerted.
- **Impact:** Unrecorded losses, and no workflow to contest disputes within Stripe's deadlines.
- **Remediation:** Handle `charge.dispute.created/closed`, record a dispute state, notify finance, and define whose ledger absorbs a lost dispute (a Project Owner decision). Decide whether partial refunds (for example a missing item) are in scope.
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
- **Priority:** P3.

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

- Tokens: `flutter_secure_storage` in `apps/user/lib/core/network/auth_token_store.dart` and the rider equivalent. Pass.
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
| Promotion abuse and subscription entitlement | `PromotionCheckoutIntegrationTests`, `OfferRulesTests`, `PricingEngineTests` | No concurrent coupon-redemption test located; no duplicate subscription-payment test (FIN-004) |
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
