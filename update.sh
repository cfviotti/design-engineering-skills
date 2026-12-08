#!/usr/bin/env bash
# Pulls upstream changes into vendor/ for review. Nothing is installed or committed.
#   ./update.sh          fetch every set in vendor/VENDOR.lock
#   ./update.sh krehel   fetch one set
# Then: git diff vendor/  (read it), ./install.sh, and commit when you are happy.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
LOCK="$ROOT/vendor/VENDOR.lock"
only="${1:-}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

newlock="$TMP/lock"
while read -r set repo commit notes; do
  case "$set" in ""|\#*) echo "$set $repo $commit $notes" >> "$newlock"; continue ;; esac
  if [ -n "$only" ] && [ "$set" != "$only" ]; then echo "$set $repo $commit $notes" >> "$newlock"; continue; fi
  git clone -q --filter=blob:none "$repo" "$TMP/$set"
  head="$(git -C "$TMP/$set" rev-parse HEAD)"
  if [ "$head" = "$commit" ]; then
    echo "$set: up to date ($commit)"
    echo "$set $repo $commit $notes" >> "$newlock"; continue
  fi
  echo "== $set: $commit -> $head"
  git -C "$TMP/$set" log --oneline "$commit..$head" | sed 's/^/   /'
  case "$set" in
    krehel)
      rsync -a --delete --exclude LICENSE "$TMP/$set/skills/" "$ROOT/vendor/krehel/"
      cp "$TMP/$set/LICENSE" "$ROOT/vendor/krehel/LICENSE" ;;
    emil)
      excluded="$(sed -n 's/.*excluded: *//p' <<< "$notes")"
      args=(--exclude LICENSE --exclude ui-cheatsheet.md --exclude performance-cheatsheet.md)
      for e in $excluded; do args+=(--exclude "$e"); done
      rsync -a --delete "${args[@]}" "$TMP/$set/skills/" "$ROOT/vendor/emil/"
      cp "$TMP/$set/LICENSE" "$TMP/$set/ui-cheatsheet.md" "$TMP/$set/performance-cheatsheet.md" "$ROOT/vendor/emil/" ;;
    vercel)
      rsync -a --delete "$TMP/$set/skills/web-design-guidelines/" "$ROOT/vendor/vercel/web-design-guidelines/" ;;
    uxcel|dembrandt)
      # notes = "files: <upstream path> ..."; each path keeps its folder minus the top level (ux/, skills/)
      rm -rf "$ROOT/vendor/$set"; mkdir -p "$ROOT/vendor/$set"
      for f in ${notes#files: }; do
        dest="$ROOT/vendor/$set/${f#*/}"; mkdir -p "$dest"
        cp "$TMP/$set/$f/SKILL.md" "$dest/"
      done
      cp "$TMP/$set/LICENSE" "$ROOT/vendor/$set/LICENSE" ;;
    *) echo "unknown set $set" >&2; exit 1 ;;
  esac
  echo "$set $repo $head $notes" >> "$newlock"
done < "$LOCK"
mv "$newlock" "$LOCK"

echo
echo "Review with: git -C \"$ROOT\" diff --stat vendor/ && git -C \"$ROOT\" diff vendor/"
"$ROOT/install.sh" --check || echo "A patch no longer applies. Regenerate it before installing."
