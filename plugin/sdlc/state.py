"""Per-task STATE.md: written by code, atomically, so a lost session can continue.

The file is Markdown for people. The JSON block inside it is the source of truth.
"""
import contextlib
import datetime
import fcntl
import json
import os
import pathlib
import re
import tempfile

DEFAULT_ROOT = pathlib.Path.home() / "sdlc" / "runs"
TASK_ID = re.compile(r"[A-Za-z0-9][A-Za-z0-9_-]{0,63}")
# The data block is always written last. json.dumps never emits a raw newline inside
# a string, so the last marker in the file is the real one.
MARKER = "\n## Data\n```json\n"
# A safety net for obvious secrets, not a full scanner.
SECRET = re.compile(
    r"xox[abposr]-[A-Za-z0-9-]{10,}|xapp-[A-Za-z0-9-]{10,}|sk-[A-Za-z0-9_-]{20,}"
    r"|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|-----BEGIN [A-Z ]*PRIVATE KEY"
)


class StateError(Exception):
    """The state cannot be trusted or the change is not allowed. Stop and ask."""


def _line(value):
    """Values shown above the data block stay on one line."""
    return " ".join(str(value).split())


def _check_step_id(step_id):
    if not isinstance(step_id, str) or not TASK_ID.fullmatch(step_id):
        raise StateError(f"invalid step id: {step_id!r}")


def _now():
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")


class TaskState:
    def __init__(self, task_id, root=DEFAULT_ROOT):
        if not TASK_ID.fullmatch(task_id):
            raise StateError(f"invalid task id: {task_id!r}")
        self.dir = pathlib.Path(root) / task_id
        self.path = self.dir / "STATE.md"
        self.task_id = task_id

    # --- reading and writing -------------------------------------------------

    def create(self, version, task, criteria):
        self.dir.mkdir(parents=True, exist_ok=True, mode=0o700)
        with self._lock():
            if self.path.exists():
                raise StateError("task already exists; load it instead")
            self._write({
                "task_id": self.task_id, "version": version, "task": task,
                "criteria": criteria, "plan": [], "steps": {}, "reviews": {},
                "revising": {}, "approvals": [], "next_action": "write the plan",
            })

    def load(self):
        try:
            _, marker, tail = self.path.read_text(encoding="utf-8").rpartition(MARKER)
            body = tail.rstrip()
            if not marker or not body.endswith("\n```"):
                raise ValueError("no data block at the end of the file")
            return json.loads(body[:-4])
        except (OSError, ValueError) as error:
            raise StateError(f"cannot read {self.path}: {error}") from error

    @contextlib.contextmanager
    def update(self):
        """Read, change and write under a lock, so parallel lanes do not overwrite each other."""
        with self._lock():
            data = self.load()
            yield data
            self._write(data)

    @contextlib.contextmanager
    def _lock(self):
        if not self.dir.is_dir():
            raise StateError(f"no such task: {self.task_id}")
        with open(self.dir / ".lock", "a") as handle:
            fcntl.flock(handle, fcntl.LOCK_EX)
            yield

    def _write(self, data):
        data["updated"] = _now()
        body = json.dumps(data, indent=2, ensure_ascii=False)
        if SECRET.search(body):
            raise StateError("refusing to write something that looks like a secret")
        steps = "\n".join(f"- {_line(key)}: {_line(value['status'])}" for key, value in data["steps"].items())
        # json.dumps escapes newlines, so no value can close the JSON block early.
        text = (
            f"# Task {data['task_id']}\n\n"
            f"- Version: {_line(data['version'])}\n- Updated: {data['updated']}\n"
            f"- Next action: {_line(data['next_action'])}\n\n"
            f"## Steps\n{steps or '- (none yet)'}\n\n"
            f"## Data\n```json\n{body}\n```\n"
        )
        descriptor, temporary = tempfile.mkstemp(dir=self.dir, prefix=".state-")
        try:
            with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
                handle.write(text)
                handle.flush()
                os.fsync(handle.fileno())
            os.replace(temporary, self.path)
        finally:
            if os.path.exists(temporary):
                os.unlink(temporary)

    # --- steps ---------------------------------------------------------------

    def start_step(self, step_id):
        """Record the step BEFORE running it."""
        _check_step_id(step_id)
        with self.update() as data:
            status = data["steps"].get(step_id, {}).get("status")
            if status in ("started", "done"):
                raise StateError(f"step {step_id} is already {status}; inspect before running again")
            data["steps"][step_id] = {"status": "started", "at": _now()}
            data["next_action"] = f"finish step {step_id}"

    def finish_step(self, step_id, ok, result, next_action):
        with self.update() as data:
            if data["steps"].get(step_id, {}).get("status") != "started":
                raise StateError(f"step {step_id} was not started")
            data["steps"][step_id] = {"status": "done" if ok else "failed", "result": result, "at": _now()}
            data["next_action"] = next_action

    def unfinished_steps(self):
        """Started with no result: these may be half done."""
        return [key for key, value in self.load()["steps"].items() if value["status"] == "started"]

    # --- approvals: one approval, one use ------------------------------------

    def record_approval(self, action):
        with self.update() as data:
            data["approvals"].append({"action": action, "used": False, "at": _now()})

    def use_approval(self, action):
        with self.update() as data:
            for approval in data["approvals"]:
                if approval["action"] == action and not approval["used"]:
                    approval["used"] = True
                    return True
        return False
