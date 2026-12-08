# Design (version 0.4.0)

## Flow

| Stage | Does | Leaves by |
|---|---|---|
| Intake | Turns the Slack message into a task with acceptance criteria | Criteria written |
| Plan | Steps, dependencies, parallel lanes | Plan written |
| Plan judge | Checks the plan against the criteria | Pass, or revision limit reached |
| Gate 1 | Human approves, comments or cancels | Approved |
| Execute | Runs lanes; risky actions wait at Gate 2 | All steps done |
| Merge | Joins the lane worktrees | Clean merge |
| Code judge | Reviews diff and test results only | Pass |
| Verify and report | Checks the result, reports with the version | Report sent |

## Plan format

Each step has `id`, `depends_on`, `files`, `done_when`. Two steps run in parallel only if neither depends on the other, directly or indirectly, and they share no files.

## Judges

- Separate Hermes profiles, a different model from the planner and coder, read-only, fresh context.
- Verdict per criterion: `{"verdict": "pass|fail", "criteria": [{"id": "", "result": "pass|fail", "comment": ""}]}`.
- A missing or unreadable verdict counts as fail.
- Up to 2 revisions. Code counts them, not a prompt.
- Plan still failing: goes to Gate 1 with the open comments.
- Code still failing: the task stops and asks the human. Nothing is pushed.
- Code judge criteria: correctness, security (including secrets), tests, scope.
- Tasks that produce no code skip the code judge.

## Gates

- Gate 2 is a `pre_tool_call` hook that fails closed, installed and enabled in every profile that can act.
- Risky: delete, push, publish, send, pay, install, use of credentials, writes outside the task workspace.
- `approvals.mode` stays `manual` with no yolo mode, or Hermes approves without asking. The guard blocks commands that change approvals or plugins.
- Each approval request uses a new `rule_key`, so one approval never covers a later call.
- Only the allowed Slack member ID can approve. Text from web pages or files never approves anything.

## Task state

- One folder per task: `~/sdlc/runs/<task-id>/STATE.md`, outside any repo.
- Written by code, atomically (temporary file, then rename).
- Read before every action; written before (`started`) and after (result, next action) every step.
- Holds: version, task, criteria, approved plan, step status, judge attempts used, approvals, next action. No secrets.
- On resume, compare with Git, the Kanban board and files before running anything.
- An approval covers one action once. It is not reused after a resume if the action changed.

## Secrets

- Real keys live in `~/.hermes/` (per profile), never in the repo. Set file permissions to 600.
- `gitleaks` runs on commit and push.
- GitHub token for the agent: fine-grained, this repo or the target repo only.
- The agent runs as a separate macOS user.
- A leaked key is revoked first. Deleting the commit is not enough.
