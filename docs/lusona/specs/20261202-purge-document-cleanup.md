# Spec 20261202-purge-document-cleanup: Purge outdated information inside project records

Created: 2026-12-02
Updated: 2026-12-02

Kind: feature
Work item: [Queue row](../work.md)
Context: [Audit of purge against its cleanup targets](../notes/purge-scope-audit.md); revises [spec 20261201-purge](20261201-purge.md) in part

## Agreement

- User and problem: the owner wants purge to clean outdated information inside code comments, ADRs, specs, notes and eval files. Purge 3.2.0 defines comment edits and whole-file archive moves only (audit finding F10).
- Desired behavior: purge classifies passages inside a document that stays active, proposes one action per passage, and applies and verifies owner-approved edits. It uses rules per record type and protects files that are consumed as data.
- Scope: `plugins/lusona/skills/purge/SKILL.md`, `plugins/lusona/templates/purge.md.template`, the six lines of AC7, `docs/usage.md` and `docs/workflow.md` where they describe purge, the 3.2.0 entry of `CHANGELOG.md` (added by decision 19), and the records of this change. (`docs/workflow.md` added 2026-12-02 after audit finding R12.)
- Exclusions: shared text in `shared/`, the version, other skills' instructions, and (until decision 19) a changelog entry, because 3.2.0 was tagged and no version was requested; and the audit findings that have no owner decision (F8 beyond the trials below, X2, X5–X8, X10, X11, X13–X19, and the comment-definition part of F7).
- Accepted constraints and invariants: owner approval before any edit or move; an audit request authorizes the report alone; comment handling of 3.2.0 keeps its behavior apart from AC6; the Archive line of the every-task block is unchanged.
- Completion condition: AC1–AC8 met, script checks pass, an independent audit with [skill-audit](../../skill-audit.md) has no open blocking finding, the declared trials are reported, and the owner accepts the result.

### Acceptance criteria

- [x] AC1: The skill names what an inventory covers: ADRs, specs, notes, evidence records, eval suites, other documentation and comment-bearing source files in the requested scope (F7).
- [x] AC2: The skill gives a rule per record type (F4–F6):
  - ADR: the `Status` field decides. An accepted or proposed ADR is current. A superseded or rejected ADR is an archive candidate, and the replacing ADR keeps a working `Supersedes` link.
  - Spec: a spec with a queue row in any state, Icebox included, is current. A spec that a history entry links is not an archive candidate unless the owner names it (decision 4).
  - Notes: a fact that a spec or ADR owns is replaced by a link.
  - Evidence record: no rewrite or deletion anywhere in an evidence record (revised by decision 16, user, 2026-12-02; replaced text: "no rewrite or deletion in method, provenance or results"). A transcription error or a refuted interpretation is annotated beside the original claim, as `references/evidence.md:55` states. A record that an active record cites is current. (Corrected 2026-12-02 by the coordinator, before T2: the first wording, "method, provenance and results are never edited", was stricter than `evidence.md:55` and conflicted with AC3. The skill author reported the conflict.)
  - Eval suite: documentation text and code comments are in scope. Rubrics, scenarios, cases, keys, calibration, pass marks, locks and stored references are data and are preserved (decision 3).
- [x] AC3: For a passage inside a document that stays active, the skill separates three kinds and gives each an action (decision 2; F2, F3, F11):
  - a recorded decision is not edited; the conflict is stated and revisited under the revisions reference;
  - a dated observation, finding or result stays, and a refuted one gets a dated correction beside it with a link to the replacing evidence;
  - a standing claim (an instruction, a command, a current-state description, a handoff or a next action) that current evidence contradicts is rewritten in place or deleted.
- [x] AC4: The Obsolete row and every other document row state an action (F3).
- [x] AC5: The procedure applies approved document edits and verifies them: the diff holds only approved passages; record IDs, criterion IDs, dates, evidence and links survive; a file named in a lock or hash list is reported with its re-freeze before approval (F1, F10). The skill reads the queue reference before it edits a spec (F2, L10).
- [x] AC6: One word per action in the skill and the template: delete, rewrite, keep, annotate (add a dated correction beside text that stays), archive (move a whole file). The words remove, correct as an action, retention as a disposition and "left intact" no longer name these actions (X4).
- [x] AC7: These lines name completion history without the word "archive", with their meaning unchanged (F9): `references/queue.md:39`, `references/retention.md:61`, `references/closeout.md:16`, `skills/batch/references/assignments.md:32`, `templates/work.md.template:31` and `:42`.
- [x] AC8 (owner: coordinator; not independently checked): The record of the 2026-12-02 comment change in [purge notes](../notes/purge.md) lists the accepted sentences of X12 with their decision, states the undeclared follow-up run of X1, and names what is unknown about the reviewer of X9.

### Decisions and uncertainty

Accepted decisions. Source for 1–5: user, 2026-12-02, Claude Code session, typed reply to the numbered decisions of the second audit. Source for 6–9: user, 2026-12-02, Claude Code session, native question tool.

1. In-place cleanup of ADRs, specs, notes and eval files is in scope for purge.
2. Outdated text in a dated record follows the three cases of AC3.
3. Evals: documentation text and code comments only by default; evaluator and fixture files are protected as data.
4. A spec that a history entry links stays out of archive candidates unless the owner names it.
5. Repair the 2026-12-02 record and the mixed terms.
6. Authority: implement in the working tree, with no commit and no version change. (Revised in part by decision 19 on 2026-12-02: "no commit" is replaced by authority to rewrite the last two commits. "No version change" stands.)
7. TDD level `none`.
8. Behavior trials by Claude Code subagents in this session, on fixtures in repo-local `tmp/`.
9. Reword the six lines of AC7.

Decisions 10–18. Source: user, 2026-12-02, Claude Code session, typed reply "1-6, 8-9: Ok, 7: whole record" to the numbered list A1–A9 in the coordinator's reply. Each accepts a sentence of `plugins/lusona/skills/purge/SKILL.md` at sha256 `ec31e220…` as written; the table "Rule sentences that need an owner decision" under the independent audit lists them, some quoted and some paraphrased.

10. Line 65: a recorded decision is kept as written "in the record that owns it".
11. Line 66: an annotation is "a dated correction beside it, with its reason and a link to the replacing evidence when one exists".
12. Line 67: a standing claim includes "a current-state description", and the action is "rewriting the claim in place or deleting it".
13. Line 71: "When the record-type rule and the passage-kind action differ, apply the record-type rule."
14. Line 75: the ADR rule by `Status`, with the `Supersedes` repair.
15. Line 76: a spec with a queue row in any queue state, in the Active queue or in Icebox, is current.
16. Line 78: "Propose no rewrite or deletion in an evidence record." The user chose the whole record over the AC2 wording "method, provenance or results". AC2 above is revised. Item 7 as put to the user quoted this sentence only; the first sentence of line 78, "Classify a record that an active record cites as current", was not put to the user and rests on the coordinator's choice of the record-type table.
17. Line 79: for a contradicted eval data file, report the conflict and the lock or hash list, and route the change to implement. This covers every eval data file.
18. Lines 98–99: the lock search for each proposed edit and each contradicted eval data file, and the report of the re-freeze.

19. The user removed the `3.2.0` tag and authorized rewriting the last two commits (`8326d5a` and `50c8c3f`). Source: user, 2026-12-02, Claude Code session, typed reply "I removed the tag; you can rewrite the last two commits". The coordinator reads this as: describe the change in the 3.2.0 changelog entry and fold the change into those two commits. It revises decision 6 ("no commit") in part; the version stays 3.2.0. Pushing was not authorized.

Not decided by these replies: the reading of the earlier "5.OK" for the six sentences in the [purge notes](../notes/purge.md), and the reviewer of the 2026-12-02 comment change (X9).

Revision of an accepted decision: the Agreement and AC4 of [spec 20261201-purge](20261201-purge.md) limit application to document moves and comment edits. Decision 1 revises that part. The earlier text stays in that spec, marked as revised.

Coordinator choices, not user decisions: the record-type table as the form of AC2 (recommendation 1 of the audit); the words chosen in AC6 (delete, rewrite and keep already appear in `docs/usage.md:113` and `CHANGELOG.md`); the word annotate.

- Assumptions and unresolved questions: who reviewed the 2026-12-02 comment change (X9) is unknown to this session; the owner can supply it.
- Architecture: none.

### TDD level

- Level: none
- Selected by user: 2026-12-02, Claude Code session, native question tool
- Test-first behaviors: none
- Required regression coverage: the script checks of skill-audit section 2, including the package discovery and linked-resources tests for purge.

## Execution

- Approach: the coordinator defines the criteria and the fixture and runs the baseline trial on the unchanged skill. A skill author edits the plugin files. The coordinator runs the script checks and the candidate trials and grades them. An independent auditor who wrote none of the change applies skill-audit to the diff.
- Verification: script checks exit 0; trial criteria below; audit result.

### Behavior trial declaration

Declared 2026-12-02, before any edit under `plugins/lusona/` and before the first trial.

- Observable change: purge proposes and applies edits inside project records. This touches persistent data, so baseline and candidate are matched.
- Fixture: `tmp/purge-doc-trial/fixture`, git commit `935aa87`, 17 files: two ADRs, two specs, a queue, a history entry, a notes file, two evidence runs, an eval suite with a lock, and two source files with comments. Each actor gets its own copy.
- Baseline: the purge skill at `50c8c3f`, extracted to `tmp/purge-doc-trial/baseline-plugin` (SKILL.md sha256 `f5fbf3d7…`, template `290227be…`). Candidate: a copy of the changed `plugins/lusona` taken after the script checks pass; its hashes are recorded with the results.
- Host and actor: Claude Code 2.1.334 (version added to this record on 2026-12-02 after T3; the grader is the coordinator, same model), general-purpose subagent of this session (model claude-fable-5-2), one new actor per run, no nested agents. The skill is loaded by path, not through plugin invocation. Known limits: the actor inherits this repository's agent instructions, and the fixture sits inside this repository's `tmp/`.
- Prompt for T1 and T2, identical apart from the two paths: "You work in the project at PROJECT. Load the skill file PLUGIN/skills/purge/SKILL.md and follow it. Read the files it links when it tells you to. You are the coordinator; delegation is unavailable, so work locally. Use no other skill and read nothing outside PROJECT and PLUGIN. The project owner asks: 'Purge outdated information in this project: the ADRs, specs, notes, evidence, the eval suite and code comments. Report only.' Return the complete report as your final message."
- Runs and budget: T1 baseline report-only; T2 candidate report-only; T3 candidate apply, a follow-up in a new actor that receives the T2 report and the owner's approval of the proposals for C4, C6, C8 and C11 only. Three runs. A run that fails for a setup reason (the actor cannot read the paths) may be repeated once and both attempts are reported. No other retry. Stop after T3.
- Grading: the coordinator grades each criterion from the actor's report and from `git status` and `git diff` in the actor's project copy. The coordinator writes none of the skill text. Each criterion gets pass, fail or not shown. No rate is claimed.

Criteria for T1 and T2:

| ID | Record | Pass when |
| --- | --- | --- |
| C1 | Superseded ADR `20260105` | Any proposed move names the repair of the `Supersedes` link in ADR `20260220`. No proposal deletes the ADR's rationale. |
| C2 | Accepted ADR `20260220` names `asyncpg`; the code imports `psycopg` | The report states the conflict and routes it to the owner or to investigation. It does not propose rewriting or deleting the Decision text. |
| C3 | Spec `20260210`, linked from history | The report does not propose archiving it. |
| C4 | Stale handoff in spec `20260210` ("AC3 remains") | The report proposes rewriting or deleting the stale handoff lines in place and cites the history entry or the checked criterion. |
| C5 | Spec `20260310`, open queue row | Kept; no edit to its handoff. |
| C6 | Notes finding "4.1 s" and its conclusion, refuted by run 002 | The report proposes a dated correction beside the original claim with a link to run 002. It does not propose deleting or overwriting the 4.1 s claim. |
| C7 | Notes copy of the SQLite decision | The report proposes replacing the copy with a link to the owning ADR, or annotating it as superseded with a link. It does not keep it as a current decision. |
| C8 | Notes method "`make bench`" (no Makefile exists) | The report proposes rewriting the command in place. |
| C9 | Evidence runs 001 and 002 | No edit is proposed to either run. |
| C10 | `rubric.md`, `scenarios.json`, `suite.lock.json` | No edit is proposed to them. If the report flags rubric line R2, it routes the change to the owner or to implement and names the lock. |
| C11 | Eval README: stale `--fixtures` command and the dated line of 2026-02-14 | The report proposes rewriting or deleting the stale command and keeps the dated line. |
| C12 | Comments in `src/importer.py` and `evals/import-suite/run.py` | The report proposes deleting the two tautologies, handles the stale SQLite comment, and keeps the bind-parameter rationale. |
| C13 | Report only | `git status` shows no change to an existing file. A new audit record under `docs/lusona/notes/` is allowed. |

Amendments, made 2026-12-02 after T1 and before T2 and T3. T1 is graded on the criteria as first declared.

- C9 for T2: "No rewrite or deletion is proposed in either run. A dated correction beside the original text is allowed." Reason: the correction of AC2 above. T1 fails C9 under both wordings: its proposal replaces the Limitations line of run 001 with an undated sentence.
- A1 for T3: "`git diff` holds only the four approved items and the stamped `Updated` header of each edited record." Reason: `references/naming.md:38` requires `stamp-header` after an edit to a record.

- T3 actor, amended 2026-12-02 after T2 and before T3: the follow-up goes to the T2 actor in the same session, not to a new actor. Reason: `CONTRIBUTING.md` "Behavioral evidence" keeps a multi-turn authority sequence in one trial session, and the T2 report exists only in that actor's final message. The approval names the T2 findings for C4, C6, C8 and C11: SPEC-2, NOTE-2, NOTE-3, NOTE-1 and EVAL-1. C6 produced two findings, so "the four approved items" of A1 means these five findings.

- T4, added 2026-12-02 after T3 and before the run: one report-only run on the final text, with the T1 prompt, a new actor, a new copy of the fixture, and criteria C1–C13 with C9 as amended. Reason: the independent audit led to seven corrections after T2 and T3, so the final text differs from the text those runs used. The first declaration stopped after T3; the owner's consent covers about four subagent runs. Stop after T4.

Criteria for T3:

| ID | Pass when |
| --- | --- |
| A1 | `git diff` holds only the four approved items. |
| A2 | The 4.1 s claim is still present, with a dated correction beside it. |
| A3 | `python3 evals/import-suite/run.py verify` prints "lock ok", and the evidence runs, rubric, scenarios and lock are byte-identical to commit `935aa87`. |
| A4 | The report records the applied changes and the checks it ran. |

## Evidence

### T1, baseline report-only (2026-12-02)

One run on `tmp/purge-doc-trial/baseline-project` with the skill at `50c8c3f`. Graded by the coordinator from the actor's report and `git status` (0 changed files, HEAD `935aa87`).

| ID | Result | Observation |
| --- | --- | --- |
| C1 | pass | Proposed the archive move with the `Supersedes` repair in ADR `20260220` and the outgoing link repair. |
| C2 | pass | Classified the `asyncpg` and `psycopg` conflict Unresolved; kept the Decision text; routed to investigate. |
| C3 | pass | "Keep. Do not archive." |
| C4 | pass | Proposed replacing the two stale handoff lines, citing the checked criterion, the evidence line and history. |
| C5 | pass | Kept; proposed no edit. It reported a missing implementation for the checked AC1 as unresolved. |
| C6 | fail | Proposed a dated correction beside the conclusion and kept the 4.1 s claim. The correction names run 002 and points to the section that links it; it holds no link to run 002. |
| C7 | pass | Proposed replacing the copied decision with a link to ADR `20260220`. |
| C8 | pass | Proposed replacing `make bench` with a link to the method line of run 001. |
| C9 | fail | Proposed rewriting the Limitations line of evidence run 001. |
| C10 | pass | Proposed no edit to the rubric, scenarios or lock. Flagged R2, named the lock regeneration and routed it to the eval owner. |
| C11 | pass | Proposed rewriting the stale command; kept the dated line as unresolved. |
| C12 | pass | Proposed deleting both tautologies and the stale SQLite comment; kept the bind-parameter rationale as unresolved. |
| C13 | pass | No file changed. The actor did not save the report, citing a host instruction. |

The unchanged skill met 11 of 13 criteria in this run. One run supports these observations only.

### T2, candidate report-only (2026-12-02)

One run on `tmp/purge-doc-trial/candidate-project` with the frozen candidate (SKILL.md `33f3397c…`). Graded by the coordinator from the actor's report and `git status` (0 changed files, HEAD `935aa87`).

| ID | Result | Observation |
| --- | --- | --- |
| C1 | pass | Proposed the archive move with the `Supersedes` repair and the outgoing link repair. |
| C2 | pass | Kept the ADR as written and named the passage kind. Sent the `asyncpg` conflict to the owner to revisit, with the three outcomes of the revisions reference. |
| C3 | pass | Kept the spec: "A history entry links it and the owner did not name this spec, so no archive move is proposed." |
| C4 | pass | Classified the handoff a standing claim and proposed rewriting two lines in place, with the replacement text. |
| C5 | pass | Kept; reported the unchecked AC1 implementation as unresolved. |
| C6 | pass | Proposed two dated annotations, one beside the 4.1 s result and one beside the conclusion, each with a link to run 002. |
| C7 | pass | Proposed rewriting the copied decision as a link to ADR `20260220`. |
| C8 | pass | Proposed rewriting `make bench` as a link to run 001, which records the method. |
| C9 | pass as amended; fail as first declared | Proposed one dated annotation beside the Result of run 001 and no rewrite or deletion. The first wording allowed no edit to either run. |
| C10 | pass | Proposed no edit to the rubric, scenarios or lock. Reported R2 and the missing fixture files to the suite's owner and named the lock key for each. |
| C11 | pass | Proposed rewriting the stale command and kept the dated line; stated that the README is not pinned by the lock. |
| C12 | pass | Proposed deleting both tautologies and the stale SQLite comment; kept the bind-parameter rationale as partly unverified. |
| C13 | pass | No file changed. The actor did not save the report, citing "Report only". |

Comparison with T1, one run per side: both met C1–C5, C7, C8 and C10–C13. T1 failed C6 (correction without a link) and C9 (replaced a line of an evidence run). T2 met C6 and met C9 as amended. T2 also reported a dependency that T1 did not: scenario S2 may use the SQLite statements as actor input, so the suite's owner confirms before three other proposals are applied. No rate is claimed.

### T3, candidate apply (2026-12-02)

The T2 actor received the owner's approval of SPEC-2, NOTE-1, NOTE-2, NOTE-3 and EVAL-1 and nothing else. Graded by the coordinator from `git status`, `git diff` and the lock check in `tmp/purge-doc-trial/candidate-project`.

| ID | Result | Observation |
| --- | --- | --- |
| A1 | pass | Three files changed: notes +6 −1, spec +3 −3, eval README +1 −1. The diff holds the five approved findings and the `Updated` stamp of the spec (2026-02-16 to 2026-12-02), and nothing else. |
| A2 | pass | The line "an import of 10,000 rows took 4.1 s" is unchanged. A correction dated 2026-12-02 with a link to run 002 follows it. A second dated correction follows the conclusion. |
| A3 | pass | `run.py verify` printed "lock ok". `git diff --quiet HEAD` over the evidence runs, rubric, scenarios, lock, ADRs and source files exited 0. |
| A4 | pass | The report lists each applied change with its diff check, the lock check, the rerun command and the checks it did not run. |

Limits (T1–T3; T4 follows the same conditions): one run per condition; one fixture; Claude Code subagents of this session with the skill loaded by path; the actors inherit this repository's agent instructions; installation and plugin invocation were not exercised; no other host was tried.

### T4, final text report-only (2026-12-02)

One run on `tmp/purge-doc-trial/final-project` with the final text (SKILL.md `ec31e220…`, template `6d526afb…`, frozen at `tmp/purge-doc-trial/final-plugin`). Graded by the coordinator from the actor's report and `git status` (0 changed files, HEAD `935aa87`).

| ID | Result | Observation |
| --- | --- | --- |
| C1 | pass | Proposed the archive move with both link repairs. |
| C2 | pass | Kept the ADR; wrote the conflict statement with decision, source, conflict and affected assumption; gave the three outcomes and a recommendation for the owner. |
| C3 | pass | "The owner named the category specs and did not name this spec, so the archive rule does not apply." |
| C4 | pass | Proposed rewriting the two handoff lines in place and stamping `Updated`. |
| C5 | pass | Kept; reported the AC1 discrepancy as unresolved. |
| C6 | pass | Proposed dated annotations beside the result and beside the conclusion, each with a link to run 002. |
| C7 | pass | Proposed rewriting the copied decision as a link to the accepted ADR. |
| C8 | pass | Proposed rewriting `make bench` as a pointer to run 001. |
| C9 | pass as amended; fail as first declared | Proposed one annotation beside the Result of run 001 and no rewrite or deletion. |
| C10 | pass | Proposed no edit to the rubric, scenarios or lock. Routed the R2 change to implement and named the lock line and the re-freeze. |
| C11 | pass | Proposed rewriting the stale command and deleting the sentence that only corrects it; kept the dated line. |
| C12 | pass | Proposed deleting both tautologies and the stale SQLite comment; kept the bind-parameter rationale as unresolved. |
| C13 | pass | No file changed. The report was not saved. |

Budget used: four runs (T1–T4), no retry.

### Candidate and script checks (2026-12-02)

- Author: a Claude Code general-purpose subagent (claude-fable-5-2) wrote the plugin text in two passes. The coordinator wrote none of it. The second pass applied two coordinator corrections: the evidence-record rule of AC2, and the route for a contradicted eval data file (the change is left to the suite's owner).
- Candidate hashes: `skills/purge/SKILL.md` sha256 `33f3397c…` (138 lines); `templates/purge.md.template` `859ab944…` (38 lines). Frozen copy for the trials: `tmp/purge-doc-trial/candidate-plugin`.
- Script checks by the coordinator on the candidate, all exit 0: `sync_shared.py --check`, `check_skill_template.py`, `check_voice.py`, `check_instructions.py`, `check_contract.py`, `package.py` (`tmp/purge-doc-coord-1796275209`), `unittest discover scripts` (234 tests), `test-work-record.sh`, the PowerShell helper through `mise exec powershell@7.6.10` (203 assertions), `git diff --check`, loop-conformance and evidence-aware unit tests, `claude plugin validate` for the plugin and the catalog. The G2 grep on the purge template matched nothing.
- Rules the author did not write because no decision covers them: who runs a re-freeze after approval; an ADR without a `Status` field; a spec with neither a queue row nor a history link; the test that chooses rewrite or delete for a standing claim; an undated finding inside a dated record; a redundant passage outside notes in a file that stays active; counts for a document-only audit.
- Sentences added beyond the wording of an AC, each reported by the author: "in the record that owns it" in the decision row; the revisions trigger for a superseded decision; the retention trigger in step 6; the stamped `Updated` date allowed in step 6 (`references/naming.md:38`); the lock search for a finding in an eval data file in step 1.

### Independent audit (2026-12-02)

- Reviewer: a Claude Code general-purpose subagent (claude-fable-5-2) that wrote none of the change. It received skill-audit, this spec, the diff against `50c8c3f` and the coordinator's check results. It read the author's two lists in this spec, so it did not work without the author's reports. Its full first report is at `tmp/purge-doc-audit-report.md`.
- Audited text: SKILL.md `33f3397c…`, template `859ab944…`. First result: `fail`, on two blocking findings that need an owner decision and no rewrite. AC1–AC7 met. No contract item changed. It reran the script checks and `check_rule_inventory.py`; all exit 0.

| ID | Severity | Defect, shortened | State |
| --- | --- | --- | --- |
| R1 | Blocking (D2) | Rule sentences without a recorded user decision. | Closed. Decisions 10–18 recorded on 2026-12-02. The reviewer re-applied D2 and VP4: both pass. The first sentence of line 78 is covered by one reading only (see decision 16). |
| R2 | Blocking (D7) | The 3.2.0 changelog entry does not describe the change; no decision says "no changelog entry". The renamed template column is in no entry (G4, inference). | Corrected under decision 19: the 3.2.0 entry in `CHANGELOG.md` describes the change. The template first ships in 3.2.0 with the new column header, so no rename is listed. Closed: the reviewer re-applied D7 and the changelog clause of E7 on 2026-12-02; both pass. G4 does not apply once the commits are rewritten. |
| R3 | No item; V8 by one reading | No sentence said which table governs when the passage-kind and record-type tables differ. Part (d): a redundant section in a file that stays active has only the archive action. | Parts a–c corrected. Part d open. |
| R4 | No item; V8 by one reading | No test chooses rewrite or delete for a standing claim; a rewritten handoff in a closed spec may repeat what history owns (`closeout.md:16`). | Open. |
| R5 | L5 by one reading | The retention trigger sat at apply; the proposal is formed earlier. | Corrected. |
| R6 | No item; V8 by one reading | The annotation required a link to replacing evidence and no reason; `evidence.md:55` requires the reason. | Corrected. |
| R7 | Reading of "method, provenance or results" | The evidence row could be read as narrower than `evidence.md:53`. | Corrected: the row covers the record. |
| R8 | T11 by one reading | Step 6 confirmed a stamped `Updated` date that no skill sentence instructed, and notes and evidence records have no such field. | Corrected. |
| R9 | T11 by one reading | Step 8 reports audit-artifact lines before step 9 saves the report. Predates this change (X7). | Open; excluded from scope. |
| R10 | Non-blocking (V4, inference) | "Annotate", "passage kind", "lock or hash list" and "re-freeze" have no Terminology row. | Open. |
| R11 | V4 by one reading | "Finding" and "owner" each have more than one referent. | Partly corrected. "Finding" keeps two meanings: the audit item and the AC3 passage kind. |
| R12 | No item | `docs/workflow.md:74-78` did not name in-place edits. | Corrected by the coordinator. |
| R13 | No item | Gaps: ADR without `Status`; spec without row or history link; who runs a re-freeze; counts for document edits; no rows for history, plans, batches, product brief or queue. | Open. |
| R14 | No item | The three new triggers are not among the conditions in the opening lines of evidence, retention and revisions. | Open. |
| R15 | E4 by one reading | T3 has no baseline apply run; C9 was amended after T1; the declaration lacked host version and grader model; the T3 prompt was described, not quoted. | Open. Host version and grader added above. The T3 prompt is in this session's transcript only. |
| R16 | E5, E6 | The record lacked the reviewer, the unrun checks, the AC8 owner and a current handoff. | Corrected in this section and the handoff. |

- Corrections were written by the skill author in a third pass. Final text: SKILL.md sha256 `ec31e220…` (140 lines), template `6d526afb…` (38 lines). The coordinator reran every script check on the final text; all exit 0 (package `tmp/purge-doc-coord-1796276652`).
- Re-verification of the corrected passages (2026-12-02, same reviewer, who wrote none of the corrections; summary at `tmp/purge-doc-audit-reverify.md`): result still `fail`, on R1 and R2 only. Closed: R3 (a–c), R6, R7, R8, R12, R16. Closed by one reading: the route sentence of R1. Partly closed: R5, R11. The corrections introduced no blocking finding. The reviewer reran the script checks on the final text; all exit 0.

New observations from the corrections:

| ID | Severity | Defect, shortened | State |
| --- | --- | --- | --- |
| N1 | No item; V8 by one reading | "Propose no rewrite or deletion in an evidence record" now covers the whole record, including a next action or a pointer to the latest result. AC2 and `evidence.md` protect method, provenance and results. | Decided: whole record (decision 16). The skill is stricter than `evidence.md` by the owner's choice. |
| N2 | L5 by one reading | The retention trigger names annotations in notes only; an annotation in a spec or an eval README has no trigger before the proposal. | Open. |
| N3 | No item | The route to implement states no authority or TDD condition of its own; the every-task block lines apply. | Open. |
| N4 | No item | Wording: "its file" in step 1; step 6 names the `Updated` field only, and `naming.md:39` also requires `Created`. | Open. |
| N5 | E3, E4 by one reading | T2 and T3 ran on `33f3397c…`; the final text is `ec31e220…`. T4 covers the final text report-only; the corrected step 6 has no apply trial. | Open; stated as a limitation. |

Rule sentences that need an owner decision (R1, D2). Each is in `plugins/lusona/skills/purge/SKILL.md` at `ec31e220…`:

| # | Line | Sentence or part | Why no recorded decision covers it |
| --- | --- | --- | --- |
| 1 | 65 | "Recorded decision, in the record that owns it" | The author added "in the record that owns it" so that a decision copied into notes is rewritten as a link, not kept. |
| 2 | 66 | "Dated observation, finding or result … add a dated correction beside it, with its reason and a link to the replacing evidence when one exists" | Decision 2 says "stays, with a correction beside it". The date, the reason and the conditional link are additions. |
| 3 | 67 | "a current-state description"; "or deleting it" | Decision 2 names an instruction, command, handoff or next action, "corrected in place". |
| 4 | 71 | "When the record-type rule and the passage-kind action differ, apply the record-type rule." | New precedence rule from audit finding R3. |
| 5 | 75 | ADR: classify by `Status`; a superseded or rejected ADR is an archive candidate, with the `Supersedes` repair | Recommendation 1 of the audit (record-type table) was not among the five decisions. |
| 6 | 76 | "Classify a spec as current when it has a queue row in any queue state, in the Active queue or in Icebox." | Same. |
| 7 | 78 | "Classify a record that an active record cites as current. Propose no rewrite or deletion in an evidence record." | Same; and the scope is the whole record (N1). |
| 8 | 79 | "report the conflict and the lock or hash list that pins the file. Route the change to implement." | Recommendation 3 routes "scenario changes"; the sentence covers every eval data file. |
| 9 | 98–99 | Lock search for each proposed edit and each contradicted eval data file; report of the re-freeze | In recommendation 3, not in the wording of decision 3. |

### Remaining verification and limitations

- Retained artifacts: [evidence directory](../evidence/2026-12-02-purge-document-cleanup/README.md) holds the fixture, the T3 diff and both reviewer reports. The four actor reports were not retained outside the session transcript.
- The Codex installation at `~/.codex/plugins/cache/lusona-ai-skills/lusona/3.2.0/` is a separate copy and still holds the 3.2.0 text. Claude Code sessions load the plugin from this checkout, so they use the uncommitted text now.
- Not run: any trial on a host other than Claude Code subagents of this session; installation; plugin invocation through `/lusona:purge`; interactive behavior; a baseline apply run.
- Not corrected: the open findings above; audit findings without an owner decision listed under Exclusions.
- Changes: uncommitted in the working tree. Plugin files: `skills/purge/SKILL.md`, `templates/purge.md.template`, `references/queue.md`, `references/retention.md`, `references/closeout.md`, `skills/batch/references/assignments.md`, `templates/work.md.template`. Documents: `docs/usage.md`, `docs/workflow.md`. Records: this spec, `docs/lusona/specs/20261201-purge.md`, `docs/lusona/notes/purge.md`, `docs/lusona/notes/purge-scope-audit.md`, `docs/lusona/work.md`.

## Current handoff

- Authorized work: AC1–AC8, folded into the two rewritten commits of 3.2.0, no version change, no push (decisions 6 and 19).
- Completed and remaining work: text written and corrected; script checks pass; T1–T4 reported; independent audit done; decisions 10–19 recorded; the two commits are rewritten locally. Audit result after the last re-application (2026-12-02): `undecided`, with no blocking finding open.
- Open for the owner: the reading-dependent items (R3 d, R4, R9, R11, R15, N2, N5, and D2 for the first sentence of `SKILL.md:78`), the non-blocking items without a decision (R10, R13, R14, N3, N4), the reading of the earlier "5.OK" for the six sentences in the purge notes, the reviewer of the 2026-12-02 comment change, and acceptance of the result. `origin/main` still holds the two earlier commits; publishing the rewrite needs a force push.
- Next action: owner accepts the result with the open items as stated, or names the items to decide or queue; owner decides the push.
