# Hermes SDLC

**Version 0.5.0** (early build: core pieces written, not yet connected to Hermes)

A Slack-controlled software development life cycle that runs tasks on a Mac with [Hermes Agent](https://github.com/NousResearch/hermes-agent): code, computer chores and web tasks.

Flow: intake, plan, plan judge, Gate 1 (human), parallel execution with Gate 2 (human, risky actions), merge, code judge, verify and report.

| File | What it holds |
|---|---|
| `STATE.md` | Where the build is. Read it first. |
| `docs/GETTING_STARTED.md` | Install, connect and run |
| `hermes/soul-rules.md` | Working rules for Hermes: plan approval, testing evidence |
| `docs/DIAGRAMS.md` | Pipeline, components, checkpoints, approval gate |
| `scripts/install.sh` | macOS setup (`--check` changes nothing) |
| `docs/DESIGN.md` | The rules of the pipeline |
| `docs/EXECUTION_PLAN.md` | Milestones, steps and parallel lanes |
| `AGENTS.md` | Rules for any agent working in this repo |
| `.env.example` | Names of the settings, with no values |

## First setup in a clone

```bash
brew install gitleaks
git config core.hooksPath .githooks
```

Never commit keys, tokens, passwords, browser profiles, run logs or per-task state.
