# Work tracking across services in a monorepo

## 2026-12-26 — How can an agent work on one service without losing a shared goal?

### Current understanding

The user works in a monorepo with at least four independent but connected services. On 2026-12-26 the user identified unrelated work entering a service session as the main problem.

### Decision and scope

On 2026-12-26 the user accepted service-scoped context loading as a separate change alongside epic tracking. Keeping one project queue gives shared work a single state. Selecting the relevant content before loading it addresses the reported context problem without moving project records.

The service-scoping specification owns the agreement, targeted TDD selection, work items and current handoff. The example below supplies its acceptance scenarios.

```
docs/lusona/specs/20261226-monorepo-work-queue.md
```

### Four-service example

The following data are fictional. An Orders session is resuming A. The epic is to let customers follow a refund. A relevant unresolved concern is what the customer sees if delivery is delayed.

| ID | Service | Item | Prerequisite | What enters the Orders session |
| --- | --- | --- | --- | --- |
| A | Orders | Display the refund | B | Selected story and handoff |
| B | Billing and Audit | Publish a refund event | C | One shared prerequisite summary |
| C | Identity | Allow delivery of refund events | None | Upstream prerequisite summary |
| D | Billing | Invoice export | None | Omit |
| E | Unknown | Legacy item | Unknown | Report one unclassified item, omit the details |

The coordinator checked the example in memory. Start with the items tagged Orders, visit prerequisites by ID once and count unclassified items separately. Adding 100 independent items alternating between Billing and Audit left the result unchanged. Changing C from Doing to Review changed its summary. Removing C flagged the missing ID. Combining the Billing and Audit selections returned B once and D once. This checks the example's selection logic only. No live context use was measured.

### Options and tradeoffs

| Option | Benefit | Cost |
| --- | --- | --- |
| Filter one project queue before loading context | Preserves project order and one state per item. A service can see blockers owned elsewhere. | Requires explicit scope data and a reliable lookup. Concurrent edits still touch one file. |
| Maintain a queue per service | Local work has an obvious home. Independent services can edit different files. | Shared work needs a single owner and cross-references. A service that reads only its own file can miss a blocker. Global ordering needs a rule. |
| Store one record per tracked item and derive service views | Independent edits usually touch different files. A shared story still has one state. | Requires discovery, ordering and compatibility rules. Reading every file still fills the context. A checked-in summary can reintroduce concurrent edits. |

### Context and evidence

At `ca973d2`, status directs agents to read the project queue and product brief when present (lines 47–52), then report within scope (lines 81–90). The queue template orders rows by priority within each state and has no standard service or dependency fields (lines 3–24). Named work already has a narrower entry through the owning handoff (retention, lines 94–108). A revision review has separate coverage obligations (lines 48–58).

```
plugins/lusona/skills/status/SKILL.md
plugins/lusona/templates/work.md.template
plugins/lusona/references/retention.md
plugins/lusona/references/revisions.md
```

The accepted project layout includes the current queue (K2, lines 44–49). It owns active state and priority (files, line 18). Multiple selected items can link one parent spec (specify, lines 73–81). Completed items retain history (closeout, lines 7–16). The agreed epic visibility and selection rules (AC5 and AC7) work with either storage model.

```
docs/lusona/specs/20261111-loop-principles-and-skill-rewrite.md
plugins/lusona/references/files.md
plugins/lusona/skills/specify/SKILL.md
plugins/lusona/references/closeout.md
docs/lusona/specs/20261226-preserve-epic-intent-across-stories.md
```

A read-only workflow analyst (`gpt-6.2-sol`, medium reasoning) checked the current contract and traced the example. In a separate synthetic check, Git 2.98.0 reported a conflict for two edits to adjacent lines and for competing transitions on the same line. It merged edits separated by one unchanged line. These examples say nothing about conflict frequency in the user's monorepo. Revisit per-item files if independent edits to different items routinely conflict.
