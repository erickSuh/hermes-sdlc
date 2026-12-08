# Design (version 0.6.0)

The rules the pipeline must follow. This is the target: for what works today, see the [README](../README.md#what-works-today).

## Words used here

| Word | Means |
|---|---|
| Task | One request sent from Slack |
| Acceptance criteria | Short checks that say the task is done |
| Judge | A second agent that reviews and cannot change anything |
| Gate | A point where the work waits for the human |
| Lane | Work that can run at the same time as other work |

## Flow

| Stage | Does | Leaves by |
|---|---|---|
| Intake | Turns the Slack message into a task with acceptance criteria | Criteria written |
| Plan | Steps, dependencies, parallel lanes | Plan written |
| Plan judge | Checks the plan against the criteria | Pass, or revision limit reached |
| Gate 1 | Sends the plan file to Slack; human replies implement, comments or cancels | Approved |
| Execute | Runs lanes; risky actions wait at Gate 2 | All steps done |
| Merge | Joins the lane worktrees | Clean merge |
| Code judge | Reviews diff and test results only | Pass |
| Verify and report | Checks the result, sends testing evidence and the version | Report and evidence sent |

## Plan format

Each step has `id`, `depends_on`, `files`, `done_when`. Two steps run in parallel only if neither depends on the other, directly or indirectly, and they share no files.

## Plan file and approval

- Each plan sent to the human is a file: `plan-v1.md`, `plan-v2.md`, and so on. It includes open judge comments.
- Nothing is implemented before the human approves that exact file. The approval is stored with the file's hash.
- If the plan changes for any reason, including during implementation, the new file is sent and approval is asked again.

## Testing evidence

- Sent by default, without being asked, as `evidence.md` plus screenshots for web or screen results.
- For each acceptance criterion: what was run or checked, the real output, pass or fail.
- Untested items say "not tested" and why. A criterion with no evidence is not reported as done.
- No keys, tokens or `.env` contents in evidence.

## Judges

- Each judge is a new `delegate_task` sub-agent with a fresh context. It gets only what the call gives it.
- It is told to change nothing. Hermes cannot limit one sub-agent's tools, so this is an instruction, not a lock.
- Goal: a different model from the planner and coder. Not solved yet: `delegation.model` is one setting for all sub-agents (see Open questions in `STATE.md`).
- The verdict is requested with `output_schema`.
- Verdict per criterion: `{"verdict": "pass|fail", "criteria": [{"id": "", "result": "pass|fail", "comment": ""}]}`.
- A missing or unreadable verdict counts as fail.
- Up to 2 revisions. Code counts them, not a prompt (until connected, the working rules ask for it).
- A new plan version (after your comments, or a change during the work) is judged again, with its own limit of 2 revisions.
- Plan still failing: goes to Gate 1 with the open comments.
- Code still failing: the task stops and asks the human. Nothing is pushed.
- Code judge criteria: correctness, security (including secrets), tests, scope.
- Tasks that produce no code skip the code judge.

## Parallel execution

- Independent steps run as one `delegate_task` batch, with `delegation.worktree_isolation: true` for code.
- `delegate_task` runs in the background and does not survive a restart: a child that was running is "unknown". The task `STATE.md` is what allows continuing, after checking what the child changed.
- Kanban workers are not used: they run unattended, so an approval request from one is refused instead of reaching Slack.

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
- On resume, compare with Git, running sub-agents and files before running anything.
- An approval covers one action once. It is not reused after a resume if the action changed.

## Secrets

- Real keys live in `~/.hermes/` (per profile), never in the repo. Set file permissions to 600.
- `gitleaks` runs on commit and push.
- GitHub token for the agent: fine-grained, this repo or the target repo only.
- The agent runs as a separate macOS user.
- A leaked key is revoked first. Deleting the commit is not enough.
