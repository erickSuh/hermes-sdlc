# Getting started

This takes you from a clean Mac to a Hermes agent that answers you in Slack.

1. [Install](#1-install)
2. [Connect Claude](#2-connect-claude)
3. [Connect Slack](#3-connect-slack)
4. [Run it](#4-run-it)
5. [Turn on the working rules](#5-turn-on-the-working-rules)
6. [Test the approval gate](#6-test-the-approval-gate)

## Before you start

| You need | Notes |
|---|---|
| A Mac with git | `xcode-select --install` if git is missing |
| [Homebrew](https://brew.sh) | Used to install `gitleaks` |
| An Anthropic API key | From platform.claude.com. Set a spending limit |
| Your own Slack workspace | Do not use a company or shared workspace: this bot can run commands on your Mac |

While you test on your own macOS user, the agent can reach your files and keys. Give it harmless tasks only.

## 1. Install

```bash
git clone git@github.com:erickSuh/hermes-sdlc.git
cd hermes-sdlc
scripts/install.sh --check    # shows what is missing, changes nothing
scripts/install.sh            # asks before each change
```

If you already have the folder, skip the clone.

The script also offers to set `approvals.mode` to `manual`: Hermes defaults to `smart`, which approves some commands by itself.

The script installs `gitleaks`, turns on the secret-scanning git hooks, and offers to download the Hermes installer so you can read it before running it. It never asks for or stores keys. Lines marked `[todo]` are what is left.

| Option | Effect |
|---|---|
| `--check` | Report only |
| `--with-rules` | Also add the working rules (step 5). Needs an existing `~/.hermes/SOUL.md` |
| `--with-spike` | Also install the approval test plugin (step 6) |
| `--help` | Show the options |

## 2. Connect Claude

```bash
hermes setup      # choose Anthropic, then the API key option
chmod 600 ~/.hermes/.env
hermes config set approvals.mode manual
hermes doctor
hermes chat
```

Send one message, then check that the usage appears in the Anthropic Console.

## 3. Connect Slack

### 3.1 Create the app

```bash
hermes slack manifest --agent-view --write
pbcopy < ~/.hermes/slack-manifest.json    # copies it to the clipboard
```

1. Open https://api.slack.com/apps and choose **Create an App**, then **Paste a manifest**.
2. Select your own workspace. This cannot be changed later.
3. Replace the example text with your manifest (**Cmd+A**, **Cmd+V**), then **Next** and **Create**.
4. In the left menu, open **Install App** and install it to your workspace.
5. Open **Socket Mode** and check that it is on.

Recommended: in **App Manifest**, delete the `/yolo` and `/approvals` commands and save. They can switch approval prompts off from Slack. This only removes them from the menu: Hermes still accepts them typed as `!yolo`. Only you can send them, so never do.

### 3.2 Collect three values

| Setting | Starts with | Where to find it |
|---|---|---|
| `SLACK_APP_TOKEN` | `xapp-` | App settings, **Basic Information** → **App-Level Tokens** → **Generate**, with scope `connections:write` |
| `SLACK_BOT_TOKEN` | `xoxb-` | App settings, **Install App** → **Bot User OAuth Token** |
| `SLACK_ALLOWED_USERS` | `U` | In Slack: your picture (bottom left) → **Profile** → **⋮** → **Copy member ID** |

### 3.3 Save them

```bash
nano ~/.hermes/.env
```

Add or edit these lines, without `#` in front:

```
SLACK_APP_TOKEN=xapp-...
SLACK_BOT_TOKEN=xoxb-...
SLACK_ALLOWED_USERS=U...
```

Save with **Ctrl+O**, **Enter**, then exit with **Ctrl+X**. Never paste this file or the tokens into a chat.

## 4. Run it

```bash
hermes gateway      # keep this window open; Ctrl+C stops it
```

In Slack, open **Hermes** under **Direct messages** and send `Hello`. The reply may arrive inside a thread.

- It should answer you and nobody else.
- The first reply may say no home channel is set. This is optional: send `/hermes sethome` to receive scheduled results in that chat.

## 5. Turn on the working rules

Stop the gateway, then:

```bash
scripts/install.sh --with-rules
hermes gateway
```

Send `/new` in Slack to start a fresh session. See [Using Hermes](USAGE.md) for what to expect.

## 6. Test the approval gate

```bash
scripts/install.sh --with-spike
```

Restart the gateway, then follow [spike/README.md](../spike/README.md). This test decides how the approval gate will be built.

## Next

- [Using Hermes](USAGE.md)
- [Troubleshooting](TROUBLESHOOTING.md)
