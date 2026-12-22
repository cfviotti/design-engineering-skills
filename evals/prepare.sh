#!/usr/bin/env bash
# Render two trusted revisions with their own installers, without registering either.
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# != 2 ]]; then
    echo "Usage: bash evals/prepare.sh BASELINE CANDIDATE" >&2
    exit 2
fi
mkdir -p .tools
run="$(mktemp -d "$PWD/.tools/comparison.XXXXXXXX")"
mkdir -p "$run/bin" "$run/home"
# Both client names resolve to the same inert command, as in the installer tests.
printf '#!/bin/sh\nexit 0\n' > "$run/bin/claude"
chmod +x "$run/bin/claude"
snapshot() {
    local root="$run/$1" commit
    commit="$(git rev-parse --verify --end-of-options "$2^{commit}")"
    mkdir "$root"
    git archive "$commit" | tar -xf - -C "$root"
    git -C "$root" init -q
    HOME="$run/home" PATH="$run/bin:$PATH" CODEX="$run/bin/claude" \
        "$root/install.sh" --auto > "$run/$1.log"
    printf '%s  %s/dist\n' "$commit" "$root"
}
snapshot baseline "$1"
snapshot candidate "$2"
cp evals/evals.json "$run/"
