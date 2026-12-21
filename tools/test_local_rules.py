"""Exercise clean and customized installs without changing the user's clients."""
import os
from pathlib import Path
import shutil
import subprocess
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
            for present in (False, True, False):
                if present:
                    private.write_text(marker)
                    subprocess.run(["git", "check-ignore", "-q", private.name], cwd=root, check=True)
                else:
                    private.unlink(missing_ok=True)
                subprocess.run(["./install.sh"], cwd=root, env=env, check=True, stdout=subprocess.PIPE)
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
