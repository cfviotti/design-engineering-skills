"""Run the bundled prototype check as a project would, without touching a real guide."""
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


class HandoffTest(unittest.TestCase):
    def setUp(self):
        source = Path(__file__).resolve().parents[1]
        self.script = source / "routers/prototype/scripts/check_handoff.py"
        state = source / ".learn-state"
        state.mkdir(exist_ok=True)
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory(dir=state)))
        self.record = self.root / "handoff-review.json"
        self.screen = self.root / "app" / "screen"
        self.screen.parent.mkdir()
        self.screen.write_text("first draft")
        self.guide = self.root / "guide notes.md"
        self.guide.write_text("review steps")

    def invoke(self, *args, ok=True):
        result = subprocess.run([sys.executable, self.script, *args], cwd=self.root,
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 0 if ok else 1, result)

    def review(self, *args, ok=True):
        self.invoke("review", "--evidence", "Reopened the draft", *args, ok=ok)

    def test_review_scope_and_changes(self):
        self.invoke("check", ok=False)
        self.assertFalse(self.record.exists())
        self.review("--inputs", "app", self.guide.name)
        initial = self.record.read_bytes()
        self.invoke("check")
        self.screen.write_text("new behavior")
        self.invoke("check", ok=False)
        self.assertEqual(self.record.read_bytes(), initial)
        self.review()
        self.invoke("check")
        fixture = self.screen.with_name("fixture")
        fixture.write_text("new scenario")
        self.invoke("check", ok=False)
        self.review()
        fixture.unlink()
        self.invoke("check", ok=False)
        self.review()
        self.guide.write_text("new guidance")
        self.invoke("check", ok=False)
        self.guide.unlink()
        self.invoke("check", ok=False)

    def test_unreviewable_inputs(self):
        (self.root / "alias").symlink_to(self.screen)
        for invalid in ("alias", "missing", ".", "../", self.record.name, str(self.screen)):
            self.review("--inputs", invalid, ok=False)
        self.invoke("review", "--inputs", "app", "--evidence", "  ", ok=False)
        self.assertFalse(self.record.exists())

    def test_no_silent_scope_change(self):
        self.review("--inputs", "app", self.guide.name)
        other = self.root / "other"
        other.write_text("not covered until explicitly chosen")
        self.invoke("check")
        self.review("--inputs", "app", self.guide.name, other.name)
        other.rename(self.root / "renamed")
        self.invoke("check", ok=False)
