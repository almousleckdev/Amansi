# Mobile Auth + Driver Onboarding — Design Spec

## Goal

Implement real, working authentication UI for the Customer and Driver Flutter apps against the
already-built backend auth module, plus a new backend module + matching UI for driver document
submission (profile photo, national ID, driving license, vehicle type) — the piece that turns a
`PENDING_APPROVAL` driver into someone an admin can actually approve. No mock data, no fake
screens calling endpoints that don't exist.

## Scope

**In scope:**
- Customer app: full auth (phone+OTP, Google, Apple, phone-verification-after-OAuth), Meituan
  Takeaway-referenced UX.
- Driver app: phone+OTP login, then either Home (if `APPROVED`) or the onboarding flow below (if
  not) — Grab Driver-referenced UX for onboarding specifically.
- New backend module: `DriverProfile` (driver-identity) — document upload via Cloudinary, vehicle
  type, national ID, consents, submission.
- A fix to already-shipped Task 4/6 code: `TokenPurpose.STATUS_CHECK` is renamed
  `TokenPurpose.ONBOARDING` and its allowed-paths widened — see "Backend fix" below. This is
  necessary, not optional: without it, a `PENDING_APPROVAL` driver has no way to reach the new
  document-submission endpoints at all.

**In scope (added 2026-09-18, Project Owner review of the Grab reference set):**
- Emergency contact capture (name, relationship, phone, address) as its own onboarding step.
- Granular marketing-consent checkboxes (SMS / Call / Email / Push / Chat Apps), separate from
  and not required by the legal consents.
- A third individually-checkable legal consent, Code of Conduct, alongside Terms of Service and
  Privacy Policy (Grab's own screen has five product-line-specific agreements; Amansi has no
  equivalent product lines yet, so three — not five — is the honest match for what actually
  exists today).
- Vehicle registration document ("Carte Grise" — the term used in Mali and Francophone Africa,
  not Singapore's "Vehicle Log Card"), plate number, and vehicle color, required for Car and
  Motorcycle (not Bicycle).
- An optional commercial/professional driving permit document slot (Mali's analogue to
  Singapore's PDVL/TDVL vocational license) — never required by `submit()`; see Open Items for
  why this is optional-only rather than gated.

**Explicitly out of scope:**
- Training courses (Grab has a full LMS-style course/lesson/graded-assessment system — Project
  Owner decided against building this for V1; documents + admin review only).
- In-app messages, partner-support chat (Project Owner decided to defer these from the onboarding
  flow; not part of this spec).
- Singpass-equivalent digital-identity fast path — no Malian (or broader West African) government
  digital-identity API is confirmed as available; manual document entry is the only path, full
  stop, not a stopgap.
- Singapore's demerit-point (DIPS) screenshot requirement — tied to a specific Singapore LTA
  system with no confirmed African equivalent to integrate against. Replaced with a generic
  honesty declaration in the Consents step rather than a fabricated points system (see Consents
  below and Open Items).
- Platform Admin's review/approve UI (`DriverAccount.approve()`/`reject()` already exist from
  Task 10 with no caller — they remain uncalled; Platform Admin auth itself is still PRQ-2,
  unconfirmed).
- Resubmission after rejection (`DriverAccount.reject()` is currently a terminal transition with
  no path back to `PENDING_APPROVAL` — out of scope to add a resubmission state machine now).
- The actual post-approval driver home/dashboard (accepting deliveries, going online, earnings) —
  no Grab Driver reference for this exists in Mobbin either; both apps' Home screens stay the
  existing generic shimmer placeholder from the frontend-foundation plan.
- Vendor and Admin web apps — not touched by this spec at all.

## Backend fix required before the new work

**`TokenPurpose.STATUS_CHECK` → `TokenPurpose.ONBOARDING`.** Currently, when a driver
authenticates and their account isn't `APPROVED`, `DriverAuthenticationService` issues a
`STATUS_CHECK`-purpose token good only for `GET /api/v1/driver/auth/status`. But onboarding
document submission has to happen *while* `PENDING_APPROVAL` — that's the entire point — and
there is currently no token purpose that grants access to anything else. Rename the purpose to
`ONBOARDING` (same token, same issuance logic, same 10-minute TTL) and widen
`ActorTypeAuthenticationFilter.resolveRequirement` so both `/api/v1/driver/auth/status` and every
`/api/v1/driver/profile/**` path require `(DRIVER, ONBOARDING)` instead of two different purposes.
This is a rename + one filter-path addition, not a new concept — update the one existing test
that references `TokenPurpose.STATUS_CHECK` accordingly.

## Backend: `DriverProfile` module

New aggregate in the existing `driver-identity` module (not a new bounded context — it's
driver-specific data, same module as `DriverAccount`), kept **separate** from `DriverAccount`
itself: `DriverAccount` owns identity + approval status (Task 10, already built and must not be
touched beyond the token-purpose rename above); `DriverProfile` owns the onboarding data, a
distinct lifecycle (submitted once, currently no resubmission path).

```
DriverProfile (aggregate root, domain — zero framework imports)
  id, driverAccountId (FK, one-to-one)
  profilePhotoUrl: String?
  nationalIdFrontUrl: String?, nationalIdBackUrl: String?, nationalIdNumber: String?
  drivingLicenseFrontUrl: String?, drivingLicenseBackUrl: String?
  vehicleType: VehicleType?  (MOTORCYCLE | BICYCLE | CAR)
  vehiclePlateNumber: String?, vehicleColor: String?, vehicleRegistrationUrl: String?
  commercialPermitUrl: String?  (optional, never required — see Open Items)
  emergencyContactName: String?, emergencyContactRelationship: String?,
  emergencyContactPhone: String?, emergencyContactAddress: String?  (address only field that's
    optional; the other three are required by submit())
  marketingSmsConsent/marketingCallConsent/marketingEmailConsent/marketingPushConsent/
  marketingChatAppsConsent: boolean  (all default false, all optional, independent of the legal
    consents below and never required by submit())
  acceptedTermsAt: Instant?, acceptedPrivacyAt: Instant?, acceptedCodeOfConductAt: Instant?
  declaredGoodStanding: boolean  (single honesty declaration — "my documents are genuine and I
    have no serious pending traffic or criminal offenses" — replacing Singapore's demerit-point
    screenshot requirement, which has no confirmed Malian equivalent to integrate against)
  submitted: boolean, submittedAt: Instant?

  factory: startFor(driverAccountId) — creates an empty, unsubmitted profile
  attachDocument(DocumentType, String url) — sets the corresponding URL field
  updateDetails(String nationalIdNumber, VehicleType vehicleType, String vehiclePlateNumber,
    String vehicleColor)
  updateEmergencyContact(String name, String relationship, String phone, String address)
  updateMarketingPreferences(boolean sms, boolean call, boolean email, boolean push,
    boolean chatApps)
  acceptTerms() / acceptPrivacy() / acceptCodeOfConduct()
  declareGoodStanding()
  submit() — validates: profile photo; national ID front+back+number; license front+back;
    vehicleType; vehiclePlateNumber+vehicleColor+vehicleRegistrationUrl (required unless
    vehicleType is BICYCLE); emergencyContactName+Relationship+Phone; all three legal consents;
    declaredGoodStanding == true. Commercial permit and marketing preferences are never required.
    Throws DomainException (422, already exists) naming what's missing if not; sets
    submitted=true, submittedAt=now
```

`DocumentType` enum: `PROFILE_PHOTO`, `NATIONAL_ID_FRONT`, `NATIONAL_ID_BACK`, `LICENSE_FRONT`,
`LICENSE_BACK`, `VEHICLE_REGISTRATION`, `COMMERCIAL_PERMIT` (the last one attachable but never
required by `submit()`).

**Document storage — Cloudinary, with a swappable interface** (mirrors the `OtpSender`
interface/impl pattern from Task 3, for the same reason: dev/test must never call a real
third-party network service).

```
DocumentStorage (domain interface)
  upload(byte[] imageData, DocumentType type, UUID driverAccountId): String  // returns URL

CloudinaryDocumentStorage (infrastructure, @Profile("prod"), @Service)
  — uses Cloudinary's Java SDK, credentials from a new validated AmansiCloudinaryProperties
    (@ConfigurationProperties, fail-fast @NotBlank on cloudName/apiKey/apiSecret — same pattern
    as AmansiSecurityProperties), env vars AMANSI_CLOUDINARY_CLOUD_NAME /
    AMANSI_CLOUDINARY_API_KEY / AMANSI_CLOUDINARY_API_SECRET (add to backend/.env.example and
    backend/.env alongside the existing three).

InMemoryDocumentStorage (infrastructure, @Profile("!prod"), @Service)
  — dev/test implementation: does not touch the network, just returns a deterministic fake URL
    (e.g. "in-memory://{type}/{driverAccountId}/{randomId}") so integration tests can assert a
    URL was stored without needing a real Cloudinary account or WireMock stubbing (Cloudinary's
    SDK is a heavier surface than a REST call — a fake implementation of our own interface,
    exactly like LoggingOtpSender, is the right boundary here, not a WireMock stub of Cloudinary
    itself).
```

**API** (`driveridentity.interfaces`, new `DriverProfileController`), all requiring
`(DRIVER, ONBOARDING)` per the filter fix above:

- `POST /api/v1/driver/profile/documents/{documentType}` — multipart image upload. Validates
  `documentType` against the enum (400 if invalid), uploads via `DocumentStorage`, calls
  `profile.attachDocument(type, url)`, saves, returns the URL.
- `PUT /api/v1/driver/profile` — body `{ nationalIdNumber, vehicleType, vehiclePlateNumber,
  vehicleColor }`, calls `updateDetails(...)`.
- `PUT /api/v1/driver/profile/emergency-contact` — body `{ name, relationship, phone, address }`,
  calls `updateEmergencyContact(...)`.
- `PUT /api/v1/driver/profile/marketing-preferences` — body `{ sms, call, email, push, chatApps }`
  (all booleans, independently settable, no validation beyond type), calls
  `updateMarketingPreferences(...)`.
- `POST /api/v1/driver/profile/consents/terms`, `.../privacy`, and `.../code-of-conduct` — three
  separate endpoints (each a single explicit action, matching how Grab's own consent screen has
  individually-checkable items) calling `acceptTerms()`/`acceptPrivacy()`/`acceptCodeOfConduct()`.
- `POST /api/v1/driver/profile/declarations/good-standing` — calls `declareGoodStanding()`.
- `POST /api/v1/driver/profile/submit` — calls `submit()`; the `DomainException` on incomplete
  data already maps to 422 via the existing `GlobalExceptionHandler`.
- `GET /api/v1/driver/profile` — returns current state (all fields, `submitted` flag) so the app
  can resume an interrupted onboarding across app restarts.

Migration: new Flyway version, `driveridentity.driver_profile` table, `grant select, insert,
update, delete ... to amansi_app` (same explicit-grant convention as every other migration in
this codebase since `V5`).

## Mobile: shared design-system additions needed

`packages/design_system` currently has `AmansiButton`, shimmer widgets, tokens, and the new
`AmansiLogo`. This work needs:
- `AmansiTextField` — adaptive (Cupertino text field on iOS, Material on Android), used by every
  phone/OTP/ID-number input.
- `AmansiScaffold` / `AmansiAppBar` — adaptive page chrome (Cupertino nav bar vs. Material app
  bar), so individual screens never hand-roll a `Scaffold` vs `CupertinoPageScaffold` check.
  (Both apps currently use a bare `MaterialApp`/`Scaffold` from the frontend-foundation plan —
  README already flagged this as a known gap for "the first real screen" to fix; this is that
  screen.)
- `AmansiDocumentUploadTile` — the "dashed border, camera icon, tap to upload" pattern seen
  repeatedly in Grab's ID/license upload screens; wraps platform image-picker access.
- `AmansiProgressTracker` — the vertical checkmark/in-progress/pending step list used on the
  Grab "while waiting" status screen, generalized to N steps.
- i18n: add `flutter_localizations` + `intl`, English and French ARB files only (per the
  confirmed EN/FR-only requirement) — no other locale, and the app's locale resolution falls back
  to English if the device locale is neither.
- A real HTTP client layer: `dio` (or `http`) + one repository per backend module the app talks
  to (`CustomerAuthRepository`, `DriverAuthRepository`, `DriverProfileRepository`), each a thin
  typed wrapper over the actual REST endpoints already built — no `core`/shared API-client
  package yet per the frontend-foundation plan's own YAGNI stance (still true: only two apps and
  one small endpoint set each, a shared client package would be premature).

## Mobile: Customer app screens

Referenced from Meituan Takeaway's confirmed login flow: single primary phone-number entry with
one big CTA, a required consent checkbox, small secondary social-login icons below (Meituan uses
WeChat + Apple; Amansi substitutes Google + Apple per its own confirmed auth model — the pattern
being borrowed is the *hierarchy*, not the literal providers).

1. **Splash** → routes to Phone screen (always; no "skip if logged in" logic yet since no token
   persistence work is in this spec — see Open Items).
2. **Phone entry** — `AmansiTextField` (phone, E.164-formatted as typed), consent checkbox
   (static placeholder ToS/Privacy links — real legal copy doesn't exist yet, flagged as an open
   item), primary CTA "Send code" → `POST /api/v1/customer/auth/otp/request`. Secondary: "Continue
   with Google" / "Continue with Apple" buttons below a divider.
3. **OTP verify** — 6-digit code input, auto-advance per digit, "Didn't receive it? Resend" (a
   live countdown mirroring Grab's "00:28" pattern, disabled until it expires) →
   `POST /api/v1/customer/auth/otp/verify`. On success: store token pair, go to Home.
4. **Google/Apple sign-in** — native platform sign-in SDK flow, then
   `POST /api/v1/customer/auth/google` or `/apple`. Two outcomes:
   - `phoneVerificationRequired: false` → store tokens, go to Home.
   - `phoneVerificationRequired: true` → go to **Phone-link entry** (same UI as step 2 but posts
     to `/verify-phone/otp/request` with the `verificationToken` as the bearer token) → **Phone-
     link OTP verify** (same UI as step 3, posts to `/verify-phone/otp/verify`) → Home.
5. **Home** — unchanged existing shimmer placeholder from the frontend-foundation plan; this spec
   does not add real content here.

Every network-triggering action shows a loading state on the CTA itself (not a full-screen
spinner) and a clear inline error message on failure, mapped from the backend's `ProblemDetail`
`detail` field (rate-limited → "Too many attempts, try again in a few minutes", expired code →
"Code expired, request a new one", wrong code → "Incorrect code", validation failure → the
field-level message).

## Mobile: Driver app screens

**Login** (identical structure to Customer's phone+OTP, steps 1-3 above, minus Google/Apple —
Driver never has social login): Splash → Phone entry → OTP verify →
`POST /api/v1/driver/auth/otp/verify`. Response branches on `approved`:
- `true` → store full token pair, go to Home.
- `false` → store the `ONBOARDING`-purpose `statusToken`, go to **Onboarding entry**.

**Onboarding** (Grab Driver-referenced, confirmed via Mobbin research — see the flow's 37-screen
"Applying to be a GrabCar driver" and its "Requirements"/"Completing registration" sub-flows):

1. **Onboarding entry / requirements gate** — adapts Grab's eligibility-gate pattern: a plain
   list of what's needed ("A valid national ID", "A valid driving license", "A registered
   vehicle") with a single "Get Started" CTA — no Yes/No qualifying questions like Grab's
   Singapore-specific ones (no equivalent Amansi business rule exists for those yet), just an
   informational gate.
2. **Profile photo** — Grab's exact requirements-card pattern: green-check "do" list ("Clear
   front-facing photo, plain background", "Include your upper body", "Dress appropriately"),
   red-X "don't" list ("No sunglasses or face coverings", "Not blurry or overexposed"),
   `AmansiDocumentUploadTile` (camera capture, not gallery-only, matching Grab's "Take Photo"
   CTA) → `POST /api/v1/driver/profile/documents/PROFILE_PHOTO`.
3. **National ID** — heading "National ID", two `AmansiDocumentUploadTile`s (front/back) →
   `POST .../NATIONAL_ID_FRONT` / `.../NATIONAL_ID_BACK`, plus an `AmansiTextField` for the ID
   number → `PUT /api/v1/driver/profile`. Save/Next footer, matching Grab's pattern. Free-text
   field, no format regex — Mali's national ID (NINA/CIN) format isn't confirmed in any governing
   document (see Open Items), unlike Singapore's fixed NRIC pattern.
4. **Driving license** — identical structure to step 3, two upload tiles, no text field (no
   equivalent "license number" field requested — matches Grab, which doesn't collect one either
   on this screen; the photos alone suffice for this plan's scope).
5. **Vehicle type & registration** — single-select list (`AmansiButton`-styled options, not a
   bottom sheet modal like Grab's — three options fit inline): Motorcycle, Bicycle, Car. When
   Motorcycle or Car is selected, the same screen reveals plate number (`AmansiTextField`),
   vehicle color (`AmansiTextField`), and an `AmansiDocumentUploadTile` for the vehicle
   registration document — labeled "Carte Grise", the term actually used in Mali, not Singapore's
   "Vehicle Log Card" — plus a separate, clearly-optional `AmansiDocumentUploadTile` for a
   commercial/professional driving permit (labeled "Commercial driving permit (if you have one)")
   → `PUT /api/v1/driver/profile` for the text fields, `POST .../documents/VEHICLE_REGISTRATION`
   and `POST .../documents/COMMERCIAL_PERMIT` for the two uploads.
6. **Emergency contact** — `AmansiTextField`s for name, relationship (free text, no dropdown —
   a fixed relationship list isn't sourced from any governing document), phone (E.164), and
   address (optional) → `PUT /api/v1/driver/profile/emergency-contact`.
7. **Consents** — five individually-checkable rows: Terms of Service, Privacy Policy, and Code of
   Conduct (three legal consents, all required — matching Grab's per-item checkbox pattern,
   scaled to what Amansi actually has today rather than Grab's five product-line-specific
   agreements), then a divider, then "Offers from Amansi" with five independent marketing
   channel toggles (SMS / Call / Email / Push / Chat Apps — all optional, off by default), then a
   single good-standing declaration checkbox ("I declare that my documents are genuine and that I
   have no serious pending traffic or criminal offenses" — replacing Singapore's demerit-point
   screenshot, required). Each legal-consent and declaration check calls its own endpoint
   immediately (not batched), so partial progress survives an app restart; marketing toggles are
   saved together via `/marketing-preferences` on change.
8. **Review & submit** — a read-only summary of everything entered (thumbnails of every uploaded
   document, the ID number, vehicle details, emergency contact, consent checkmarks), primary CTA
   "Submit application" → `POST /api/v1/driver/profile/submit`. A 422 (incomplete) surfaces
   field-level errors and routes back to whichever step is missing data.
9. **Pending review** — adapts Grab's "while waiting" tracker, with the training step removed
   (2 steps, not 3, matching the "no training courses" decision):
   `AmansiProgressTracker` — ✅ "Application submitted", 🟢 "Under review by our team". No CTA;
   this screen polls `GET /api/v1/driver/auth/status` on a reasonable interval (e.g. every 30s
   while the screen is visible) and re-routes automatically the moment status changes.
10. **Approved** → routes to Home (driver must re-authenticate via a fresh OTP verify to obtain a
   real `ACCESS` token pair, since the `ONBOARDING` token never grants one — the pending-review
   screen's poll, on detecting `APPROVED`, prompts a silent re-verify using the phone number
   already on file rather than asking the driver to type it again... **actually, re-examine:**
   the existing `/driver/auth/status` endpoint doesn't re-issue a token; only
   `/driver/auth/otp/verify` does. The pending-review screen must therefore prompt the driver to
   re-request and re-enter an OTP once approved, exactly like a normal login — this is a real UX
   rough edge inherited from the existing (already-shipped, Task 11/12) status/approval design,
   not something this spec can silently paper over. **Open item, flagged below.**
11. **Rejected** — no Grab reference exists for this state (confirmed unavailable in Mobbin after
    multiple searches); designed fresh: a clear, non-alarmist message ("Your application wasn't
    approved this time"), no fabricated reason (the backend doesn't capture one), and a "Contact
    support" CTA (a `mailto:`/external link, not an in-app chat — in-app support chat is
    explicitly deferred). No resubmission path, matching the backend's terminal `REJECTED` state.

## Testing strategy

Backend: `DriverProfile` domain unit-tested framework-free (submit() validation, in particular).
`DriverProfileRepositoryImpl`, `DriverProfileController` integration-tested with real
Testcontainers Postgres, exactly like every prior task. `InMemoryDocumentStorage` used in every
test (never `CloudinaryDocumentStorage`, never a real network call) — mirrors the
`LoggingOtpSender` precedent from Task 3.

Mobile: widget tests for each new shared component (`AmansiTextField`, `AmansiDocumentUploadTile`,
`AmansiProgressTracker`) in `packages/design_system`. Integration/widget tests per screen in each
app verifying the correct repository call happens on the correct user action and the correct
next-screen navigation occurs on each response shape (success, each documented error).

## Open items requiring a decision before or during implementation

1. **Approved-driver re-authentication UX rough edge** (see step 9 above) — the pending-review
   screen cannot silently promote an `ONBOARDING` token to a real `ACCESS` token pair; the driver
   will need to re-enter their phone/OTP once approved. Acceptable as-is, or should
   `DriverAuthenticationService` gain a way to exchange a still-valid `ONBOARDING` token for a
   full pair once status flips to `APPROVED` (avoiding a second OTP round-trip)? This is a small
   addition if wanted, but changes the already-shipped Task 11 service's public contract.
2. **Legal copy** (Terms of Service, Privacy Policy text/links) doesn't exist yet anywhere in the
   project — screens reference placeholder links until real copy is provided.
3. **Vehicle type list** (Motorcycle/Bicycle/Car) is this spec's own reasonable default for the
   Mali market, not sourced from any governing document — confirm or adjust before building.
4. **National ID (NINA/CIN) format** — the `nationalIdNumber` field is free text with no
   validation regex. Mali's national ID system (NINA, issued via RAVEC) has a real format, but
   it isn't confirmed in any governing document; add `@Pattern` validation once confirmed.
5. **Commercial/professional driving permit legal requirement** — added 2026-09-18 as the Malian
   analogue to Singapore's PDVL/TDVL, but *whether Mali (or Amansi's other target markets) legally
   requires a separate professional permit for ride-hailing/delivery driving is unconfirmed*. Built
   as a fully optional, never-required document slot (`COMMERCIAL_PERMIT`) precisely so this
   uncertainty doesn't block submission; if a real legal requirement is later confirmed, `submit()`
   should be updated to require it conditionally (likely by vehicle type or region).
6. **Good-standing declaration wording** — added 2026-09-18 as the replacement for Singapore's
   demerit-point (DIPS) screenshot requirement, which has no confirmed African equivalent. The
   current wording ("no serious pending traffic or criminal offenses") is a placeholder pending
   legal review, same status as the ToS/Privacy Policy/Code of Conduct copy in item 2 above.
7. **Emergency contact relationship** is free text, not a fixed dropdown (Grab's reference used a
   fixed list) — no governing document defines Amansi's own relationship taxonomy; confirm if a
   fixed list is wanted later.
