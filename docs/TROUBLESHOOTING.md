# Troubleshooting

## Setup

| Problem | Try |
|---|---|
| `hermes: command not found` | Open a new Terminal window |
| Install script says "This script is for macOS" | Run it on the Mac, not in a container or server |
| "Copy member ID" not visible | Open your **Profile** first, then the **⋮** next to **View as** |
| No place for the allowed user in `hermes setup` | Add `SLACK_ALLOWED_USERS` to `~/.hermes/.env` yourself |
| "Install App" not visible | It is in the app settings at api.slack.com/apps (left menu, under **Settings**), not inside Slack |
| A commit or push is blocked | Read the `gitleaks` message and remove the secret. Do not skip the hook |

## Slack

| Problem | Try |
|---|---|
| Bot does not answer | Is `hermes gateway` running? Check both tokens and your member ID, then restart |
| Answer seems missing | Open the thread under your message |
| Changed the app manifest | Reinstall the app if Slack asks, then restart the gateway |
| No approval request appears | Check that `approvals.mode` is `manual` and `hermes plugins list` shows the plugin enabled |

## Files and rules

| Problem | Try |
|---|---|
| Install script says `SOUL.md does not exist yet` | Run `hermes chat` once, exit, then run the script again |
| Hermes does not send a plan | Run `scripts/install.sh --with-rules`, restart, send `/new` |
| A file shows as a path, not an attachment | Ask Hermes to reply with the full path on its own line, without backticks |

## Warnings in Terminal

| Message | Meaning |
|---|---|
| `slack_bolt ... token will be unused` | A library notice. Slack worked with it present |
| `browser.supervisor: CDP supervisor ... connect failed` | Hermes could not reach a local browser port and gave up after 5 tries. Cause not confirmed. Test browsing with `Go to https://example.com and tell me the page title.` |

## Still stuck

1. Run `hermes doctor`.
2. Copy the last lines from Terminal. **Remove tokens and keys first.**
3. Check `STATE.md` for what was already tried.
