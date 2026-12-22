---
name: frame
description: Frame a new product, flow, screen, explainer or presentation before designing it. Identify the audience, the decision or task, evidence and a way to tell whether it worked. Revisit the frame if feedback challenges the direction, even on an existing design. Skip isolated polish and bug fixes. Visual direction goes to look and motion goes to feel.
{{CLAUDE_INVOCATION}}---

# frame

Before proposing a solution, write down the problem it solves and how we would know it worked. Then design. The output is a short frame, not a deliverable: aim for one screen, put it in your reply before the design work, and let the design work read from it.

Write it in plain language. Never name a framework in the output ("jobs to be done", "HEART", "double diamond"); use what the framework asks for, not its label.

## 1. Start with the encounter

Use where people arrive from, what they know and how often they return. A name like "report" tells you little about the job. Different parts of the same design can serve different needs.

| What someone is doing | What success looks like |
| --- | --- |
| Using a product to make a choice | They can predict the consequence, act and recover. |
| Running a repeated operation | They can spot exceptions, act again and keep their place. |
| Exploring an explanation on their own | They can tell someone else the main point, find its basis and see where it stops applying. |
| Following a presentation | They can follow the argument at the speaker's pace and recall the takeaway. |

These are examples. Keep the relevant test with the brief through handoffs and revisions. When feedback questions the premise or repeated corrections point to the same difficulty, revisit the affected job and signal **before** treating it as polish. Name what the current design makes hard, preserve settled requirements and reconsider the structure if needed.

### Size the request

| The request | What to do |
| --- | --- |
| An isolated copy fix, visual polish, bug, refactor or change within an agreed direction | Skip framing, but confirm the thing the request names exists and works as the request assumes. If it does not, say so before doing the work. |
| A changed flow, a new control, or a revision that calls the design direction into question | Short frame: Who, Job, Today, Signal. Four lines. |
| A new capability, flow, screen or page; a change to plans, pricing, limits or onboarding; a change to how much a user is charged | Full frame. |

When the job is to explain or present, use a short frame for new work or a challenged direction. Use the brief and source material as evidence. State what should be clear at first glance, what should stick and a plausible misreading to prevent. Use that as the test for the design critic. Skip product discovery, analytics and commercial questions unless relevant. When unsure, use the short frame.

If the request already comes framed (a brief, a ticket with a problem statement, a doc), do not redo it. Fill only the missing lines and say which ones you added.

## 2. Read before asking

Read the relevant sources available for this task. For product work, check the following before asking the user anything.

- Whether this was already built, started or decided: search open and merged pull requests, tickets and design decisions on the same topic. If it was, lead with that finding. The frame then checks the existing work against the request instead of starting over, and a past decision against it is named before anything is proposed.
- The product as it is today: the current screen or flow, and its defaults as the code sets them. A frame that ignores today's behavior is a guess. When a ticket or doc describes "today" differently from the code, the code is today: say where they disagree. Today's code says what exists now. It does not limit what a prototype or a design for the future may show: note what the backend cannot do yet as a gap to build, and design the intended experience unless the user asks to stay within today's limits.
- The ticket, doc, thread or call the request came from.
- The project's own docs on plans, feature flags, analytics events and experiments, where they exist.

## 3. Write the frame

The full frame has eight lines. The short frame uses Who, Job, Today and Signal.

1. **Who.** The person who uses it, described by what they are doing and where, not by demographics. If someone else decides, approves or pays (an admin, a buyer, a manager), name them too and say where their needs differ. Never pool them: an admin and a labeler who both want "more control" want different things.
2. **Job.** What they are trying to get done, as their goal, not as our feature. "Know the new model is better before switching production to it" is a job. "A comparison table" is a solution.
3. **Evidence.** Why we believe this is a problem, each item tagged with its source and judged by the rules in section 4.
4. **Today.** How they manage now, including workarounds, and what that costs them. If today works fine, say so: that is a finding, and it may end the work here.
5. **Company.** What changes for the business: revenue or plan effect, cost to serve (compute, storage, support load), effect on sales, and risk. One line each where it applies; leave out what does not.
6. **Signal.** How we would know it worked: one success signal and one guardrail that must not get worse (section 6).
7. **Not doing.** What is out of scope on purpose, so the design does not drift into it.
8. **Directions.** Only now: two or three genuinely different approaches, one line each, and which you would pick and why. Different means different bets about the problem, not three layouts of one idea.

Then the work the user asked for follows, with the frame as its brief: a plan, or the design itself (`look` for the interface).

## 4. Evidence

- Tag every claim about users, customers, the market or the business with `[source: ...]` (the ticket, call, metric, file or doc) or `[assumption]`. Claims about how the product behaves today cite `file:line`. No untagged claims.
- Never invent users, quotes, numbers, personas or baselines. A guess labeled as a guess is useful. A guess dressed as a fact corrupts every decision built on it.
- Strength, strongest first: measured behavior (events, logs, usage data); what someone actually did, told in their words; what people say they want; what we think. A hypothetical ("would you use...?") is not evidence.
- A feature request is a proposed solution. Find the job behind it before accepting the solution.
- Support tickets come from people who hit a wall and took the time to write. They show where it hurts, not how many people it hurts. Sales notes carry the rep's goal of closing a deal. Both are real evidence and both are skewed: say which way.
- One loud customer is one data point, however large the account. Say how many independent sources stand behind each claim.

## 5. Asking the user

- Ask only questions whose answer would change the frame or the design. For everything else, state an assumption, tag it, and keep going.
- At most three questions, asked together.
- If one answer could make the whole frame moot (the work already exists, or a past decision rules it out), ask that question alone, with what you found, and stop until the user answers. Otherwise ask alongside the frame and keep going.
- If the user says to just build it, write the short frame with tagged assumptions and build. The frame still exists; it does not block.

## 6. Product metrics (when relevant)

- Pick the signal from the job. Kinds to choose from: task success (they finished, faster, with fewer errors), adoption (they started using it), retention (they came back to it), or a business outcome (an upgrade, an expansion). Look at one or two kinds, never all, and still name one success signal.
- Clicks and page views are not success unless the click is the job.
- The guardrail catches the obvious way the success signal could be gamed or do harm: more upgrades but more cancellations, faster labeling but worse labels.
- Baseline before target. Give today's number; pull it yourself if the tools to do so are at hand. If the event exists but the number was not pulled, name the event and how to get the number. Write "today: unknown" only when no data exists. Never make a number up to fill the line.
- If measuring it needs an event that does not exist, name the event in one line (when it fires, what it carries) and include it in the work.

## Final check before you answer

1. The frame's size matches the request. No full frame on a small change, and even a skipped frame confirmed that the thing named exists.
2. The frame uses the relevant sources and respects prior decisions.
3. Every claim about users or the business carries a source or `[assumption]`. Nothing invented.
4. The job reads as the user's goal, not as our feature.
5. Users, buyers and admins are named apart wherever they differ.
6. The test fits the encounter. For product metrics, include a guardrail and a baseline or "unknown".
7. For a full frame, directions differ in substance.
8. No em dash or en dash anywhere. The project's own rules win over this skill.

## Where the rules come from

- Searching for existing work and past decisions first, and confirming a request's premise: added after a test run on past requests, where both findings mattered more than the frame itself.
- Sizing the frame to the request, and asking only questions that change the outcome: Ghaida Zahran's `intent` (when not to gate; one question at a time) and Samsad Rashid's `problem-framing` ("ask one question only if its answer would change which problem is framed").
- Tagged assumptions, never filling a gap silently, inventing no persona: `intent`, Rashid's `problem-framing` and Ryan Singer's `framing-doc` ("don't connect dots and present inferences as facts").
- The user's goal over our feature, and today's workaround: Clayton Christensen and Bob Moesta on jobs to be done; Teresa Torres, *Continuous Discovery Habits* (opportunities before solutions).
- Past behavior over stated wants, hypotheticals as non-evidence, requests as solutions: Rob Fitzpatrick, *The Mom Test*.
- Users, buyers, approvers and blockers named apart: the Mom Test actor map, and the segment-pooling red flag in AgLyx3's `interview-synthesis`.
- Company effect: Marty Cagan's four risks (value, usability, feasibility, business viability).
- Signals: Kerry Rodden's HEART and Goals, Signals, Metrics (Google); one or two categories from Carlos Cuellar's `ux-strategy`; the guardrail from `intent/measure`, GrowthBook and Mixpanel; baseline before target from Tair Asim's `metrics-framework`.
- Several directions before choosing one: Torres (compare and contrast solutions).
