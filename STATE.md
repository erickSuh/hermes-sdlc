# Build state

- Project version: 0.4.0
- Updated: 2026-12-08
- Current milestone: M1 (repository and safety)

## Done
- Design agreed (see docs/DESIGN.md)
- M1.1: execution plan and repo skeleton written in `~/Dev/hermes-sdlc`
- `git init` on branch `main`, hooks path set
- M1.2: hook blocked a throwaway key and passed the clean files (gitleaks 8.30.1, in a Linux sandbox); first commit made
- M3.1 code: `spike/sdlc-spike/`, 3 unit tests pass. Not yet installed or tried in Hermes

## Started, no result yet
- (none)

## Next action
- M1.3: on the Mac, `brew install gitleaks`, create the private GitHub repo and push
- Then M2 (Hermes and Slack), then the M3 tests in `spike/README.md`

## Decisions
- Engine: Hermes Agent, with more than one model provider
- Computer: macOS
- Control: Slack (Socket Mode)
- Approvals: plan (Gate 1) and risky actions (Gate 2)
- Judge limit: up to 2 revisions, so at most 3 reviews

## Open questions
- Does an approval request from a Kanban worker reach Slack? (M3)
- Which two model providers?
