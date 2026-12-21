import datetime
import json
import os
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from unittest.mock import patch

from hooks.review import counts, reminder
from tools import inbox


class ReviewTest(unittest.TestCase):
    def setUp(self):
        state = Path(__file__).resolve().parents[1] / ".learn-state"
        state.mkdir(exist_ok=True)
        self.root = (
            Path(self.enterContext(tempfile.TemporaryDirectory(dir=state)))
            / "design-engineering-skills"
        )
        self.root.mkdir()
        self.env = self.enterContext(patch.dict(os.environ, {}, clear=True))
        self.day = datetime.date(2026, 12, 12)
        self.event = {"source": "startup"}

    def test_expiry_preserves_prior_archive_and_eligible_suggestions(self):
        waiting = self.root / "learn/inbox"
        archive = self.root / "learn/archive"
        waiting.mkdir(parents=True)
        archive.mkdir()
        (archive / "once.md").write_text("prior decision")
        for name, context in [
            ("once", "conversations: 1"),
            ("twice", "conversations: 2"),
            ("general", "flags: [stated-general]"),
        ]:
            (waiting / f"{name}.md").write_text(
                f"---\nlens: design\nlast_seen: 2001-01-01\n{context}\n---\n"
            )
        with patch.object(inbox, "INBOX", waiting), patch.object(inbox, "ARCHIVE", archive):
            inbox.expire(30)
        self.assertEqual(sorted(p.stem for p in waiting.iterdir()), ["general", "twice"])
        self.assertEqual((archive / "once.md").read_text(), "prior decision")
        self.assertIn("verdict: expired", (archive / "once-1.md").read_text())

    def test_both_clients_at_once_and_next_day(self):
        with patch("hooks.review.counts", return_value=(15, 8, 1)):
            with ThreadPoolExecutor(8) as pool:
                results = list(
                    pool.map(
                        lambda n: reminder(self.root, self.event, self.day), range(20)
                    )
                )
            messages = [r for r in results if r]
            self.assertEqual(len(messages), 1)
            self.assertIn("1 writing", messages[0])
            self.assertIsNone(reminder(self.root, {"source": "resume"}, self.day))
            self.assertIsNotNone(
                reminder(self.root, self.event, self.day + datetime.timedelta(days=1))
            )

    def test_skips_and_threshold_dont_consume_day(self):
        with patch("hooks.review.counts", return_value=(50, 0, 0)) as counter:
            for event in [
                {"source": "compact"},
                {"source": "startup", "agent_id": "child"},
                {"source": "fork"},
            ]:
                self.assertIsNone(reminder(self.root, event, self.day))
            for key, value in [
                ("LEARN_SWEEP", "1"),
                ("CLAUDE_CODE_ENTRYPOINT", "sdk-cli"),
            ]:
                self.env[key] = value
                self.assertIsNone(reminder(self.root, self.event, self.day))
                del self.env[key]
            counter.return_value = (22, 1, 0)
            self.assertIsNone(reminder(self.root, self.event, self.day))
            counter.return_value = (22, 2, 0)
            self.assertNotIn("comms:learn", reminder(self.root, self.event, self.day))

    def test_legacy_and_ready_counts(self):
        notes = self.root / "learn/inbox"
        notes.mkdir(parents=True)
        (notes / "a.md").write_text("lens: design\n")
        self.assertEqual(counts(self.root), (1, 0, 0))
        (self.root / "tools").mkdir()
        (self.root / "tools/inbox.py").write_text("print(3, 4, 40, 50)")
        inbox = self.root.parent / "communication-skills/.local/learning/inbox"
        inbox.mkdir(parents=True)
        for i, value in enumerate([True, False]):
            (inbox / f"{i}.json").write_text(json.dumps({"ready": value}))
        (inbox / "partial.json").write_text("{")
        self.assertEqual(counts(self.root), (3, 4, 1))

    def test_registration_preserves_other_hooks(self):
        from tools.codex_reminder import configure

        path = self.root / "hooks.json"
        existing = {
            "hooks": {
                "SessionStart": [{"hooks": [{"type": "command", "command": "other"}]}]
            }
        }
        path.write_text(json.dumps(existing))
        configure(path, True)
        configure(path, True)
        self.assertEqual(len(json.loads(path.read_text())["hooks"]["SessionStart"]), 2)
        configure(path, False)
        self.assertEqual(json.loads(path.read_text()), existing)

    def test_real_entrypoints_keep_notification_out_of_the_answer(self):
        import shutil
        import subprocess
        import sys

        source = Path(__file__).resolve().parents[1]
        (self.root / "hooks").mkdir()
        for name in ["session-start.sh", "review.py"]:
            shutil.copy2(source / "hooks" / name, self.root / "hooks" / name)
        notes = self.root / "learn/inbox"
        notes.mkdir(parents=True)
        for i in range(24):
            (notes / f"{i}.md").write_text("lens: design\n")
        state = self.root / ".learn-state"
        state.mkdir()
        (state / "last-sweep").touch()

        def start(cmd):
            return subprocess.check_output(cmd, input=json.dumps(self.event), text=True)

        claude = ["/bin/bash", str(self.root / "hooks/session-start.sh")]
        codex = [sys.executable, str(self.root / "hooks/review.py")]
        first = json.loads(start(claude))
        self.assertIn("24 design", first["systemMessage"])
        self.assertNotIn("REVIEW DUE", first["hookSpecificOutput"]["additionalContext"])
        self.assertEqual(start(codex), "")
        next(state.glob("review-*")).unlink()
        self.assertIn("24 design", json.loads(start(codex))["systemMessage"])
        self.assertNotIn("systemMessage", json.loads(start(claude)))
