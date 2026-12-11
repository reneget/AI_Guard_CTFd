# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.0] — 2026-12-11

First public release of AI Guard, a CTFd plugin that scores and handles
AI-assisted automated solving.

### Added

- **AI-risk score** from 0 to 10 per team (`teams` mode) or per user (`users`
  mode), with a configurable hiding threshold (default `7.0`).
- **Detection signals**: mass/parallel solving, short interval between flags of
  one participant (with a critical tier), quick solve after the first challenge
  opening (with a critical tier), correct submissions made with an API token,
  and honeypot flags. Every weight, window and threshold is configurable; a
  weight of `0` disables the signal.
- **Honeypot flag type** registered in CTFd, with exact, case-insensitive,
  regular-expression and case-insensitive-regexp matching; per-flag submission
  counters; support for adding them from the challenge card.
- **Automatic hiding** from the scoreboard at the threshold, with an
  observation mode that alerts without hiding.
- **Participant notice**: a popup and a persistent banner for members of a
  hidden account, an optional ticket link, and editable texts.
- **Wall of shame**: an optional public `/wall-of-shame` page with public
  comments, and flag-submission blocking (browser and API) for listed accounts.
- **Admin experience**: Team risk board, alerts feed with a menu counter,
  AI Risk column on the Teams/Users pages, a badge on the account page, and a
  full per-account history.
- **Admin actions**: restore to the scoreboard (with or without a risk reset),
  trust/untrust, manual score with a comment, reset risk, shame/unshame.
- **External alerts**: Discord/Slack/Mattermost webhooks, Telegram and e-mail,
  with a test button and an "only when hidden" mode.
- **Database support**: Alembic migrations for MySQL/PostgreSQL, `create_all`
  for SQLite; safe for multiple gunicorn (gevent) workers.
- **Test suite** covering signals, auto-hide, the wall of shame, the JSON API,
  migrations and custom texts; CI against CTFd 3.8.4, 3.8.8 and 3.8.9.
- Documentation: English and Russian READMEs, architecture notes, a full
  configuration reference, branding assets and interface screenshots.

[Unreleased]: https://github.com/reneget/AI_Guard_CTFd/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/reneget/AI_Guard_CTFd/releases/tag/v1.0.0
