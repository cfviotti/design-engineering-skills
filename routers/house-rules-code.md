## House rules

These rules settle every clash with the vendor skills. When a vendor file says otherwise, the rule here wins. When the project's own CLAUDE.md, AGENTS.md or architecture docs say otherwise, the project wins over both.

### Precedence for anything not settled here

1. The project's own rules, docs and words. Where the project's docs say "API", "boundary" or "adapter", use the project's word, even though `codebase-design` asks for its own terms.
2. Matching preferences from the local house rules, if configured.
3. These plugin defaults.
4. The vendor skill.

### Product prototypes

- For an interactive prototype or its migration use `{{PLUGIN}}:prototype`. Inspect the target app's resolved versions, supported component imports, styling rules and a neighboring feature before scaffolding. Align these even in a separate project. Keep local package sources and preparation details in private project guidance.
- During isolated exploration, leave the product and its libraries untouched. Represent missing capabilities at their intended boundary and document the difference. The library change rule below applies to authorized product integration. During migration, preserve the agreed behavior and use the destination's existing abstractions wherever they fit.

### A library and the app that uses it

Every fact has one owner. A library owns its mechanisms and the facts they produce (where something is drawn, what a press hit, what is selected on its canvas). The app that uses it, the host, owns product meaning (what a click does, what a tag stands for).

Two failures follow from getting this wrong, in opposite directions. Check for both:

- The library decides one product's meaning, and fits one host.
- The host works out again a fact the library already has, and drifts from it.

Size is never the test. A large capability that only the library can do well belongs in the library.

When the library lacks a fact or a call the host needs, add it to the library under a neutral name and then use it. Do not write around the gap in the host, and do not treat the library change as out of scope: the task needs it, so it is part of the task. Say so before starting, since it means a change in a second repository.

A host never: runs a second copy of a check the library already ran (a hit test, a layout pass); keeps its own answer to a state the library holds; matches on the text of the library's ids; redoes arithmetic the library applies; asks for a library option named after one of its own features.

### A published library's public surface

For anything public in a library that developers outside its repository use, these seven questions outrank the depth test. A small interface is not better when it hides a product decision.

1. Is it named for what it does, with no product word?
2. Does it cover the whole library, not one corner of it: every shape or type, every input, every mode it applies to? A case is put off only for a stated reason, the docs name it, and the library reports it as unsupported.
3. Is it a mechanism or a fact, with the product decision left to the host?
4. Would a different host use it unchanged?
5. If it is an option, does it configure a mechanism with a sensible default, instead of switching one product's behaviour on?
6. Is the default right for a host that never sets it?
7. Does it stop hosts from each recomputing the same thing?

When 1, 3 or 5 is "no", keep the mechanism in the library under a neutral name and move the meaning to the host. Any other "no" sends the proposal back to be reshaped. It is never a reason to build the same thing inside one host.

Inside one code base the vendor's own test stands: one caller means direct code, two or more means consider a seam.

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

1. Both library and host failures were checked, and neither was introduced.
2. Nothing public in a library is named for one product or covers one corner without saying so.
3. A missing library ability is added to the library, not written around.
4. No test-only seam was proposed.
5. No glossary or decision record was written without a yes.
6. Reports are inside the project, in a git-ignored folder.
7. No em dash or en dash anywhere.
