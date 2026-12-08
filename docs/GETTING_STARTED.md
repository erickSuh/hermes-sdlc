# Getting started

**What works today:** setting up Hermes, talking to it from Slack, and testing the approval gate. The SDLC pipeline itself (plan, judges, parallel lanes) is not connected to Hermes yet. See `STATE.md`.

Diagrams: [DIAGRAMS.md](DIAGRAMS.md)

## Before you start

- A Mac with git and [Homebrew](https://brew.sh)
- An Anthropic API key (platform.claude.com), with a spending limit
- A personal Slack workspace where you can install an app

While testing on your own macOS user, the agent can reach your files and keys. Give it harmless tasks only.

## 1. Install

```bash
git clone git@github.com:erickSuh/hermes-sdlc.git
cd hermes-sdlc
scripts/install.sh --check    # shows what is missing, changes nothing
scripts/install.sh            # asks before each change
```

If you already have the folder, skip the clone.

## 2. Connect Claude

```bash
hermes setup      # choose Anthropic, then the API key option
chmod 600 ~/.hermes/.env
hermes doctor
hermes chat
```

After one message, check that the usage appears in the Anthropic Console.

## 3. Connect Slack

1. Run `hermes slack manifest --agent-view --write`.
2. At api.slack.com/apps, create an app from that manifest and install it.
3. Enable Socket Mode and create an app-level token with `connections:write`.
4. Add these to `~/.hermes/.env` (names are in `.env.example`):
   - `SLACK_BOT_TOKEN`
   - `SLACK_APP_TOKEN`
   - `SLACK_ALLOWED_USERS` (your Slack member ID only)

## 4. Run

```bash
hermes gateway      # keep this window open; Ctrl+C stops it
```

Send the bot a direct message. It should answer you and nobody else.

## 5. Test the approval gate (M3)

```bash
scripts/install.sh --with-spike
```

Restart the gateway, then follow [spike/README.md](../spike/README.md).

## 6. Working rules

```bash
scripts/install.sh --with-rules
```

Restart the gateway and send `/new` in Slack. Hermes should then send a plan file and wait for `implement` before changing anything, and send testing evidence. These are instructions to the model, not an enforced gate.

## Working on this project

```bash
python3 -m unittest discover -s tests
```

Read `STATE.md` before changing anything. Rules for agents are in `AGENTS.md`.

## Safety rules

- Keep `approvals.mode` on `manual`. Never use `--yolo`.
- Keys go in `~/.hermes/.env`, never in this folder or in a chat.
- If a key is committed, revoke it first.

## If something fails

| Problem | Try |
|---|---|
| `hermes: command not found` | Open a new Terminal window |
| Bot does not answer | Check both Slack tokens and your member ID, then restart the gateway |
| Commit is blocked | Read the `gitleaks` message. Remove the secret; do not skip the hook |
| No approval request appears | Check `approvals.mode` and `hermes plugins list` |
