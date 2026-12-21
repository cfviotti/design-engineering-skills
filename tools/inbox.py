#!/usr/bin/env python3
"""Inbox housekeeping for the learning loop.

  inbox.py ready            print "<design ready> <engineering ready> <design waiting> <engineering waiting>"
  inbox.py expire [--days N] move one-conversation candidates not seen for N days (default 30) to the archive

Ready means seen in two or more conversations, or stated in general terms by the user
(flag stated-general). See learn/FORMAT.md.
"""
import datetime
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
INBOX = ROOT / "learn" / "inbox"
ARCHIVE = ROOT / "learn" / "archive"


def field(text, name):
    m = re.search(rf"^{name}:[ \t]*(.*)$", text, re.M)
    return m.group(1).strip() if m else ""


def conversations(text):
    value = field(text, "conversations")
    if value.isdigit():
        return int(value)
    # older files: count distinct session ids in the sources
    ids = set()
    for source in re.findall(r"^\s*where:[ \t]*(.*)$", text, re.M):
        _, separator, suffix = source.rpartition(",")
        if separator and suffix.strip():
            ids.add(suffix.split()[0])
    return max(len(ids), 1)


def candidates():
    for path in sorted(INBOX.glob("*.md")):
        text = path.read_text()
        yield path, text, field(text, "lens"), conversations(text), field(text, "flags")


def is_ready(convs, flags):
    return convs >= 2 or "stated-general" in flags


def ready():
    counts = {"design": [0, 0], "engineering": [0, 0]}
    for _, _, lens, convs, flags in candidates():
        if lens in counts:
            counts[lens][1] += 1
            counts[lens][0] += is_ready(convs, flags)
    print(counts["design"][0], counts["engineering"][0], counts["design"][1], counts["engineering"][1])


def expire(days):
    today = datetime.date.today()
    moved = 0
    for path, text, _, convs, flags in candidates():
        if is_ready(convs, flags):
            continue
        last = field(text, "last_seen")
        try:
            age = (today - datetime.date.fromisoformat(last)).days
        except ValueError:
            continue
        if age <= days:
            continue
        stamp = f"verdict: expired\nreviewed: {today.isoformat()}\nreason: one conversation, not seen again in {days} days\n"
        ARCHIVE.mkdir(parents=True, exist_ok=True)
        destination = ARCHIVE / path.name
        index = 1
        while destination.exists():
            destination = ARCHIVE / f"{path.stem}-{index}.md"
            index += 1
        with destination.open("x") as archive:
            archive.write(text.replace("---\n", "---\n" + stamp, 1))
        path.unlink()
        moved += 1
    print(f"expired {moved}")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["ready"]:
        ready()
    elif args[:1] == ["expire"]:
        expire(int(args[2]) if args[1:2] == ["--days"] else 30)
    else:
        sys.exit(__doc__)
