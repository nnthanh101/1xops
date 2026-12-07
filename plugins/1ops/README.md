# 1ops

AWS's open operations playbooks as one plugin, with a switch. Every file from AWS is copied unchanged; the only thing
added is a governed way to turn each skill, helper and connector on or off.

Built from AWS's open-source Tools for AWS Ops Agent (Apache-2.0). Not an AWS product; not affiliated with or endorsed by AWS.

## What you get

| | |
|---|---|
| **Skills** | AWS's operations playbooks and its partners' skills, as published. On by default: those from AWS that only read and need nothing but your AWS read-only sign-in |
| **Helpers** | AWS's ready reviews (health events, support cases, operations reviews, cost of security services…), limited to reading tools |
| **Connectors** | The partners' own hosted services, listed with how people sign in. All off until you turn one on |
| **Reference only** | The servers and templates AWS publishes for deployment. 1ops never deploys them |

The counts, and the reason for every part that is off, are in [SKILLS.md](SKILLS.md) and [CONNECTORS.md](CONNECTORS.md).

## Use it

From a clone of this repository:

```
claude --plugin-dir plugins/1ops
```

Then ask an operations question, or run `/1ops:setup` to see what is on. Before the first cloud call, run
`1xops doctor`: every skill reads through the tenant's read-only sign-in, never through a person's own login.

## The switch

```sh
sh plugins/1ops/scripts/switch.sh status
sh plugins/1ops/scripts/switch.sh on Honeycomb --by "Head of Platform" --endpoint https://mcp.honeycomb.io/mcp
sh plugins/1ops/scripts/switch.sh off aws-routing --by "Head of Platform"
```

- `switch.json` is the one record: every part, what it needs, what it can do, whether it is on, and who approved it.
- The switch writes what a session reads: the two lists in the plugin manifest (`plugin.json`), `.mcp.json`, the helper
  files in `agents/`, and the two tables. `switch.sh status` fails if any of them was edited by hand.
- A group turns on only its read-only parts. A part that can change things is turned on by name, with the approving role.
- Nothing in `library/` is edited, moved or deployed.

## What is different from running it in AWS's own service

AWS wrote these files for its own hosted service. Here they run in your workspace, so:

- A helper returns its report in the reply. There is no artifacts page.
- There are no schedules, memories or approval cards. A step that needs one is skipped, and the helper says so.
- A change is never made for you: the command is written out for a person to run.

## Where things are

| Path | What |
|---|---|
| `library/` | AWS's files, unchanged, in AWS's own layout (`skills/`, `custom-agents/`, `connectors/`, `mcp/`, `cloudformation/`) |
| `switch.json`, `scripts/switch.sh` | The switch |
| `SKILLS.md`, `CONNECTORS.md` | The tables the switch writes |
| `agents/` | One file per helper: reading tools only, then AWS's instructions word for word |
| `skills/setup/` | `/1ops:setup` |
| `UPSTREAM.md` | Origin, pinned commit, what was left out, and the list to review before it ships |
| `plugin-overview.html` | The plugin on one page: what it answers, the decision asked, what is proven and what is not. Open it in a browser |
| `agent-overview-<review>.html` | One page per review that is on (seven): what it answers, how to ask, what it needs |
| `pages/` | The pages' source: two layouts and one data file per page. Change a data file or a layout, then run `python3 ../1xops/skills/overview/scripts/pages.py build .`; the pages are output and are never edited by hand |
| `plugin.xlsx`, `overview.css`, `agent.css` | The facts behind the pages, and their styles |

## Licence and governance

Kept once, at the repository root, for every plugin: [LICENSE](../../LICENSE) (Apache-2.0), [NOTICE](../../NOTICE) (AWS's notice in full),
[CONTRIBUTING.md](../../CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](../../CODE_OF_CONDUCT.md). A link to one of these inside AWS's own
files in `library/` refers to AWS's repository. If you copy this folder on its own, copy `LICENSE` and `NOTICE` with it.

## Take an update from AWS

1. Compare AWS's repository at the commit in `UPSTREAM.md` with the new one.
2. Copy what the team approves into `library/` and update the pinned commit.
3. Run `sh plugins/1ops/scripts/switch.sh init`: a new part is added off and marked "not reviewed".
4. Review each new part, record what it can do (`switch.sh set <kind:name> access=…`), and turn it on by name.
