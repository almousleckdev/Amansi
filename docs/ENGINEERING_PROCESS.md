# Engineering process

How Amansi changes are specified, built, reviewed, released and operated. `CLAUDE.md` holds the rules Claude follows; this document is the procedure everyone follows.

## Roles

| Role | Who | Does |
|---|---|---|
| Project Owner | the repository owner | Approves specs, reviews risky changes, commits, pushes, opens and merges pull requests |
| Claude | the AI assistant | Writes specs, code, tests and docs in the working tree, runs checks, reports. Never commits or pushes |

## Change lifecycle

1. **Spec.** A short written spec: goal, rules, what is out of scope, open questions. Stored in `docs/` (or the pull request description for small changes). The Project Owner approves it.
2. **Branch.** One branch per concern, named `feat/…`, `fix/…`, `chore/…`, `docs/…`, created from an up-to-date `main`.
3. **Build.** Code and tests together, in small steps, following the layering and one-type-per-file rules in `CLAUDE.md`.
4. **Check locally in a clean state.** The same commands as CI (see below), run from a clean checkout so nothing depends on the developer's machine.
5. **Pull request.** The template is filled in completely. Size limit: about 400 changed lines; split otherwise.
6. **CI.** Every required check is green. A red check is fixed at its cause.
7. **Review.** The Project Owner reads the pull request. Changes to money, authentication, deletion, permissions and migrations get a line-by-line review.
8. **Merge.** Squash merge into `main` by the Project Owner. The branch is deleted.
9. **Release.** See the release section.

## The checks (what CI runs)

| Area | Commands |
|---|---|
| Backend | `cd backend && ./mvnw -B verify` (needs Docker for Postgres and Redis containers) |
| Flutter packages | `flutter pub get && flutter analyze && flutter test` in each of `packages/*` |
| Flutter apps | the same in `apps/user` and `apps/rider`; `flutter analyze` must report no issue at all, infos included |
| Web panels | `pnpm install --frozen-lockfile`, then `lint`, `next typegen`, `typecheck`, `test`, `build` with `NEXT_PUBLIC_API_BASE_URL` set |
| Website | the same in `web/amansi` with `tsc --noEmit` and `build` |

Backend integration tests share one Postgres and one Redis container for the whole run. A test helper never opens a new database connection per statement (that costs a full password handshake each time and made the suite more than twice as slow): seed helpers use `SeedDataSource`, a small shared pool. A new helper that talks to the database follows the same rule.

A test never relies on the machine it runs on: no time zone, no local Redis or Postgres, no local files, no network.

## Tests that must exist

- **Money, orders, deletion, authentication, tenant isolation:** unit tests for the rules and integration tests through the real database. Cover refusals and failure paths, not only success.
- **Every endpoint:** authentication required, another actor refused, validation, and the main error codes.
- **Every screen with a decision:** loading, empty, error and success states, on Android and iOS.
- **Every migration:** applies on an empty database and on a copy of staging.

## Releases

1. Version bump (`pubspec.yaml`, backend version) and release notes.
2. Deploy to **staging** (Railway + Stripe test mode). Run the real-device checklist below.
3. Record the commit that was built, the version, the date and the person who tested.
4. Promote to production only with the Project Owner's approval. Keep the previous version available for rollback.

Rollback: redeploy the previous Railway deployment, or ship the previous app version. A migration is never edited after it was applied; a bad migration is fixed with a new one.

## Real-device checklist (before every release)

Run on one Android and one iOS device, with staging.

- [ ] Sign up with a phone number and a code; sign in again with the password.
- [ ] Customer: browse as a guest, sign in, add to cart, pay with a Stripe test card, follow the order.
- [ ] Restaurant (panel): accept, prepare, mark ready.
- [ ] Rider: go online, receive the offer, pick up, deliver with the customer's code.
- [ ] Customer: tip the rider; the rider sees the tip in earnings.
- [ ] Refund path: cancel an order before pickup.
- [ ] Chat between customer, restaurant, rider and support; push notifications arrive with the app closed.
- [ ] Delete an account with the password, and check the data is gone and the phone number can register again.
- [ ] Live tracking: with a delivery active, lock the rider phone for 10 minutes and use another app; the customer app and the vendor panel keep showing the rider moving (the scooter glides, no jumps backwards). Turn on airplane mode for 20 seconds and turn it off: the marker catches up. Deliver: the vendor map closes.
- [ ] Both languages (French first) and a small phone screen.
- [ ] Airplane mode and a slow connection show a clear message.

## Secrets and environments

- Local, staging and production have different databases, keys and secrets. Stripe stays in test mode until the Project Owner approves live keys.
- A secret never goes into git, a chat, a screenshot or a log. If one is exposed it is rotated at once.
- GitHub secrets live in a named environment (`staging`, `production`), not in the code.

## Operating the system

- Error monitoring and alerts for the backend and the panels, uptime checks on `/actuator/health`, and log search.
- Database backups with a tested restore, on a schedule.
- A named person is on call during each release window.

## Branch protection and pull requests

Settings are applied by the Project Owner in GitHub (Settings → Rules → Rulesets): protect `main`, require a pull request and these checks: `verify` (backend), `apps (user)`, `apps (rider)`, `packages (chat)`, `packages (design_system)`, `packages (env_config)`, `packages (push_messaging)`, `panels (admin)`, `panels (vendor)`, `site`. Block direct pushes and force pushes, require the branch to be up to date, and delete merged branches. The pull request template is `.github/pull_request_template.md`.

GitHub enforces these rules on a private repository only with a paid plan (Pro or Team). Until then the ruleset is saved but inactive, and the rule is kept by discipline plus a local hook: `git config core.hooksPath scripts/git-hooks` installs `scripts/git-hooks/pre-push`, which refuses any push to `main`. The hook protects one machine only; move to a paid plan to enforce it for real.
