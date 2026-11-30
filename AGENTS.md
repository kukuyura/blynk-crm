# AGENTS.md — BLYNK CRM

## Product

BLYNK — CRM + online booking for beauty masters, with an AI assistant (Yandex AI Studio). Domain: `blynk-crm.ru`. Hosting: shared Yandex Cloud VM (do not disrupt other projects).

## Read first

- `docs/00-index.md` for map
- Only the `docs/0x-*.md` files relevant to the current slice
- `docs/09-vibe-coding.md` for workflow

## Hard rules

1. One vertical slice per session; small diffs.
2. AI never invents prices or slots — tools/API only; booking needs explicit user confirm.
3. Slot double-booking must be impossible (app check + DB constraint).
4. On the shared VM: isolate under `/opt/blynk` or equivalent; separate nginx `server_name`; no global toolchain breakage.
5. Secrets only in env; never commit keys.
6. Russian product UI copy; code/identifiers in English.
7. Out of scope: custom neural net, app store publish, full accounting, every third-party integration.

## Stack direction

PostgreSQL · HTTP API · Web/PWA client · Yandex AI Studio · static landing in `/landing`.

## Done means

Acceptance criterion from the slice brief is verified (manual or test), not “code compiles”.
