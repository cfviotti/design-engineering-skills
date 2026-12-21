#!/usr/bin/env python3
"""Detect changes to explicitly reviewed prototype inputs. Run from the project root."""
import argparse
import hashlib
import json
from pathlib import Path
import sys

RECORD = Path("handoff-review.json")


def fingerprint(name):
    root = Path(name)
    if root.is_absolute() or not root.parts or ".." in root.parts or root == RECORD:
        raise ValueError(f"Choose a project-relative source file or directory: {name}")
    if any(p.is_symlink() for p in (root, *root.parents)):
        raise ValueError(f"Choose a local path without symlinks: {name}")
    paths = sorted(root.rglob("*")) if root.is_dir() else [root]
    digest = hashlib.sha256()
    count = 0
    for path in paths:
        if path.is_symlink():
            raise ValueError(f"Review the source of this symlink separately: {path}")
        if path.is_dir():
            continue
        if not path.is_file():
            raise ValueError(f"Missing or unsupported input: {path}")
        with path.open("rb") as stream:
            data = hashlib.file_digest(stream, "sha256")
        digest.update(path.as_posix().encode() + b"\0" + data.digest())
        count += 1
    if not count:
        raise ValueError(f"No files to review in {name}")
    return digest.hexdigest()


def run():
    cli = argparse.ArgumentParser(description=__doc__)
    actions = cli.add_subparsers(required=True, dest="action")
    actions.add_parser("check", help="Check inputs against the last review without writing")
    review = actions.add_parser("review", help="Record a completed review after testing the build")
    review.add_argument("--inputs", nargs="+", help="Set or replace the list of files and directories")
    review.add_argument("--evidence", required=True, help="What you exercised and observed, or a test record")
    args = cli.parse_args()
    if RECORD.is_symlink():
        raise ValueError("The review record must be a local file")
    previous = json.loads(RECORD.read_text(encoding="utf-8")) if RECORD.exists() else {}
    if not isinstance(previous, dict) or not isinstance(previous.get("inputs", {}), dict):
        raise ValueError(f"Invalid review record: {RECORD}")
    inputs = previous.get("inputs", {})
    if args.action == "check":
        if not inputs or not str(previous.get("evidence") or "").strip():
            raise ValueError("No completed review. Check the running build against Handoff first.")
        changed = [name for name, old in inputs.items() if fingerprint(name) != old]
        if changed:
            raise ValueError("Review required. Changed since the last review: " + ", ".join(changed))
        print("Reviewed inputs unchanged. This does not verify behavior.")
        return

    names = args.inputs or list(inputs)
    if not names or not args.evidence.strip():
        raise ValueError("List the reviewed --inputs and provide --evidence of the check")
    values = {name: fingerprint(name) for name in names}
    record = {"inputs": values, "evidence": args.evidence.strip()}
    RECORD.write_text(json.dumps(record, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    print(f"Recorded {len(values)} reviewed inputs in {RECORD}")


if __name__ == "__main__":
    try:
        run()
    except (OSError, ValueError) as exc:
        sys.exit(str(exc))
