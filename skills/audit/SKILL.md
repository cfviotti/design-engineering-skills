---
name: audit
description: Checks UI code against Vercel's Web Interface Guidelines, under house rules, and reports terse file:line findings. Use when asked to audit, lint or check UI files against best practices or web interface guidelines, or as a last pass before shipping a frontend change. A ranked design critique goes to look; motion goes to feel.
{{CLAUDE_INVOCATION}}---

# audit

Runs Vercel's Web Interface Guidelines as a checklist over the files the user names, then applies the house rules below.

## How to run

1. Read `{{V}}/vercel/web-design-guidelines/SKILL.md` and follow it. Its guidelines are in `{{V}}/vercel/web-design-guidelines/references/command.md`, already patched with the house rules. Never fetch them from the network.
2. If the user named no files, use the files changed on the current branch; if there are none, ask which files to check.
3. Report in the guidelines' terse `file:line` format, grouped by file. Accessibility items go in their own group headed "Accessibility notes", after the rest, and never block.
4. Cap the report at 15 findings, highest impact first, and say how many more exist.
5. Fix nothing unless the user asks. When asked, fix with the project's own components and tokens.

For a ranked critique of a screen or flow, the user wants `look`. For motion findings beyond the checklist, `feel`.

{{HOUSE_RULES}}
