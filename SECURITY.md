# Security Policy

## Supported versions

| Version | Supported |
|---|---|
| 1.x | ✅ |
| < 1.0 | ❌ |

AI Guard is a plugin, so the security of the surrounding CTFd installation is out of scope here — but a plugin can
open a hole in an otherwise safe instance, so reports are taken seriously.

## Reporting a vulnerability

**Do not open a public issue.**

Use GitHub's private reporting:

1. Open <https://github.com/reneget/AI_Guard_CTFd/security/advisories/new>.
2. Describe the impact, the affected version and the steps to reproduce.
3. Add a proof of concept if you have one (a failing test is ideal).

You will get an acknowledgement within **72 hours** and a status update at least every **7 days**. If a fix is
needed, it lands in a patch release and the advisory is published after the release, crediting you unless you ask
otherwise.

If GitHub private reporting is unavailable, contact the maintainer through the profile at
<https://github.com/reneget>.

## Scope

In scope:

- privilege escalation from a participant to an administrator through the plugin's routes, templates or API;
- access to another team's data (scores, signals, notices) by a participant;
- bypass of the wall-of-shame submission block through the official CTFd API;
- SQL injection, XSS, SSRF, CSRF or template injection in the plugin's own code;
- secret leakage (webhook URLs, Telegram tokens) to participants;
- denial of service caused by the plugin under normal competition load.

Out of scope:

- vulnerabilities in CTFd itself — report them to <https://github.com/CTFd/CTFd/security>;
- findings that require an already-compromised administrator account;
- the plugin's intended behaviour: hiding a team, blocking a shamed team, or exposing the published wall of shame.

## Security model

- The plugin stores no passwords; it reads CTFd's own session/user objects.
- Admin pages are guarded with CTFd's `@admins_only`; the participant notice API requires an authenticated user
  and only returns that user's account.
- The wall-of-shame page is unpublished by default and returns 404 to everyone except administrators.
- External alert channels (webhook token, Telegram token) are stored in the CTFd `config` table like any other
  CTFd setting and are never rendered to participants.
- Regex honeypot flags are matched with `re.match` on the submitted flag; a bad regex raises a `FlagException`
  instead of a 500.
