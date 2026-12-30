# Design Eng

A plugin for Claude Code and Codex. Ask for a second look at a screen, try different layouts, tune an interaction or review where a design decision belongs in the code. These are my own defaults. [Customize the house rules](#customize-the-house-rules) without maintaining a fork.

## Install

Use Bash, Git, Python 3.11+ and at least one client CLI. Keep the checkout in place. The generated skills refer back to files in it.

```sh
git clone https://github.com/cfviotti/design-engineering-skills.git
cd design-engineering-skills
./install.sh --check
./install.sh
```

The installer builds the plugin locally, registers it with each available client and creates empty local profiles if missing. Set `CODEX` to the executable path if needed. Review the plugin hooks in your client before trusting them. Start a new session.

Try `/design-eng:look` in Claude Code or `$design-eng:look` in Codex with a screenshot and “What can someone understand before scrolling? Show me two ways to make the next step obvious.”

| Skill | When to use it |
| --- | --- |
| `frame` | Identify the audience and task, or revisit a direction that still confuses people. |
| `prototype` | Build and iterate a working product flow, keep its handoff and checks current, or move agreed behavior into the app. |
| `look` | Choose a visual direction, compare layouts, improve hierarchy or review a design. |
| `feel` | Tune feedback and motion for each interaction, including explanation and delight. |
| `audit` | Check a UI against Vercel's Web Interface Guidelines. |
| `carve` | Design an interface. Decide what one side guarantees and what the caller chooses. |
| `seam-check` | Follow a change through both sides, including unchanged callers. Review work in progress or a PR. It reports first. |
| `grilling` | Interview the author about unresolved choices in a plan. |
| `learn-taste` and `learn-standards` | Review suggested preferences and approve or reject each one. Manual only. |

Use `carve` before changing a boundary. For example, decide which layer can confirm a reservation and which one shows the result. Once the first action works across both sides, run `seam-check` on that change. It can catch a client that still assumes success before confirmation. Review findings before asking for `seam-check fix`. Public contract changes require approval.

The default mode lets agents select relevant skills. Use `./install.sh --manual` for explicit invocation or `./install.sh --auto` to switch back. Bundled skills can also be selected directly, for example `design-eng:look:better-layout`. These individual skills are manual only.

## Prototype a feature

Start with `/design-eng:prototype` in Claude Code or `$design-eng:prototype` in Codex. Name the target project if you have one. You can use the same skill throughout the work.

- **Build.** “Prototype changing a reminder for one meeting in our calendar app. I want to see whether someone understands who will get notified. Keep all changes local.”
- **Iterate.** “Try editing an entire series. Keep the single meeting as the default. Make it possible to recover from a failed save.”
- **Review.** “Which behaviors and tests must carry over from this demo? Check both the calendar and meeting detail entry points. Report gaps only.”
- **Migrate.** “Implement the agreed flow in our app, including the missing server operation. Verify both entry points and preserve existing reminders.”

The skill checks [how the target is built](skills/prototype/references/build.md) before choosing a stack. It brings in Frame, Carve, Look and Feel when their decisions arise. Comms helps with explanations when available.

A prototype for an existing app follows its component and motion conventions from the first build. My [stack defaults](preferences/stack.md) fill the gaps for a new project. [See how to check the destination](skills/prototype/references/build.md#choose-components-and-motion).

You can try capabilities the product doesn't have yet. For example, the current calendar might save immediately. Prototype reviewing the affected meetings before saving. Keep the actual client when possible and [simulate the proposed operation](skills/prototype/references/services.md). Try losing a response after the save and retrying after someone else edits the series. Replay the same checks against the real service during migration.

Every working build includes a [prototype bar](skills/prototype/references/bar.md). **Prototype Options** can open a couple of controls or a full workspace of examples. It stays open while you change settings and switch scenarios. **Reset** restarts the current example. **Handoff** explains what to try, why it behaves that way and what is still simulated. You can return to your draft.

Keep [the guide](skills/prototype/references/handoff.md) and [executable checks](skills/prototype/references/checks.md) current as you change the flow. For example, edit a reminder, leave to read the guide, then come back. A browser test should catch a lost draft. Handoff explains why the draft belongs to that meeting and what a save affects. At [migration](skills/prototype/references/migrate.md), replay those checks in the destination, even when the implementation changes completely.

## Customize the house rules

| Change | Where to look |
| --- | --- |
| Layout, interaction and review standards | [preferences/design.md](preferences/design.md) |
| Ownership questions shared by Carve and Seam Check | [preferences/seams.md](preferences/seams.md) |
| Interface design and public library defaults | [preferences/engineering.md](preferences/engineering.md) |
| Component libraries, styling, motion and API mocking defaults | [preferences/stack.md](preferences/stack.md) |
| Personal or project-specific exceptions | Copy [preferences/overrides.example.md](preferences/overrides.example.md) as shown below. |

Project instructions come first. Local preferences apply only where they match. The shared design rules guide the work, upstream skills supply specialist advice and the stack fills open technology choices. For example, a project may require its own dialog while leaving animation choices open.

From your Design Eng checkout, create a local file once.

```sh
cp -n preferences/overrides.example.md preferences/overrides.local.md
# Edit preferences/overrides.local.md, then run
./install.sh
```

Upgrading from `house-rules.local.md`? It still works. To move it, use `mv -n house-rules.local.md preferences/overrides.local.md` and reinstall. If both exist, the file under `preferences/` wins. Update any personal instructions that refer to the old path.

The installer puts a reference to your file in `look`, `feel`, `audit`, `frame`, `prototype`, `carve` and `seam-check`. Their bundled design and code skills read it through the same house rules. Git ignores the file. Its contents stay out of the plugin bundle, but an agent can read them when it uses a skill. Keep secrets out.

Edit the file and start a new session to pick up changes. To remove the reference, move the file outside the checkout and rerun the installer. For future updates, run `git pull --ff-only` followed by `./install.sh`. Your local rules stay in place.

## How the files fit together

- [skills/](skills/) contains the source templates for each workflow. Prototype keeps its guides, checks and bar assets together.
- [preferences/](preferences/) holds the shared decisions. The [installer](install.sh) includes the stack in the design rules for Look, Feel and Audit. Prototype reads the same rules plus the engineering rules used by Carve.
- [vendor/](vendor/) holds pinned upstream sources. The installer applies [patches/](patches/) to generated copies. Use [update.sh](update.sh) to review upstream changes.
- `dist/` is the local plugin both clients use. Edit the sources and rerun `./install.sh` to rebuild it.

## Using Comms alongside Design Eng

[Comms](https://github.com/cfviotti/communication-skills) helps explain decisions and write PRs for readers who haven't seen the conversation. Design Eng works independently. To install both, keep the checkouts side by side and run these commands from this repository.

```sh
git clone https://github.com/cfviotti/communication-skills.git ../communication-skills
./install.sh --with-comms
```

This registers both plugins. It does not enable background reviews or change your global instructions.

## What stays on your machine

**Session context.** The [plugin hooks](plugin/hooks/keep_active.py) keep `look` and `feel` active through context compaction and pass relevant instructions to subagents. They save session state and response lines beginning with `Agreed:` under `$XDG_STATE_HOME/design-eng` (normally `~/.local/state/design-eng`). They use local Python. Send `design skills off` as its own message to pause them for the session.

**Optional transcript review.** The default install leaves any existing learning settings alone. Only run `./install.sh --learning` if you want Claude Code to process new excerpts from **both Claude Code and Codex sessions across projects**. This sends text to the Claude service through your signed-in CLI and lets it write suggestions. The first enablement marks existing history as read. Claude's session-start and pre-compaction hooks run the [review script](tools/sweep.sh). Run `./install.sh --no-learning` to remove those hooks.

**Preferences.** One suggestion becomes eligible for review after two distinct conversations or an explicit general preference. Single examples expire to the archive after 30 days without a repeat. Only accept rules you want future agents to follow. Profiles, suggestions, archived decisions and review state are ignored by Git. To apply approved preferences, point your own agent instructions at the appropriate files in `profiles/`.

**Reminder.** At 24 eligible suggestions, the [daily reminder](hooks/README.md) can show a single count shared across clients. It also counts writing suggestions if Comms is adjacent. The Codex reminder is a separate opt-in.

## Maintenance

Use the [interface trials](evals/README.md#interface-design-and-review) to compare ownership advice and review findings. Use the [paired design trials](evals/README.md) to compare two revisions without changing your installed plugin. Judge the first impression and the complete interaction separately from functional checks.

- Pull updates and run `./install.sh` to rebuild with your current mode. Run one installer option at a time.
- `./install.sh --check` checks skill recognition and renders the patched sources without installing anything. Run `python3 -m unittest tools.test_review tools.test_local_rules tools.test_handoff` for reminder, inbox, installation and prototype review checks.
- Run `node --test tools/test_reviewed_save.cjs` to exercise the example save contract, including two deliberately broken behaviors. Use the [prototype trials](tools/prototype-evals.md) to check what a fresh agent actually builds in Claude Code and Codex.
- `./update.sh` refreshes upstream copies for maintainers. Review the diff and check the patches before installing.
- If you enabled the Codex reminder, run `python3 tools/codex_reminder.py remove` first. Then `./install.sh --uninstall` removes Design Eng and its Claude learning hooks. It keeps Comms, the local profiles and agreed details.

## Credits and license

Original work is [MIT licensed](LICENSE) © Caio Viotti. Keep the copyright and permission notices when redistributing. The [pinned upstream copies](vendor/VENDOR.lock) retain their own notices.

| Source | Used for | License |
| --- | --- | --- |
| [Jakub Krehel](https://github.com/jakubkrehel/skills) | Visual design | [MIT](vendor/krehel/LICENSE) |
| [Emil Kowalski](https://github.com/emilkowalski/skills) | Motion and interaction | [MIT](vendor/emil/LICENSE) |
| [Vercel Labs](https://github.com/vercel-labs/agent-skills) | Web Interface Guidelines | [MIT](vendor/vercel/LICENSE-web-interface-guidelines) |
| [Matt Pocock](https://github.com/mattpocock/skills) | Code structure and interviews | [MIT](vendor/pocock/LICENSE) |

The build applies [local patches](patches/) to the generated copies and keeps the upstream originals intact.
