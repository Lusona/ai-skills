# How Lusona work proceeds

[Back to the README](../README.md) · [Usage and skill choices](usage.md) · [Installation](../INSTALL.md)

This guide explains scope, testing, evidence, and saved work for readers who need the details.
The linked canonical references define the workflow; this guide summarizes them for plugin users.
No tutorial or fixed sequence is required before starting a task.

[Scope and testing](#scope-and-testing) · [Evidence](#evidence) · [Records and resumption](#records-and-resumption) · [Revising decisions](#revising-decisions) · [Task replies](#task-replies) · [Principles](#principles) · [Further reading](#further-reading)

## Scope and testing

Specs, plans, architecture records, queue states, discussions, and read-only reviews do not
authorize implementation. Selecting one task does not authorize the rest of its change.
The agent asks before destructive actions or changes to accepted outcomes, contracts,
TDD level, or consequential commitments.
Status requests neither grant nor remove execution authority.

Authorized implementation and refactoring include local commits, subject to your instructions
and repository limits. Pushing and publishing require authority too. **batch** requires explicit
authorization for a fixed selection of queue items; see its [coordination rules](../plugins/lusona/skills/batch/SKILL.md)
for concurrency and repair limits.

> [!IMPORTANT]
> Implementation and refactoring require an explicitly selected TDD level. There is no default.

| TDD level | Requirement |
| --- | --- |
| `none` | No test-first requirement; agreed verification and repository checks still apply |
| `targeted` | Test first for named behaviors |
| `strict` | Test first for every new or changed testable behavior |

Select it in your request or as a standing preference in `docs/lusona/README.md`, `CLAUDE.md`,
or `AGENTS.md`. Until you select a level, the agent defines, plans and does standalone
reviews, then asks with a recommendation before implementing or refactoring. It records
the level and source and asks before revising an infeasible level.
See [TDD and verification](../plugins/lusona/references/tdd.md).

Within authorized scope, the agent continues bounded work without another command. When a
decision is needed, it uses the host's native question tool when available, recommends an
answer, and pauses only affected work. Silence and preselected options are not consent.

## Evidence

The agent claims behavior only from observed checks and names failed or unrun checks.
Completion requires the authorized outcome, its criteria, passing required checks, and any
required human acceptance. Passing tests do not establish human acceptance.

The coordinator delegates specialist work, integrates it, and verifies the result. Some work
stays with the coordinator; when delegation is prohibited or unavailable, it works locally and
reports the limitation. Independent review is required by user or repository rules, and for
changes affecting security boundaries, persistent data, shared contracts, or multiple coordinated
writers. Local work cannot satisfy independent review. See [delegation and model routing](../plugins/lusona/references/delegation.md).

Repeated failures have [correction limits](../plugins/lusona/references/corrections.md).
Measurements and experiments need bounded scope, resources, and appropriate authority; evidence
used for decisions is saved under `docs/lusona/evidence/`. See [evidence and studies](../plugins/lusona/references/evidence.md).
When a choice depends on layout, structure, flow, or appearance, the agent offers visual options
and retains your chosen reference for implementation and review; see [visual references](../plugins/lusona/references/visuals.md).

## Records and resumption

The agent saves decisions, agreements, findings, evidence, and other substantive outputs that
later work depends on under the project's `docs/lusona/`. Status updates and explanations that
later work does not depend on need no record. If saving is prohibited, the agent reports what
was not saved. Without setup, skills create the records their work needs.

Specs go in `specs/`, architecture decisions in `adr/`, and direct changes without a spec in
`notes/`. Product work uses `product.md`; batch work uses `batches/`. The work queue is `work.md`.
A spec and queue row are required when the skill produces a spec, you request one or tracking,
a spec already exists, or the change has multiple coordinated writers or needs independent
review because of what it affects.
Queue states do not authorize work. See [record locations](../plugins/lusona/references/files.md)
and [queue rules](../plugins/lusona/references/queue.md).

An **epic** keeps a goal visible when several stories can finish independently.
The coordinator reuses an agreement that already covers it. Otherwise the coordinator
records the proposal in notes and links it from the queue's Epic overview.
The owner decides whether to accept it. Proposing or accepting the goal leaves the
selected work, priority, TDD level and authority unchanged.

Each concern has an ID that survives corrections and story splits. A story links to the
concerns it addresses. When the story closes, those concerns link to its history and
evidence. A goal can still have uncovered requirements with no active stories.
Use **status** to find those gaps. Completion requires evidence that the combined
outcome works and that the accepted requirements and delivery conditions are met.
See [epics and stories](../plugins/lusona/references/epics.md).

In a monorepo, classify each item once in the project queue. The first service
owns it. A service view includes shared items, while a story view selects just
that item. Both include the prerequisites that affect the next action, including
indirect blockers. A switch changes subsequent reads and leaves prior messages
in the conversation.

The [scoped lookup](../plugins/lusona/references/scoping.md) selects marked passages
locally before returning project content to the agent. The coordinator carries
the selection into assignments and handoffs. An omitted prerequisite list means
unknown. An empty list means none. A missing record, unclassified row or conflict
limits what the agent can claim. Project-wide status and required revision reviews
keep their original coverage.

**purge** inventories obsolete or redundant documents and comments, checks their evidence
and dependencies, and proposes cleanup for approval. In a document that stays active, it
rewrites or deletes an approved outdated instruction and adds a dated correction beside a
refuted finding. It archives approved documents under
`docs/lusona/archive/`, retaining their original relative paths. Archive contents are excluded
from routine discovery, search, and link traversal unless you explicitly request archived
material. Active records must support current work independently of the archive.

A current handoff preserves the objective, accepted decisions, authority, TDD level, evidence,
uncertainty, and next action. Authorization carries across handoffs. On resumption, the agent
checks surviving records and the working tree; earlier-version records remain valid. See
[retention and handoff](../plugins/lusona/references/retention.md).

Use **status** to assess what remains, or name the saved work. For an investigation,
replace the bracketed field with the actual findings path before sending. This example
uses Claude Code syntax; see [host invocation](usage.md#host-invocation) for other applications.

```text
/lusona:investigate
Continue the investigation from [path to saved findings]. Check the retained reproduction
against the current build. Do not change production behavior.
```

## Revising decisions

When you own a decision, your latest clear instruction replaces the parts it contradicts.
You can say “Send reports on Friday” without naming the record that says Monday.
The agent keeps the other requirements, records the change and preserves the earlier rationale.
If you ask “Should we send reports on Friday?” the agent gives a recommendation and leaves
the decision open. It asks only about unresolved intent or authority.

The agent reviews the project's decision and work records and any designated contracts. Before
resuming dependent work, it runs `revision-check` against the saved review. An edit since the
last review reopens that record. If another owner must resolve a conflict, the handoff identifies
the owner and the work waiting on them. Unaffected authorized work can continue. Changes to
the product still require implementation authority.
[Decision revisions](../plugins/lusona/references/revisions.md) · [Review file and checker](../plugins/lusona/references/revision-commands.md#checking-a-saved-revision-review)

A follow-up changes the current objective while preserving progress. It replaces the objective
only when you explicitly cancel or replace it, or request an incompatible one.

## Task replies

Task replies report **Result:** and status, **Evidence:**, and one next action with its owner,
prerequisites, and authority. They add consequential decisions and open issues when applicable.
Statuses are **✅ Complete**, **🔄 In progress**, **❓ Needs input**, or **⏸ Paused**; they describe
the reply, not a queue state. A blocking question comes first. If no action remains, the reply
says so and explains why. See [reply format and examples](../plugins/lusona/references/completion.md).

## Principles

![Lusona work loop, guiding principles and skill groups](../plugins/lusona/assets/workflow-loop.svg)

Choose the next bounded action, act, check, and refine. Any skill can follow any other.
Each pass compares the result with the intended outcome, separates facts from assumptions,
and carries accepted decisions, authority, testing requirements, and uncertainty forward.

All skills follow [eight principles, P1-P8](../plugins/lusona/references/workflow-guide.md#loop-principles):
non-sequential work, refinement, prior decisions as inputs, recorded invalidation, evidence over
assertion, user authority, continued bounded work, and a next action in every task reply.

## Further reading

- [Canonical workflow guide: routing, responsibilities, and terminology](../plugins/lusona/references/workflow-guide.md)
- [Closeout and reopening](../plugins/lusona/references/closeout.md)
- [Intent interviews](../plugins/lusona/references/interviews.md)
- [Plugin catalog: skills, references, and templates](../plugins/lusona/README.md)

For installation, updates, removal, and older project records, see [INSTALL.md](../INSTALL.md).
