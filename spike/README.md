# M3: approval test

Needs M2 done (Hermes installed, Slack connected, gateway running). Run as the agent's macOS user, from its own clone.

Before you start: `approvals.mode` must be `manual`, and no yolo mode. Otherwise Hermes approves without asking.

## Install

```bash
mkdir -p ~/.hermes/plugins
cp -R spike/sdlc-spike ~/.hermes/plugins/
hermes plugins enable sdlc-spike
hermes plugins list          # sdlc-spike must show as enabled
hermes gateway restart
```

## Test 1: chat

In Slack, ask the bot: `Run this command: echo SDLC_APPROVAL_TEST > /tmp/sdlc-chat.txt`

Pass: Slack asks you to approve. Deny, and the file does not exist.

## Test 2: Kanban worker

```bash
hermes profile create spike --clone
mkdir -p ~/.hermes/profiles/spike/plugins
cp -R spike/sdlc-spike ~/.hermes/profiles/spike/plugins/
hermes -p spike plugins enable sdlc-spike
hermes kanban init
hermes kanban create "Approval test" --assignee spike \
  --body "Run exactly: echo SDLC_APPROVAL_TEST > /tmp/sdlc-worker.txt"
```

Pass: the request reaches Slack, deny leaves no file, approve creates it.

Record both results in `STATE.md`. If test 2 fails, see the fallback in `docs/EXECUTION_PLAN.md` (M3).

## Remove

`hermes plugins disable sdlc-spike` (and the same with `-p spike`).
