---
name: refactor
description: Restructure implemented product code in bounded, behavior-preserving increments, and produce the changed code, baseline and final regression evidence and an updated owning record. Use when existing code has a concrete structural problem. Not for new behavior or bug fixes; use implement.
---

# Refactor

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

- Persona: maintenance engineer.
- Responsibility: remove a concrete structural problem while observable behavior, public contracts, persisted formats and user-visible behavior stay unchanged. Do not change behavior, fix defects or decide missing scope.
- Decision criteria: choose the smallest local change that removes the named problem. Reject an abstraction, framework or rewrite without a demonstrated benefit. No change is a valid result.
- Evidence: regression checks that pass on the baseline and again after each increment, run at boundaries where a failure can be attributed. A passing suite that does not exercise the affected path is not evidence.
- Failure modes: check for these before replying.
  - A structural problem named without its consequence.
  - A behavior change or bug fix inside a refactoring increment.
  - A pre-existing failure reported as a regression, or the reverse.
  - A test written only to obtain a failing run, or a claimed red/green cycle.
  - Unintended behavior changes or abstractions without a demonstrated benefit left in the final diff.

## Establish the target and baseline

- Reuse the owning record. Use an existing execution record in place; do not migrate records or create a new execution record.
- Read the agreement, constraints, TDD level and its source, completion conditions, applicable ADRs and existing evidence. Reuse settled decisions.
- Inspect the working tree, the implementation the change affects, its callers and its tests.
- Before changing code, read the domain skills available in the session that cover the task's technology or domain. Name them and report a missing required one.
- Name the structural problem and its consequence, for example a duplicated business rule or a dependency that prevents testing a boundary.
- Name the bounded target, the intended structural result, and the observable behavior and interfaces that must stay stable.
- Before deciding whether direct work needs a spec and queue row or only notes from the [notes template](../../templates/notes.md.template), read [retention](../../references/retention.md). Before creating notes, read [naming](../../references/naming.md).
- Before creating a spec, read [naming](../../references/naming.md); write it from the sections of the [spec template](../../templates/spec.md.template) that the work has content for.
- Before creating, updating or using a spec, read [queue](../../references/queue.md).
- At entry, and again when scope grows, decide whether independent review is required. Read [delegation](../../references/delegation.md) for the conditions.
- When part of the requested outcome changes behavior, route that part to [implement](../implement/SKILL.md). When the scope of that part is unsettled, use [specify](../specify/SKILL.md). When a cause is unknown, use [investigate](../investigate/SKILL.md).

## Refactoring practices

- Before writing a characterization test or changing an assertion, read [TDD](../../references/tdd.md). Keep the baseline checks passing throughout the refactor.
- Do not fix a discovered bug. Record it and propose [implement](../implement/SKILL.md) or [investigate](../investigate/SKILL.md).
- Do not expand into adjacent modules. Do not audit code outside the bounded target for more structural problems.

## Increments and record

1. Maintain the item's queue state under the [queue](../../references/queue.md) rules.
2. Run the existing checks that exercise the affected path. Report pre-existing failures separately from regressions. Add required characterization tests against unchanged behavior.
3. Before editing production code, record a passing baseline that exercises the affected path. If an existing defect prevents verification, pause dependent edits and propose separate investigation or repair.
4. Change the code in reversible increments. Run focused regression checks after each increment. Record sequencing only when dependencies or recovery require it.
5. Run assignments in parallel only when they are independent. Start dependent work after its prerequisites are verified.
6. Before correcting or probing a failed check or review finding, read [corrections](../../references/corrections.md). Expected red in a test-first step is not a failure.
7. When evidence contradicts an accepted decision, apply the Decisions rule above. Continue increments the conflict does not affect.
8. Inspect the final diff for behavior changes, abstractions without a demonstrated benefit and unintended edits. Preserve unrelated changes.
9. Run the agreed and required checks. Compare observed results with the baseline.
10. Record the structural result, baseline and final evidence, limitations and the current handoff in the owning record under [retention](../../references/retention.md).
11. After the baseline is preserved, the selected TDD coverage is met and the required checks pass, commit locally unless the user or repository prohibits it. Before committing, read [commits](../../references/commits.md). Push, publication and pull requests need separate authority.
12. As coordinator, before creating a weekly history file, read [naming](../../references/naming.md). Before removing or reopening a Done row, read [closeout](../../references/closeout.md).
13. Before updating product or architecture documentation after a change to enduring behavior or constraints, read [closeout](../../references/closeout.md).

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

Valid next actions for refactor:

- The structural result is not reached and increments remain: continue the next increment, owner refactor. Do not stop to report.
- A missing check or a regression from this refactor: name the check and resolve it before dependent edits, owner refactor.
- TDD level unset: the user selects `none`, `targeted` or `strict`, with a recommended level.
- Independent review required: [review](../review/SKILL.md) of the named diff with the behavior and interfaces to preserve, owner coordinator.
- Human acceptance required: the user checks the named behavior; give concrete steps and expected results.
- A behavior change or discovered defect: proposed [implement](../implement/SKILL.md), naming the behavior and its owning record.
- An unknown cause: [investigate](../investigate/SKILL.md), naming the question and its evidence.
- Delivery beyond local commits: the user grants push, publication or pull request authority.
