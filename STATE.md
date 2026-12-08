# Build state

- Project version: 0.5.0
- Updated: 2026-12-08
- Current milestone: M2 (Hermes and Slack)

## Done
- Design agreed (see docs/DESIGN.md)
- M1.1: execution plan and repo skeleton written in `~/Dev/hermes-sdlc`
- `git init` on branch `main`, hooks path set
- M1.2: hook blocked a throwaway key and passed the clean files (gitleaks 8.30.1, in a Linux sandbox); first commit made
- M1.3: pushed to private repo `erickSuh/hermes-sdlc` (commit aa15ee9). M1 complete
- M3.1 code: `spike/sdlc-spike/`, 3 unit tests pass. Not yet installed or tried in Hermes
- M4.A state store, M5.2 plan checker, M5.3 judge loop in `plugin/sdlc/`, with tests (run: `python3 -m unittest discover -s tests`). Not yet connected to Hermes
- Startup guide, diagrams and `scripts/install.sh` (dry runs with stand-in commands only; not yet run on the Mac)
- M2.2 to M2.4: Hermes running, Slack app installed in Erick Workspace, gateway in the foreground; DM "open my browser" answered (2026-12-08). Seen: `browser.supervisor` CDP connect warnings, cause not confirmed
- Design 0.5.0: plan file and approval before implementing, testing evidence by default. Interim rules in `hermes/soul-rules.md`; not yet tried in Hermes
- Documentation rewrite: README, getting started, usage, troubleshooting, security, development (links and code examples checked)

## Started, no result yet
- (none)

## Next action
- Erick: `scripts/install.sh --with-rules`, restart gateway, `/new`, try one small task
- M3 tests in `spike/README.md`

## Notes for later
- M4.C guard must block the agent from writing under `~/sdlc/`, or it could reset its own review count or add approvals

## Decisions
- Engine: Hermes Agent. For now only Claude models, through an Anthropic API key (more providers later). Judges use a different Claude model from planner and coder
- Computer: macOS
- Control: Slack (Socket Mode)
- Approvals: plan (Gate 1) and risky actions (Gate 2)
- 2026-12-08: every plan version is sent as a file and approved before implementing; testing evidence is sent by default
- Judge limit: up to 2 revisions, so at most 3 reviews

- Testing phase (2026-12-08): Hermes runs on Erick's own macOS user, only for harmless tests, gateway stopped afterwards. M2.1 (separate user) and M2.5 are deferred and must be done before real tasks (M6)
- 2026-12-08: keep Hermes (not Claude Code), because local LLMs are planned for later. Do not hard-code a provider or model in the pipeline

## Open questions
- Does an approval request from a Kanban worker reach Slack? (M3)
- Which Claude models for planner/coder and for the judges?
