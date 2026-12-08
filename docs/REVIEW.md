# Review: hermes-sdlc 0.5.0

Date: 2026-12-08 · Reviewer: independent Opus sub-agent · Hermes checked against `NousResearch/hermes-agent` main at commit `1e1de36` (2026-12-08)

> **Update, version 0.6.0:** H1, H3 and H4 were fixed, and the plan moved from Kanban to `delegate_task` (H2). Also fixed: L3, L5 (documented) and the L6 items for the plugin version and M3 wording. **Still open: M1, M2, M3, M4, L1, L2.** The text below describes version 0.5.0.

## Verdict

The safety basics around GitHub are solid, and the docs are honest about status. The pipeline itself is mostly not there yet. The next thing you will test, the SOUL.md working rules, leaves out four of your own requirements. Two Hermes facts work against the current design. First, the default approval mode is `smart`, not `manual` (your own config was not read), and the install check does not notice this. Second, Kanban workers cannot ask for approval in Slack. The custom Python in `plugin/sdlc` works under its own tests, but my probes found a state-forgery bug. A lot of what it plans to build already exists in Hermes. I found no Critical issue. Before you add more code, fix the configuration and the rules.

## Requirements

| Requirement | Status | Why |
|---|---|---|
| Slack-controlled agent on the Mac: code, chores, web, browser | Partly | Slack chat works. Browser page loading is not confirmed (CDP warnings). |
| Built on Hermes; Claude only now; local models later | Met | No provider is hard-coded in the code. |
| Plan judge as a sub-agent, max 2 revisions, parallel work in the plan, then send for approval | Partly | The loop code exists but is not connected. The interim rules have no judge and no parallel section. |
| Second judge, code only, after Gate 2 | Not met | Not built. |
| An MD checkpoint after every step, read before acting | Partly | Met for building this repo (`STATE.md`, `AGENTS.md`). For real tasks, the rules do not ask for it and `state.py` is not connected. |
| Safe on GitHub (keys) | Met | The hooks block real-format keys (reproduced). The snapshot scans clean. |
| Summary includes the version | Not met at runtime | `evidence.md` (soul-rules step 5) has no version line. |
| Plan file and approval before implementing; testing evidence by default | Partly | Prompt-only and untried. The file-delivery method does match Hermes. |
| Plain English | Met | |

## Findings

### High

**H1. Approvals default to `smart`, not `manual`, and the installer says any mode but `off` is fine.** `scripts/install.sh:92-99`. *Verified in Hermes source, and reproduced.*
- Hermes defaults to `approvals.mode: "smart"` (`hermes_cli/config_defaults.py:1620`). In smart mode, an auxiliary LLM approves "low-risk" commands by itself.
- The script reports `[ok] approvals are not switched off` when the mode is `smart`, when there is no `approvals` key, and when the YAML uses flow style (`approvals: {mode: off}`). I tested all three with stub commands and a fake HOME. It also never checks the profile configs.
- `SECURITY.md` and `DESIGN.md` say "keep `manual`", as if it already were.
- Fix: run `hermes config set approvals.mode manual`. Make the check fail on any value other than `manual`. Parse the YAML with Python instead of awk.

**H2. Kanban workers cannot send an approval to Slack, so M3.2 and the M6 design will fail.** `docs/EXECUTION_PLAN.md` M3.2 and M6.1. *Verified in Hermes source and docs. Not run.*
- Hermes treats a Kanban worker as a headless, Hermes-launched run (`approval/gate.py:774-780`, `approval/write_approval.py:171-182`). The default `single_query_mode: deny` resolves the approval at once. A plugin `approve` then blocks with "no interactive user or gateway is present" (`request_tool_approval`, `fail_closed_when_no_human=True`).
- By contrast, `delegate_task` children do ask in the parent's chat (`delegation.md`, "Approvals from background children").
- Fix: decide this now. Option 1: run the parallel lanes with `delegate_task`. Option 2: keep Kanban, but make every risky step `kanban_block` and wait for you. Treat M3 test 2 as a confirmation, not as an open question.

**H3. A step id can forge the task state, including approvals and judge passes.** `plugin/sdlc/state.py:16,81,85` and `plan.py:33`. *Reproduced.*
- Step ids and `version` are written raw into the Markdown header. `BLOCK` is a multiline regex, so the *first* fenced `json` block wins. `start_step('x\n```json\n{...forged...}\n```')` made `load()` return a forged task, a `reviews.plan` pass, and an unused approval for `git push --force`. `use_approval("git push --force")` then returned `True`.
- `plan.validate` accepts any string as an id, newlines included, so a plan written by the model (or injected into it) is enough to do this.
- Fix: validate step ids with the `TASK_ID` pattern in both `validate` and `start_step`. Store the data in a separate `state.json` and render the MD from it, or anchor the parse to the last block under `## Data`.

**H4. The interim working rules miss four of your requirements.** `hermes/soul-rules.md`. *Judgement.*
- These rules are what you will try next. They have no plan judge and no 2-revision limit. They do not ask the plan to mark parallel work. There is no per-task checkpoint MD to read before acting, and no version in the summary.
- Plan files must use only `[A-Za-z0-9._-]` in each path segment. Otherwise the Slack upload regex (`gateway/platforms/base.py:3213`) does not match, and you get plain text instead of a file. *Verified in source.*
- Fix: add these items to the rules. For example: "ask a `delegate_task` judge; record attempt N/3 in the plan file; write `~/sdlc-out/<task>/STATE.md` before and after each step; first line of evidence: `hermes-sdlc <version>`". Hermes docs suggest a skill or `AGENTS.md` for procedures, and SOUL.md for identity.

### Medium

**M1. A judge verdict is not tied to a plan version.** `plugin/sdlc/judge.py:36-44`. *Reproduced.*
- After a pass, a changed plan returns `(True, [])` without calling the judge.
- After 3 failed reviews, a plan revised from your Gate 1 comments returns the old failure and is never judged again.
- Your rule is that every changed plan is sent again. The judge should see it too.
- Fix: key `reviews` by the plan file's hash.

**M2. The secret filter refuses ordinary text.** `state.py:19`. *Reproduced.*
- `sk-[A-Za-z0-9_-]{20,}` has no word boundary. The step ids `task-add-login-form-validation` and `risk-review-before-deploying`, and a task mentioning `desk-booking-calendar-component`, are all refused as secrets.
- Fix: use `(?<![A-Za-z0-9])sk-ant-…` and similar anchored patterns.

**M3. Much of M4–M7 already exists in Hermes, and the build order is backwards.** *Verified in Hermes docs, plus judgement.*
- Kanban already has:
  - decomposition with `parents` (parallel graph)
  - `worktree` workspaces
  - a review lane with the bundled `sdlc-review` skill
  - goal-mode cards with a judge against acceptance criteria
  - `kanban_complete(artifacts=…)` uploads to Slack
- `/goal` has completion contracts and shell quality gates.
- `/review` runs a separate reviewer with its own model (`auxiliary.review`).
- Sessions survive with `/resume`.
- The state store, plan checker and judge loop were built before the M3 go/no-go spike, which "decides how the approval gate will be built". Four profiles, a guard, lanes, a merge step and 9 milestones are heavy for one person.
- Fix: try the built-ins first. Then write code only for the gaps: the 2-revision cap and the per-task checkpoint.

**M4. The spike's tamper filter is easy to get around, and it blocks ordinary docs.** `spike/sdlc-spike/__init__.py:9-12`. *Reproduced, with the alias verified in source.*
- These were allowed:
  - `cd ~/.hermes && sed … config.yaml`
  - writing `$HERMES_HOME/config.yaml`
  - `hermes plugins uninstall` (an alias of `remove`, `hermes_cli/subcommands/plugins.py:136`)
  - `git commit --no-verify`
  - writing `~/.hermes/hooks/*/handler.py`
- These were blocked: writing `docs/USAGE.md`, and `echo 'never use --yolo'`.
- Fix: do not carry this regex into M4.C. Use Hermes `approvals.deny` instead. It uses normalised globs and applies even under yolo or off. Add `security.protected_instruction_files` and a separate macOS user.

### Low

- **L1** `judge.py:11`. A verdict wrapped in ```` ```json ```` fences (common LLM output) counts as unreadable and uses up a review. With duplicate criterion ids, the last one wins, so a `fail` followed by a `pass` passes. *Reproduced.* Fix: strip fences or use structured output, and reject duplicate ids.
- **L2** `plan.py:35-43`. `depends_on: [["b"]]` crashes with `TypeError` instead of `PlanError`. `done_when: None` or `[]` passes. `?` globs and NFC/NFD forms of the same name (`café.py`) run in parallel. *Reproduced.*
- **L3** `install.sh`:
  - Line 102 chmods `.env` without asking, but the docs say the script asks before each change.
  - Line 134 overwrites `SOUL.md.bak` on the second run, so the original file is lost.
  - Line 130: if SOUL.md does not exist yet, it creates a rules-only file. That file replaces Hermes' default identity (`use-soul-with-hermes.md`).
  - *Reproduced, and verified in docs.*
- **L4** `.githooks/*`. Checked after the review: **no problem**. Git records both hooks and `install.sh` as `100755`. `--no-verify` skips the commit hook, but pre-push still caught that commit (reproduced).
- **L5** `GETTING_STARTED.md:69`. Removing `/yolo` from the manifest does not disable it: `!yolo` and `@Hermes /yolo` typed as text still dispatch (`slack.md`, "!cmd prefix"). Today only you can send these. *Verified in docs.*
- **L6** Small inconsistencies:
  - `spike/sdlc-spike/plugin.yaml` says version 0.4.0, and the tests use 0.4.0.
  - M3.1 "depends on M2.5", but M2.5 is deferred.
  - The spike README says Hermes "approves without asking" unless the mode is `manual`. For plugin escalations, only `off` or yolo do that (`approval/gate.py:1299`).

## What is good

- The status tables in README and STATE are honest, and "not enforced" is stated plainly.
- The `pre_tool_call` return shapes (`approve`, `block`, `rule_key`) and fail-closed on exceptions and timeouts match Hermes exactly. A fresh `rule_key` per call is correct.
- The gitleaks hooks block real Slack and Anthropic key formats on commit and push (gitleaks 8.30.1, reproduced). Keys stay outside the repo, and the snapshot scans clean.
- The judge loop counts the attempt before it asks the judge, and an interrupted revision stops. All 17 tests pass.
- The docs are in plain English, and the install script downloads the installer for you to read before running it.

## What I did not verify

- Nothing ran on macOS, in real Hermes, or in Slack. The installer ran on Linux with stubbed `uname`, `id`, `hermes` and `gitleaks`. BSD `mktemp` and `less` paths were not exercised.
- The Kanban approval behaviour (H2) comes from reading the source and docs, not from a run.
- Your installed Hermes version may differ from main.
- The cause of the browser CDP warnings.
- Whether the model obeys the SOUL rules.

## Second check

The main session repeated these on a copy: H1 (default in Hermes source; installer prints `[ok]` for `smart` and for no setting), H3 (forged approval was usable), M2 (ordinary text refused) and L4 (hook modes). For H2 it read the same source comment, without running it. The other findings were not rechecked.

## Next steps

1. Set `approvals.mode: manual`, add an `approvals.deny` list (force-push, `rm -rf`, edits under `~/.hermes`), and fix the install check (H1).
2. Extend the working rules for the missing requirements and safe file names (H4). Then run your first small task and keep the evidence.
3. Run M3 test 1 only. Choose `delegate_task` or Kanban with `kanban_block` for parallel work (H2).
4. Spend one session trying Kanban, `/goal` and `/review`, with a separate judge model (M3). Write down which gaps really need code.
5. Connect any custom code only after fixing H3, M1 and M2. Move to the separate macOS user before real tasks.
