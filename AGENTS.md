# Rules for agents working in this repo

1. Read `STATE.md` before you run or change anything.
2. Check that `STATE.md` matches reality (`git status`, `git log`). If it does not, stop and report.
3. Before a step, record it in `STATE.md` as `started`. After it, record the result and the next action.
4. A step marked `started` with no result may be half done. Inspect it before running it again.
5. Never write keys, tokens or passwords to any file in this repo, including `STATE.md`.
6. Never read `.env` files, the Keychain or browser profiles.
7. Never push, delete, pay or change the guard plugin installed in `~/.hermes` without human approval.
8. Never skip or disable the git hooks.
