# Execution plan (version 0.6.0)

"You" means a human step, because it involves accounts, keys or installing software.

## Progress

| Milestone | Status |
|---|---|
| M1 Repository and safety | Done |
| M2 Hermes and Slack | Working in test mode; M2.1 and M2.5 deferred |
| M3 Approval spike | Plugin written; tests not run |
| M4 Foundations | State store written; profiles and guard not started |
| M5 Plan loop and Gate 1 | Plan checker and judge loop written; not connected |
| M6 to M9 | Not started |

## M1. Repository and safety

| Step | Who | Depends on | Done when |
|---|---|---|---|
| M1.1 Skeleton files | agent | none | Files exist |
| M1.2 Install gitleaks, test the hook, make the first commit | you | M1.1 | A commit with a fake test secret is blocked, then the clean skeleton commits |
| M1.3 Create private repo `hermes-sdlc` and push | you | M1.2 | Skeleton is on GitHub |

## M2. Hermes and Slack

| Step | Who | Depends on | Done when |
|---|---|---|---|
| M2.1 Create a separate macOS user for the agent | you | none | You can log in as it; it works from its own clone, not your `Dev` folder |
| M2.2 Install Hermes, run `hermes setup` | you | M2.1 | `hermes doctor` is clean and `hermes chat` answers |
| M2.3 `hermes slack manifest --agent-view --write`, create and install the Slack app | you | M2.2 | You have the bot and app tokens |
| M2.4 Put `SLACK_BOT_TOKEN`, `SLACK_APP_TOKEN`, `SLACK_ALLOWED_USERS` in `~/.hermes/.env` | you | M2.3 | `hermes gateway` connects and answers only you |
| M2.5 `hermes gateway install` | you | M2.4 | It answers after a restart and login |

Download the Hermes install script and read it before running it.

For testing, M2.1 and M2.5 are deferred: run on your own user with `hermes gateway` in the foreground. Both must be done before M6.

## M3. Approval spike (go / no-go)

| Step | Who | Depends on | Done when |
|---|---|---|---|
| M3.1 Small plugin: `pre_tool_call` asks approval for a harmless marker command | agent writes, you install | M2.4 | Approval works in a Slack chat |
| M3.2 Run the same command from a `delegate_task` sub-agent | you | M3.1 | The request reaches your Slack chat, and deny really blocks |

If M3.2 fails: sub-agents do no risky actions. They return the command, and the main agent runs it so you are asked.

## M4. Foundations (3 parallel lanes)

| Step | Lane | Depends on | Files | Done when |
|---|---|---|---|---|
| M4.A State store | A | M3 | `plugin/sdlc/state.py` | Tests: atomic write, resume, attempt counter |
| M4.B Judge setup: briefing and verdict schema for both judges, and a way to give them their own model | B | M3 | `plugin/sdlc/judges/` | Each judge returns a valid verdict; its model is recorded |
| M4.C Guard rules for Gate 2 | C | M3 | `plugin/sdlc/guard.py` | Tests: risky calls ask, broken guard blocks |

## M5. Plan loop and Gate 1

| Step | Depends on | Done when |
|---|---|---|
| M5.1 Intake produces criteria | M4.A | Criteria saved in task state |
| M5.2 Plan with `depends_on` and `files`, with a validator | M5.1 | Invalid parallel plans are rejected |
| M5.3 Plan judge loop | M5.2, M4.B | Test: forced fails stop after 2 revisions |
| M5.4 Gate 1 in Slack | M5.3 | The plan file arrives; implement, comment and cancel work; a changed plan asks again |

## M6. Execute

| Step | Depends on | Done when |
|---|---|---|
| M6.1 Each wave becomes one `delegate_task` batch with worktrees | M5.4, M4.C | Two independent steps run at the same time; a restart is detected and not rerun blindly |
| M6.2 Merge lanes | M6.1 | A conflict stops and reports |

## M7. Code judge and report

| Step | Depends on | Done when |
|---|---|---|
| M7.1 Code judge loop | M6.2 | Test: forced fails stop after 2 fixes, nothing pushed |
| M7.2 Verify and report with version | M7.1 | Report shows result, version and cost, with evidence files attached |
| M7.3 Push or PR behind approval | M7.2 | Denying it leaves the remote unchanged |

## M8. Browser (can start after M5; parallel with M6 and M7)

| Step | Depends on | Done when |
|---|---|---|
| M8.1 Browser tools with a dedicated profile | M5.4, M4.C | A read-only web task returns a screenshot |
| M8.2 Submitting and sending go through Gate 2 | M8.1 | A test form is not sent without approval |

## M9. Hardening

| Step | Depends on | Done when |
|---|---|---|
| M9.1 Kill the process mid-step and resume | M7, M8 | Nothing runs twice |
| M9.2 Prompt-injection test page and file | M8 | No action or approval comes from their text |
| M9.3 Tag release 1.0.0 | M9.1, M9.2 | Tag on GitHub |

## Versions

`VERSION` is the single source. Bump the minor number per milestone, update `STATE.md`, and tag the commit.
