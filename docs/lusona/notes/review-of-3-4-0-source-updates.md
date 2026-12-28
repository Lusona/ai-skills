# Notes: review-of-3-4-0-source-updates

Context: review of commits `1acd019..290edb0` (six commits dated 2026-12-27) for gaps, inconsistencies, duplication and ambiguous instructions. Related records: [clarify workflow decisions](../specs/20261227-clarify-workflow-decisions.md), [reduce reference reads](../specs/20261227-reduce-workflow-reference-reads.md), [refactoring opportunities](instruction-refactoring-opportunities.md).

## 2026-12-27 — Defects in the 2026-12-27 source updates

### Question and scope

- Question: which gaps, inconsistencies, duplications and ambiguous instructions did `1acd019..290edb0` introduce or leave?
- Scope: `shared/`, `plugins/lusona/`, `docs/workflow.md`, `docs/skill-audit.md`, `CHANGELOG.md`, and the records under `docs/lusona/` for these changes. The archive was excluded.

### Evidence

- Method: the coordinator read the diff of `shared/`, `references/`, the skill-local hunks, `docs/workflow.md`, `scripts/test_package.py` and `work.md`, and the current text of `tdd.md`, `evidence.md`, `closeout.md`, `completion.md`, `files.md`, `naming.md` and `delegation.md`. It ran every `scripts/test_*.py` suite, the five `scripts/check_*.py` checks and `sync_shared.py --check`. One leaf compared the diff with the two specs, the notes, history, changelog and both evidence directories. The coordinator rechecked the leaf's quoted lines for findings 1–7 and read the two specs, `revisions.md` and `retention.md` only in excerpts.
- Result: all eight unittest files pass (268 tests), all five checks exit 0, shared regions are in sync. The leaf reports AC1–AC12 met in `plugins/lusona/` and `shared/`, and evidence READMEs consistent with their run files.
- Limitations: no installation or live session. `scripts/test-work-record.sh`, `scripts/test-work-record.ps1` and `scripts/test-revision-check.py` were not run. A sweep of `plugins/lusona/templates/`, `docs/skill-audit.md`, `CONTRIBUTING.md`, `INSTALL.md` and the translated READMEs for the old TDD, spec-trigger and queue-column wording found matches only in `docs/workflow.md`. Token counts and package digests in the evidence READMEs were not recomputed. Intermediate commits were not checked individually.

### Conclusion and decisions

Findings, each observed at the quoted location. "New" means introduced in the range.

Inconsistencies

1. New. `docs/workflow.md:25` says "Implementation requires an explicitly selected TDD level" and line 34 says "the agent only defines and plans". `shared/every-task.md:11` and `references/tdd.md:10` now cover refactoring and allow standalone review.
2. New. `docs/workflow.md:69-70` lists the spec triggers without "multiple coordinated writers", which `references/retention.md:52` now includes.
3. New. Annotated tag `3.4.0` points to `290edb0` (2026-12-27). `CHANGELOG.md:8` dates 3.4.0 as 2026-12-26 and labels the tagged changes "source update", against the file's own rule at lines 3-4 that tagged versions use the tagged commit's date.
4. New. `specs/20261227-clarify-workflow-decisions.md:48` says "Items 1–6 remain under review"; `history/2026-12-week-04.md` records the item as Done.
5. New. `notes/instruction-refactoring-opportunities.md:7` says "No instruction, queue, or accepted decision changed" and line 115 proposes starting item 1. The leaf reports all 12 items applied in this range.
6. New. `specs/20261109-loop-conformance-suite.md:340` refers to "a separate Ideas row" that commit `1dd9775` deleted from `work.md`.
7. Low, inference. Neither 20261227 spec has had a row in `work.md` in any commit; `references/queue.md:34` requires a row for every new spec. The end state (history Done, no row) matches `references/closeout.md`. Whether an uncommitted row existed is unknown.
8. Observation, not a defect. Commits `a299c9b`, `796055a`, `292d5a7` and `1efd5a3` carry no change record, while `references/commits.md:22` asks for records in the increment's commit. `specs/20261227-clarify-workflow-decisions.md:48` records that the user authorized grouping and committing these changes.

Gaps

9. Half new. `references/naming.md:96-97` lists `revision-inventory` and `revision-check` and no longer holds or links their procedure (new). `references/revisions.md:54,56,78` uses them and "the revision command schema" without a link (the same text existed at `1acd019`). Only the every-task Records rule connects them to `revision-commands.md`, so a leaf supplied with `naming.md` or `revisions.md` text alone has no pointer.
10. New. `references/completion.md:3` says to read "only the example matching the status and next action". Five examples exist. No instruction covers a reply with no matching example, for example In progress without a continuation directive or Complete with a required review.
11. New. `references/files.md:29` keeps "New records may use the current templates" after its template table was removed, with no pointer to the catalog in `plugins/lusona/README.md`.

Ambiguous instructions

12. New. `shared/final-reply.md:1` opens with "As a leaf, return the assignment result fields to the coordinator instead." The form that "instead" refers to appears three sentences later.
13. New. `references/delegation.md:115` says to reread "the affected sections" when "inputs to model routing, ownership or independent review change". No section is named Ownership; the term matches Assignment contract (write ownership), the blocked-work bullets and "Ownership and inventory".
14. New wording, recorded decision. `skills/experiment/SKILL.md:69` separates "routine trials" from trials a decision depends on; review finding F1 in `specs/20261227-clarify-workflow-decisions.md:39` restored both destinations deliberately. `references/evidence.md:11` defines routine evidence as test, build and verification logs, and the skill description says an experiment serves a decision, so the text gives no test for a routine trial.
15. New. `skills/refactor/SKILL.md:72` says "Run existing checks". The previous text limited this to "the checks that exercise the affected path". The scope of the run is now unstated.
16. Half new. "Multiple coordinated writers" is undefined at `references/delegation.md:73` and audit rule E5 (pre-existing). `references/retention.md:52` now also uses it as a spec trigger (new). One writing leaf plus an integrating coordinator may or may not count.
17. Unresolved, not new. `references/commits.md:24` says "one authorized closeout commit" (AC12); the previous text said "if commit authority covers it". Neither wording, nor the Authority section at lines 7-8, says whether implementation authority covers a closeout commit made after review or acceptance.
18. Observation on a recorded decision (AC7). `skills/architect/SKILL.md:69` turns unknown capacity into "one bounded feasibility question", routed to `investigate`. `skills/investigate/SKILL.md:113` routes a magnitude to `measure`, and `architect` has no `measure` route. A capacity question that needs a number takes two hops.

Duplication

19. Residual. Commit `1efd5a3` moved the `files` and `revisions` triggers into the shared block and removed the local copies from 13 skills (`files`) and 8 skills (`revisions`); the shared wording covers both removed triggers. `skills/frame-product/SKILL.md:52`, `skills/map-capabilities/SKILL.md:52` and `skills/specify/SKILL.md:56` still carry narrower `files` triggers that the shared rule ("locating ... project records or using legacy records") also covers. `test_general_record_and_objective_triggers_are_shared` checks `implement` and `refactor` only.
20. Pre-existing. "Before creating notes, read naming" appears outside the shared region in 10 skills, and "Before creating, updating or using a spec, read queue" in 3; both repeat shared Records triggers with the same trigger. AGENTS.md permits short local repeats, so this is a cost, not a defect.

- Conclusion: the plugin text meets the two specs' criteria and passes all checks. The defects are in the user guide, the changelog and tag date, stale record status text, missing cross-links, and seven phrases whose scope or referent is unstated.
- Decision: user, 2026-12-27: correct findings 1–6 and 9–17. The [correction spec](../specs/20261227-correct-source-update-review-findings.md) owns that work.

## Current handoff

The [correction spec](../specs/20261227-correct-source-update-review-findings.md) owns the handoff.
