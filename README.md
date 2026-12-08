# design-engineering-skills

Caio's design-engineering setup for Claude Code and Codex, installed as one plugin, `design-eng`: three design skills (each a router over one author's skills, all bound by one set of house rules), a problem-framing skill that runs before them, his two reviewed profiles, and a learning loop that captures his corrections without enforcing them until he approves them.

| Skill | What it covers | Built from |
| --- | --- | --- |
| `design-eng:look` | Layout, type, color, surfaces, copy, edge cases, states, variants, design reviews | Jakub Krehel's skills |
| `design-eng:feel` | Animation, transitions, gestures, press and hover feel, jank, layout shift | Emil Kowalski's skills |
| `design-eng:audit` | A checklist pass against the Web Interface Guidelines, reported as `file:line` | Vercel's web-design-guidelines |
| `design-eng:frame` | Before a new feature or flow: who it is for, the job, tagged evidence, today, company effect, one signal and one guardrail, then directions | House skill; sources listed at its end |

| `design-eng:learn-taste` | Review captured UI and UX corrections into the design profile (manual only) | Adapted from Emil Kowalski's learn-taste |
| `design-eng:learn-standards` | Review captured engineering corrections into the engineering profile (manual only) | Same loop, engineering lens |

Every vendor skill also installs on its own, manual-only, under its router: `design-eng:look:better-layout`, `design-eng:feel:animate` and so on (`/design-eng:look:better-layout` in Claude Code, `$design-eng:look:better-layout` in Codex). Each reads the house rules first. Left out: Krehel's `better-motion` and Emil's `break-ui` and `prototype` (the house rules route that work elsewhere), Emil's `learn-taste` (ours replaces it), and Vercel's guidelines (that is `audit` itself). In Claude Code, `/look` still works as a shorthand for `/design-eng:look`.

## Profiles

`profiles/design-profile.md` and `profiles/engineering-profile.md` are the only rules. Both global instruction files (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`) point to them. New rules enter only through a review.

## The learning loop

1. **Capture, never enforce.** A SessionStart hook tells every Claude Code session to log corrections (explicit ones, edits to files the agent wrote, repeated nudges, rejections, confirmed non-obvious choices) as candidates in `learn/inbox/`, one file each (`learn/FORMAT.md`). Codex gets the same instruction from `~/.codex/AGENTS.md`.
2. **Background sweep.** The same hook starts `tools/sweep.sh` at most every 20 minutes, and a PreCompact hook runs it on a long session before it is summarized. It reads only new text from Claude Code and Codex transcripts (`tools/digest.py`), and a headless Claude writes or merges candidates and flags narrow ones. Sessions that are never closed are still swept.
3. **Review at 24.** When 24 or more candidates wait, the next session opens by offering `/design-eng:learn-taste review` and `/design-eng:learn-standards review`. You keep, narrow, kill or turn each into a code check; kept rules go to the profile, every reviewed candidate goes to `learn/archive/` with its verdict.
4. **Blank slate.** Install marks every existing transcript as read, and nothing is imported from auto-memory, which keeps working as before.

State (offsets, the sweep log, the last digest) lives in the git-ignored `.learn-state/`.

## How it fits together

- `vendor/` holds exact copies of the upstream skills, pinned in `vendor/VENDOR.lock`. They are never edited by hand and never installed as skills, so they cannot trigger on their own.
- `patches/` changes the few vendor lines that contradict the house rules (dashes, title case, overflow masking, accessibility as blockers, disabled submit buttons). A patch that stops applying after an update fails the build loudly.
- `parked/` holds work that is not built or installed (see its README).
- `routers/` holds the three router skills, `frame` (a house skill, not a router, with no house rules inlined since they cover UI) and `house-rules.md`, which is inlined into each router at build time, followed by a final check the agent runs before answering.
- `learn/` holds the method, the candidate format, the inbox and the archive; `hooks/` and `tools/` run the capture.
- `install.sh` builds `dist/` as the `design-eng` plugin (vendor copies with the patches applied, the routers, `frame`, the learn skills and each vendor skill on its own), registers `.claude-plugin/marketplace.json` as a local marketplace in Claude Code and Codex, installs the plugin in both, and adds the two learn hooks to `~/.claude/settings.json`. Claude Code reads `dist/` in place, so a rebuild shows at the next session or after `/reload-plugins`. Codex keeps a copy, which every install refreshes.

## Commands

```bash
./install.sh            # rebuild and link, keeping the current mode
./install.sh --auto     # agents may pick look, feel, audit or frame on their own (default)
./install.sh --manual   # they run only when called by name: /design-eng:look in Claude Code, $design-eng:look in Codex
./install.sh --check    # prove the patches still apply, without touching anything
./install.sh --uninstall  # removes the plugin, the marketplace and the learn hooks
./update.sh             # pull upstream changes into vendor/ for review; installs nothing
```

After `./update.sh`, read `git diff vendor/`, run `./install.sh`, then commit.

## Licenses

Krehel's and Emil's skills are MIT (`vendor/krehel/LICENSE`, `vendor/emil/LICENSE`). Uxcel's and dembrandt's files are MIT (`vendor/uxcel/LICENSE`, `vendor/dembrandt/LICENSE`). Vercel's guidelines carry their own license in `vendor/vercel/`.
