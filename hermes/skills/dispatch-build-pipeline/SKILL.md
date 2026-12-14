---
name: dispatch-build-pipeline
description: Use when building a new app or changing an app in ~/Dev/dispatch-builds (the build track of the hermes-sdlc working rules).
---

# dispatch-build pipeline (build track, hermes-sdlc 0.8.0)

This skill is the build track of the hermes-sdlc working rules in SOUL.md. Those rules still apply in full: checkpoint, knowledge base, clarify, plan judge, `implement` approval, approval before risky actions, code judge and evidence. This skill adds the build steps on top. Project rules live in `/Users/erick/Dev/dispatch-builds/CLAUDE.md` (read it first; it wins over this file). Formats: `specs/_example/`.

## Where the working rules land here
| Working rule | In dispatch-builds |
|---|---|
| Task folder, `STATE.md` | `specs/<slug>/` (also `log.md`, append-only) |
| Clarify | `specs/<slug>/pending-question.md`, then `-2`, `-3` per round |
| Plan | `specs/<slug>/01-refinement-vN.md` |
| Plan judge | `specs/<slug>/02-judge-refinement-N.md` |
| Approval | Erick replies `implement` for one refinement version |
| Code judge | `specs/<slug>/05-judge-implementation-N.md` |
| Evidence | `specs/<slug>/evidence.md` |

## Steps
1. **Read** CLAUDE.md and `specs/_example/` (`00-request`, `01-refinement`, `02-judge`, `03a/03b`, `04`, `05`, `log.md`, `pending-question.md`).
2. **Request**: create `specs/<slug>/00-request.md`, `STATE.md`, `log.md`, then `scripts/sync.sh "[<slug>] <stage> <n>: <result> (log #N)"`.
3. **Clarify before refining** when the request is vague (stack, language, features, persistence, platforms to verify), as the working rules say. Mark the question file OPEN; on reply mark it ANSWERED, record the interpretation, and cite the log row as a decision (D1..Dn) in the refinement.
4. **Refinement** `01-refinement-vN.md` (never overwrite; new version per fix). ACs as Given/When/Then, test plan table, tech approach, decisions, revision history.
5. **Refinement judge**: spawn a NEW independent agent each round via delegate_task, writing `02-judge-refinement-N.md` and ending with `VERDICT: PASS|FAIL`. Give it paths, the confirmed decisions, and the previous judge file. On FAIL, apply the fixes that need no decision (removing an unrequested feature returns to confirmed scope; no decision needed) and re-judge. At most 2 revisions (3 reviews); a missing verdict is a fail. If it still fails, go to step 6 with the open comments, split into "needs your decision" and "wording fixes I can apply".
6. **Approval**: send the refinement path on its own line, the last verdict and any open comments, and ask: "Reply implement to start, or send comments." Log + sync, then END the turn. Nothing from step 7 on happens until Erick replies `implement` for that version. If he changes scope, write a new version, re-judge and ask again.
7. **Scaffold** (orchestrator, before test agent): create project in `dispatch-builds/<slug>/`, install test deps, add `test` script; pre-check required simulators/emulators exist AND that you can actually tap/type in each (see `references/expo-manual-verification.md`; ask Erick early if not); log + sync.
8. **3a test agent** (delegate): tests only, red run proves failure is missing implementation, writes `03a-test-report.md` with the testID/export/action-shape contract, `tests.sha256` (shasum paths relative to repo root).
9. **3b code agent** (delegate): never edits tests, green run + `shasum -a 256 -c`. Gate: re-run jest, `tsc --noEmit` and `shasum -c` yourself, do not trust the agent's report.
10. **04 verification**: rerun tests yourself, manual checks per `references/expo-manual-verification.md`, screenshots.
11. **05 implementation judge** (the code judge): a new agent each round. On FAIL, fix and re-judge, at most 2 times; if it still fails, stop and tell Erick (keep logging and syncing).
12. **Evidence**: write `evidence.md` as the working rules say (first line `hermes-sdlc 0.8.0`; for each AC what ran, the real output or the `04-verification.md` section, pass or fail; both judge results; screenshots) and send it.
13. **Final report** to Erick: what passed, spec choices he can object to, suggestions.

## Pitfalls
- Log + sync after EVERY iteration (judge result, answer, new version), one log row each; confirm sync output says `pushed`.
- Never dispatch a judge/agent in the same turn as the write that creates its input unless that write is confirmed successful; a blocked/failed write leaves the agent reviewing a missing file (stop it with delegate_task action=stop and redo).
- Turns started by a delegation-result notification run unattended: `execute_code` may be refused there. Use `write_file` for documents and `terminal` (plain shell, heredocs with newlines instead of `cmd && VAR=$(...) &&` chains, which trip the background-`&` guard) for log + sync.
- In those unattended turns, `terminal` heredoc scripts (`python3 - <<EOF`) are also blocked as "script execution": build documents with `write_file` (new file per plan/spec version) and edit existing ones with `patch`. `write_file` on an existing file (e.g. STATE.md) is refused until it has been `read_file`'d in that task, so use `patch` for small state updates.
- Other commands refused in unattended turns: `node -e`/`python -c`, `pkill`, and `nohup ... &`. Start emulators/servers with `terminal(background=true)` (no wrapper), probe readiness in a separate call (`adb devices`, `adb shell getprop sys.boot_completed`), and use `npm pkg set ... --json` plus `grep` instead of `node -e` to edit/check package.json.
- Read device names from the tools, not memory or notes: `emulator -list-avds`, `xcrun simctl list devices booted`, `adb shell pm list packages`. A guessed AVD name boots nothing.
- Before the refinement names a native target app, grep its source for `testID`/`Pressable`/`TextInput`: a verb like tap/type needs a real tappable element and input with an observable effect. If the app has none, stop and ask (retarget, extend the app, or new fixture) instead of mocking; do this check at refinement time, not after scaffold.
- Maestro install (when the user approves): `brew tap mobile-dev-inc/tap && brew install mobile-dev-inc/tap/maestro`; it needs Java (17 works).
- Judges dispatched from an unattended turn inherit the same approval block: a judge that tries `execute_code`/`terminal` to read files hangs ~5 min and returns no verdict. Tell every judge in the task text to use ONLY `read_file` (inputs) and `write_file` (its one review file), and to answer in short bullets (a long table can be truncated in the live log). A missing verdict is a fail: re-dispatch, never assume PASS.
- Chrome refuses `--remote-debugging-port` on its default profile, so a browser-driving tool must use a dedicated `--user-data-dir` (the user logs in once there); state this in the refinement as a decision the user may object to, not as 'attaches to your Chrome with your logins'.
- When the project goes to GitHub, add `.out/`, `.env*`, `*.pem`, `*.key` to `.gitignore` before the first sync, check `git show --stat HEAD` after each push, and never read or print `.git/gh-token`.
- When Erick changes scope mid-plan (e.g. adds a platform), write a NEW plan version, re-judge and re-ask for approval; an earlier "passed" verdict or pending approval no longer applies. When you stop a judge, its later `interrupted` completion notice has no verdict: ignore it and wait for the replacement judge.
- After verification, stop Metro, the emulator and adb server (leave the simulator state as found) and log it; leaving dev servers running blocks the next feature's port 8081.
- Do not summarize judge verdicts without reading the exact required fixes; separate "needs decision" fixes from wording fixes.
- Expo scaffold: `npx create-expo-app@latest <slug> --template blank-typescript --no-install`, `npm install`, then test deps with `npm install --save-dev jest-expo jest @types/jest @testing-library/react-native react-test-renderer` (match react version) and `npm pkg set scripts.test=jest jest.preset=jest-expo`. `npx expo install ... -- --save-dev` can error out after partially installing; verify package.json.
- Expo + RNTL 14 tests are async (`await render/fireEvent`) and `tsc --noEmit` fails on jest globals until tsconfig has `"types": ["jest"]`; tell the code agent up front (tsconfig is not a locked test file).
- After the 3a test agent: re-run the suite yourself, run `shasum -a 256 -c specs/<slug>/tests.sha256`, and grep tests/specs for literal secret shapes (`ghp_`, `github_pat_`, `eyJ...`, PEM headers) before syncing; tests must build fake secrets at runtime by string concatenation or the repo's own secret scan fails.
- Splitting 3b across parallel code agents: give each a disjoint directory set (e.g. core+web+cli vs ios+android), make the shared entrypoint load the other agent's modules with dynamic `import()` so it works before they exist, have each write its own report (`03b-code-report.md`, `03b-code-report-native.md`), then re-run the full suite and checksums yourself after both finish.
- Native drivers reaching Metro: iOS Simulator can use `exp://127.0.0.1:8081`; the Android emulator needs `adb reverse tcp:8081 tcp:8081` (or host `10.0.2.2`). Put this in the refinement/test contract, not as a code-agent discovery.
- If a judge's completion message never arrives, read its live transcript (`~/.hermes/cache/delegation/live/<id>/task-0.log`); if the verdict is truncated there, re-dispatch the judge asking for short bullets and a final `OVERALL:`/`VERDICT:` line rather than assuming PASS.
- A code agent can die mid-build on a usage/credit limit and leave partial files. Before re-dispatching, inventory disk (`find src -type f | xargs wc -l`), run the suite to see which tests already pass, then finish the missing pieces yourself in small steps (driver, CLI, scripts, docs, skill) rather than re-running a big agent; the locked tests and checksums stay the source of truth.
- When a locked test file trips a repo-wide scanner (e.g. fake `password=...` values), add an explicit one-file/one-pattern allow-list in the scanner with a comment; never edit the locked test.
- Shell scanners that count hits inside `cmd | while/check` lose the counter in the pipe subshell and exit 0 on a hit; feed loops with process substitution (`check < <(git show :path)`) and assert exit 1 on a seeded secret.
- Redact BEFORE truncating labels in output formatters: a secret cut mid-token no longer matches the redaction regex and leaks.
- Device-backed test runs (Maestro costs 10-40 s per call, a suite takes minutes) go in `terminal(background=true, notify=true)` with output redirected to a log file in the scratch dir; a foreground run hits the 600 s cap and loses the result. Run iOS and Android files separately so one platform's failure is visible on its own.
- The `patch` tool can mangle backslash escapes in regex literals (a `\/\//i` lost a slash and broke the file). After patching any line with a regex, run `tsc --noEmit`; fix with `sed` using single backslashes and verify with `sed -n <line>p` or `od -c`.
- Playwright `page.evaluate` with a TS function under tsx can fail (`__name is not defined`); pass the in-page script as a string.
- Judges find inconsistencies between a rule stated in the decisions, the AC, and the test row: write each rule once, literally as Erick confirmed it, and copy the same wording into all three.
