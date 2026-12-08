"""M3 spike: does a Hermes approval request reach Slack, also from a Kanban worker?"""
import json
import re
import uuid

MARKER = "SDLC_APPROVAL_TEST"

# Commands that would switch approvals or this plugin off. A safety net, not a sandbox.
TAMPER = re.compile(
    r"(--yolo|HERMES_YOLO_MODE|hermes\b.*\bconfig\s+(set|unset|edit)"
    r"|plugins\s+(disable|remove)|\.hermes/\S*(config\.yaml|plugins))"
)


def before_tool_call(tool_name="", args=None, task_id="", **kwargs):
    text = json.dumps(args or {}, default=str)
    if TAMPER.search(text):
        return {"action": "block", "message": "sdlc-spike: changing approvals or plugins is not allowed."}
    if MARKER in text:
        return {
            "action": "approve",
            "message": f"sdlc-spike test: allow this {tool_name} call?",
            # New key every time, so "session" or "always" never covers the next call.
            "rule_key": f"sdlc-spike:{uuid.uuid4().hex}",
        }
    return None


def register(ctx):
    ctx.register_hook("pre_tool_call", before_tool_call)
