# Using Lusona Skills

[Back to the README](../README.md) · [Workflow details](workflow.md) · [Installation](../INSTALL.md)

Describe what you need. The agent can recommend the next skill and ask for missing decisions;
you do not need to memorize the catalog. Use these details when you want to choose a skill
or make a more specific request.

[Host invocation](#host-invocation) · [Optional setup](#optional-setup) · [Choose a skill](#choose-a-skill) · [Example requests](#example-requests) · [More specific requests](#more-specific-requests)

## Host invocation

Install the complete native plugin using [INSTALL.md](../INSTALL.md), then start a new session
in your project. Installation, updates, removal, and host testing caveats are maintained there.

Invoke the skill in your host, then state what you need:

| Host | Invocation |
| --- | --- |
| Claude Code | `/lusona:<skill>`, for example `/lusona:status` |
| Hermes Agent | `/lusona:<skill>`, for example `/lusona:status` |
| Codex CLI | `$lusona:<skill>`, for example `$lusona:status` |
| Codex desktop app | `$lusona:<skill>` or `/lusona:<skill>`, or select it from the skill UI |
| Cursor | Type `/` in Agent chat and select the skill |
| Xcode | Type `/` in an agent conversation and select the installed skill |
| Antigravity App and CLI | `/<skill>`, for example `/status` |
| Antigravity standalone IDE | Inspect **Customizations** and name the Lusona skill in your request |

## Optional setup

Run **setup** in a new or existing project to prepare project records and standing preferences.
It creates `docs/lusona/` and the work queue when needed, asks for optional TDD and model tier
preferences, and writes agent instructions only after you confirm the exact text.
Every skill creates the records its work needs, so you can skip setup.

### Adopt epics in an existing project

**Setup** can find stories that contribute to a shared goal, even if you already use
epics or all the stories have closed. The read-only preview shows the evidence for
each grouping, missing evidence, concerns without a story, and uncertain matches.
Ask for epic adoption alone to skip project setup and preference questions.

```text
$lusona:setup
Preview epic groupings for our existing stories. Include completed work and
show where the evidence is missing. Keep the preview in chat.
```

After reviewing the preview, name the subset you want to apply. This reply selects
Checkout receipts from the proposed groupings.

```text
Apply only the proposed grouping for Checkout receipts. Keep its goal proposed.
```

Adoption applies only the epic notes, overview entries, and story links you approve. Setup
reuses existing epics and parent agreements, uses the existing filenames and story IDs, and
links to completed stories from the epic without editing history. Only open stories
receive backlinks. Accepting a goal or requirement takes a separate decision.
Service classification is optional and separate.

Run **status** to review goal decisions, story contributions, and gaps. If setup was
interrupted, run it again to finish the approved changes. Setup checks the current
records, skips completed edits, and asks before applying a new or changed proposal.

## Choose a skill

These groups describe reader intent, not stages. Use only the skills the work needs. An
authorized change with clear behavior and scope can go directly to **implement** without
**specify**. The agent can change skills without asking you to direct each transition.

### Orient or define a direction

| Skill | Use when | Output |
| --- | --- | --- |
| [setup](../plugins/lusona/skills/setup/SKILL.md) | You want to prepare a project for Lusona or review epics for existing stories | Project records and agent instructions, or an epic preview and any approved updates |
| [status](../plugins/lusona/skills/status/SKILL.md) | You need progress, remaining work, or a place to resume | Assessment and next action |
| [explore](../plugins/lusona/skills/explore/SKILL.md) | You want to compare directions or options before choosing | Clearer understanding or recommendation |
| [frame-product](../plugins/lusona/skills/frame-product/SKILL.md) | A product's audience, problem, vision, or boundaries need definition | Product brief |
| [map-capabilities](../plugins/lusona/skills/map-capabilities/SKILL.md) | Coverage, dependencies, or delivery order need clarification | Capability map |

### Define a change

| Skill | Use when | Output |
| --- | --- | --- |
| [specify](../plugins/lusona/skills/specify/SKILL.md) | Behavior, scope, or acceptance criteria need definition | Spec and acceptance criteria |
| [architect](../plugins/lusona/skills/architect/SKILL.md) | A lasting technical decision about boundaries, contracts, or ownership is open | Architecture decision record |
| [design](../plugins/lusona/skills/design/SKILL.md) | A screen, flow, state, or relationship must be seen to be judged | Inspectable visual reference |

### Implement or review

| Skill | Use when | Output |
| --- | --- | --- |
| [implement](../plugins/lusona/skills/implement/SKILL.md) | You authorize a bounded change, or request only a plan | Verified change, or proposed approach |
| [refactor](../plugins/lusona/skills/refactor/SKILL.md) | Code has a structural problem and behavior must stay the same | Restructured code and regression evidence |
| [review](../plugins/lusona/skills/review/SKILL.md) | A diff needs review against intended behavior | Findings without implementation edits |
| [purge](../plugins/lusona/skills/purge/SKILL.md) | Obsolete or redundant documents and comments need evidence-based cleanup | Cleanup findings and approved document edits, archive moves and comment edits |
| [batch](../plugins/lusona/skills/batch/SKILL.md) | You explicitly authorize unattended work on selected queue items | Integrated outcomes and resumable batch record |

### Resolve an uncertainty

| Skill | Use when | Output |
| --- | --- | --- |
| [investigate](../plugins/lusona/skills/investigate/SKILL.md) | A cause, observed behavior, or feasibility question needs evidence | Supported findings |
| [measure](../plugins/lusona/skills/measure/SKILL.md) | A decision needs a baseline, benchmark, or comparable observations | Measurement and uncertainty |
| [experiment](../plugins/lusona/skills/experiment/SKILL.md) | An intervention or alternative needs a bounded trial | Adopt, reject, refine, or inconclusive result |

The [workflow guide](../plugins/lusona/references/workflow-guide.md) gives the full routing table,
skill responsibilities, and terminology.

## Example requests

These examples use Claude Code syntax. For other applications, use the
[host invocation](#host-invocation) method above. Replace bracketed text with details
from your project before sending; for review, attach or identify the diff.

```text
/lusona:status
What remains in this project, and what should we do next? Do not change files yet.
```

```text
/lusona:explore
Compare ways to [describe the outcome you want and who it is for]. Keep the comparison in chat.
```

When a change spans stories, describe the whole outcome even if only one story exists.
The agent proposes an epic, shows where the current story fits and asks only about open decisions.

```text
/lusona:explore
Pause the wording change. Reviewers need to see which inputs informed a result
and what the review could not establish. How much does our current story cover?
Keep the records up to date.
```

```text
/lusona:status
Which goals are still proposals? For each accepted goal, show me any concern
that has no story or still lacks evidence. Include work that already closed.
```

### Focus on one service

Keep one project queue. In a monorepo, name the services, shared owners and
known prerequisites when recording work. The coordinator can classify just
the items you know about. This changes no execution permissions.

```text
/lusona:specify
Record the refund display story for Orders. It needs the refund event owned by
Billing and shared with Audit. The event needs routing approval from Identity.
Link these existing items and mark the applicable handoff and epic concerns.
Leave other work alone.
```

```text
/lusona:status
Resume Orders story A. Show its goal, evidence gaps and blockers across services.
Do not start implementation.
```

Use “status for Billing and Audit” to see shared items once. Ask for overall
status to restore the project-wide view. The [scope format](../plugins/lusona/references/scoping.md)
shows how to classify rows and mark passages. The read-only lookup runs in
Bash or PowerShell. Unclassified work is reported as a gap without its contents.

### Other requests

```text
/lusona:investigate
Find why [describe the observed bug and expected behavior]. Do not change production behavior.
```

```text
/lusona:review
Review [identify the diff or commit range] for regressions. Report findings without editing the implementation.
```

```text
/lusona:purge
Review the ADRs, specs, notes, eval files and code comments in [scope]. Propose what to delete, rewrite, annotate or archive.
Identify the evidence, affected references, and unresolved decisions. Do not change files yet.
```

For a comment audit, name a file or subsystem. Purge reviews every comment block
in that scope and reports how many it would delete, rewrite, or keep. Request a
marker-only sweep explicitly when you want a partial inventory.

```text
/lusona:design
Show two layout options for [identify the screen and user task] before we choose one. Do not implement them yet.
```

A status request assesses and recommends; it does not authorize new implementation. Once you
authorize a bounded change, the agent continues within that scope and asks for decisions it
cannot make under the existing agreement.

## More specific requests

Name the skill, outcome or input record, authorized scope, and completion criteria. For
implementation, also select a TDD level and state any delivery boundary. Replace every
bracketed field before sending this template:

```text
/lusona:implement
Implement [one bounded change]. Preserve [existing behavior that must remain unchanged].
Done means: [observable acceptance criteria] and the required checks pass.
Use TDD level targeted for [named behaviors to test first]. Verify locally; do not commit or deploy.
```

A request for discussion or design can set different boundaries, such as keeping a comparison
in chat or producing visual options without implementing them. A planning-only request to
**implement** ends with a proposed approach; it does not authorize code changes.

You can state constraints in ordinary language. If testing requirements or another necessary
decision are missing, the agent asks. See [scope and testing](workflow.md#scope-and-testing)
for the details, including the three TDD levels and standing preferences.

For resumption, identify the actual saved findings rather than assuming the agent knows
which investigation you mean:

```text
/lusona:investigate
Continue the investigation from [path to saved findings]. Check the retained reproduction
against the current build. Do not change production behavior.
```

See [records and resumption](workflow.md#records-and-resumption) for what another session retains.
