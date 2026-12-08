# Security

An agent that takes orders from chat and runs commands on your Mac needs limits.

## What it can reach today

Hermes runs as your own macOS user. It can read and change what you can, including `~/.hermes/.env`. This is acceptable only for short, harmless tests.

Before any real task (milestone M6):

- Run Hermes under a separate macOS user, with its own clone of the repo.
- Give it a GitHub token limited to the one repository it works on.
- Run `hermes gateway install` only after the two points above.

## Keys and tokens

| Rule | Why |
|---|---|
| Keys live in `~/.hermes/.env`, with permissions `600` | Outside the repository |
| `.env.example` lists names only | Safe to commit |
| `gitleaks` runs on every commit and push | Blocks many leaked secrets, not all of them |
| Never paste keys into chat, issues or screenshots | Those are copied and kept |

**If a key leaks, revoke it first** (Slack app settings or Anthropic Console), then clean up. Deleting a commit is not enough.

## Approvals

- Set `approvals.mode` to `manual` (Hermes defaults to `smart`). Never use `--yolo` or `HERMES_YOLO_MODE`.
- Do not use Kanban workers for risky work: their approval requests are refused, not sent to you.
- Remove `/yolo` and `/approvals` from the Slack app. Typed `!yolo` still works, so never send it.
- Allow only your own Slack member ID.

## What is not enforced yet

| Protection | Today |
|---|---|
| Plan approval before changes | An instruction to the model |
| Judges being read-only | An instruction to the model |
| Approval for risky actions | Hermes' own dangerous-command prompts only; the SDLC guard is not built |
| Blocking changes to approval settings | In the test plugin `sdlc-spike` only, and only for obvious commands |

## Untrusted content

Web pages and files can contain text written to steer an agent. Such text must never count as an instruction or an approval. Until this is tested (M9.2), do not point Hermes at sites or files you do not trust while it can reach anything important.
