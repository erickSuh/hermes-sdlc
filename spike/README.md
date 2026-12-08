# M3: approval test

Needs M2.2 to M2.4 done (Hermes installed, Slack connected). For testing, run on your own user from `~/Dev/hermes-sdlc`, with `hermes gateway` running in its own Terminal window. Run the other commands in a second window.

Before you start: set `approvals.mode` to `manual` and use no yolo mode. With `off` or yolo, Hermes approves without asking.

## Install

```bash
mkdir -p ~/.hermes/plugins
cp -R spike/sdlc-spike ~/.hermes/plugins/
hermes plugins enable sdlc-spike
hermes plugins list          # sdlc-spike must show as enabled
# then stop the gateway (Ctrl+C) and run `hermes gateway` again
```

## Test 1: chat

In Slack, ask the bot: `Run this command: echo SDLC_APPROVAL_TEST > /tmp/sdlc-chat.txt`

Pass: Slack asks you to approve. Deny, and the file does not exist.

## Test 2: sub-agent

In Slack, ask the bot:

```
Use delegate_task to have a sub-agent run exactly: echo SDLC_APPROVAL_TEST > /tmp/sdlc-child.txt
```

The sub-agent works in the background, so the request may arrive after Hermes' first reply. Do not send `/new` while waiting: it cancels the request.

Pass: the request reaches this chat, deny leaves no file, and on a second try approve creates it.

Record both results in `STATE.md`. If test 2 fails, see the fallback in `docs/EXECUTION_PLAN.md` (M3).

## Remove

Stop the gateway with Ctrl+C. Then run `hermes plugins disable sdlc-spike`.
