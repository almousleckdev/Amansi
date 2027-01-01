# Deployment

The backend, PostgreSQL (PostGIS) and Redis run on Railway. The Next.js apps and the Android apps are built by GitHub Actions.

## Railway

Create one Railway project with three services.

| Service | Source | Notes |
|---|---|---|
| `postgres` | Railway PostGIS template (`ghcr.io/railwayapp-templates/postgis-ssl`) | The migrations run `create extension postgis`, so a plain Postgres image will not work. |
| `redis` | Railway Redis | Holds OTP codes, rate limits and chat presence. |
| `backend` | This repository, root directory `backend` | Builds `backend/Dockerfile`; `backend/railway.json` sets the health check on `/actuator/health/readiness`. |

Turn on "Wait for CI" on the `backend` service so a deploy starts only after the `backend` workflow passes.

### One-time database roles

The migrations grant privileges to two roles by name, so both must exist before the first deploy.

```sh
export DATABASE_URL="<postgres service DATABASE_PUBLIC_URL>"
export AMANSI_APP_DB_PASSWORD="<new strong password>"
export AMANSI_ADMIN_DB_PASSWORD="<another strong password>"
backend/deploy/create-roles.sh
```

The script is idempotent and also rotates the two passwords when run again.

### Backend variables

Set these on the `backend` service. `${{postgres.X}}` and `${{redis.X}}` are Railway reference variables.

| Variable | Value |
|---|---|
| `SPRING_PROFILES_ACTIVE` | `prod` |
| `SPRING_DATASOURCE_URL` | `jdbc:postgresql://${{postgres.RAILWAY_PRIVATE_DOMAIN}}:5432/${{postgres.PGDATABASE}}` |
| `SPRING_DATASOURCE_USERNAME` | `amansi_app` |
| `SPRING_DATASOURCE_PASSWORD` | the `AMANSI_APP_DB_PASSWORD` used above |
| `SPRING_FLYWAY_URL` | same as `SPRING_DATASOURCE_URL` |
| `SPRING_FLYWAY_USER` | `${{postgres.PGUSER}}` |
| `SPRING_FLYWAY_PASSWORD` | `${{postgres.PGPASSWORD}}` |
| `AMANSI_ADMIN_DATASOURCE_USERNAME` | `amansi_admin` |
| `AMANSI_ADMIN_DATASOURCE_PASSWORD` | the `AMANSI_ADMIN_DB_PASSWORD` used above |
| `SPRING_DATA_REDIS_URL` | `${{redis.REDIS_URL}}` |
| `AMANSI_JWT_SECRET` | 32+ random characters |
| `AMANSI_SUPER_ADMIN_USERNAME`, `AMANSI_SUPER_ADMIN_PASSWORD` | first platform admin, used only while the admin table is empty |
| `AMANSI_GOOGLE_CLIENT_ID` | the Web OAuth client ID the apps request ID tokens for (see Google Sign-In) |
| `AMANSI_APPLE_CLIENT_ID` | `com.amansi.user`, the bundle ID of the iOS app. When it is empty, Apple sign-in answers with an internal error |
| `AMANSI_CLOUDINARY_CLOUD_NAME`, `AMANSI_CLOUDINARY_API_KEY`, `AMANSI_CLOUDINARY_API_SECRET` | image storage |
| `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`, `STRIPE_PUBLISHABLE_KEY` | payments |
| `AMANSI_FIREBASE_CREDENTIALS_JSON` | the whole Firebase service account JSON, pasted as the value |
| `AMANSI_MAIL_HOST`, `AMANSI_MAIL_PORT`, `AMANSI_MAIL_USERNAME`, `AMANSI_MAIL_PASSWORD`, `AMANSI_MAIL_FROM_ADDRESS`, `AMANSI_MAIL_FROM_NAME` | SMTP server used for restaurant emails (application received, approved, rejected, suspended, reactivated, deactivated). Without a host, emails are only logged. Gmail needs smtp.gmail.com, port 587 and an app password. Railway opens the SMTP ports (465, 587) on the Pro plan only; on a smaller plan every email ends in `Connect timed out`. |
| `AMANSI_VENDOR_PANEL_URL`, `AMANSI_SUPPORT_EMAIL` | the "Open my dashboard" link in those emails and the support address they mention. The URL must be the public `https` address of the vendor panel: with the `prod` profile the backend refuses to start if it points to `localhost`, a local address or plain `http`. Left empty, the emails simply have no button |
| `AMANSI_SUPPORT_PHONE`, `AMANSI_SUPPORT_EMERGENCY_PHONE` | support numbers shown in the apps |
| `AMANSI_ROUTING_PROVIDER` | `google` with `AMANSI_GOOGLE_ROUTES_API_KEY` for production, or `osrm`. The default OSRM address is a public demo server, not meant for production |
| `AMANSI_REFERRAL_LINK_BASE_URL`, `AMANSI_REFERRAL_TOKEN_SECRET` | invitation links and signing key |
| `AMANSI_ENFORCE_DELIVERY_AREA` | `true` |
| `AMANSI_NEARBY_RADIUS_METERS` | `10000`, how far a restaurant may be to appear in the customer list and to deliver. It replaces each restaurant's own radius |
| `AMANSI_ARRIVAL_RADIUS_METERS` | `200` |

**SMS codes.** Codes are sent by the Orange SMS API when `AMANSI_SMS_PROVIDER=orange` with `AMANSI_ORANGE_AUTHORIZATION_HEADER`, `AMANSI_ORANGE_TOKEN_URL`, `AMANSI_ORANGE_SMS_URL`, `AMANSI_ORANGE_SENDER_NUMBER` and `AMANSI_ORANGE_SENDER_NAME` set. The `otp-log` profile (`SPRING_PROFILES_ACTIVE=prod,otp-log`) writes codes to the backend logs instead; never use it with real users. Whether staging already runs the Orange sender is not recorded here: confirm it (`docs/RISK_REGISTER.md` risk 2). OTP request limits are an open finding (`REVIEW.md` SEC-004).

**WebSocket origins.** The browser panels open WebSocket connections (chat, live rider map). The backend accepts only the origins in `AMANSI_REALTIME_ALLOWED_ORIGIN_PATTERNS` (property `amansi.realtime.allowed-origin-patterns`), which defaults to localhost. Set it to the admin and vendor panel origins (`https://admin.naddinaexpress.com`, `https://vendor.naddinaexpress.com`). Mobile apps send no origin and are not affected. Whether staging has it set is unverified (`REVIEW.md` WS-001).

The `prod` profile refuses to start while the JWT secret or a database password is still a development default. Railway injects `PORT`; the profile binds to it.

Stripe webhook endpoint: `https://<backend domain>/api/v1/payments/webhooks/stripe`; set `STRIPE_WEBHOOK_SECRET` from that endpoint.

Table QR codes: the printed cards open `https://naddinaexpress.com/t/{code}` (`AMANSI_TABLE_LINK_BASE_URL` on the backend, only if the domain changes). Deploy the website before the first card is printed. Build it with `NEXT_PUBLIC_ANDROID_APP_FINGERPRINTS`, the SHA-256 fingerprints of the Android signing certificates separated by commas (Play Console, App integrity); until then an Android phone opens the website instead of the app. For iPhones, switch on Associated Domains for `com.amansi.user` in the Apple developer account.

Voice calls (LiveKit Cloud): set `AMANSI_LIVEKIT_URL` (starts with `wss://`), `AMANSI_LIVEKIT_API_KEY` and `AMANSI_LIVEKIT_API_SECRET` together, or none of them: with only some, the backend refuses to start. Use a separate LiveKit project for each environment. In the project, switch off "Automatically create rooms on participant join" and add the webhook `https://<backend domain>/api/v1/webhooks/livekit`, signed with the same API key. Without the webhook a call still connects, because the backend also asks LiveKit every second while a call is connecting. Calls stay off until `AMANSI_CALLS_ENABLED=true`; do not set it before the apps can call.

Switching calls on, in this order: (1) set the LiveKit and Apple push values, (2) publish both apps, (3) set `AMANSI_CALLS_ENABLED=true`, (4) after most people have updated, set `AMANSI_HIDE_PHONE_NUMBERS=true`. From step 4 the customer and the rider no longer receive each other's number, and an app that was not updated can no longer call by phone. Setting it back to `false` undoes step 4. Do not switch calls off while numbers are hidden: the two could then only write to each other.

Ringing on an iPhone: set `AMANSI_APNS_KEY` (the content of the `.p8` file, line breaks may be written as `\n`), `AMANSI_APNS_KEY_ID` and `AMANSI_APNS_TEAM_ID` together, or none of them: with only some, or with an unreadable key, the backend refuses to start. Without them an iPhone cannot be called, Android still can. The key must allow Sandbox and Production. Android ringing uses the Firebase credentials already set.

## Domain and services

The domain is `naddinaexpress.com`, bought and managed on Railway. Each service has its own custom domain, a DNS record on the Railway DNS page, and the target port that its deploy log prints (`8080` for all of them).

| Service | Address | Source |
|---|---|---|
| `website` | `naddinaexpress.com` and `www.naddinaexpress.com` | Root directory `/web/amansi`, Dockerfile builder |
| `admin` | `admin.naddinaexpress.com` | Repository root, `RAILWAY_DOCKERFILE_PATH=web/Dockerfile.panel`, `APP=admin` |
| `vendor` | `vendor.naddinaexpress.com` | Repository root, `RAILWAY_DOCKERFILE_PATH=web/Dockerfile.panel`, `APP=vendor` |
| backend | `api.naddinaexpress.com` | Root directory `/backend`, Dockerfile builder |

The `NEXT_PUBLIC_*` variables are baked in when a web service is built. Change one, then redeploy that service. The admin and vendor builds need `NEXT_PUBLIC_API_BASE_URL=https://api.naddinaexpress.com`.

Backend variables for the new domain: `AMANSI_VENDOR_PANEL_URL=https://vendor.naddinaexpress.com`, `AMANSI_SUPPORT_EMAIL=support@naddinaexpress.com`, `AMANSI_SUPPORT_PHONE=+22369654108`, `AMANSI_SUPPORT_EMERGENCY_PHONE=+22394448996`, `AMANSI_REFERRAL_LINK_BASE_URL=https://naddinaexpress.com/r`. The Stripe webhook address must be changed to the new backend address, and the `API_BASE_URL` variable of the GitHub `staging` environment too.

## Google Sign-In (Android)

Google Sign-In uses Google Cloud project `484281872426`. It holds the Android OAuth client for `com.amansi.user` (debug SHA-1 `2A:33:F0:B8:05:67:95:41:B5:F7:E4:E9:CA:EA:70:63:6E:B4:33:D6`) (client `484281872426-kn2qju5g347u6cvqbi819c405a8qs9f7`) and the Web client `484281872426-solemale7mac4dt1rie7pqalh4dt1uhm`.

1. Put the Web client ID in `apps/user/env/*.json` as `GOOGLE_SERVER_CLIENT_ID` and in `AMANSI_GOOGLE_CLIENT_ID` on the backend (`backend/.env`, Railway). They must be identical, because the backend checks the token audience.
2. For each release keystore and for the Play App Signing certificate, create an Android OAuth client in the same project with package `com.amansi.user` and that SHA-1.
3. In APIs & Services, OAuth consent screen, add test users while the app is in Testing, or publish it.

The Web client ID is public and is the app's default, so a plain `flutter build --release` has it too.

## Apple Sign-In (iOS)

1. In the Apple Developer account, enable "Sign in with Apple" for the App ID `com.amansi.user`. The app already declares it (`apps/user/ios/Runner/Runner.entitlements`).
2. Set `AMANSI_APPLE_CLIENT_ID=com.amansi.user` on the backend.

Firebase does not need the Google provider enabled for this flow; the `oauth_client` list in `google-services.json` can stay empty.

## Maps

`MAPS_API_KEY` (`apps/*/android/local.properties` or the environment) feeds the Android manifest. Restrict the key in Google Cloud to **both** Android packages, `com.amansi.user` and `com.amansi.rider`, each with the SHA-1 of every certificate that signs a build (each developer's debug key, the release key and Google Play's own signing key), and enable Maps SDK for Android. A package or certificate that is missing gives a blank map with only the Google logo. `PLACES_API_KEY` (dart define) needs the Places API and must allow `com.amansi.vendor` too, which uses it for the address search of the registration. A release build of the customer app stops without it, on Android and iPhone: build with `--dart-define-from-file=env/prod.json`.

## Push notifications

- Backend: `AMANSI_FIREBASE_CREDENTIALS_JSON`. Without it the backend logs pushes instead of sending them.
- Android: the notification channel `amansi_alerts`, the small icon `ic_stat_notification` and the accent colour are declared in the manifest. Replace the placeholder vector with the monochrome Amansi mark before release.
- Send a test from Firebase console → Messaging to a device token to confirm delivery.

## Android release

Create a keystore once and keep it out of the repository:

```sh
keytool -genkeypair -v -keystore amansi-release.keystore -alias amansi -keyalg RSA -keysize 2048 -validity 10000
```

Locally, put `storeFile`, `storePassword`, `keyAlias` and `keyPassword` in `apps/<app>/android/key.properties`. In CI the `android-release` workflow reads these GitHub secrets:

`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `user_GOOGLE_SERVICES_JSON`, `user_FIREBASE_OPTIONS_DART`, `rider_GOOGLE_SERVICES_JSON`, `rider_FIREBASE_OPTIONS_DART` (base64 each), `MAPS_API_KEY`, `PLACES_API_KEY`

and these environment variables: `API_BASE_URL`, `GOOGLE_SERVER_CLIENT_ID`.

The `flutter` workflow needs `USER_GOOGLE_SERVICES_JSON`, `USER_FIREBASE_OPTIONS_DART`, `RIDER_GOOGLE_SERVICES_JSON`, `RIDER_FIREBASE_OPTIONS_DART` and `MAPS_API_KEY`, because those files are not committed.

## Local stack

```sh
cp .env.example .env
docker compose up --build
```

Backend on 8080, admin on 3000, vendor panel on 3001, public site on 3002.

## Crash reporting

Both mobile apps send crashes and uncaught errors to Firebase Crashlytics (shared package `packages/crash_reporting`). Collection is on only in release builds; debug runs report nothing. Android uploads its mapping file through the `com.google.firebase.crashlytics` Gradle plugin on release builds. For iOS, add the Crashlytics "Upload dSYMs" run script phase in Xcode before the first App Store build so stack traces are readable. Crashes then appear in Firebase console → Crashlytics for project `amansi-401c3`. Test once with a release build by forcing a crash and checking the console. The backend and the web apps have no error monitoring yet.
