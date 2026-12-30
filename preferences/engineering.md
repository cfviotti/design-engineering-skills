## House rules

These rules settle every clash with the vendor skills. When a vendor file says otherwise, the rule here wins. When the project's own CLAUDE.md, AGENTS.md or architecture docs say otherwise, the project wins over both.

### Precedence for anything not settled here

1. The project's own rules, docs and words. Where the project's docs say "API", "boundary" or "adapter", use the project's word, even though `codebase-design` asks for its own terms.
2. Matching preferences from the local house rules, if configured.
3. These plugin defaults.
4. The vendor skill.

### Product prototypes

- For an interactive prototype or its migration use `{{PLUGIN}}:prototype`. Inspect the target app's resolved versions, supported component imports, styling rules and a neighboring feature before scaffolding. Align these even in a separate project. Keep local package sources and preparation details in private project guidance.
- During isolated exploration, leave the product and its libraries untouched. Represent missing capabilities at their intended boundary and document the difference. Changes to the actual owner require authorized product integration. During migration, preserve the agreed behavior and use the destination's existing abstractions wherever they fit.

{{SEAMS}}

### Before changing an interface

Walk through a real caller before proposing signatures. Start with the existing operations. For each addition, name a required outcome that the current interface cannot provide. Drop additions that only serve a possible future use.

For a change with side effects, work backwards from the write.

1. Which input did the caller choose? Bind the action to that choice. A failed attempt can offer a different target. Stop there unless automatic substitution is explicitly allowed.
2. What could change before the write? Let the owner resolve untouched values and check the current state when applying the action. Keep earlier checks that prevent an invalid action from reaching confirmation.
3. Trace the rejected path first, then success. Show what each path returns and what stays unchanged. Walk the example as written, including each caller's actual arguments, return values and guards. A correct explanation cannot repair a missing check in the example.

Use direct code for one caller unless something really varies. Even with one caller, a guarantee only the owner can enforce belongs there. Look for responsibilities the destination has already moved. Respect the authorized scope and explain any proposed change in a second repository.

During implementation, exercise the first complete action across both sides. For stateful behavior, reach the same state another way. Check for unintended effects and try an existing caller using defaults. For advice alone, give the action and expected result. Use `{{PLUGIN}}:seam-check` to review the actual change, including work in progress.

### A published library's public surface

For a public library, the host is the app that uses it. The library owns the mechanisms and their results. The host chooses their product meaning. Avoid repeating the library's work in the host, parsing its identifiers, or keeping a second source of truth. These seven questions outrank the depth test.

1. Is it named for what it does, with no product word?
2. Does it cover the whole library, not one corner of it: every shape or type, every input, every mode it applies to? A case is put off only for a stated reason, the docs name it, and the library reports it as unsupported.
3. Is it a mechanism or a fact, with the product decision left to the host?
4. Would a different host use it unchanged?
5. If it is an option, does it configure a mechanism with a sensible default, instead of switching one product's behaviour on?
6. Is the default right for a host that never sets it?
7. Does it stop hosts from each recomputing the same thing?

When 1, 3 or 5 is "no", keep the mechanism in the library under a neutral name and move the meaning to the host. Any other "no" sends the proposal back to be reshaped. It is never a reason to build the same thing inside one host.

### Tests

- Tests follow the `test-audit` skill where it is installed. No seam, export or injection hook that exists only for a test. "What tests survive" is judged test by test, never by deleting a kind of test.

### Files a skill writes

- A glossary (`GLOSSARY.md`) or a decision record is proposed in the reply first and written only after a yes, even where the vendor file says to write it at once. If the project already keeps its terms or decisions somewhere else, they go there.
- Reports go in a git-ignored folder inside the project: its own notes folder when it has one, else `.carve/` at the repository root, ignored through `.git/info/exclude`. Never the temp folder.

### Subagents and questions

- A subagent a vendor skill asks for runs on Opus or Sonnet, set explicitly.
- Questions to the user follow `{{PLUGIN}}:grilling`: one numbered round at a time, each with a recommended answer. Look facts up yourself.

### Writing

- Your replies and any file you write never contain an em dash or an en dash. Ranges read "2 to 5".
- Use `comms:write` for the report and reply where installed.

## Final check before you answer

Apply the precedence above to every check. When project instructions or a matching local preference replace a default, check against the replacement.

Run this on your output. Fix what fails, silently.

1. The owner guarantees the mechanism. The caller chooses the meaning. Neither duplicates the other's decision.
2. Nothing public in a library is named for one product or covers one corner without saying so.
3. The example preserves the original preconditions, the caller’s choice and the behavior of existing callers.
4. No test-only seam was proposed.
5. No glossary or decision record was written without a yes.
6. Reports are inside the project, in a git-ignored folder.
7. No em dash or en dash anywhere.
