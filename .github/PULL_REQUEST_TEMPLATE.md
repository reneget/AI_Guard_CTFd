<!-- Keep it short. A reviewer should understand the change in 30 seconds. -->

## What

<!-- One or two sentences: what does this PR change? -->

## Why

<!-- The problem or the issue it closes: "Closes #123" -->

## How

<!-- The main design decision, and anything a reviewer might question. -->

## Checklist

- [ ] Tests cover the change (`python -m pytest CTFd/plugins/ai_guard/tests -p no:randomly`)
- [ ] `ruff check .` and `ruff format --check .` pass
- [ ] `README.md` / `README.ru.md` updated if behaviour or settings changed
- [ ] `CHANGELOG.md` has an entry under `Unreleased`
- [ ] No secrets, tokens, flags or participant data in the diff

## Screenshots (UI changes)

<!-- Before / after, if the admin or participant interface changed. -->
