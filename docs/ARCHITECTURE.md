# Architecture

AI Guard is a standard CTFd plugin: it is loaded from `CTFd/plugins/ai_guard`, registers a Flask blueprint, and
hooks the challenge-attempt API. It never forks CTFd and never patches its code.

## Components

```
                    ┌─────────────────────────────────────────────┐
  participant ─────▶│ POST /api/v1/challenges/attempt             │
                    │ GET  /api/v1/challenges/<id>                │
                    └───────────────┬─────────────────────────────┘
                                    │ after_request
                    ┌───────────────▼─────────────────────────────┐
                    │ __init__.py                                 │
                    │  • block_shamed_attempts (before_request)   │
                    │  • after_attempt / after_challenge_view     │
                    └───────┬─────────────────────┬───────────────┘
                            │                     │
                    ┌───────▼───────┐     ┌───────▼────────┐
                    │ detector.py   │     │ flags.py       │
                    │ scoring, hide │     │ honeypot match │
                    └───────┬───────┘     └────────────────┘
                            │
          ┌─────────────────┼──────────────────┐
   ┌──────▼──────┐   ┌──────▼──────┐    ┌──────▼──────┐
   │ models.py   │   │ notify.py   │    │ routes.py   │
   │ aiguard_*   │   │ webhook/tg/ │    │ admin pages │
   │ tables      │   │ e-mail      │    │ + JSON API  │
   └─────────────┘   └─────────────┘    └─────────────┘
```

| Module | Responsibility |
|---|---|
| `__init__.py` | `load(app)`: run migrations, register the blueprint and the honeypot flag type, install the hooks and inject the JS. |
| `config.py` | typed settings with defaults and bounds; default participant texts. |
| `detector.py` | the five signals, scoring, auto-hide, notices, admin actions. |
| `flags.py` | `HoneypotFlag` and the matching rules (exact, case-insensitive, regex). |
| `notify.py` | background delivery to webhook, Telegram and e-mail. |
| `routes.py` | the blueprint: admin pages, `/wall-of-shame`, `/ai_guard/api/*`. |
| `models.py` | SQLAlchemy models (below). |
| `assets/*.js` | admin polling and the participant notice/banner. |

## Request lifecycle

### Flag submission

1. CTFd authenticates the request (session cookie or `Authorization` token) and processes the attempt.
2. `after_attempt` fires for the attempt endpoint. It reads the response status and, only for
   `correct / incorrect / partial / already_solved`, calls `detector.process_attempt`.
3. `process_attempt` returns early when analysis is disabled, CTF is not running, the user is an admin, the
   challenge is unknown, or the account is trusted.
4. The account's `aiguard_states` row is locked with `SELECT … FOR UPDATE`, which serializes concurrent solves of
   one account (several gevent workers can process them at once).
5. `detect()` builds the list of signals; `apply_signals()` adds weights, writes one `aiguard_events` row per
   signal, and hides the account if the threshold is crossed.
6. The transaction commits; standings/session caches are cleared on a hide; external alerts are sent after the
   commit, in a background thread.

Every step after CTFd's own handling is wrapped in `try/except`: a plugin failure is logged and rolled back, the
participant still gets the normal CTFd answer.

### Challenge opening

`after_challenge_view` records the first successful `GET /api/v1/challenges/<id>` per account in
`aiguard_views`, with an in-process cache to avoid a query per page view. Anonymous, admin and locked
(`type: hidden`) challenges are skipped. Openings are recorded even when analysis is disabled — the data is what
makes the quick-solve signal possible later.

### Wall-of-shame block

`block_shamed_attempts` runs **before** CTFd's attempt handler. If the current account has an `aiguard_shames`
row, it answers `403` with `{"status": "paused", "message": ...}` in the same shape CTFd themes already render as
a warning. This covers both browser and API submissions.

## Data model

| Table | Purpose | Key columns |
|---|---|---|
| `aiguard_states` | one row per account | `team_id` / `user_id` (unique), `score`, `whitelisted`, `auto_hidden`, `hidden_at`, `last_burst_at`, `last_event_at` |
| `aiguard_events` | audit trail, one row per signal or admin action | `kind`, `weight`, `score_after`, `actor_id`, `challenge_id`, `flag_id`, `details` (JSON), `acknowledged`, `date` |
| `aiguard_views` | first opening of a challenge per account | `team_id`/`user_id` + `challenge_id` (unique), `viewer_id`, `date` |
| `aiguard_shames` | accounts on the wall of shame | `team_id`/`user_id` (unique), `admin_id`, `comment`, `date` |
| `aiguard_notices` | notices sent to an account | `title`, `content`, `date` |
| `aiguard_notice_reads` | which member read which notice | `notice_id` + `user_id` (unique), `date` |

An "account" is a team in `teams` mode and a user in `users` mode; exactly one of `team_id` / `user_id` is set.
Foreign keys cascade on delete, except `actor_id`/`viewer_id`, which are set to `NULL` so history survives a
deleted user. `flag_id` is deliberately not a foreign key: deleting a honeypot flag must not rewrite history.

`details` is JSON with a human-readable `summary` plus machine fields (`delta`, `solves`, `user_ids`,
`user_agent`, `submission`, …). The UI and the alert text both read it.

## Migrations

- MySQL/PostgreSQL: Alembic revisions in `migrations/`, applied through CTFd's plugin migration helper on load.
- SQLite: `create_all` (CTFd does not run plugin Alembic migrations on SQLite).
- Every migration checks `get_all_tables()` first, so it is idempotent. On start-up all gunicorn workers load the
  plugin and may race: the loser retries a few times instead of failing the boot.

## Scaling and consistency

- Analysis is per account and serialized by a row lock, so concurrent first solves cannot create duplicate state
  rows (the insert is guarded by a unique constraint and an `IntegrityError` fallback).
- Reads are indexed: `(team_id, date)`, `(user_id, date)`, `kind`, `acknowledged`.
- The admin panel polls a small JSON endpoint every 20 seconds; the participant notice is a single request per
  page load.
- Outbound alerts never block the request; failures are logged and do not change the score.

## Extending

- **New signal**: add a kind, settings, a `detect_*` function and a test (see `CONTRIBUTING.md`).
- **New alert channel**: extend `notify.send_external` with a transport and add its settings to the form.
- **New participant text**: add it to `SETTINGS`, `defaults()` and the relevant form; `config.text()` returns the
  organizer's version or the default.
