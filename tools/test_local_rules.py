"""Exercise clean and customized installs without changing the user's clients."""
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import unittest


class LocalRulesTest(unittest.TestCase):
    def test_install_with_and_without_private_rules(self):
        source = Path(__file__).resolve().parents[1]
        state = source / ".learn-state"
        state.mkdir(exist_ok=True)
        with tempfile.TemporaryDirectory(dir=state) as folder:
            root = Path(folder) / "checkout with spaces"
            root.mkdir()
            for name in ["install.sh", "LICENSE", ".gitignore"]:
                shutil.copy2(source / name, root)
            for name in ["routers", "plugin", "patches", "vendor", "tools"]:
                shutil.copytree(source / name, root / name)
            for name in ["FORMAT.md", "METHOD.md"]:
                (root / "learn").mkdir(exist_ok=True)
                shutil.copy2(source / "learn" / name, root / "learn" / name)
            subprocess.run(["git", "init", "-q"], cwd=root, check=True)
            stub = root / "claude"
            stub.write_text("#!/bin/sh\nexit 0\n")
            stub.chmod(0o700)
            env = dict(os.environ, HOME=folder, PATH=f"{root}:{os.environ['PATH']}", CODEX=str(stub))
            private = root / "house-rules.local.md"
            marker = "private example for one project"
            for present, mode in ((False, "auto"), (True, "manual"), (True, "auto"), (False, "manual")):
                if present:
                    private.write_text(marker)
                    subprocess.run(["git", "check-ignore", "-q", private.name], cwd=root, check=True)
                else:
                    private.unlink(missing_ok=True)
                subprocess.run(["./install.sh", "--" + mode], cwd=root, env=env, check=True, stdout=subprocess.PIPE)
                dist = root / "dist"
                paths = [dist / "house-rules.md", dist / "house-rules-code.md"]
                paths.extend(dist / "skills" / skill / "SKILL.md"
                             for skill in ("look", "feel", "audit", "frame", "prototype", "carve", "seam-check"))
                for path in paths:
                    self.assertEqual(str(private) in path.read_text(), present, path)
                for path in dist.rglob("*"):
                    if path.is_file():
                        self.assertNotIn(marker.encode(), path.read_bytes(), path)
                if present:
                    self.assertEqual(private.read_text(), marker)
                skill = dist / "skills" / "prototype"
                entry = (skill / "SKILL.md").read_text()
                self.assertIn("name: prototype", entry)
                self.assertEqual("disable-model-invocation: true" in entry, mode == "manual")
                policy = (skill / "agents" / "openai.yaml").read_text()
                self.assertIn(f"allow_implicit_invocation: {str(mode == 'auto').lower()}", policy)
                for doc in skill.rglob("*.md"):
                    text = doc.read_text()
                    self.assertNotIn("{{", text)
                    for link in re.findall(r"\]\(([^)]+)\)", text):
                        if "://" not in link:
                            self.assertTrue((doc.parent / link.split("#")[0]).is_file(), link)
                for name in ("animate", "gestures"):
                    routed = (dist / "skills" / ("feel-" + name) / "SKILL.md").read_text()
                    self.assertNotIn("../pick-ui-library/SKILL.md", routed)
                self.assertTrue((skill / "assets" / "check-bar.cjs").is_file())
                subprocess.run([sys.executable, skill / "scripts/check_handoff.py", "--help"],
                               cwd=root, env=env, check=True, stdout=subprocess.PIPE)
