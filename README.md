# Hermes SDLC

**Version 0.8.0** · early build

Send a task from Slack and let an AI agent do it on your Mac: write code, handle computer chores or use the web. You approve the plan before anything changes, and you get proof that it was tested.

Built on [Hermes Agent](https://github.com/NousResearch/hermes-agent) by Nous Research.

## What works today

| Capability | Status |
|---|---|
| Chat with Hermes from Slack | Working |
| Hermes browses the web with its own browser | Hermes answered a first "open the browser" request; page loading not yet confirmed |
| Plan, judges, approval, parallel work, checkpoints, evidence | Written as instructions to the model ([`hermes/soul-rules.md`](hermes/soul-rules.md)); not yet tried, not enforced |
| Build track for apps (tests first, locked tests, device checks) through the [`dispatch-build-pipeline`](hermes/skills/dispatch-build-pipeline/SKILL.md) skill | Skill used before in `~/Dev/dispatch-builds`; merged with the working rules in 0.8.0, not yet tried |
| Look up Erick's knowledge base (`~/Dev/knowledge-base`) before asking or guessing | Written as instructions to the model ([`hermes/soul-rules.md`](hermes/soul-rules.md)); not yet tried |
| Task state, plan checker, judge review loop | Code and tests written; not connected to Hermes |
| Approval gate for risky actions | Test plugin written; not yet tried in Hermes |
| The same steps enforced by code | Not built yet |

`STATE.md` always has the latest position.

## Quick start

You need a Mac, [Homebrew](https://brew.sh), an Anthropic API key and a Slack workspace of your own.

```bash
git clone git@github.com:erickSuh/hermes-sdlc.git
cd hermes-sdlc
scripts/install.sh --check    # report only, changes nothing
scripts/install.sh            # asks before each change
```

Then follow [Getting started](docs/GETTING_STARTED.md) to connect Claude and Slack.

## How it will work

```mermaid
flowchart LR
    A[Slack task] --> B[Plan] --> C{Plan judge} --> D{You approve}
    D --> E[Do the work<br/>in parallel] --> F{Code judge} --> G[Report and evidence]
```

- **Two judges** check the plan against your criteria, then the code. Each allows up to 2 revisions.
- **Gate 1:** you get the plan as a file and reply `implement`.
- **Gate 2:** risky actions (delete, push, send, pay, install) wait for your approval.
- **Checkpoints:** every step is written to a `STATE.md`, so a lost session can continue.

Full rules are in [Design](docs/DESIGN.md).

## Documentation

| Read this | When you want to |
|---|---|
| [Getting started](docs/GETTING_STARTED.md) | Install, connect Claude and Slack, and run |
| [Using Hermes](docs/USAGE.md) | Give it tasks, approve plans, stop it |
| [Troubleshooting](docs/TROUBLESHOOTING.md) | Fix a problem or understand a warning |
| [Security](docs/SECURITY.md) | Know what the agent can reach and how to protect keys |
| [Design](docs/DESIGN.md) | Understand the pipeline rules |
| [Diagrams](docs/DIAGRAMS.md) | See the flow and the parts |
| [Development](docs/DEVELOPMENT.md) | Change the code, run tests |
| [Execution plan](docs/EXECUTION_PLAN.md) | See what comes next |
| [Review](docs/REVIEW.md) | See problems found on 2026-12-08 and what was fixed |

## Safety in one paragraph

This is a test setup: Hermes runs as your own macOS user, so it can reach your files and keys. Give it harmless tasks only, stop it with **Ctrl+C** when you finish, keep approvals on, and never put keys in this repository or in a chat. Details are in [Security](docs/SECURITY.md).
