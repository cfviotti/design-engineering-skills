# Does a change improve the design?

Run the same briefs against two revisions. A working control and a good first impression answer different questions. Keep their results separate.

## Prepare

From the project root, run `bash evals/prepare.sh BASELINE CANDIDATE` with two trusted local commit IDs. The script runs each version's installer with stand-ins for Claude Code and Codex and an isolated home. It prints two generated plugin paths and saves a copy of [the briefs](evals.json) alongside them under the ignored `.tools/` directory. This leaves installed plugins alone. Use a checkout without personal rules for a public comparison.

## Run a pair

1. Keep the client, model, effort, starting files, tools, screen sizes and user prompt identical within a pair. Use fresh sessions. Give each only its own generated plugin path and the prompt. Keep the other solution, expected output and assertions out of view.
2. For the two builds, supply Frame, Look and Feel from that path. Request one offline HTML file with embedded CSS, JavaScript and SVG. Let each run test its work. Freeze the first render before feedback. For the advice trial use Frame and Look. For the retest give the critic its instructions and house rules. No build is available in that trial.
3. To test discovery separately, use isolated client profiles with one version installed each and omit the skill names. Record which files were actually loaded. A successful run with supplied instructions says nothing about automatic selection.
4. For revisions, give both authors the same feedback about the user's difficulty. Preserve constraints. Check if the next result resolves the misunderstanding without another hint. Count corrective turns separately from new requests.

## Judge before revealing the versions

- Shuffle the outputs for each pair. Remove version names and build notes. Have a fresh reviewer open each from its normal entry point. Record the first impression before showing the brief or a list of fixes. For visual comparisons use a small laptop and a phone where relevant.
- Record what the reviewer understood, the first wrong turn, what the visual treatment contributed and whether the whole interaction was easy to follow. Watch at normal speed. Try interruption, keyboard and reduced motion. Check actual state as well as visible feedback. Do not count animations, reward a preferred layout or infer continuity from a final screenshot.
- Score each assertion with evidence. Leave unavailable observations unverified. Record a separate blind preference, including ties, with one concrete reason. A strong preference cannot excuse lost functionality.
- Use an intentionally broken example to test the checks themselves. A final state can be correct while the path loses the reader. Preserve a private example of a previous failure when useful. Keep customer material and individual outputs out of this repository.

## Does it need fewer corrections?

Before running a new comparison, write down the misunderstanding a first-time reader must avoid and what would count as success. Keep those criteria fixed for both versions. After both authors finish their own checks, save the results and do a blind first read. If a reader gets lost, record the specific wrong turn. A switch can end in the right state while the old and new cues briefly contradict each other.

Keep a record per task of first-try success, whether the same difficulty returned after a correction, and how many more corrections it took to resolve. Mark unfinished or abandoned work separately. Silence is not acceptance. Keep new requirements out of this count. When a check passes for both versions but overlooks a meaningful difference, add a stronger test for the next comparison and preserve the original grades.

One pair is a smoke test. Before claiming a consistent improvement, repeat in each client with fresh runs, rotate equivalent briefs across unrelated subjects, and include an unseen task. Try changing only the noun used for the deliverable while keeping its audience fixed. Report wins, ties, losses and regressions per task. If preferences split or functionality regresses, report that rather than averaging it away.

For product behavior and migration, also run the [prototype trials](../tools/prototype-evals.md).

## Interface design and review

Use [boundaries.json](boundaries.json) with the two plugin paths from Prepare. These trials cover design advice and review decisions. They do not measure automatic skill selection, independent reviewer availability or fix mode.

1. Give each fresh author only the case prompt and its rendered skill. For Carve include its routed `vendor/pocock/codebase-design/SKILL.md`. For Seam Check request sections 1 through 7. Include the same source evidence and tool permissions on both sides. Keep the assertions and the alternate answer hidden.
2. Freeze both answers. Shuffle A and B independently per case. Have a fresh judge score each assertion from evidence in each answer. The one-based `critical` indices flag decisions that could lead to a broken implementation. Check every new miss. Equivalent behavior earns credit regardless of terms or example values.
3. Ask which answer leads to the better decision and why. Allow ties. Check disputed claims against the supplied code. Record false alarms on working paths, unnecessary public changes and omissions separately from preference.
4. Report each skill and client separately. Repeat with fresh contexts and include a new case the author of the instructions has never seen. Keep a first run even when you revise the instructions. If both answers score equally, say what the test could and could not distinguish.

Keep individual answers, grading records and private cases outside this repository.
