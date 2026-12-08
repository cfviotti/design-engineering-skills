# design-skills

Three design skills for Claude Code and Codex, each a router over one author's skills, all bound by one set of house rules.

| Skill | What it covers | Built from |
| --- | --- | --- |
| `look` | Layout, type, color, surfaces, copy, edge cases, states, variants, design reviews, and UX structure | Jakub Krehel's skills, plus a house `ux-structure` skill over chosen Uxcel and dembrandt files |
| `feel` | Animation, transitions, gestures, press and hover feel, jank, layout shift | Emil Kowalski's skills |
| `audit` | A checklist pass against the Web Interface Guidelines, reported as `file:line` | Vercel's web-design-guidelines |

## How it fits together

- `vendor/` holds exact copies of the upstream skills, pinned in `vendor/VENDOR.lock`. They are never edited by hand and never installed as skills, so they cannot trigger on their own.
- `patches/` changes the few vendor lines that contradict the house rules (dashes, title case, overflow masking, accessibility as blockers, disabled submit buttons). A patch that stops applying after an update fails the build loudly.
- `house/ux-structure/` is the one skill written here: how to structure a screen or flow before styling it. `look` routes to it, and it points to the vendored Uxcel and dembrandt files for depth.
- `routers/` holds the three router skills and `house-rules.md`, which is inlined into each router at build time, followed by a final check the agent runs before answering.
- `install.sh` builds `dist/` (vendor copies with the patches applied, plus the routers) and links `dist/look`, `dist/feel` and `dist/audit` into `~/.claude/skills` and `~/.agents/skills`.

## Commands

```bash
./install.sh            # rebuild and link, keeping the current mode
./install.sh --auto     # agents may pick look, feel or audit on their own (default)
./install.sh --manual   # they run only when called by name: /look in Claude Code, $look in Codex
./install.sh --check    # prove the patches still apply, without touching anything
./install.sh --uninstall
./update.sh             # pull upstream changes into vendor/ for review; installs nothing
```

After `./update.sh`, read `git diff vendor/`, run `./install.sh`, then commit.

## Licenses

Krehel's and Emil's skills are MIT (`vendor/krehel/LICENSE`, `vendor/emil/LICENSE`). Uxcel's and dembrandt's files are MIT (`vendor/uxcel/LICENSE`, `vendor/dembrandt/LICENSE`). Vercel's guidelines carry their own license in `vendor/vercel/`.
