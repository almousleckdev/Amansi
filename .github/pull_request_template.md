## What and why

<!-- One or two sentences. Link the spec or the decision in docs/ if there is one. -->

## Type

- [ ] Feature
- [ ] Fix
- [ ] Refactor (no behaviour change)
- [ ] Migration
- [ ] CI / tooling
- [ ] Docs

## Risk

- [ ] Touches money, orders or delivery rules
- [ ] Touches authentication, sessions or account deletion
- [ ] Touches permissions or tenant isolation (`business_id`, RLS)
- [ ] Adds or changes a database migration
- [ ] Changes an API contract used by the apps or panels
- [ ] None of the above

If any box above is ticked, name the files to review line by line:

## Checklist

- [ ] The spec or the open questions are written down and approved
- [ ] The change is small (about 400 lines) and does one thing
- [ ] Tests were added or updated: behaviour, failure paths, and authorisation
- [ ] No test depends on this machine (time zone, local services, local data, network)
- [ ] All CI checks are green
- [ ] No comments, one type per file, layering respected (`CLAUDE.md`)
- [ ] No secret, key or personal data in code, tests, logs or screenshots
- [ ] Docs updated (`docs/`, `CLAUDE.md` if a rule changed)
- [ ] The app change was tried on Android and iOS (screens, French and English)
- [ ] Rollback is possible (and described below if it is not obvious)

## Evidence

**Verified** (what was run, and where):

**Not verified:**

**Assumed:**

## Rollback

<!-- How to undo this safely. -->
