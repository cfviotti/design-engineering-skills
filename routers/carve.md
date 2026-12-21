---
name: carve
description: Code structure and interfaces, from Matt Pocock's skills under house rules. Designing or changing a module's interface, deciding where the seam between two parts goes, what belongs in a library and what belongs in the app that uses it, scanning a code base for shallow modules and for facts worked out twice across a seam, and settling the words a project uses (glossary, decision records). Use when designing or restructuring code, when a library and its host disagree about who owns something, or when asked for an architecture review. How a screen looks goes to look; motion goes to feel; an interview about a plan goes to grilling.
{{CLAUDE_INVOCATION}}---

# carve

Routes code design work to Matt Pocock's skills, then applies the house rules below. You do the work the routed skill describes; this file only picks the skill and settles conflicts.

## How to route

0. If the user names skills, by bare name or in any spelling (`/{{PLUGIN}}:carve codebase-design`, `carve:domain-modeling`, `/{{PLUGIN}}:carve:improve-codebase-architecture`), use exactly those, in the order named, and skip the table: read each `{{V}}/pocock/<name>/SKILL.md` in full. Then go to step 4.
1. Match the request to rows in the table. Most tasks match one.
2. Read each matched `SKILL.md` in full and follow it. Links inside a skill are relative to its own folder.
3. Pocock's skills call each other by name ("Call the Skill tool with ..."). Each one lives at `{{V}}/pocock/<name>/SKILL.md`; read it there instead of calling a tool. The same skills are installed manual-only as `{{PLUGIN}}:carve:<name>` for the user to call one directly, and `grilling` as `{{PLUGIN}}:grilling`.
4. Apply the house rules over anything the vendor file says, then run the final check.

| The request is about | Skill |
| --- | --- |
| Designing or changing an interface, where a seam goes, who owns a fact, what belongs in a library or in its host | `{{V}}/pocock/codebase-design/SKILL.md`, read with the library rules below |
| Comparing several shapes for one interface before choosing | `{{V}}/pocock/codebase-design/DESIGN-IT-TWICE.md` |
| Settling a project's words, a glossary, a decision record | `{{V}}/pocock/domain-modeling/SKILL.md` |
| An interview about a design that also settles its words as it goes | `{{V}}/pocock/grilling/SKILL.md`, then `{{V}}/pocock/domain-modeling/SKILL.md` |

Run only when the user names it or asks for a scan or review of a code base: `improve-codebase-architecture` (same folder pattern). It reads widely, spawns a subagent and writes a report. When the code base is a library or its host, the scan also looks for the two failures in the library rules below, and reports each one as a candidate.

A plain interview about a plan with no code question is `{{PLUGIN}}:grilling`, not this router. Checking a finished branch or pull request for seam problems is `{{PLUGIN}}:seam-check`.

{{HOUSE_RULES}}
