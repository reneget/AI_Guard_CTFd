# Contributing to AI Guard

Thanks for taking the time to improve the plugin. This document covers everything you need to build, test and
submit a change.

## Ways to help

- **Bug reports** — use the issue template; include the CTFd version, database and the relevant log lines.
- **Signal ideas** — open a "Feature request" describing the behaviour, how it can be measured from CTFd data,
  and the false-positive risk.
- **Translations** — the participant-facing texts are editable in the admin panel; a ready-made translation for
  the defaults is welcome.
- **Documentation** — fixes to the READMEs, architecture or configuration reference.

## Development setup

AI Guard is a CTFd plugin, so the test suite needs a CTFd checkout.

```bash
git clone https://github.com/CTFd/CTFd.git ctfd
git clone https://github.com/reneget/AI_Guard_CTFd.git ctfd/CTFd/plugins/ai_guard
cd ctfd

python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
pip install pytest ruff

python -m pytest CTFd/plugins/ai_guard/tests -p no:randomly -q
```

With Docker (no local Python setup):

```bash
docker run --rm \
  -v "$PWD":/opt/CTFd/CTFd/plugins/ai_guard \
  -w /opt/CTFd ctfd/ctfd:3.8.9 \
  sh -c 'pip install -q pytest && python -m pytest CTFd/plugins/ai_guard/tests -p no:randomly -q'
```

The tests use CTFd's own helpers and create their own database, so they are safe to run repeatedly.

## Code style

- Python 3.11, 4-space indentation, lines up to 100 characters.
- `ruff check` and `ruff format --check` must pass (config in `pyproject.toml`).
- Keep the plugin's failure mode "do nothing": detection code runs inside `try/except` and must never break flag
  submission or challenge loading.
- No new runtime dependencies: the plugin uses CTFd, Flask and SQLAlchemy only.
- New database columns need an Alembic migration in `migrations/` and a matching `models.py` change.

## Commit messages

[Conventional Commits](https://www.conventionalcommits.org/):

```
feat(detector): count API-token solves per challenge
fix(routes): keep the events filter when acknowledging
docs(readme): document the observation mode
```

Types: `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `build`, `ci`, `chore`.

## Pull request checklist

- [ ] The change is covered by a test, or the PR explains why a test is impractical.
- [ ] `python -m pytest CTFd/plugins/ai_guard/tests -p no:randomly` passes.
- [ ] `ruff check .` and `ruff format --check .` pass.
- [ ] Both READMEs are updated if behaviour or configuration changed.
- [ ] `CHANGELOG.md` has an entry under `Unreleased` for user-visible changes.
- [ ] No secrets, tokens, real challenge flags or participant data in the diff.

## Adding a signal

1. Add the kind to `kinds.py` (constant, `SIGNALS` if it is a detector signal, `LABELS` entry).
2. Add the weights/windows to `SETTINGS` in `config.py`, with sensible `min`/`max`.
3. Implement detection in `detector.py` and return a `_signal(...)` dict; include a human-readable `summary` in
   the details.
4. Add it to the settings form (`templates/ai_guard/settings.html`) if it needs an input.
5. Cover the happy path, the disabled weight and a false-positive case in `tests/test_ai_guard.py`.

## Reports of abuse

AI Guard is meant to support a human decision, not to replace it. Changes that make the plugin punish a team
without an organizer action (beyond the documented auto-hide) need a very good reason and a documented escape
hatch.

## Code of Conduct

By participating you agree to the [Code of Conduct](CODE_OF_CONDUCT.md).
