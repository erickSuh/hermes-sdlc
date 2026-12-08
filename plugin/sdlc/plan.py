"""Check a plan and group its steps into waves that are safe to run in parallel."""
import posixpath
import re

REQUIRED = ("id", "depends_on", "files", "done_when")
STEP_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]{0,63}")  # same rule as state.TASK_ID


class PlanError(Exception):
    pass


def _path(raw):
    if not isinstance(raw, str) or not raw.strip():
        raise PlanError(f"invalid file path: {raw!r}")
    path = posixpath.normpath(raw.strip())
    if path.startswith(("/", "~")) or path in (".", "..") or path.startswith("../") or "*" in path:
        raise PlanError(f"use a plain path inside the workspace, not {raw!r}")
    return path.casefold()  # macOS file names usually ignore case


def _overlap(first, second):
    return any(a == b or a.startswith(b + "/") or b.startswith(a + "/") for a in first for b in second)


def validate(steps):
    """Return {id: step} with normalised paths, or raise PlanError."""
    if not isinstance(steps, list) or not steps:
        raise PlanError("the plan has no steps")
    by_id = {}
    for step in steps:
        missing = [key for key in REQUIRED if not isinstance(step, dict) or key not in step]
        if missing:
            raise PlanError(f"step is missing {missing}")
        if not isinstance(step["id"], str) or not STEP_ID.fullmatch(step["id"]):
            raise PlanError(f"step id may use only letters, digits, _ and -: {step['id']!r}")
        if step["id"] in by_id:
            raise PlanError(f"repeated step id: {step['id']!r}")
        if not isinstance(step["depends_on"], list) or not isinstance(step["files"], list):
            raise PlanError(f"{step['id']}: depends_on and files must be lists")
        if not str(step["done_when"]).strip():
            raise PlanError(f"{step['id']}: done_when is empty")
        by_id[step["id"]] = {**step, "files": [_path(f) for f in step["files"]]}
    for step in by_id.values():
        unknown = [d for d in step["depends_on"] if d not in by_id]
        if unknown:
            raise PlanError(f"{step['id']} depends on unknown steps {unknown}")
    return by_id


def waves(steps):
    """List of waves. A step with no files declared always runs alone."""
    pending = validate(steps)
    done, result = set(), []
    while pending:
        ready = [s for s in pending.values() if set(s["depends_on"]) <= done]
        if not ready:
            raise PlanError(f"circular dependency among {sorted(pending)}")
        wave = []
        for step in ready:
            alone = not step["files"] or any(not other["files"] for other in wave)
            if wave and (alone or any(_overlap(step["files"], other["files"]) for other in wave)):
                continue
            wave.append(step)
        result.append([s["id"] for s in wave])
        for step in wave:
            done.add(step["id"])
            del pending[step["id"]]
    return result
