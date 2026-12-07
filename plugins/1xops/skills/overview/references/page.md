# The page: layout, order, brand and state

Read from `SKILL.md` when writing the page for the first time, or when a section, the brand or the state changes.

## Two layouts, one stylesheet, one set of facts

| Layout | Template | For | Pick it when |
|---|---|---|---|
| Plugin board | `overview-template.html` | the board deciding whether to adopt a plugin, then the CTO | the outcome is a plugin people run (commands, skills, scripts, connectors) |
| Agent page | `agent-template.html` + `agent.css` | a buyer choosing a hosted agent by the questions it answers | the outcome is an agent that runs on its own (hosted, scheduled or on demand) with a model, a trigger and a spend cap |

Both link `overview.css`, copied once next to the page and never edited. The agent page also links `agent.css`, whose
selectors all sit under `body.agent-board`, so it never restyles a base class. A plugin that ships a hosted agent may
have both pages, written from the same workbook. Ask which one when it is not clear; never write a third design.

## Plugin board: order on the page

Each section answers the next question the board asks, in plain words.

1. **Identity:** name, state pill, owner role and domain; four stat cells (version, runs in, can change things, shipped).
2. **The value:** the question it answers and the outcome, in the owner's words; three chips for where it fits (kind
   of job, who uses it, the pilot measure); then the three questions every board asks, one line each. **Trust:** what
   it reads, what it writes and what it never does without a person, each "never" with how it is held: "blocked" when
   the plugin itself refuses it, "by instruction" when only the written rules say so. **Fit:** where it runs and what it connects to.
   **Goals:** what it is for, what it costs to adopt and to run, and the measure a pilot would be judged by.
   A word in the value that claims proof (tested, proven, reviewed) with no passed case behind it is the first item
   of the decision's "Not yet".
3. **Business case:** baseline, target and measured result, each a figure a sheet holds with its source under it.
   Leave the block out when no figure is measured or given: the gap is said once, in the decision's footer, never as a
   tile or a line that says "not yet".
4. **Decision asked,** with who reviewed it, and one footer: what is proven on which real case, and what is not yet.
   A first decision is a pilot: one job, one measure agreed before it starts, a named reviewer. Show every term of
   the pilot (team and job, owner, reviewer, length, rounds, spend limit, who checks); a term nobody gave is written
   "open" with the role that settles it, never left out. Say why in one line:
   the board sees the result on its own work before it commits, and the review names where to use it next.
   For a plugin that builds other plugins, **What you can build from** follows: one card per kind of part in the
   catalogue, what that kind does for the buyer, and the count the catalogue script printed.
5. **How it works, for the CTO,** visible: how it starts → what the plugin does (rules, never, where it stops) → what
   it hands over; then the six component cards and the proof (readiness, strict validation, copy check, pass mark).
6. **Architecture:** one picture of the data flow, with a design record when there is one. Keep it only when the plugin
   has more than one moving part (a script, a record, an agent).
7. **Where it runs:** one row per place; 🟢 only when a case passed there.
8. **Who approves what:** every operation as read · draft · after a yes · never, its approver, where it lands and how
   the yes is enforced.
9. **Next versions,** then the open questions in plain words, each with the role that answers it. A question only the
   builder can answer (a missing rules file, a tools list) goes in the closed section.
10. **Evidence for reviewers,** one closed section, left out of print: evals and runs, one note per figure or claim with
    its source and date, the data it uses, who can access what, what each part can use, and the team of agents (delete
    that lane when there are none).

## Agent page: order on the page

1. **Identity:** the agent's name, state and four cells (model, trigger, agent, spend cap). Write the model only once a
   hosted run has used it; otherwise "picked at launch".
2. **The value:** the reader's question in one line, then three short lines: what problem goes away, what it is worth,
   why they can trust it.
3. **Capabilities,** grouped by the reader's own domains (for example a published framework's domains plus "Governance
   and audit"). One card each: the reader's role, their question in quotes, what they get, and what happens without it.
4. **One real scenario,** start to finish, in the reader's words.
5. **The system,** visible: trigger → agent → deliverable → outcome.
6. **Evidence for reviewers,** one closed section: evals, the run log, what comes next.

Status words ("tested", "next", "pending"), session IDs, build dates, file, tool or scaffold names never appear in the
value lines or cards; they live in the closed section. A planned item carries a clock glyph and "Planned:" for screen
readers.

## Both layouts

- **Forty words, counted.** Count the words of every block above "How it works" before writing it; a block over 40 is split or cut. The decision's footer is two lines, "Proven" and "Not yet", each within the limit.
- **Dates.** The day a fact was read (updated, counted, checked) may be shown. A day something will be delivered is shown only when the owner committed to it.
- **Words the board does not need:** no licence names, version numbers (the Version stat cell is the one exception),
  tool, script or model names, and no date the owner did not commit to, above "How it works" (plugin) or above the
  system (agent). The copy check beside the state pill is in plain words ("rules kept in one place", or "n copied
  rules" in red); when it compared nothing, leave it out there and say so in the proof checks. Each sentence answers "what does the buyer
  gain, or what is still open". No block over 40 words.
- **Brand:** the page wears the buyer's brand from the Brand sheet:
  - the display name, the logo (`assets/logo.png` in the plugin, with an emoji fallback) and the legal line;
  - two colour tokens on the root element: `style="--brand:#…; --brand-accent:#…"`.
  The stylesheet lightens the brand colour in dark mode. With no Brand sheet, keep the neutral defaults; never invent a brand.
- **Colour by action, on the thing that acts:** green keep or proven, amber a person decides, red fix or never, blue
  information. Size alone never earns red.
- **State pill**, one of:
  - `PLANNED` (spec only)
  - `BUILT` (folder exists)
  - `VALIDATED` (strict validation passed)
  - `PROVEN` (the pass mark from the spec was met on a real case)
  - `LISTED` (in `marketplace.json`)

  The title attribute holds the one-line reason. A state says where the plugin is, not how well it is proven: when the
  state is `LISTED` and no case has met a pass mark, the "Proven" line starts with exactly that: "Listed; no case has met a pass mark yet."
- **Done means seen:** open the page at desktop and phone width (390px), in light and dark, with no sideways scroll, and
  look at it before saying it is done.
