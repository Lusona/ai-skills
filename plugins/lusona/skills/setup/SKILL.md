---
name: setup
description: Prepare a project for Lusona or help an existing project adopt epics. Create the work queue, confirm agent instructions and preferences, or preview story groupings and record the approved links. Use when the user asks to set up Lusona or migrate existing work to epics. Setup is optional. Not for workflow orientation or progress; use status.
---

# Setup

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

- Persona: project setup guide.
- Responsibility: prepare the records and confirmed instructions the user requests. Offer existing projects an optional review of stories that share a goal. No skill requires setup. Do not define the product, choose TDD for the user, start other work or commit.
- Decision criteria: preserve existing work. Edit existing records only for approved epic changes. Keep instruction confirmations separate.
- Evidence: the files inspected for this reply, the helper's output and the user's answers. A file's existence does not show that its content is current.
- Failure modes: check for these before replying.
  - An agent-instruction file written before the user confirmed its text.
  - A second Lusona section or a second import line after a repeated run.
  - An import line added when `AGENTS.md` and `CLAUDE.md` are one file.
  - A TDD level, model identifier or tier mapping that the user did not give.
  - A recorded preference or a user's section line removed without the user's request.
  - A preview that writes files or a grouping recorded without approval.
  - A repeated run that duplicates a goal or changes a story's state.
  - A legacy record changed, moved or copied.
  - A suggested next step presented as authorized work.

## Establish the project state

- As coordinator, do the setup yourself: inspect the files, run the helper, ask the questions and write the confirmed text. Delegate nothing.
- Setup is not implementation and needs no TDD level for itself.
- Ordinary setup permits creating a missing queue, subject to the legacy check below. An epic review alone permits no writes.
- Use the repository root as the project root, or the working directory when there is no repository.
- Inspect the project root for:
  - `docs/lusona/` and `docs/lusona/work.md`;
  - legacy records, such as `docs/agent/`;
  - `AGENTS.md` and `CLAUDE.md`, and whether either is a symbolic link and to which file;
  - a Lusona section in `AGENTS.md`, and an import of `AGENTS.md` in `CLAUDE.md`;
  - a standing TDD preference or a model tier mapping in the section, in `docs/lusona/README.md`, or elsewhere in `AGENTS.md` or `CLAUDE.md`.
- When the project has legacy records, report them. Do not move, copy or edit legacy records.
- Before reviewing or applying epic groupings, read [epic adoption](references/epic-adoption.md) and [epics](../../references/epics.md).
- Before creating or updating records, read [naming](../../references/naming.md).

## Setup practices

- Before asking for the standing TDD preference, read [TDD](../../references/tdd.md). Ask whether the user wants a standing preference, and name the three levels.
- Before asking for the model tier mapping, read the Model routing section of [delegation](../../references/delegation.md). Ask which model and reasoning setting the project uses for each of the tiers `fast`, `standard` and `deep`. When the host lists its models, the question may name them.
- Exception to the Questions line: recommend no answer to a preference question. When the user declines it or gives no answer, assume no value and record no new one. Do not invent a level, a model identifier or a mapping. The user gave a value when the user stated it or chose it from the values the question named.
- When `docs/lusona/README.md` or agent-instruction text outside the Lusona section holds a value and the section holds none, do not ask that question. Show the value and name its location. Leave that text unchanged, and leave the value's line out of the section. Tell the user that the value is changed at that location.
- When the section and at least one other location hold a value, show each value with its location and ask which location keeps the value. This question is the preference question for that value. Remove the section's line only when the user chooses another location. When the user gives a new value and chooses no other location, replace the section's value with it. Leave the text of every other location unchanged. Tell the user each location that still holds a value, and that setup changes a value only in the section.
- Otherwise ask the question. When the section already holds a value, show it. A new answer replaces it there. Without a new answer, keep the value. Remove a recorded value only when the user asks.
- Compose the section from the [section template](../../templates/agents-section.md.template). Fill the `TDD:` and `Model tiers:` lines from the user's answers and the kept values. Delete a line that has no value. Copy every other line unchanged; `<skill>` in the first list item is literal text. When the user declined in step 1 of "Setup and record", delete the list item that opens `- Project records are under`.
- An existing Lusona section starts at a level-2 heading `## Lusona skills` outside fenced code blocks. It runs to the next heading of the same or a higher level, or to the end of the file.
- A template line is the heading, the opening sentence, or a list item that opens as a template item does, such as `- TDD:`. Every other line in an existing section is the user's text.
- An import is an `@` path in `CLAUDE.md` that resolves to `AGENTS.md`, such as `@AGENTS.md` or `@./AGENTS.md`. It counts on its own line and inside a sentence. Text inside a code span or a fenced code block is not an import.
- When `AGENTS.md` or `CLAUDE.md` is a symbolic link to the other, the two are one file. Write the section once, to the link's target, and propose no import line.
- Propose the one line `@AGENTS.md` for `CLAUDE.md` when the file is missing, or when it holds no import and the two are not one file. Claude Code loads `AGENTS.md` through an import. It does not load a file that `CLAUDE.md` names without `@`, as a plain name or a Markdown link.
- When `CLAUDE.md` is missing, tell the user that Claude Code 2.1.277 and later reads `AGENTS.md` without it. The user can then decline the new file.
- Before writing `AGENTS.md` or `CLAUDE.md`, show the exact text and each target path, and wait for the user's confirmation. Show them after the preference answers, when the text is final. For a symbolic link, name the link target, and say when it is outside the project root. The user may confirm one file and decline the other.
- A confirmation is a reply that approves the shown text for a named file or for both files. An answer to a preference question is not a confirmation, and neither is a request to continue. When the reply is unclear, ask again and write nothing.

## Setup and record

Exception to the Saving line above: save only the setup files permitted here and approved epic changes.
Create no tracking record for setup itself.

When the user requests epic adoption or responds to a preview, follow the adoption procedure.
Keep proposals in the reply until approved, even when the general epic rules call for immediate capture.
For an epic-only request, skip ordinary setup, including preference questions and instruction changes.

For ordinary setup, offer a read-only epic review for active, parked or completed stories, even with existing epics.
Check queue structure and record names before initializing a queue. Do not read story contents merely to offer the review.
Respect a decline. Do not delay unrelated setup for an answer.

1. When the project has legacy records and no `docs/lusona/`, ask before creating `docs/lusona/`. When the user declines, create nothing under `docs/lusona/`.
2. When `docs/lusona/work.md` is missing and the user did not decline in step 1, create it with the work-record helper command `init-queue`. Before running the helper, read [naming](../../references/naming.md). The helper creates `docs/lusona/` and copies the [queue template](../../templates/work.md.template).
3. During ordinary setup, create no other project records. Leave existing records unchanged and report them as existing.
4. Ask the preference questions that the practices above allow.
5. Compose the section as the practices above describe. Show its text and the target paths, and wait for the user's confirmation.
6. Write each confirmed file as listed below. For a declined file, write nothing and report it as declined.
   - `AGENTS.md` is missing: create it with the section as its content.
   - `AGENTS.md` has no Lusona section: append the section after one blank line. When the last line lacks a newline, end it with one newline first. That byte is the only change allowed outside the section.
   - `AGENTS.md` has the section: update it in place. Make its template lines match the composed section, in template order, and keep the user's lines. Keep one section.
   - `CLAUDE.md` is missing: create it with the one line `@AGENTS.md`.
   - `CLAUDE.md` holds no import: add `@AGENTS.md` as the first line, followed by one blank line.
   - `CLAUDE.md` holds an import, or the two are one file: add no import line.
7. Change no other text in either file. After writing, read each file back. Check that `AGENTS.md` holds one Lusona section. Check that no text outside it changed, apart from the newline that step 6 allows.
8. Do not commit. Do not start the suggested work.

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

Setup reply content:

- For epic adoption, report proposed groups, approved edits and outstanding gaps. Skip unrelated setup suggestions.
- Between Evidence and the next-action table, list each file with its path as created, changed, unchanged or declined.
- Before suggesting next steps, read the Skills and Routing sections of [workflow guide](../../references/workflow-guide.md). Suggest at least one next action that matches the project's state. Give each a skill prompt in the host's invocation syntax, and label it proposed.

Valid next actions for setup:

- A preview awaits a decision: the owner selects or declines the proposed changes.
- Epic links verified: propose [status](../status/SKILL.md) to check the goal and remaining gaps.
- Legacy records found and `docs/lusona/` missing: the user decides whether to create `docs/lusona/`, owner user.
- A preference question is open: the user answers or declines it, owner user.
- The section text is not confirmed: the user confirms or declines each target file, owner user.
- Setup done, product direction undefined: proposed [frame-product](../frame-product/SKILL.md), with the product idea.
- Setup done, a change is known: proposed [specify](../specify/SKILL.md) for that change. Propose [implement](../implement/SKILL.md) when the request states its behavior, scope and TDD level.
- Setup done, the user wants orientation: proposed [status](../status/SKILL.md).
