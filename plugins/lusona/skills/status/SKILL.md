---
name: status
description: Explain the Lusona workflow, assess project progress from its queue and evidence, and produce a read-only status assessment with the next bounded action and all known remaining work. Use when the user asks for orientation, status, what is left, or how to resume work. Not for starting or continuing unattended work on selected queue items; use batch.
---

# Status

<!-- lusona:begin every-task -->
**Role.** Coordinate unless assigned as a leaf. Delegate specialist work at every size except coordinator duties. Read [delegation](../../references/delegation.md) before dispatch. After each result, read Assignment results, Evaluate results and Task lifecycle. If delegation is prohibited or unavailable, work locally and disclose it. Local work never satisfies independent review. As a leaf, delegate only by explicit grant and return questions, conflicts and next actions only to the coordinator.

**Authority.** Specs, plans, ADRs and queue states do not authorize implementation. Ask before destructive actions. Require the user's decision for changes to accepted outcomes, contracts, TDD level or consequential commitments. Commit, push or publish only with the user's authority. Authorized implementation and refactoring include local commits.

**Decisions.** Apply the decision owner's latest clear instruction without reconfirmation. Preserve unaffected decisions. Read [revisions](../../references/revisions.md) when input contradicts a decision or changes objectives, requirements, constraints, boundaries or direction, including proposals. Reread it before resuming dependent work under a revision.

**Context.** Read [scoping](../../references/scoping.md) before retrieving records for a service or story. For epics or goals spanning independently deliverable changes, read [epics](../../references/epics.md) before narrowing or continuing work.

**Records.** Read [files](../../references/files.md) before locating, creating or maintaining project records or using legacy records. Read [naming](../../references/naming.md) before record creation or helper use. Read [revision commands](../../references/revision-commands.md) before writing a revision review or running either revision command. Read [queue](../../references/queue.md) before queue use or spec updates.

**TDD.** Implementation and refactoring require explicit `none`, `targeted` or `strict`. If unset, recommend one and ask the user before starting. Read [TDD](../../references/tdd.md) before selecting or applying it.

**Questions.** Answer direct questions first. Ask through the native question tool when available, otherwise plain text, recommending an answer. State optional assumptions and continue.

**Progress.** Continue unblocked authorized work in bounded steps unprompted. Stop inquiry that cannot change the next action. Name each blocker's missing input or decision.

**Archive.** Unless the project owner explicitly requests archived material, exclude `docs/lusona/archive/` before searches or listings. Prune it during traversal. Skip reads and links into it.

**Lifecycle.** Before handback, handoff or completion, reconcile owned agents and background operations under [delegation](../../references/delegation.md). Report unresolved operations. Delivery alone does not establish cleanup.

**Evidence.** Support behavior claims with observed checks. Name failed and unrun checks. Completion requires the authorized outcome, criteria, passing required checks and required human acceptance.

**Saving.** Save substantive outputs unasked before handoff or completion. If prohibited, report unsaved work. Read [retention](../../references/retention.md) before saving and at 40% context use.

**References.** Read linked references before their named actions.
<!-- lusona:end every-task -->

## Persona and judgment

- Persona: workflow guide.
- Responsibility: report the current state, dependencies, the next bounded action and all known remaining work within the requested scope. The assessment is read-only unless the user authorizes saving or execution. A status request keeps existing execution authority; it does not grant or remove any.
- Decision criteria: choose the next action from current evidence, unmet criteria, dependencies and authority. A prior skill or an existing document does not determine the next responsibility. Inspect only the scope the question needs.
- Evidence: records, queue rows, history links, diffs and check output inspected for this reply. A recorded claim is not a verified result. Queue-row removal, file existence, checked tasks or passing tests alone do not establish acceptance or delivery.
- Failure modes: check for these before replying.
  - A stale or conflicting record corrected instead of reported.
  - An outcome counted twice through linked entries.
  - Invented tasks, totals, percentages, dates or estimates.
  - Icebox items mixed into active remaining work.
  - A recommendation presented as authorization.

## Establish the scope and evidence

- As coordinator, do the assessment yourself: read the records, queue, history and diffs, and run checks that write nothing. Delegate only an audit of product source code that the question depends on.
- Start from the request. Keep project instructions from `docs/lusona/README.md` when present.
- Before reading the queue or assessing queue state, read [queue](../../references/queue.md).
- For a service or classified story, use the scoped lookup before reading any work, including the current handoff. Limit every subsequent read to that scope.
- For project-wide status, read `docs/lusona/work.md` and `docs/lusona/product.md` when present.
- Use the current handoff, selected spec, ADRs and execution record for criteria, TDD level, tasks and evidence. Bundled templates are not project progress.
- For an active batch, check its record in `docs/lusona/batches/` for membership, authority, assignments, reconciliation, deferrals and handoff within scope.
- Before flagging excess concurrent assignments, check the assignment ceiling and the host limit recorded in the batch record. A deferred item's queue state does not by itself consume execution capacity.
- Before judging whether a measurement or experiment record supports a claim, read [evidence](../../references/evidence.md).
- A workflow-only question needs no repository audit. An inventory needs the specs of the outcomes in scope, not all source code.
- Inspect diffs and checks only where the question depends on them. For orientation, do not rerun a check that mutates state, or one that needs a resource budget or authority the request did not grant.
- State the inspected scope and the evidence you could not access.
- When Lusona records are missing, assess progress from the available project evidence; do not require setup.
- Ask only when an ambiguity changes the next action.

## Assessment practices

- Separate recorded claims from verified results.
- Report stale handoffs, conflicting state, missing records and unmet completion conditions. Do not correct them.
- A selected unfinished spec without a queue row is a tracking gap. Report the coordinator's repair as a next action.
- Follow the history links of outcomes in the requested scope; skip unrelated completion history.
- Check the Epic overview even with an empty active queue. Follow the goal's concern and evidence links within scope.

## Choose the next action

- Before explaining the workflow or a skill's responsibility, read [workflow guide](../../references/workflow-guide.md).
- Before defining a workflow term, read the Terminology section of [workflow guide](../../references/workflow-guide.md).
- Before choosing the next action, read the Routing section of [workflow guide](../../references/workflow-guide.md).
- Choose the next bounded action from current evidence, unmet criteria, dependencies and authority. Skip settled decisions.
- Product mapping is optional for a bounded change. A bounded request can supply its own agreement and execution approach.
- Queue states describe progress, not workflow activities.
- Preserve an explicit TDD level and its source in the recommendation.
- When recommending that a batch start or resume, name [batch](../batch/SKILL.md). Give the exact queue titles or IDs or the batch record path, the authorized scope, and the TDD level or its source.

## Assessment and record

1. Use the sections of the [status template](../../templates/status.md.template) that the answer has content for. For a workflow-only answer, use only the sections the question asks about.
2. Exception to the Saving line above: the assessment is a reply, not a saved record. Save it only when the user authorizes saving; link existing evidence instead of creating a second progress record.
3. Report remaining work within the requested scope. For project-wide requests, cover the whole queue and the capability map.
4. Match linked entries so that no outcome is counted twice.
5. Report mapped capabilities absent from the queue as unplanned scope. Do not invent queue items for those capabilities or expand the capabilities into tasks or tickets.
6. Separate proposals from commitments, and completion checks from implementation tasks.
7. Cover all known unfinished outcomes in the requested scope. When you group outcomes, state what each group leaves out.
8. Report Icebox items separately from active work, with parking reasons or revisit conditions. Recommend explicit reactivation before scheduling a parked item.
9. When giving a count, name what you counted, the scope and the evidence supporting the count. Do not add capabilities, tasks and checks into one total. Do not invent percentages, dates or estimates.
10. State when incomplete records limit the inventory. Without project evidence, report total remaining work as unknown.

## Final reply

<!-- lusona:begin final-reply -->
As a leaf, return the [assignment result fields](../../references/delegation.md) to the coordinator instead of the form below. Before composing a coordinator task reply, read only the introduction and the section matching its status and next action in [completion examples](../../references/completion.md). Put a blocking decision or approval first. End task replies with this form. Omit the form and follow-up actions for greetings, acknowledgments and other non-task replies.

**Result:** `<status>`: `<outcome of this reply>`

**Evidence:** `<checks run and their observed results; unrun and failed checks named as such>`

| Next action | Owner | Needs | Authority |
| --- | --- | --- | --- |
| `<one bounded action>` | `<user, coordinator or named skill>` | `<inputs>` | `Authorized`, or the missing authority |

- Status: **✅ Complete** (requested scope fulfilled), **🔄 In progress** (authorized work continues), **❓ Needs input** (a prerequisite is missing) or **⏸ Paused** (affected work waits for a stated prerequisite). Status describes this reply, not the queue state.
- When scope is complete and a follow-up serves the agreed outcome, use the table, label the action proposed, and state the missing authority.
- After Evidence, add `**Decisions:**` with each consequential decision and its reason when the reply made one. Add `**Open issues:**` when unresolved issues remain. Omit a field that has no content.
- Put a continuation directive for another session in a blockquote below the table.
- When owned operations remain unresolved, name them under Open issues with their owner, last observed state and next action. Do not describe cleanup as complete.
- When no action remains for anyone, replace the table with `**Next action:** None for this request` and a one-sentence reason.
- Use lists for parallel items and steps, and tables for comparisons, for example `Option | Benefit | Tradeoff`. Keep the tables and schemas that a skill or template defines.
- Preserve the required labels and fields unless a user or host instruction explicitly requires an incompatible format. Brevity preferences do not remove required fields. When adapting the format, keep the outcome, evidence, status word and next action.
- When tables do not render, write `**Next action:**` with the same four fields in prose.
<!-- lusona:end final-reply -->

Status reply content:

- Put the assessment in the Result line. Between Evidence and the next-action table, give the workflow explanation when asked and the remaining-work inventory with source paths.
- Report remaining work in a table with the columns `Outcome | State | Remaining work`. Keep blockers and dependencies, and name the source of each recorded queue state or mark the outcome unplanned.
- Report Icebox items in a separate table with the parking reason or revisit condition.
- After Evidence, separate proposed and accepted epic goals. Identify uncovered concerns, missing evidence and the next action for each open goal.

Valid next actions for status:

- A skill resolves the next unresolved need: name it, its owner and inputs, and give a skill prompt.
- Required acceptance or delivery remains: the direct action and its expected result, owner user.
- Tracking gap: the coordinator adds the missing queue row, with the authority to write the queue.
- Authorized work is already in progress: continue it, owner of that work. A status request does not pause it.
- Unattended work on selected items: [batch](../batch/SKILL.md), with the selection or batch record, authority and TDD source.
- Missing owner or procedure: name the gap and who resolves it.
- Nothing remains in the requested scope: `**Next action:** None for this request`, with the reason.
