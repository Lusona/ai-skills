# Spec 20261227-correct-source-update-review-findings: Correct the defects found in the 2026-12-27 source updates

Created: 2026-12-27
Updated: 2026-12-27

Kind: bug fix
Work item: [Correct source update review findings](../history/2026-12-week-04.md)
Context: [review findings](../notes/review-of-3-4-0-source-updates.md), numbered 1–20 there

## Agreement

- User and problem: the review of commits `1acd019..290edb0` found 15 defects in the user guide, changelog, record status text and instruction wording.
- Desired behavior or structural outcome: each defect is corrected in its canonical source.
- Scope and exclusions: notes findings 1–6 and 9–17. Excluded: findings 7, 8, 18, 19 and 20 (observations and permitted repeats), version changes, the tag.
- Accepted constraints and invariants: references do not link other references or the plugin README (`check_skill_template` rule P-a). Generated regions change only through `sync_shared.py`. The every-task block is unchanged.
- Completion condition: AC1–AC11, passing repository checks and independent review with verified repairs. Commit needs the user's request (`AGENTS.md`).

### Acceptance criteria

- [x] AC1: `docs/workflow.md` states that implementation and refactoring need an explicit TDD level, that definition, planning and standalone review continue without one, and that multiple coordinated writers require a spec.
- [x] AC2: `CHANGELOG.md` dates 3.4.0 by its tagged commit and records this change as a source update after the tag.
- [x] AC3: stale status text is corrected in the clarify-decisions spec, the loop-conformance spec and the refactoring-opportunities notes.
- [x] AC4: `naming.md` and `revisions.md` name the revision commands reference without a reference-to-reference link.
- [x] AC5: `completion.md` says what to do when no example matches.
- [x] AC6: `files.md` says where templates are linked, without linking the README.
- [x] AC7: the first sentence of `shared/final-reply.md` names what "instead" refers to.
- [x] AC8: `delegation.md` names the sections to reread and defines multiple coordinated writers.
- [x] AC9: `experiment` defines a routine trial; every other trial's design goes in the evidence record.
- [x] AC10: `refactor` step 2 limits the baseline run to existing checks that exercise the affected path.
- [x] AC11: `commits.md` states which authority covers the closeout commit.

### Decisions and uncertainty

- Accepted decisions and source: user, 2026-12-27, native question tool.
  - A routine trial runs inside the current task and its result only selects that task's next step.
  - Multiple coordinated writers means two or more agents edit files of the same change. A coordinator that only integrates, verifies or writes records does not count.
  - The authority that covered the increment's commits covers the closeout commit.
- Coordinator decisions:
  - AC4 names the reference in prose. Audit rule L9 (no reference named without a link) conflicts with rule P-a here; P-a is enforced by a check, so L9 is an accepted exception for these two sentences.
  - `workflow-guide.md` defines Writer as any holder of write ownership. The new definition is scoped to the independent review and spec requirements and leaves that row unchanged.
- Assumptions and unresolved questions: a leaf that writes only records counts as an editing agent under the chosen definition. The user has not confirmed that case.

### TDD level

- Level: none
- Selected by user: 2026-12-27, native question tool.
- Required regression coverage: the existing `scripts/test_*.py` suites and `scripts/check_*.py` checks.

## Evidence

- Checks and outcomes: after the final edits, all eight `scripts/test_*.py` files pass (268 tests), the five `scripts/check_*.py` scripts exit 0 and `sync_shared.py --check` reports the regions in sync. The first candidate failed `check_skill_template` with 3 findings (two reference-to-reference links, one README link); the links were replaced with prose and the check passed.
- Review: independent reviewer (general-purpose leaf, Claude Sonnet) wrote none of the change. Verdict: pass with findings; 6 should-fix and 5 minor. Corrected: non-routine trial destination (AC9), changelog wording and coverage, writer definition scope, the "ownership" trigger restored with Task lifecycle added, the template sentence, "standalone" in the user guide, the narrower trigger removed from `naming.md`, tense and header stamp in the loop-conformance spec. Not changed: the reviewer's concern that AC10 leaves required checks outside the affected path without a baseline; step 3 of `refactor` and the pre-range text use the same scope. Re-verification by the same reviewer: its findings 1–7, 9 and 10 resolved; one defect introduced by the repair (the writer definition did not cover the spec trigger) was corrected by the coordinator afterwards and is not re-reviewed. The user accepted the baseline scope and the L9 exception on 2026-12-27.
- Remaining verification and limitations: `scripts/test-work-record.sh`, `scripts/test-work-record.ps1` and `scripts/test-revision-check.py` were not run (helpers unchanged). No installation or live session. No behavioral trial of the new wording.
- Changes: one local commit on `main` after `290edb0`.

## Current handoff

- Authorized work: correction of the listed findings and one local commit, user, 2026-12-27. Push and publication are not authorized.
- Completed and remaining work: AC1–AC11 applied, checked and closed in history. Nothing remains.
- Resume context: diff base `290edb0`; no active leaves.
- Correction rounds: `check_skill_template` failure, 1 round, resolved. Review findings, 2 rounds.
- Next action: none.
