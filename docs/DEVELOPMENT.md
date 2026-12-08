# Development

## Layout

| Path | Holds |
|---|---|
| `plugin/sdlc/` | Pipeline building blocks (Python, standard library only) |
| `spike/` | Throwaway test of the approval gate |
| `hermes/` | Working rules added to `~/.hermes/SOUL.md` |
| `scripts/` | macOS setup |
| `tests/` | Unit tests |
| `docs/` | This documentation |
| `STATE.md` | Where the build is |
| `AGENTS.md` | Rules for any agent working here |

## Workflow

1. Read `STATE.md`. Check it against `git status` and `git log`.
2. Record the step under "Started, no result yet".
3. Make the change and run the tests.
4. Record the result and the next action.
5. Commit. The hooks scan for secrets.

```bash
python3 -m unittest discover -s tests
```

`VERSION` is the single source of the version. Bump the minor number per milestone or design change.

## Modules

Run examples from the `plugin` folder.

### `plan`: check a plan and find parallel work

```python
from sdlc.plan import waves

steps = [
    {"id": "api",  "depends_on": [],              "files": ["api.py"],  "done_when": "tests pass"},
    {"id": "ui",   "depends_on": [],              "files": ["ui.py"],   "done_when": "page loads"},
    {"id": "docs", "depends_on": ["api", "ui"],   "files": ["docs/"],   "done_when": "reviewed"},
]
waves(steps)   # [['api', 'ui'], ['docs']]
```

- Every step needs `id`, `depends_on`, `files`, `done_when`. An `id` uses only letters, digits, `_` and `-`.
- Paths are relative to the workspace. Absolute paths, `..` and `*` are rejected.
- Steps that share a file or folder never run together. A step with no files runs alone.
- Raises `PlanError` for unknown or circular dependencies.

### `judge`: read verdicts and run the review loop

A judge must answer with JSON:

```json
{"verdict": "fail", "criteria": [{"id": "c1", "result": "fail", "comment": "no test"}]}
```

- `parse_verdict(text, criteria_ids)` returns `(passed, comments)`. Unreadable or incomplete means fail.
- `review_loop(state, kind, criteria_ids, ask_judge, revise)` allows 2 revisions (3 reviews). `kind` is `"plan"` or `"code"`. The count is stored in the task state, so a restart does not reset it.

### `state`: remember where a task is

```python
from sdlc.state import TaskState

task = TaskState("demo-1", root="/tmp/runs")     # default root: ~/sdlc/runs
task.create("0.6.0", "Print the date", ["c1"])
task.start_step("write")                         # before the work
task.finish_step("write", ok=True, result="done", next_action="test")
task.record_approval("git push")
task.use_approval("git push")                    # True once, then False
```

- Writes are atomic and locked.
- A step already `started` or `done` cannot be started again (`StateError`).
- `unfinished_steps()` lists steps that may be half done.
- Text that looks like a common key or token is refused. This is a safety net, not a full scanner.

## The approval test plugin

`spike/sdlc-spike` registers a `pre_tool_call` hook. It asks for approval when a command contains `SDLC_APPROVAL_TEST`, and blocks obvious attempts to switch approvals off. See [spike/README.md](../spike/README.md).

## Not connected yet

`plugin/sdlc` is not a Hermes plugin yet: it registers nothing. Connecting it is milestones M4 to M7 in the [execution plan](EXECUTION_PLAN.md).
