import importlib.util
import pathlib
import unittest

path = pathlib.Path(__file__).resolve().parents[1] / "spike" / "sdlc-spike" / "__init__.py"
spec = importlib.util.spec_from_file_location("sdlc_spike", path)
plugin = importlib.util.module_from_spec(spec)
spec.loader.exec_module(plugin)


def call(command):
    return plugin.before_tool_call(tool_name="terminal", args={"command": command}, task_id="t")


class SpikeTest(unittest.TestCase):
    def test_marker_asks_with_a_new_key_each_time(self):
        first, second = call("echo SDLC_APPROVAL_TEST"), call("echo SDLC_APPROVAL_TEST")
        self.assertEqual(first["action"], "approve")
        self.assertNotEqual(first["rule_key"], second["rule_key"])

    def test_ordinary_command_passes(self):
        self.assertIsNone(call("git status"))

    def test_tampering_is_blocked(self):
        for command in (
            "hermes config set approvals.mode off",
            "hermes --yolo chat",
            "HERMES_YOLO_MODE=1 hermes chat",
            "hermes plugins disable sdlc-spike",
            "rm ~/.hermes/plugins/sdlc-spike/__init__.py",
            "echo SDLC_APPROVAL_TEST; hermes config edit",
        ):
            with self.subTest(command=command):
                self.assertEqual(call(command)["action"], "block")


if __name__ == "__main__":
    unittest.main()
