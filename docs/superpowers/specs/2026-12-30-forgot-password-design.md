# Forgot password in the three apps

Status: **postponed by the Project Owner on 2026-12-30**. Not approved, nothing built (authentication change).

## Today

- No app has a "forgot password" link. The help sheet only says to sign in with a code.
- A signed-in customer can set a new password without the old one. An approved rider and a restaurant account cannot: the server accepts `password/set` from them only during the application. So a person who forgot the password keeps signing in by code and never gets a working password back.

## What the person sees

1. "Mot de passe oublié ?" under the password field of the password login, in the customer, rider and restaurant apps.
2. Phone number, then the code received by SMS.
3. New password, typed twice, at least 8 characters.
4. Signed in, on the usual first screen. A rider or a restaurant still under review lands on the waiting screen.

## Rules

- One new server call per app, `POST /api/v1/{customer|driver|vendor}/auth/password/reset`: phone number, code, new password. The code and the password are checked together, so a code alone changes nothing. A password that is too short does not use up the code.
- Codes are requested through the existing call, with its existing limits per number, per address and per day.
- A number without an account gets a clear answer after the right code. No account is created.
- A blocked, suspended, removed or deactivated account is refused exactly as at login.
- After the reset, **every other device of that account is signed out**. This follows the approved rule for a restaurant's password change.
- A staff member with a temporary password may use it too: owning the phone number is proof enough, and the temporary password stops working.
- The number and the password are never written to a log.

## Shared code

One "forgot password" screen flow in `packages/sign_in`, built from the existing phone, code and new-password layouts. The apps only connect it to their own server call.

## Not included

The web panels of the restaurants and the admins. Admin login is left alone (`REVIEW.md` SEC-002).

## Tests

Wrong, expired and reused code; short password; unknown number; blocked account; the old password stops working; other devices are signed out; the full flow in each app on both platforms.
