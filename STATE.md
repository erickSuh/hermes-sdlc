# Build state

- Project version: 0.8.0
- Updated: 2026-12-13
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
- Independent review saved in `docs/REVIEW.md`
- 0.6.0: review findings H1, H3, H4 fixed (19 tests pass; installer dry-run with stand-ins only); plan moved to `delegate_task`. Open: M1, M2, M3, M4, L1, L2
- 0.7.0 (2026-12-12): rule to look up Erick's knowledge base (`~/Dev/knowledge-base`, `scripts/wiki.py find`/`context`) before asking or guessing; writes only through `new research`/`propose`, with approval. Added to `hermes/soul-rules.md`; not yet installed or tried in Hermes

- 0.8.0 (2026-12-13): general flow and `dispatch-build-pipeline` merged into one core plus a build track. Core gains the clarify step and the track choice; build track gains the `implement` approval, `STATE.md` and `evidence.md`; judge rule for both: 2 revisions, then send with open comments. Skill moved into `hermes/skills/` and installed by `install.sh --with-rules`. `~/Dev/dispatch-builds/CLAUDE.md` updated to match (not committed). Not yet installed or tried in Hermes

## Started, no result yet
- (none)

## Next action
- Erick: review and commit the 0.8.0 changes here and in `~/Dev/dispatch-builds` (CLAUDE.md), then `scripts/install.sh --with-rules`, restart the gateway, `/new`, and try one small build-track task
- Erick: `scripts/install.sh --with-rules` to copy the 0.7.0 rules into `~/.hermes/SOUL.md`, restart the gateway, then ask in Slack "Which of my projects use Supabase?" (pass: Hermes runs `wiki.py find` and cites [[care-log]] and [[championship-sorter]]). Check whether the `wiki.py` commands ask for approval under `approvals.mode manual`
- Erick: `hermes config set approvals.mode manual`, then `scripts/install.sh --with-rules`, restart gateway, `/new`, try one small task
- M3 tests in `spike/README.md`
- Before writing more pipeline code, try Hermes built-ins (`/goal`, `/review`) and note the real gaps (review M3)

## Notes for later
- M4.C guard must block the agent from writing under `~/sdlc/`, or it could reset its own review count or add approvals

## Decisions
- 2026-12-13: one shared core plus a build track; plan judge allows 2 revisions, then sends the plan with open comments (for both tracks); build-track files stay in `~/Dev/dispatch-builds/specs/<slug>/`; the skill lives in this repo
- 2026-12-12: Hermes reads Erick's knowledge base for anything about him or his projects; it never edits pages by hand (only `new research`/`propose`, with approval) and writes there in English
- Engine: Hermes Agent. For now only Claude models, through an Anthropic API key (more providers later). Judges use a different Claude model from planner and coder
- Computer: macOS
- Control: Slack (Socket Mode)
- Approvals: plan (Gate 1) and risky actions (Gate 2)
- 2026-12-08: every plan version is sent as a file and approved before implementing; testing evidence is sent by default
- Judge limit: up to 2 revisions, so at most 3 reviews, counted per plan version sent to Erick
- 2026-12-08: parallel work uses `delegate_task`, not Kanban (Kanban workers cannot ask for approval)

- Testing phase (2026-12-08): Hermes runs on Erick's own macOS user, only for harmless tests, gateway stopped afterwards. M2.1 (separate user) and M2.5 are deferred and must be done before real tasks (M6)
- 2026-12-08: keep Hermes (not Claude Code), because local LLMs are planned for later. Do not hard-code a provider or model in the pipeline

## Open questions
- Does the approval from our hook reach Slack from a `delegate_task` sub-agent? (M3.2)
- How to give judges a different model: `delegation.model` is shared by all sub-agents (options: `profile_routes` from the advanced-delegation plugin, or `/review` with `auxiliary.review`)
- Which Claude models for planner/coder and for the judges?
