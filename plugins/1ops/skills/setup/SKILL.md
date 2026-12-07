---
name: setup
description: Show which of the library's skills, helpers and connectors are on, and turn a part or a whole group on or off after a recorded yes. Use when the user says "what is on", "which skills do we have", "turn on the Honeycomb skills", "enable", "disable", "switch off", "set up 1ops" or "why is this skill not listed". Changes nothing without a yes.
disallowed-tools: Bash(git commit:*), Bash(git push:*)
---

# /1ops:setup

Usage: `/1ops:setup` | `/1ops:setup on <name or group>` | `/1ops:setup off <name or group>`

1ops is AWS's open operations library, copied unchanged, with one switch. This skill reads the switch, explains it in
plain words and changes it only after a yes. It never edits a file in `library/` and never deploys anything.

## 1. Find the copy to change

The switch belongs to the team's own copy in its repository (`plugins/1ops`), where a change is reviewed.

- Look for `plugins/1ops/scripts/switch.sh` from the top of the current repository.
- If it is not there, the plugin is running from an installed copy. Say so, show the state from
  `${CLAUDE_PLUGIN_ROOT}/SKILLS.md`, and stop before any change: a change to an installed copy is lost at the next
  update and nobody reviews it.

## 2. Show what is on

1. Run `sh plugins/1ops/scripts/switch.sh status`. Exit 1 means a table was edited by hand: say which file, and offer
   `switch.sh render`.
2. If `1xops` is installed, run `1xops doctor --brief` (read-only) and say in one line whether the AWS read-only
   sign-in is ready. A row that says `can change things` means stop and say so.
3. Answer from `plugins/1ops/SKILLS.md` and `plugins/1ops/CONNECTORS.md`, in this order: how many are on per group,
   then only the rows the person asked about. For a part that is off, give its reason as the table states it.

Say it in the person's words: what each part is for, what it needs, and whether it only reads.

## 3. Ask once, then change

Ask one question that names exactly what will change and who approves it (a role, for example "Head of Platform").
Do not ask again for a detail the person already gave.

| The person wants | Run |
|---|---|
| one part on or off | `sh plugins/1ops/scripts/switch.sh on <kind:name> --by "<role>"` (or `off`) |
| a partner's group | `sh plugins/1ops/scripts/switch.sh on "<group>" --by "<role>" --endpoint <the address they chose>` |
| every part of a group, including those that change things | add `--all`, only when the person said so in these words |

Rules:

- **A part that can change things** is turned on by name, never as part of a group, and only with the approving role.
  Read its row to the person first.
- **A partner connector:** show the partner's terms (`plugins/1ops/library/connectors/TERMS.md`) and how people sign
  in. The address comes from the partner's own list in `library/connectors/<name>/connector.yaml`; let the person
  pick the region. A key is never typed into a file or the chat: the switch writes a `${ONEOPS_…}` variable name.
- **A server or a template** creates resources in an AWS account. Never deploy it. Point to its folder, say the owner
  deploys it, and record its address only when the owner gives one.
- **A part that is not reviewed yet** stays off: say who reviews it (`switch.sh set <kind:name> access=…`).

## 4. Show the result

- Print the lines the switch printed, including every `skip` and `note`.
- Show `git diff --stat -- plugins/1ops` so the change can be reviewed. Never stage, commit or push.
- Say that the change takes effect in the next session.
