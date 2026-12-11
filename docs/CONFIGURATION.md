# Configuration reference

Every setting lives in **Admin → AI Guard → Settings** and is stored in the CTFd `config` table under
`ai_guard_<name>`. Values are read on every request, so changing them needs no restart.

Defaults are safe for a first competition: detection on, auto-hide on, threshold `7.0`.

## General

| Key | Default | Range | Meaning |
|---|---|---|---|
| `enabled` | `true` | bool | Analyze flag submissions. When off, no score is added, but challenge openings and honeypot definitions are kept. |
| `auto_hide` | `true` | bool | Hide an account when its score reaches the threshold. Off = **observation mode**: scores and alerts keep working, accounts stay on the scoreboard. |
| `threshold` | `7.0` | 0.5 – 10.0 | Score at which an account is hidden (and highlighted as critical). |

## Signal: mass (parallel) solving

| Key | Default | Range | Meaning |
|---|---|---|---|
| `burst_window` | `300` | 10 – 86400 | Time window in seconds. |
| `burst_count` | `5` | 2 – 1000 | Number of solves inside the window that triggers the signal. |
| `burst_weight` | `3.0` | 0 – 10 | Weight added when the signal fires. `0` disables it. |

Solves that already produced a signal are not counted again: the next `burst_count` solves produce a new one.

## Signal: short interval between flags of one participant

| Key | Default | Range | Meaning |
|---|---|---|---|
| `delta_threshold` | `60` | 1 – 86400 | Seconds between two correct submissions of the same participant that triggers the signal. |
| `delta_weight` | `1.5` | 0 – 10 | Weight for the regular interval. |
| `delta_critical` | `15` | 0 – 86400 | A shorter interval that counts as critical (`0` disables the critical tier). |
| `delta_critical_weight` | `3.0` | 0 – 10 | Weight used instead of `delta_weight` when the interval is critical. |

## Signal: quick solve after opening

| Key | Default | Range | Meaning |
|---|---|---|---|
| `view_threshold` | `120` | 1 – 86400 | Seconds between the first opening of a challenge and its solve. |
| `view_weight` | `1.5` | 0 – 10 | Weight for the regular interval. |
| `view_critical` | `30` | 0 – 86400 | A shorter interval that counts as critical (`0` disables the critical tier). |
| `view_critical_weight` | `3.0` | 0 – 10 | Weight used instead of `view_weight` when the interval is critical. |
| `view_min_value` | `100` | 0 – 1000000 | Challenges worth less than this many points are skipped (warm-ups, sanity checks). Dynamic challenges use their initial value. |

## Signal: API token

| Key | Default | Range | Meaning |
|---|---|---|---|
| `token_weight` | `1.5` | 0 – 10 | Weight for a correct flag submitted with an `Authorization` header instead of a browser session. Counted once per challenge solved that way. |

## Signal: honeypot flag

| Key | Default | Range | Meaning |
|---|---|---|---|
| `honeypot_weight` | `6.0` | 0 – 10 | Weight for a submitted honeypot flag. Each honeypot counts once per account, even if the challenge was already solved. |

Honeypot flags themselves are managed in **AI Guard → Honeypot flags** (or as the `honeypot` flag type in the
challenge card); see the README.

## Participant notice

| Key | Default | Meaning |
|---|---|---|
| `notice_title` | *(empty → "Hidden by AI Guard")* | Popup title. |
| `notice_text` | *(empty → built-in text)* | Popup text; `{account}` is replaced with "your team" or "your account". |
| `notice_banner` | *(empty → "{title}. Please open a ticket…")* | Text of the persistent banner on every page. |
| `ticket_url` | *(empty)* | If set, the notice gets an **Open a ticket** button linking here (Discord, Telegram, a form). |

Notices are snapshotted when sent, so edits apply to accounts hidden **after** saving. Banners and the
"submission blocked" message update immediately.

## Wall of shame

| Key | Default | Meaning |
|---|---|---|
| `shame_enabled` | `false` | Publish `/wall-of-shame`. While off, the page is 404 for everyone except administrators (preview). |
| `shame_title` | *(empty → "Wall of Shame")* | Page heading. |
| `shame_text` | *(empty → built-in text)* | Text under the heading. |
| `shame_notice_title` | *(empty)* | Title of the notice sent to an account put on the wall. |
| `shame_notice_text` | *(empty)* | Text of that notice; `{account}` is replaced. |
| `shame_blocked` | *(empty)* | Message returned with the `403 paused` answer when a shamed account submits a flag; also used as its banner. |

## Admin alerts

| Key | Default | Meaning |
|---|---|---|
| `webhook_url` | *(empty)* | Discord, Slack or Mattermost incoming webhook. Both `content` and `text` are sent. |
| `telegram_token` | *(empty)* | Bot token from [@BotFather](https://t.me/BotFather). |
| `telegram_chat_id` | *(empty)* | Chat or channel id that receives the alerts. |
| `admin_emails` | *(empty)* | Comma-separated addresses; uses the CTFd mail settings (**Config → Email**). |
| `external_only_hide` | `false` | Send external alerts only when an account is hidden, not for every signal while it is still on the scoreboard. |

In-panel alerts always work: popups on any admin page, a counter on the **AI Guard** menu item, and the
**Alerts** tab. Use **Send a test alert to the external channels** to validate a channel; it reports the error.

## Editing settings outside the UI

```sql
-- MySQL / PostgreSQL example: observation mode with a stricter threshold
UPDATE config SET value = 'false' WHERE key = 'ai_guard_auto_hide';
UPDATE config SET value = '8.5'   WHERE key = 'ai_guard_threshold';
```

CTFd caches config values, so a running instance may need `docker restart ctfd` (or any cache clear) after a
manual `UPDATE`. Prefer the admin panel.

## Recommended profiles

| Event type | Profile |
|---|---|
| First run / test drive | `enabled=true`, `auto_hide=false`, and read the history to calibrate. |
| Classic jeopardy, mixed difficulty | defaults; raise `view_min_value` to 150–200 if warm-ups are numerous. |
| Many very easy tasks | `burst_count=8`, `view_min_value=200`, `burst_weight=2.0`. |
| Competition that allows scripts | `token_weight=0.5` or `0` if your rules explicitly permit automation. |
| Post-event audit | `enabled=false`, `auto_hide=false`: keep reviewing the recorded history without scoring new solves. |
