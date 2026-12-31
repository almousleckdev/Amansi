# Engineering process

How Amansi changes are specified, built, reviewed, released and operated. `CLAUDE.md` holds the rules Claude follows; this document is the procedure everyone follows.

## Where each rule lives

Each kind of rule has one authoritative document. Other documents reference it and do not keep their own copy; if two documents disagree, the authoritative one wins and the other is corrected.

| Subject | Authoritative document |
|---|---|
| Code standards, architecture rules, Claude's behaviour, test-first development, definition of done | `CLAUDE.md` |
| Change lifecycle, CI checks, required tests, releases, real-device checklist, environments, branch protection | this document |
| Technical findings: ID, severity, evidence, remediation status, approved remediation sequence, verification record | `REVIEW.md` (the living audit) |
| Open risks that need an owner and a next action, including non-code risks (devices, store listings, legal, mailboxes) | `docs/RISK_REGISTER.md`, which cites `REVIEW.md` finding IDs and never restates their evidence |
| Business and money rules, domain model, tenancy | `docs/DOMAIN_MODEL.md`, `docs/MULTI_TENANCY.md`, `docs/FINANCIAL_LEDGER.md`, `docs/PRODUCT_REQUIREMENTS.md` |
| Module layout, stack, deployment | `docs/ARCHITECTURE.md`, `docs/IMPLEMENTATION_BLUEPRINT.md`, `docs/DEPLOYMENT.md` (`docs/DEPLOYMENT.md` wins on what is actually deployed where) |

Severity of a technical finding is set in `REVIEW.md`. Owner and next action of a risk are set in the register.

## Roles

| Role | Who | Does |
|---|---|---|
| Project Owner | the repository owner | Approves specs, reviews risky changes, commits, pushes, opens and merges pull requests |
| Claude | the AI assistant | Writes specs, code, tests and docs in the working tree, runs checks, reports. Never commits or pushes |

## Change lifecycle

1. **Spec.** A short written spec: goal, rules, what is out of scope, open questions, and the `REVIEW.md` findings the change touches. Stored in `docs/` (or the pull request description for small changes). The Project Owner approves it.
2. **Branch.** One branch per concern, named `feat/…`, `fix/…`, `chore/…`, `docs/…`, created from an up-to-date `main`.
3. **Build.** Tests first where practical (a bug fix starts with a test that reproduces it), then the smallest correct code, in small steps, following the layering, one-type-per-file and test-first rules in `CLAUDE.md`.
4. **Check locally in a clean state.** The same commands as CI (see below), run from a clean checkout so nothing depends on the developer's machine.
5. **Pull request.** The template is filled in completely. Size limit: about 400 changed lines; split otherwise.
6. **CI.** Every required check is green. A red check is fixed at its cause.
7. **Review.** The Project Owner reads the pull request. Changes to money, authentication, deletion, permissions and migrations get a line-by-line review. The pull request names every `REVIEW.md` finding it resolves or affects, with the test and command that prove it, and includes the matching `REVIEW.md` and `docs/RISK_REGISTER.md` updates.
8. **Merge.** Squash merge into `main` by the Project Owner. The branch is deleted.
9. **Release.** See the release section.

## The checks (what CI runs)

| Area | Commands |
|---|---|
| Backend | `cd backend && ./mvnw -B verify` (needs Docker for Postgres and Redis containers). CI runs the same tests in four parallel parts chosen by `backend/ci/list-test-shard.sh`; the `verify` check passes only when all four pass |
| Flutter packages | `flutter pub get && flutter analyze && flutter test` in each of `packages/*` |
| Flutter apps | the same in `apps/user`, `apps/rider` and `apps/vendor`; `flutter analyze` must report no issue at all, infos included |
| Web panels | `pnpm install --frozen-lockfile`, then `lint`, `next typegen`, `typecheck`, `test`, `build` with `NEXT_PUBLIC_API_BASE_URL` set |
| Website | the same in `web/amansi` with `tsc --noEmit` and `build` |

Backend integration tests share one Postgres and one Redis container for the whole run. A test helper never opens a new database connection per statement (that costs a full password handshake each time and made the suite more than twice as slow): seed helpers use `SeedDataSource`, a small shared pool. A new helper that talks to the database follows the same rule.

A test never relies on the machine it runs on: no time zone, no local Redis or Postgres, no local files, no network.

CI does not yet run dependency scanning, secret scanning or static security analysis (`REVIEW.md` OPS-003). Adding them belongs to the separately approved DevOps phase (`CLAUDE.md`), not to feature or remediation work. Until then, run `pnpm audit --prod` for web changes and record the result in the pull request.

## Tests that must exist

- **Money, orders, deletion, authentication, tenant isolation:** unit tests for the rules and integration tests through the real database. Cover refusals and failure paths, not only success.
- **Every endpoint:** authentication required, another actor refused, validation, and the main error codes.
- **Every screen with a decision:** loading, empty, error and success states, on Android and iOS.
- **Every migration:** applies on an empty database and on a copy of staging.

## Releases

1. Version bump (`pubspec.yaml`, backend version) and release notes.
2. Deploy to **staging** (Railway + Stripe test mode). Run the real-device checklist below.
3. Record the commit that was built, the version, the date and the person who tested.
4. Promote to production only with the Project Owner's approval, and only when the release gates in `REVIEW.md` section 17 for that stage (pilot or production) are met. Keep the previous version available for rollback.

Rollback: redeploy the previous Railway deployment, or ship the previous app version. A migration is never edited after it was applied; a bad migration is fixed with a new one.

## Real-device checklist (before every release)

Run on one Android and one iOS device, with staging. The first release also uses the detailed list in `docs/PHONE_TESTS.md`.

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

This is the target for production. None of it is in place yet (`REVIEW.md` OPS-001, OPS-002; risk 9). Monitoring infrastructure is planned and approved as its own phase (see `CLAUDE.md`, "DevOps and Observability"), never added inside unrelated feature work.

- Error monitoring and alerts for the backend and the panels, uptime checks on `/actuator/health`, and log search.
- Database backups with a tested restore, on a schedule.
- A named person is on call during each release window.

## Branch protection and pull requests

Settings are applied by the Project Owner in GitHub (Settings → Rules → Rulesets): protect `main`, require a pull request and these checks: `verify` (backend), `apps (user)`, `apps (rider)`, `packages (chat)`, `packages (design_system)`, `packages (env_config)`, `packages (push_messaging)`, `panels (admin)`, `panels (vendor)`, `site`. Block direct pushes and force pushes, require the branch to be up to date, and delete merged branches. The pull request template is `.github/pull_request_template.md`.

GitHub enforces these rules on a private repository only with a paid plan (Pro or Team). Until then the ruleset is saved but inactive, and the rule is kept by discipline plus a local hook: `git config core.hooksPath scripts/git-hooks` installs `scripts/git-hooks/pre-push`, which refuses any push to `main`. The hook protects one machine only; move to a paid plan to enforce it for real.
