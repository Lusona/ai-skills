# Audit of purge against its cleanup targets

Reviewed on 2026-12-02 at `50c8c3f` (plugin 3.2.0). Base for the addition: `567ce14`.
Auditor: Claude Code (claude-opus-5-5). The auditor wrote none of the skill.

Scope: `plugins/lusona/skills/purge/SKILL.md`, `plugins/lusona/templates/purge.md.template`, the
references the skill links, and the shared Archive line. The owner stated the intended targets:
outdated information in code comments, ADRs, specs, notes and eval files. "Eval files" is read
as this repository's `evals/` suites and their equivalents in a consuming project. Evidence
records in `docs/lusona/evidence/` are covered under F6.

Second audit on 2026-12-02 at `50c8c3f`, same scope and same reading of the request. Auditor:
Claude Code (claude-fable-5-2), who wrote none of the skill and none of the first audit. The
second auditor added the `Second audit` column of the findings table and every section from
"Second audit" down. All other text is the first auditor's and is unchanged. The second
result is under "Second result" and replaces the Result section below for the reader.

The [earlier independent audit](purge-review.md) applied [skill-audit](../../skill-audit.md)
and passed. This audit reruns the script checks and tests fitness for the five targets.

## Script checks

All exit 0: `sync_shared.py --check`, `check_skill_template.py`, `check_voice.py`,
`check_instructions.py`, `check_contract.py`, `git diff --check`, the G2 grep on the purge
template, `unittest discover scripts` (234 tests), loop-conformance unittest (163 tests),
`test-work-record.sh`, the PowerShell helper through `mise exec` (203 assertions),
`package.py` (built `tmp/purge-audit-1796271259/lusona-3.2.0.zip`), and `claude plugin validate`
for the plugin and the catalog. No agent trial was run for this audit.

## Findings

| ID | Severity | Location | Defect | Violates | Second audit |
| --- | --- | --- | --- | --- | --- |
| F1 | Non-blocking | `skills/purge/SKILL.md:35,67,75`; `evals/loop-conformance/README.md:24` | Evals have no treatment. `suite.lock.json` pins the sha256 of `rubric.md` and `scenarios.json`, and `freeze` refuses a mismatch. Stored references in `reference/<host>.json` compare against a fixed suite. The protection for "comments consumed as data" covers comments, not hashed files. The reference search in step 1 runs only for moves. An in-place correction of a rubric therefore passes every check purge runs, and the next `freeze` refuses. No unit test compares the real files with the lock (read from `test_run.py`; not tried). Eval scenarios are test assets, and "leave executable behavior to their owners" leaves their cleanup undefined. | No item | Verified by test, corrected in four details and extended to code comments. See S1. |
| F2 | Non-blocking | `skills/purge/SKILL.md:35,63`; `templates/purge.md.template:23` | The "correct" action has no rule for dated records. `references/revisions.md:39` forbids deleting superseded text or rationale. `references/retention.md:83` corrects a refuted finding beside the original claim. Purge does not link either rule. A purge of outdated statements inside an ADR, spec evidence section or notes finding can overwrite text that those rules keep. | No item | Corrected. The skill links both references (`SKILL.md:13`, `:27`, `:82`). The defect is a missing trigger for correcting a dated record. Severity depends on a reading of P4 and L10. See S2. |
| F3 | Non-blocking | `skills/purge/SKILL.md:55,58,79` | The Obsolete row names evidence but no action. Archive moves whole files. An obsolete section inside a file that stays active has no defined outcome other than removal, which conflicts with "preserve historical evidence and rationale". Example: dated host statements in `evals/evidence-aware/README.md:11-12` sit in an active instruction file. | No item | Verified. Second example: `evals/evidence-aware/README.md:91`. See S3. |
| F4 | Non-blocking | `skills/purge/SKILL.md:35,112-113` | ADRs are not classified by `Status`. An accepted ADR that appears outdated needs revisiting with the user under `revisions.md`; the next actions route only an unresolved design choice to architect. The skill does not state that a superseded or rejected ADR is an archive candidate, or that the replacing ADR's `Supersedes` link must remain. | No item | Verified against the one ADR in this repository (`Status: accepted`). See S3. |
| F5 | Non-blocking | `skills/purge/SKILL.md:75-76`; `skills/status/SKILL.md:21,66` | Specs have no rule that an open queue row (any state, Icebox included) makes the spec current. When a Done spec is archived, its history link becomes a historical citation into the archive. Status follows history links and skips links into the archive, so completion evidence for that item is unreachable by default. | No item | Verified. Adds `references/closeout.md:24`. See S4. |
| F6 | Non-blocking | `skills/purge/SKILL.md:54`; `references/retention.md:84`; `references/evidence.md` | Notes and evidence lack type rules. Retention already defines one redundancy case: when a spec or ADR owns a fact, replace it in notes with a link. The Redundant row does not use it. Evidence records linked as exact runs are current while any active record cites them; the skill does not say so. | No item | Notes half verified. Evidence half corrected: step 1 already covers moves. See S5. |
| F7 | Non-blocking | `skills/purge/SKILL.md:3,45` | "Documentation" is undefined. The description and inventory step name neither ADRs, specs, notes, evals nor evidence, so two actors can inventory different file sets for the same request. | No item | Verified and extended: "comment" and "marker" are also undefined. See S6. |
| F8 | Non-blocking | `docs/lusona/specs/20261201-purge.md:35,44`; `docs/lusona/notes/purge.md:55-67` | Trials covered one obsolete plan file and code comments in two fixtures. No trial exercised an ADR, a spec, a notes file or an eval suite. | E4 scope, no item | Verified. E4 passes; the gap has no item. |
| F9 | Non-blocking | `references/queue.md:39`; `references/retention.md:61`; `references/closeout.md:16`; `skills/batch/references/assignments.md:32`; `templates/work.md.template:31,42` | These lines use "archive" for completion history. The Terminology table now defines Archive as `docs/lusona/archive/`, and every skill excludes that path. "Do not restore archived completed items" can now be read as the new directory. R2 of the earlier audit corrected three other files. V4 checks only the addition, so these older lines fall outside its pass condition. | No item (V4 sense) | All six lines verified. Severity depends on a reading of V4: finding R2 of the earlier audit graded the same class blocking. See S7. |

## Result

`undecided`. No blocking finding is open. Nine non-blocking findings have no correction and no
recorded user decision (step 8, condition 2).

## Proposed changes, each needing the owner's decision

1. Add a record-type table to classification practices: ADR by `Status`, spec by queue row and
   history link, notes by owning record, evidence by citing record, eval suite by lock and
   reference files. Name the inventory set in the Establish step and the description (F4–F7).
2. Choose one rule for outdated text in a dated record: annotate beside the original with date
   and replacement link, or rewrite in place. The first agrees with `revisions.md` and
   `retention.md`; the second needs a recorded exception (F2, F3).
3. For evals, choose the scope: documentation text only, or cases and rubrics too. When cases
   are in scope, require a re-freeze of the lock and a new reference as part of the approved
   change, and route scenario changes to implement (F1).
4. Allow the owner to read an archived spec when status checks completion of that item, or keep
   Done specs out of archive candidates (F5).
5. Replace "archive" in the completion-history sense with "history" at the F9 lines.
6. Run one candidate trial per new record type before accepting proposals 1–3 (F8).

## Second audit

Method: reran the script checks, read every cited line, tested F1 on a copy of the suite, and
walked one real record of each target type through the skill text, read-only. The second
auditor worked locally except for the item verdicts in S9, which an independent leaf produced
from the skill and [skill-audit](../../skill-audit.md) without this note.

### Script checks, rerun

All exit 0: `sync_shared.py --check`, `check_skill_template.py`, `check_voice.py`,
`check_instructions.py`, `check_contract.py`, `git diff --check`, the G2 grep on the purge
template (no match), `unittest discover scripts` (234 tests), loop-conformance unittest (163
tests), evidence-aware unittest (8 tests, not listed by the first audit), `test-work-record.sh`,
the PowerShell helper through `mise exec powershell@7.6.10` (203 assertions), `package.py`
(built `tmp/purge-audit-2-1796272490/lusona-3.2.0.zip`), and `claude plugin validate` for the
plugin and the catalog.

Not run: an agent trial of purge on any host. A trial needs the owner's consent, and a Codex
trial writes trust entries to `~/.codex/config.toml`. Installation and interactive behavior
were not tested.

### S1. Evals and hashed files (F1)

- The loop-conformance lock pins four files: `judge-calibration.json`, `pass-marks.json`,
  `rubric.md` and `scenarios.json`. The evidence-aware lock pins `rubric.md` and
  `scenarios.json`. Both locks match the current files.
- Test: in a copy at `tmp/purge-audit-2-evalcopy/loop-conformance`, two lines were appended to
  `rubric.md`. `python3 -m unittest` gave the same result with and without the edit: 163 tests,
  1 failure in `test_outputs_inside_the_repository_must_be_git_ignored`, caused by the copy
  sitting in ignored `tmp/`. `run.py freeze` on the edited copy refused: "rubric.md does not
  match suite.lock.json". No unit test compares the real files with the lock.
- Extension to code comments: `evals/loop-conformance/run.py:24` lists `run.py`, `checks.py` and
  `compare.py` as hashed code. `run.py:899` refuses capture on a frozen condition after any
  byte of them changes. `compare.py:55-58` adds a warning when code hashes differ from the
  reference. A comment-only edit in these files passes purge step 6, which inspects directives,
  program behavior and unrelated text.
- The stored references are already not comparable with the current suite
  (`evals/loop-conformance/README.md:144-148`; the `rubric.md` hash in `reference/claude.json`
  is `121b6b3c…`, the current file is `981beb98…`). A rubric edit adds no new cost on that
  path in this repository today.
- `evals/regression-requirements/cases.md` and `review-key.md` have no lock. Their README
  (`:5-8`) states that every date, host and result in them is fictional fixture data. The
  protection at `SKILL.md:67` names comments consumed as data. It does not name documents
  consumed as data.

### S2. Corrections in dated records (F2)

The skill links revisions at `SKILL.md:13` and retention at `:27` and `:82`. Neither trigger
fires when purge corrects or removes text inside an existing record:

- `revisions.md:3` fires on new input that contradicts an accepted decision.
- `SKILL.md:82` fires before saving the report.
- `evidence.md:54` (do not overwrite an earlier result) and `evidence.md:77` (do not replace
  method, provenance and results with a conclusion) are not linked by purge.
- `SKILL.md:79` reads queue before repairing a spec or queue reference. `queue.md:3` names
  "updating a spec" as its trigger. An approved correction inside a spec is applied at step 4
  without that trigger.

Severity depends on two readings. P4 passes when "text about a superseded decision links
revisions, or is absent"; the Obsolete row (`SKILL.md:55`, "Identify the replacement decision")
links nothing. L10 requires the queue link for "updating a spec" in the skill's steps; finding
R3 of the earlier audit graded the reference-repair case blocking. Neither item carries the
inference mark. If either reading applies, F2 is blocking.

### S3. Obsolete text inside an active file (F3, F4)

- `evals/evidence-aware/README.md:91` states "Next action: coordinator freezes baseline".
  `docs/lusona/history/2026-10-week-04.md:39` records the item as completed. The line is an
  obsolete section in an active file. The skill gives it the Obsolete row and no action.
- The one ADR, `docs/lusona/adr/20261111-skill-file-layout-and-shared-sources.md`, has
  `Status: accepted`. The skill reads no `Status` field. For an outdated sentence in it the
  rows give "Obsolete" with no action, and the only stated move is the whole file.

### S4. Done specs and history links (F5)

`docs/lusona/history/2026-12-week-01.md:39` links `../specs/20261201-purge.md`. Archiving that
spec changes the target of a history link. `closeout.md:24` says "Keep existing history records
and link targets intact". Purge does not link closeout. After the move, status skips the link
under the Archive line (`skills/status/SKILL.md:21`).

### S5. Notes and evidence (F6)

The notes half holds: `retention.md:84` replaces a fact in notes with a link, and the Redundant
row (`SKILL.md:54`) proposes archiving only. The evidence half is covered for moves: step 1
(`SKILL.md:75`) makes a cited evidence record a current dependency. Example:
`docs/lusona/work.md` Ideas rows cite
`evidence/2026-11-09-loop-conformance-pilot/runs/003/README.md`. The open gap is an in-place
edit to an evidence run, which S2 covers.

### S6. Undefined terms (F7)

"Comment" is undefined as well as "documentation". The comment table (`SKILL.md:60-65`) has no
row for commented-out code or for a `TODO` marker. "Marker" (`SKILL.md:46`) has no definition.
A Python docstring (`evals/loop-conformance/run.py:2-4`) is part of the syntax tree, so a
docstring edit changes `__doc__`. A Markdown HTML comment can hold instructions
(`plugins/lusona/templates/history.md.template:13`). The skill does not say whether either is
a comment.

### S7. "Archive" in the completion-history sense (F9)

All six lines exist as cited. Finding R2 of the [earlier audit](purge-review.md) graded
the same defect at three other lines blocking under V4. The first audit grades these six
non-blocking because V4 tests the addition only. The term row at
`references/workflow-guide.md:78` is part of the addition. The owner decides the reading.

### S8. New findings

| ID | Severity | Location | Defect | Violates |
| --- | --- | --- | --- | --- |
| F10 | Non-blocking | `docs/lusona/specs/20261201-purge.md:12,17`; `CHANGELOG.md:10-12`; `docs/usage.md:66`; `skills/purge/SKILL.md:3,35,51-58,78-81`; `templates/purge.md.template:23` | The accepted agreement covers two operations: moving whole documents to the archive and editing comment blocks. The owner's stated target is outdated information inside ADRs, specs, notes and eval files. The skill names in-place document edits in three places ("edits", "correct, remove"). No document row yields a correct or remove action. No step applies or verifies one: step 5 covers moves, step 6 covers comment edits and moved paths, and steps 3 and 7 count comment blocks only. The operation the stated intent depends on most is the one the skill defines least. | No item |
| F11 | Non-blocking | `skills/purge/SKILL.md:37,55,63` | No test separates a dated observation from a standing claim. The Stale claim row exists for comments only. In `evals/evidence-aware/README.md`, `:11-12` ("Claude 2.1.310 was available but unauthenticated at setup") is an observation that was true on its date, and `:30` (`--model gpt-6.1-sol` in a run command) is an instruction a reader will execute now. The skill gives both the same rows. "Age only identifies candidates" (`:37`) does not say which of the two is outdated information. | No item |
| F12 | Blocking by one reading, through X1 and X12 | `docs/lusona/notes/purge.md:57-69`; `docs/lusona/notes/purge-review.md` | The earlier audit covers the text of 2026-12-01 (`tmp/lusona-3.2.0-verified`, skill sha256 `5f37c6c9…`). The passages added on 2026-12-02 (`SKILL.md:46,67,69,77,81`; template `:9-17,25`) have no recorded item verdicts. `purge.md:69` reports an independent review without naming the reviewer or its model. `AGENTS.md` requires an audit with skill-audit before a changed skill is accepted. | See S9 |

### S9. Item verdicts for the 2026-12-02 passages

An independent leaf (Claude Code general-purpose subagent, same model as the second auditor)
applied the changed-text and changed-template item sets. It received the skill, the template,
skill-audit and the two owning records. It did not receive this note. Its findings carry the
prefix X; X3 was not used. The second auditor reread `docs/lusona/notes/purge.md:55-69` for
X1 and X12 and regraded both from the leaf's "blocking" to "blocking by one reading"; the
reasons are in their rows. X4 and X11 agree with lines the second auditor read earlier in this
audit. The other X findings were not rechecked.

Base for these passages: `tmp/lusona-3.2.0-verified` (skill sha256 `5f37c6c9…`, equal to the
baseline hash at `docs/lusona/notes/purge.md:61`). Commit `8326d5a` holds both the 12-01 and
the 12-02 text, so no commit separates them.

Item verdicts. Pass: P0–P8, T10, T12, T13, V1–V3, V5–V9, VL1–VL5, VP1–VP3, VP5, VP6, E3, D5, D7,
L13, G1–G3. Fail: E4, D2, VP4 (follows D2). Fail by one reading: T11, V4, E1, E6, D1. Depends
on whether independent review was required: E5. Not applicable: section 6 for the skill (no
link changed), VP7, D3, D4, G4, G5. D6: commit format passes; no record states the commit
request.

| ID | Severity | Location | Defect | Violates |
| --- | --- | --- | --- | --- |
| X1 | Blocking by one reading (the follow-up is a trial that needs its own declaration) | `docs/lusona/notes/purge.md:61,65,67` | The declaration says "Stop after one audit per version." The results report a third run, the follow-up that applied seven deletions. It has no declared actor or budget and is the only evidence for step 7. The results do not name the candidate's outcome for the "Skip comments" restatement. Other reading: the declared criterion "distinguish proposed source effects from actual changes to source and audit files" cannot be graded without an apply run, the stopping condition limits audits, and `:67` reports the actual change (1 line added, 7 removed, no audit files). | E4 |
| X2 | Blocking by one reading (E4 imports all of `CONTRIBUTING.md` "Behavioral evidence") | `docs/lusona/notes/purge.md:61-69` | No candidate hash, no pass or fail label per criterion, no retained trial report (`docs/lusona/evidence/` has no purge entry), and no model named for the grader. No trial is recorded after the sequencing correction, so the committed step order was not trialled. | E4 |
| X4 | Blocking by one reading ("Do not introduce a synonym" applies to concepts without a Terminology row) | `SKILL.md:62,63,65,67,69,77`; `purge.md.template:9,11,14,23,25` | Two words for one action. "Delete" and "deletion" against "remove" and "removal". "Rewrite" against "correct" and "correction": `template:25` says "For a proposed rewrite", and the action list at `template:23` offers no rewrite. "Retention", "Keep" and "left intact" for one disposition. "Unresolved blocks" against "uncertain comments". "Marker-only sweep" against "partial marker sweep". | V4 |
| X5 | Blocking by one reading | `SKILL.md:46,69,77` | "Block" has two extents: `:46` lists inline comments beside blocks, and `:77` counts a trailing inline comment as its own unit. The grouping rule is stated at `:77`, after `:46` and `:69` use the term. "Retention" at `:77` is a disposition; at `:27` and `:82` it is the link label of the reference. | V4 |
| X6 | Non-blocking | `SKILL.md:46,69,77`; `purge.md.template:9-14` | "Block", "protected", "unreviewed" and "marker sweep" occur in 2 files and have no Terminology row. | V4 (2-file clause, inference) |
| X7 | Blocking by one reading (the report file first exists at step 8) | `SKILL.md:81`; `purge.md.template:17` | Step 7 reports audit-artifact lines. The report is saved at step 8, so step 7 needs an input that a later step produces. | T11 |
| X8 | Blocking by one reading ("states who selected it" read literally) | `docs/lusona/notes/purge.md:59` | The record gives the TDD level and date for the 12-02 change. It does not say who selected the level. The spec's TDD statement (`specs/20261201-purge.md:22`) covers discovery, archive exclusion and repair routing only. | E1 |
| X9 | Blocking if independent review was required | `docs/lusona/notes/purge.md:69` | The record does not name the reviewer or its model, and does not state that the reviewer wrote none of the change. The 12-02 diff changes no shared text and no contract item. | E5 |
| X10 | Blocking by one reading (the 12-02 record needs its own statement) | `docs/lusona/notes/purge.md:67,69` | The record names no unrun check for the 12-02 change. "The fixture had no Cargo manifest" does not say which source check did not run. | E6 |
| X11 | Blocking by one reading (12-02 is part of the change the spec defines) | `docs/lusona/specs/20261201-purge.md:4,10-22`; `docs/lusona/notes/purge.md:45,59` | The spec has "Updated: 2026-12-01" and no criterion, TDD statement or evidence for the three 12-02 changes. `purge.md:45` says the spec owns the verification. The 12-02 agreement and results are in the notes. | D1 |
| X12 | Blocking by one reading (one decision per sentence, or a source that names the channel) | `SKILL.md:46,67,69,77`; `docs/lusona/notes/purge.md:55,59` | Changes of rule meaning with no listed decision: the marker-only sweep and its "partial" label (`:46`); "required API documentation" (`:67`, in the proposal at `purge.md:55`, absent from the approval at `:59`); "Keep verified rationale as written" and "retain only the facts that need stating at that site" (`:69`); "Count protected and unresolved blocks under retention" and the grouping rule (`:77`). The three approved changes carry "The owner approved" with a date and no channel. Other reading: `specs/20261111-loop-principles-and-skill-rewrite.md:232` records decisions per change with user, date and channel, and the earlier audit passed D2 for the whole skill on decisions recorded per change. | D2, VP4 |
| X13 | Non-blocking | `SKILL.md:46,67,69,77` | Words that ask for judgment without a stated test, none on the VP1 list: "required API documentation", "unprotected", "protected", "markers", "mixed block", "the facts that need stating at that site", "about one site". | No item |
| X14 | Non-blocking | `docs/lusona/notes/purge.md:59,65` | "Full-block coverage" is a targeted-TDD behavior. Both the baseline and the candidate found all 16 blocks, so no failing baseline exists for it. | E2 (outside the assigned item set) |
| X15 | Non-blocking | `purge.md.template:11-14` | The "Applied, after cleanup" row has no instruction for a report-only audit. The count table has none for a document-only audit. | No item |
| X16 | Non-blocking | `purge.md.template:21-25` | `:25` asks for the fact that deleting a block would lose. No column receives it. | No item |
| X17 | Non-blocking | `SKILL.md:64,71,77` | The Excuse row gives no delete, rewrite or keep disposition, so step 3 has no column for an Excuse block. | No item |
| X18 | Non-blocking | `docs/lusona/specs/20261201-purge.md:48`; `docs/lusona/history/2026-12-week-01.md:48` | The spec names `tmp/lusona-3.2.0-verified/lusona-3.2.0.zip` as the build. That zip holds the 12-01 skill. The history says the independent audit passed; that audit read the 12-01 text. | No item |
| X19 | Non-blocking | `docs/usage.md:112-114` | Changed on 12-02. It says "partial inventory" where `SKILL.md:46` says "coverage partial". Not audited further. | No item |

Not determined: the order of the 12-02 declaration, trial, edit and review (one commit holds
all of them, and the declaration carries no time of its own); which text the candidate actor
ran; whether the user requested the commit; whether the V4 synonym reading holds for the 14
skills of 3.0.0. The leaf ran `sync_shared.py --check`, `check_skill_template.py`,
`check_voice.py`, `check_instructions.py`, `check_contract.py`, `git diff --check` and the G2,
VP5 and P0 greps; all passed.

## Second result

`undecided`. No finding is blocking under every reading. The leaf reported `fail` on X1 and
X12; the second auditor regraded both (S9).

Reading-dependent, for the owner to decide under step 8: F2 (P4, L10), F9 (V4), X1, X2, X4, X5,
X7, X8, X9, X10, X11, X12. Step 8 names a test for such items: apply the reading that the 14
skills of 3.0.0 and the records of their rewrite meet. The second auditor ran that test for
X12 only. Open non-blocking findings without a correction or a recorded decision: F1, F3–F8,
F10, F11, X6, X13–X19. X1, X2 and X8–X12 concern the record of the 2026-12-02 change, not what
the skill tells an agent to do.

Fitness for the five targets, from the walkthroughs:

| Target | What the skill defines | What is missing |
| --- | --- | --- |
| Code comments | Four classes, protections, full-block coverage, counts, diff check | Rows for commented-out code and `TODO` markers; a definition of comment; hash-bound files (S1, S6) |
| ADRs | Whole-file archive with reference repair | Use of `Status`; an action for an outdated passage; the revisions rule (S2, S3) |
| Specs | Whole-file archive with reference repair; queue read for reference repair | Open queue row as a keep test; history links; in-place correction (S2, S4) |
| Notes | Whole-file archive | Replace-with-link for a fact another record owns; correction beside the original claim (S2, S5) |
| Eval files | Nothing specific | Protection for rubrics, scenarios, cases, keys and locks; re-freeze after a change (S1) |

## Recommendations, each needing the owner's decision

The second auditor's recommendation for each proposal of the first audit, then two additions.

1. Record-type table (first audit, proposal 1): accept. One table of five rows: record type,
   what makes it current, permitted actions. The skill has 115 of 500 lines.
2. Rule for outdated text in a dated record (proposal 2): accept a rule with three cases, which
   also closes F11. A decision follows the revisions reference. A dated observation, finding
   or result stays, with a correction beside it. A standing claim (an instruction, a command, a
   current-state description, a handoff or a next action) is corrected in place.
3. Evals (proposal 3): default to documentation text and code comments. Protect rubrics,
   scenarios, cases, keys, calibration, pass marks, locks and stored references as data. For a
   file named in a lock or a code-hash list, report the re-freeze as part of the proposed
   action. Route scenario changes to implement.
4. Done specs (proposal 4): keep a spec that a history entry links out of archive candidates
   unless the owner names it. The alternative changes the shared Archive line, which is a rule
   change for 16 skills (item B6).
5. "Archive" wording (proposal 5): accept at the six F9 lines.
6. Trials (proposal 6): accept, after proposals 1–3 are drafted. Needs the owner's consent for
   the host and budget.
7. New, before the others: decide whether in-place cleanup of documents is in scope (F10). The
   second auditor reads the request for this audit as saying it is (user, 2026-12-02, Claude
   Code session: "cleanup and purge outdated information contained in comments, adrs, specs,
   notes, and evals files"). That reading is not a recorded decision. The spec agreement and AC4 then need a revision
   under the revisions reference, with a TDD level for the new behavior.
8. New: repair the 12-02 record. List a decision with date and source for each sentence in
   X12. Declare the follow-up apply run and name the candidate outcome for the "Skip comments"
   criterion (X1). Name the
   reviewer (X9). Choose one word each for delete or remove, rewrite or correct, and keep or
   retain (X4).

## Owner decisions

Source for all five: user, 2026-12-02, Claude Code session, typed reply ("1. Yes", "2. Ok",
"3. Ok", "4. Ok", "5.OK") to the numbered decisions in the second auditor's reply.

| Decision | Outcome | Recommendation above | Findings it answers |
| --- | --- | --- | --- |
| 1. In-place cleanup of ADRs, specs, notes and eval files is in scope for purge | Accepted | 7 | F10 |
| 2. Rule for outdated text in a dated record, with three cases: a decision follows the revisions reference; a dated observation, finding or result stays, with a correction beside it; a standing instruction, command, handoff or next action is corrected in place | Accepted | 2 | F2, F3, F11 |
| 3. Evals: documentation text and code comments only by default; rubrics, scenarios, cases, keys, locks and stored references are protected as data | Accepted | 3 | F1 |
| 4. A spec that a history entry links stays out of archive candidates unless the owner names it | Accepted | 4 | F5 |
| 5. Repair the 2026-12-02 record and the mixed terms (delete or remove, rewrite or correct, keep or retain) | Accepted | 8 | X1, X4, X9, X12 |

Not decided: recommendation 1 (record-type table, the proposed form for decisions 2–4),
recommendation 5 (the six F9 lines), recommendation 6 (trials), the TDD level for the change,
and authority to edit `plugins/lusona/`. These decisions do not authorize implementation.

Later on 2026-12-02 the owner gave authority to implement, selected TDD level `none`, consented
to trials by Claude Code subagents and accepted recommendation 5 (user, Claude Code session,
native question tool). [Spec 20261202](../specs/20261202-purge-document-cleanup.md) owns those
decisions, the change, its trials and its independent audit. Findings of this note that the
change does not answer stay open here: F8 beyond the four trials, X2, X5–X8, X10, X11, X13–X19
and the comment-definition part of F7.
