# Google Play: closed testing

How to send the customer app (`com.amansi.user`) and the rider app (`com.amansi.rider`) to testers through Google Play, without a public release.

## One-time setup

1. A Google Play developer account. A personal account created after November 2023 must run a closed test with at least 12 opted-in testers for 14 days before it can publish to production; an organisation account does not.
2. An upload keystore (`keytool -genkeypair -v -keystore amansi-upload.jks -alias amansi -keyalg RSA -keysize 2048 -validity 10000`). Keep the file and its passwords out of git. Use Play App Signing.
3. A deployed HTTPS backend. The release workflow refuses to build with a non-HTTPS `API_BASE_URL`.
4. In Firebase and in the Google OAuth Android client, add the SHA-1 and SHA-256 of the **Play App Signing** key (Play Console → Setup → App signing), otherwise Google sign-in and push fail on Play builds.

## GitHub configuration (environment `staging`)

| Kind | Name | Content |
|---|---|---|
| Secret | `user_GOOGLE_SERVICES_JSON`, `rider_GOOGLE_SERVICES_JSON` | base64 of each app's `android/app/google-services.json` |
| Secret | `user_FIREBASE_OPTIONS_DART`, `rider_FIREBASE_OPTIONS_DART` | base64 of each app's `lib/firebase_options.dart` |
| Secret | `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | the upload keystore |
| Secret | `MAPS_API_KEY`, `PLACES_API_KEY` | Google Maps and Places keys |
| Variable | `API_BASE_URL` | `https://…` of the backend |
| Variable | `GOOGLE_SERVER_CLIENT_ID` | the Web client id used by Google sign-in |

## Build

Actions → **android-release** → Run workflow → pick `user` or `rider` and `staging`. The `.aab` is attached to the run. The build number is the run number, so each upload has a higher version code. Change `version:` in `pubspec.yaml` for a new user-facing version.

## Play Console, for each app

1. Create the app (free, default language French).
2. **App access:** give reviewers a test phone number and how to sign in (login is phone and OTP or password).
3. **Privacy policy:** `https://naddinaexpress.com/en/legal/privacy`.
4. **Data safety:** use the tables below.
5. **Content rating**, **Target audience** (18 and over), **Ads** (none), **Government apps** (no), **Financial features** (none declared: payments go through Stripe).
6. **Testing → Closed testing** (or **Internal testing**, up to 100 people, no review): create the track, upload the `.aab`, add release notes.
7. Create the tester list (Google account emails) or a Google Group, add it to the track, and send the **opt-in link** to the testers. They join, then install from Play.

Payments are Stripe test mode, so testers pay with Stripe test cards.

## Data safety answers

All data is encrypted in transit (HTTPS). Users can ask for deletion in the app (Profile → Delete account) and by email. Nothing is sold. Data is shared only with the service providers that run the app: Stripe (payments), Firebase (push and crash reports), Cloudinary (photos and voice messages), Google Maps (maps and addresses), and the SMS and email providers.

### Customer app

| Data | Collected | Purpose |
|---|---|---|
| Phone number, name, email | Yes | Account, sign-in, order contact |
| Approximate and precise location | Yes (only while the app is open, when the customer picks or uses their position) | Delivery address, nearby restaurants |
| Delivery addresses | Yes | Delivery |
| Purchase history, payment info | Order history yes; card data is handled by Stripe and never stored by Naddina | Orders, refunds |
| Photos | Optional (profile picture, review photos, chat images) | Profile, reviews, chat |
| Messages | Yes (chat with restaurants, riders, support) | Chat |
| Voice or sound recordings | Optional (voice messages recorded in a chat) | Chat |
| App activity | Restaurants viewed (footprint), searches not stored | Footprint |
| Device or other ids | Push token | Notifications |
| Crash logs and diagnostics | Yes, release builds only | Stability |

### Rider app

| Data | Collected | Purpose |
|---|---|---|
| Phone number, name | Yes | Account |
| Identity documents, vehicle documents, profile photo | Yes | Verification before approval |
| Precise location | Yes, only while the app is open and the rider is online | Dispatch, delivery tracking |
| Payout account reference | Yes (the Stripe account reference) | Withdrawals |
| Earnings and delivery history | Yes | Earnings |
| Messages and photos | Yes (chat with customers and support) | Chat |
| Voice or sound recordings | Optional (voice messages recorded in a chat) | Chat |
| Device or other ids | Push token | Notifications |
| Crash logs and diagnostics | Yes, release builds only | Stability |

Neither app requests background location, contacts, SMS or call logs.

## Short descriptions

**Customer app, French.** Commandez auprès des restaurants près de chez vous au Mali et suivez votre livraison en direct.
**Customer app, English.** Order from restaurants near you in Mali and follow your delivery live.
**Rider app, French.** Recevez des livraisons, suivez chaque étape et retirez vos gains avec Naddina Rider.
**Rider app, English.** Receive deliveries, follow each step and withdraw your earnings with Naddina Rider.

## Release notes for testers

**French.** Version de test. Les paiements utilisent le mode test de Stripe : utilisez une carte de test, aucun vrai paiement n'est effectué. Dites-nous ce qui ne va pas depuis Profil → Aide et assistance.
**English.** Test version. Payments use Stripe test mode: use a test card, no real payment is made. Tell us what is wrong from Profile → Help and support.
