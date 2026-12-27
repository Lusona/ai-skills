# Spec 20261226-preserve-epic-intent-across-stories: Preserve epic intent across stories

Created: 2026-12-26
Updated: 2026-12-26

Kind: feature
Work item: The history entry for this spec ID owns the completion record.
Context: The exploration records the user's example, alternatives and source review.

```
docs/lusona/history/2026-12-week-04.md
docs/lusona/notes/preserve-epic-intent-across-stories.md
```

## Agreement

A project owner can finish a story and still lose the reason for the larger change. A later session should recover the goal, decide whether the current work advances it and identify any part of the request that still lacks work or evidence.

An **epic** preserves a user outcome across changes that can finish independently. A **story** is a bounded change. A story can contain several tasks. On 2026-12-26 the user accepted automatic proposal and reassessment in chat, then agreed to immediate visibility and targeted TDD to finalize the definition.

### Acceptance criteria

- [x] AC1. When a user describes a goal spanning changes that can finish independently, capture a proposed epic before narrowing to one story. This applies even if only one story exists. If an existing parent agreement covers the whole goal, reuse it and its work items without duplicating tracking. Preserve any new scope as a proposal. Several tasks under one agreement or a list of unrelated changes alone do not trigger an epic.
- [x] AC2. Preserve why the user raised the goal, what would demonstrate success, known constraints and each distinct concern. Show the interpretation for correction. Distinguish accepted requirements, suggestions and open questions. Repeating the goal updates the same proposal. An owner correction replaces only the affected part and survives resume.
- [x] AC3. When the broader goal emerges, tell the user what the current story contributes, what it leaves unresolved and whether the next action still fits. Continue relevant authorized work. If the user asks to reconsider before proceeding, pause the affected action and name the decision needed. Preserve unaffected work and existing authority.
- [x] AC4. Give each concern a stable identity across sessions and story splits. From the same records, a second session can identify the same concerns, linked stories, evidence and remaining gaps. Distinguish a concern with no story, one covered by work awaiting evidence and one verified by evidence. Report missing or stale references as uncertainty with a next action. A suggested solution alone creates no required work.
- [x] AC5. As soon as a proposal is captured, show it in the existing work queue's epic overview, separate from selectable work. Project status distinguishes proposed and accepted goals and shows remaining concerns without counting a story twice. Acceptance requires the owner's direction. If the owner declines a proposal, stop presenting it as open and preserve the existing stories and their authority.
- [x] AC6. When selecting, delegating or resuming a linked story, recover the goal, relevant constraints, the story's contribution and any gap affecting its next action. A new session given just the project and the story can do this without the original conversation. An unrelated story requires no epic context or migration.
- [x] AC7. Capturing or accepting an epic leaves selection, priority, TDD and execution authority unchanged. “All current queue items” excludes epic summaries and includes each eligible item once, preserving existing Ideas and Icebox rules. An active batch keeps its membership. The coordinator owns shared updates. In read-only or no-save work, report the proposed capture or missing update without writing it.
- [x] AC8. At handoff and story closeout, reconcile the contribution against the goal. A story and its batch can finish on their own terms. After the last linked story moves to history, a fresh status request can still find its evidence. If a requirement remains unmet, report the open epic, the gap and a bounded next action.
- [x] AC9. Close an accepted epic only when evidence demonstrates the combined goal, all accepted requirements are met, required checks pass and any required acceptance or delivery has occurred. A deferred requirement or missing evidence keeps it open until resolved or explicitly removed from scope by the owner. Unaccepted suggestions do not block closure. A completed epic remains traceable to the evidence.

### Scope and decisions

Use the existing queue and preserve its states, story ownership, history, Icebox rules and explicit authority. Existing projects can continue without backfilling prior work. Exclude a second execution queue, automatic backlog creation for every concern, changes to the example project, and a release. This definition leaves storage format and implementation choices open.

Immediate visibility lets a later session find the proposal even if its only story has closed. The owner chose this over waiting for acceptance. The separate service-scoping specification covers filtering project context before it reaches an agent. Epic tracking requires no service configuration or queue migration.

```
docs/lusona/specs/20261226-monorepo-work-queue.md
```

### TDD level

- Level: `targeted`, selected by the user in chat on 2026-12-26 for this change.
- Test first for capture without an explicit epic request, reassessment during a story and recovery of an uncovered requirement after the last story closes (AC1, AC3, AC8).
- Verify every criterion regardless of the selected level.

## Execution

| ID | Outcome | ACs | Depends on | Suggested skill |
| --- | --- | --- | --- | --- |
| W1 | Recognize when to capture a proposed epic and preserve the user's intent through corrections | AC1, AC2 | None | implement |
| W2 | Reassess the current story without expanding authority | AC3, AC7 | W1 | implement |
| W3 | Expose each concern's coverage, including gaps without stories | AC4 | W1 | implement |
| W4 | Make proposed and accepted epics discoverable without changing executable selections | AC5, AC7 | W1, W3 | implement |
| W5 | Recover relevant epic context from a story during selection, delegation and resume | AC6 | W2, W3 | implement |
| W6 | Preserve uncovered requirements and completed evidence through handoff and story closeout | AC8 | W3, W4 | implement |
| W7 | Verify the combined goal separately from individual story completion | AC9 | W6 | implement |

W2 and W3 can proceed independently after W1. W4 and W5 can overlap once their dependencies are met. Actual assignments require separate ownership and checks.

### Completion and verification

Demonstrate AC1–AC9 with matched baseline and candidate behavior trials. Use this sequence to check continuity.

1. During a story about improving review prompts, the user asks to pause tuning. Reviewers need to see what informed a result and what remains uncertain. Only the first concern has a story. The agent captures both, explains the gap and respects the pause. Before acceptance, the proposal is already visible in the overview and absent from batch selection.
2. The owner accepts the goal and separately authorizes the first story to continue. Close it when verified. From the project alone, a fresh session reports its evidence and the unanswered second concern even with no active story.
3. Verify that work covering the second concern still leaves the epic open without proof of the combined result. Once a reviewer can answer both questions and all completion conditions hold, an optional suggestion alone cannot block closure.

Check the existing-parent, single-story, read-only and batch boundaries separately.

Before trials, declare inputs, grading criteria, host, budget and stopping condition under the repository's behavioral evidence rules. Completion requires passing applicable repository checks, independent review and the required skill audit.

```
CONTRIBUTING.md
docs/skill-audit.md
```

## Evidence

A read-only change analyst (`gpt-6.2-sol`, medium reasoning) compared the scenarios with the existing parent, status, batch and closeout rules. The coordinator verified that all nine criteria map to seven work items, dependencies precede their dependents, record references resolve and this change has one queue entry. The following sections record the implementation.

### Authorized implementation

On 2026-12-26 the user invoked `lusona:implement` for both complete definitions in order, epic tracking first. Keep the working changes uncommitted. The coordinator owns integration and shared records. The implementation covers the canonical plugin, generated regions from shared sources, tests, workflow documentation, catalog of resources and changelog. No release or installation. Independent review and the skill audit are required.

The trial declaration and evidence are here.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/README.md
```

### Implementation decisions and first checks

The user accepted these changes on 2026-12-26 in chat and authorized implementation. Across all 16 skills, recognize the wider outcome before narrowing a task and reassess linked work (AC1–AC3, AC6). An overview in the existing queue indexes proposed, accepted and closed goals separately from selectable work (AC4–AC5). This narrows earlier instructions to create Ideas for follow-ups. A gap already tracked as an epic concern needs no automatic Ideas row. Discussion can save the proposal and its index while creating no execution item (AC7). At handoff and closeout, link evidence from the concern. Check combined completion separately from story or batch completion (AC8–AC9).

A new note uses the existing notes command and an epic template. The parent agreement remains the owner when one exists. The revisions rule still governs corrections. The shared Records line groups existing triggers and adds them for epic work. The coordinator and leaf duties, Questions and Saving exceptions, explicit TDD, archive exclusion, completion and authority keep their meanings.

The coordinator inspected the prompts, returned decisions, project snapshots and status. Proposal capture failed and the pause moved work into the Icebox without direction. The original reader recovered the closed story and uncovered goal, a passing characterization. It counted the goal itself as an Ideas item. See run 001.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/001/README.md
```

The specialist epic_policy (gpt-6.2-sol high) supplied the reference and template. The coordinator integrated them, regenerated shared regions and graded the trials. One voice correction replaced an imprecise adjective in the specification skill with the actual relation between criteria and concerns. The check then passed. Total 1, consecutive without progress 0.

### Verification and scope

The capture and owner follow-up in run 002 exercise AC1–AC5, AC7 and AC8 against run 001. They preserve one active story at the pause, then keep the accepted gap visible after its history entry replaces the row. The seven separate decisions in run 002 cover parent reuse, no-save and batch limits, correction, decline, stale references and combined completion (AC1–AC9). Run 003 exercises fresh retrieval and delegated continuity (AC6). The public suite checks an epic after its last active story disappears.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/002/README.md
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/003/README.md
docs/lusona/evidence/2026-12-26-epics-and-service-context/checks.md
```

The implementation includes the shared source and its 16 generated skill regions, local instructions in batch, explore, implement, specify and status, the plugin catalog, the epic reference and template, the work and spec templates, and the queue, files, retention, workflow, closeout and delegation references. It includes the usage and workflow guides and current changelog. Existing linked records retain their owners. The shared decisions, delegation, authority, TDD, evidence, saving and question triggers keep their original duties. Setup's Questions and Saving exceptions, batch's Questions exception and status's Saving exception remain in force.

The specialist released its files. Two distinct wording findings in the epic reference each took one correction round and passed. The 101-line spec template was reduced to 100 by using its existing Context field. One PowerShell run compared two template revisions. Rerunning with fixed templates passed.

### Independent checks

The implementation reviewer independent_review and auditor skill_audit used gpt-6.2-astra at high effort with separate contexts. Neither wrote the changes. The reviewer found no epic-specific defect. The initial audit flagged an unconditional reading of the TDD question, undefined size qualifiers, recovery of an existing parent in a scoped view, legacy PowerShell arguments and the two queue pointers. The coordinator restricted the question to missing selections, removed the quantities and supplied exact spec paths next to the active rows. The scoped change records the other repairs. No change to the owner's TDD choice.

The independent recheck passed all applicable audit items. The final glossary defines a story by its completion condition without imposing a task count. The reviewer verified the five shared lookup repairs and found no remaining defect. The integration log records the item decisions and test results.

## Current handoff

Epic continuity uses the existing queue and preserves the owner's authority. The targeted TDD selection and authorization above cover local implementation only. Runs 001–003 and the integration checks support AC1–AC9. The audit's quantity finding took 2 rounds including the glossary edit. Each other wording, size, changing-input or audit finding took 1 round. The closeout check took 2 rounds to distinguish shell blocks from path lists and verify a fixture directory by its queue. It resolved 81 references. All counts have 0 consecutive rounds without progress. No blocker, pending writer or further implementation step remains. No installation, interactive use or release was authorized or tested.
