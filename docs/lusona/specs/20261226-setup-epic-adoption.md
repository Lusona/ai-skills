# Spec 20261226-setup-epic-adoption: Adopt epics during setup

Created: 2026-12-26
Updated: 2026-12-26

Kind: feature
Work item: [Historical completion](../history/2026-12-week-04.md#2026-12-26--20261226-setup-epic-adoption)
Context: The user wants existing Lusona projects to recover shared goals from earlier stories without rewriting the backlog.

```
docs/lusona/history/2026-12-week-04.md
docs/lusona/specs/20261112-add-setup-skill.md
docs/lusona/specs/20261226-preserve-epic-intent-across-stories.md
docs/lusona/specs/20261226-monorepo-work-queue.md
```

## Agreement

On 2026-12-26 the user accepted the proposed optional setup enhancement and requested implementation in chat. Detect earlier project work, offer a read-only reconciliation, show proposed groupings and apply only approved changes. Keep service classification separate. Use existing epic, queue and history semantics. The change is to the plugin in this checkout. No migration in a consuming project, installation, commit or release was requested.

### Acceptance criteria

- [x] AC1. Setup recognizes existing work that predates epics and offers a review. First use, ordinary setup, a decline and legacy-only projects retain their existing protections. A request just for epic adoption skips unrelated setup.
- [x] AC2. Before editing, show evidence-based groups with their goals, reasons, success criteria, constraints, concerns and sources. Identify story contributions, closed work, missing evidence, gaps without a story and uncertain groupings. Preview and no-save requests leave all files unchanged.
- [x] AC3. Approval applies only to the selected changes. Link the overview, epic note and applicable story records by stable IDs. Reuse existing parents. Distinguish grouping approval from acceptance of the goal or its requirements. Instruction-file approval, a preference or a request to continue grants no migration authority.
- [x] AC4. A repeat run recovers existing decisions and links without duplicates or rewrites. Offer only outstanding changes. Recheck the reviewed input and reconcile stale or partial changes before proceeding.
- [x] AC5. Retain queue identity, state, order, priority, parking, decisions, TDD, authority, batch membership and completed history. Leave legacy files and unrelated content intact. Create no executable work. Keep monorepo classification optional and independent.
- [x] AC6. Explain adoption, boundaries and verification in the skill and public guides. Package the instructions and verify the result with independent technical review and the repository skill audit.

### Decisions and uncertainty

The original setup exclusions, AC2, AC3, AC8 and A4 limit new project records to the queue and protect existing work. **Revised in part**, user, 2026-12-26, chat. Ordinary setup retains these rules. After a preview, the owner may approve specific epic records, index entries and story links, including a missing queue. The earlier preference and instruction steps (AC4–AC7, D5, A5 and A6) remain part of ordinary setup. Requesting epic adoption alone skips them and authorizes no initialization. AC12 and A8 still protect legacy records and require permission to create the project record directory. Installation and shared defaults are unchanged.

```
docs/lusona/notes/setup-epic-adoption.json
```

### Scope and rule changes

The user approved offering a read-only review and applying selected epic changes through setup in chat on 2026-12-26. The same decision keeps service classification separate. These are the implementing rules for that decision (audit D2 and D4). The first three paths below are Setup, Adoption and Guide. The rest package, test or explain them. Use the 3.4.0 baseline in run 001 to distinguish earlier work in this checkout.

```
plugins/lusona/skills/setup/SKILL.md
plugins/lusona/skills/setup/references/epic-adoption.md
plugins/lusona/references/workflow-guide.md
plugins/lusona/README.md
scripts/test_package.py
CHANGELOG.md
INSTALL.md
README.md
README.de.md
README.es.md
README.ja.md
README.zh-CN.md
docs/usage.md
```

| Source lines | Effect of the owner's decision |
| --- | --- |
| Setup 3, 39–40, 48–50, 57, Guide 24 and 53 | Route optional adoption to setup. Replace the blanket ban on editing existing records only for approved epic changes. Keep legacy protection. The original confirmations and text preservation stay in ordinary steps 1–7. |
| Setup 67–68, 90–95, Adoption 3, 7–8 | Read the adoption instructions only for this request or reply. Preview in chat overrides immediate capture and general saving. Carry forward a specific approval after checking it. Skip unrelated setup for epic-only requests. |
| Setup 97–99, 103, 114 | Offer a read-only review for active, parked or closed stories, including partially indexed projects. Respect a decline. Ordinary setup still creates at most a missing queue among project records. Keep the no-commit and no-follow-on-work limits. |
| Adoption 10–21 | Keep a story or service request scoped. Check agreement titles and history for whole-project reviews even with an empty queue. Include parked work and uncertain matches. Propose only outward links to closed work. Identify the owner and link targets. Reuse existing goals and parent agreements. Ask before creating records in a legacy-only project. |
| Adoption 22–24, 28–33 | Stop with no changes or honor only specific selections. A general continuation or instruction confirmation cannot select an epic. Resolve stale proposals and skip existing writes. Keep goal acceptance separate from recording links. |
| Adoption 34–41 | Write the approved index, notes and live links under existing naming, queue, epic and scoping rules. Add backlinks only for open stories. Never edit history or legacy files. Classify no services by inference. |
| Adoption 42–44, Setup 142, 148–149 | Verify links, scope and unchanged content. Report incomplete work. Resume only missing approved edits. The owner can select a grouping or use status to inspect coverage. |

No change to the epic schema, record helpers, generated regions, shared contracts or execution authority. The package check adds coverage for the reference and its prerequisites. The documentation changes describe the same workflow. The setup agreement and this record retain the earlier rationale and approved exception.

### TDD level

Targeted, user selection through the native question tool on 2026-12-26. Test AC2 preview, AC3 selective approval and AC4 repeat behavior on the pre-edit plugin, then run the same cases against the candidate. Preserve any passing observation as characterization. Verify AC1, AC5 and AC6 independently of the test-first sequence.

## Execution

| ID | Outcome | ACs | Depends on | Suggested skill |
| --- | --- | --- | --- | --- |
| W1 | Existing teams can discover and inspect a grouping without any record edit | AC1, AC2 | None | implement |
| W2 | The owner can safely adopt a subset and resume without duplicating work | AC3, AC4, AC5 | W1 | implement |
| W3 | The packaged skill and public guidance describe verified behavior | AC6 | W1, W2 | implement |

Compare the actual project files at each step. On a conflict retain existing records and report the exact outstanding choice. Only the coordinator owns project records, integration and verification. The change affects persistent data. Completion requires all criteria, matched behavior checks, repository tests, independent review and the skill audit. No separate delivery or human signoff is required.

## Evidence

The coordinator graded the recorded conversations against the actual project files and the declared outcomes. Targeted TDD covered preview, selective approval and repeat runs before implementation. The primary cases used the original 3.4.0 setup in 001 and the first adoption version in 002.

- AC1 and AC2. O failed to offer review before the change. A1 preview and A2 refusal to treat “Continue” as approval were passing characterizations. O, A1 and A2 passed in 002. M1 exposed an offer missing in a partly indexed project with only closed stories. M1 and M2 passed in 003 and 004. The original M2 explicit preview passed too.
- AC3. S rejected authorized scoped changes in 001 and saved just the approved records in 002. A3 preserved partial selection. A grouping alone left the goal Proposed. Checked both packaged shells for story, selected service and other service.
- AC4. In 001 R3 stopped on unrelated instruction changes. In 002 R1–R3 detected the missing link, added it once and reported no remaining edits. A4 kept the A3 result byte for byte. T recognized stale approval and asked for the current target on both versions.
- AC5. A and S retained scope, existing authority, TDD, unrelated stories, active selection, historical evidence and legacy data. M3 in 003 exposed two history edits. Version 004 kept both completion links on the new epic, preserving the original files and the unresolved concern.
- AC6. The packaging assertion failed before the reference was added, then passed on the staged plugin. Independent review and the skill audit covered the changes, their repairs and the test material. The checks record the verification limits and disposition of findings.

```
docs/lusona/evidence/2026-12-26-setup-epic-adoption/README.md
docs/lusona/evidence/2026-12-26-setup-epic-adoption/runs/001/README.md
docs/lusona/evidence/2026-12-26-setup-epic-adoption/runs/002/README.md
docs/lusona/evidence/2026-12-26-setup-epic-adoption/runs/003/README.md
docs/lusona/evidence/2026-12-26-setup-epic-adoption/runs/004/README.md
docs/lusona/evidence/2026-12-26-setup-epic-adoption/checks.md
```

### Assignments and review

All named agents were fresh independent assignments without inherited conversation history. The coordinator handled questions, integration, grading and shared records. Continuations within a trial or review kept the same agent.

- The guide and translation assignment went to adopt_public, gpt-6.2-sol high. It needed coordinated language and link checks across the public guides.
- The project actors used gpt-6.2-sol medium for matching contexts and reasoning settings on bounded owner requests. Baseline agents were adopt_base_o, adopt_base_a, adopt_base_r, adopt_base_s and adopt_base_t. Candidate agents were adopt_candidate_o, adopt_candidate_a, adopt_candidate_r, adopt_candidate_s and adopt_candidate_t. The discovery and history checks used adopt_mixed_before, adopt_mixed_after and adopt_history_after.
- Independent reviewers adopt_technical and adopt_audit used gpt-6.2-astra high for the persistent-record and authorization boundaries and the repository audit. Neither wrote the change. They received the agreement, actual sources, input projects and verification records without author conclusions. The first review identified limited discovery and misleading guidance on interrupted approvals. The audit identified incomplete annotations of the old decision. The coordinator also found the history issue in the M2 response. Both reviewers verified the repairs. No finding remains open.

## Current handoff

Both independent reviewers verified the 004 repair. The remaining verification limits concern real host installation and interaction, Windows, translation review and migration of a real consuming project. These were outside the agreed scope. The user requested the 3.4.0 source change and selected targeted TDD. No authority to commit, install or release was supplied. No active operations remain.

Correction rounds (total, consecutive without progress). The rebuild command, voice check, baseline A3 patch, candidate R1 read retry, closeout path checker and each of the five review findings were 1, 0 per issue. The path checker passed after skipping labeled code examples. In 004 M3 the actor corrected its local heading parser after two unsuccessful attempts, 2, 0. The coordinator and reviewers separately resolved the two history anchors. The test-first failures are reported with their trial results. No product behavior was verified by the fictional projects.

```
docs/lusona/notes/setup-epic-adoption.json
docs/lusona/evidence/2026-12-26-setup-epic-adoption/checks.md
```
