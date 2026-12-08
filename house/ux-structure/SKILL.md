---
name: ux-structure
description: Decides how a screen or flow is structured before anyone styles it. Who uses it and how often, the one question each screen answers, what to show now versus later, where the user is and what an action will affect, every state a flow passes through, and naming. Written for dense expert tools.
---

# ux-structure

Structure comes before polish. Settle what a screen is for and what it shows before layout, type, color or motion. Krehel's skills polish; this one decides.

Work through the steps in order. Each produces a line in the output. Skip a step only when it truly does not apply, and say so.

## 0. Context first

Answer these before proposing anything. If the code, the ticket or the conversation cannot answer one, ask once, then proceed on a stated assumption.

- **Who** uses this screen: a daily expert, an occasional admin, a first-time visitor?
- **How often**: many times a day, weekly, once?
- **What job or decision** brings them here?
- **What a mistake costs**: nothing, a redo, lost work, money, other people's data?
- **Operational or analytical**: are they acting on live items, or reading trends to decide later?

Frequency and cost of a mistake drive every later call.

## 1. One question per screen

Name the question the screen answers and its one primary action. A screen that serves two questions is two screens, or one primary region with a clearly secondary one. For dashboards, ask what decision each element supports; an element that supports none is cut.

## 2. What to show now, one step away, later, or never

Sort every element:

| Bucket | Goes to | Rule of thumb |
| --- | --- | --- |
| Now | Visible on load | Used often, or needed to decide the primary action |
| One step away | Inline expansion, popover, drawer | Used sometimes; the user knows it exists |
| Later | A settings page, a detail view, a later step | Rare, or only relevant after something else happens |
| Never | Cut | Supports no decision anyone makes here |

- Never hide a frequent action, or values people compare side by side. Comparison data stays visible together; tabs are for content nobody compares.
- An unavailable action stays visible and disabled, with a tooltip saying why, or stays enabled and shows the backend's reason. Never hide it.
- A modal is for interrupting, not for storing options.
- When you hide complexity, say where it went (a default, a later step, the system). Complexity removed from the screen still lives somewhere.

## 3. Where am I, and what will this change

- The current workspace, project, version or other scope is always visible.
- Before a commit, the action names what it affects ("Delete 12 images from Version 3"). Destructive confirmations repeat the scope.
- A filter or scope that hides data shows that it is active, with a way to clear it.
- Confirm only what cannot be undone. Offer undo for everything else.

## 4. Flows are states

For each step, write what the user sees after acting. Then list the states the flow passes through and design each one:

- **Empty**: the cause picks the pattern (first use, cleared, no results, error). An empty state always has a way forward.
- **Loading**, including long jobs that finish while the user is elsewhere (training, exports).
- **Partial failure**: some items succeeded, some did not; say which, and keep the work.
- **Permission blocked**: visible, disabled, with the reason.
- **Bulk**: feedback that scales from a few items to hundreds.
- **Error**: never a dead end; it names a way to recover and preserves what the user entered.

A slip (a typo, a misclick) wants a constraint or an undo; a mistake (the wrong mental model) wants an explanation.

## 5. Naming is structure

- One word per thing across navigation, titles, breadcrumbs, dialogs and errors.
- A label predicts where it leads. One destination lives in one place.
- Keep invented terms to a handful; each one costs the user a definition.
- Growth test: where would the next 50 items go?

## 6. Dense expert tools

- Filters, columns, sort and panel sizes persist between visits.
- Scope filters (which workspace, which version) stay separate from search.
- Status sits inline next to the item, as text with its color, not color alone.
- Frequent paths have keyboard routes.
- Records people compare field by field go in a table, not cards.

## 7. When two rules fight

Decide by user expertise, task frequency, cost of a mistake and reversibility, and say which rule wins where. Never ask for more paths and more simplicity in the same breath without choosing.

## Output

Per screen, in this order:

1. Context: who, how often, the job, the cost of a mistake.
2. The question the screen answers and its primary action.
3. Now / one step away / later / never, as lists.
4. The scope line and what each commit affects.
5. A states table: state, what the user sees, the way forward.
6. Open decisions, each with a recommended default.
7. Accessibility notes, if any, as a short list. Never a gate.

Leave visual polish to the rest of `look`, motion to `feel`, and copy to the copy rule.

## Go deeper

Read these only when the task needs the detail. They are vendored copies, already patched with the house rules.

| Topic | File |
| --- | --- |
| Errors, validation, undo and confirmation | `{{V}}/uxcel/flows/error-recovery/SKILL.md` |
| Empty states | `{{V}}/uxcel/screens/empty-states/SKILL.md` |
| Onboarding and first use | `{{V}}/uxcel/flows/onboarding/SKILL.md` |
| Dashboards | `{{V}}/uxcel/screens/dashboard/SKILL.md` |
| Settings pages and saving | `{{V}}/uxcel/screens/settings/SKILL.md` |
| Data tables | `{{V}}/uxcel/components/tables/SKILL.md` |
| Forms and inputs | `{{V}}/uxcel/components/inputs-and-forms/SKILL.md` |
| Auditing navigation and information architecture | `{{V}}/uxcel/audits/information-architecture/SKILL.md` and `{{V}}/dembrandt/information-architecture/SKILL.md` |
| Scope, workspace and role indicators | `{{V}}/dembrandt/ui-context-and-scope/SKILL.md` |
| Density for expert users | `{{V}}/dembrandt/ui-density/SKILL.md` and `{{V}}/dembrandt/operational-expert-tool-ui/SKILL.md` |
| Notifications, background jobs and recovery | `{{V}}/dembrandt/notifications-and-recovery/SKILL.md` |
| Guided flows and wizards | `{{V}}/dembrandt/user-flows-and-guided-paths/SKILL.md` |

The Uxcel files mention `docs/orchestration-policy.md` and sibling skills that are not vendored here. Ignore those references; each file restates what it needs.
