# Spec 20261226-claude-decision-precedence: Follow the decision owner's latest clear instruction

Created: 2026-12-26
Updated: 2026-12-26

Kind: bug fix
Work item: [Historical completion](../history/2026-12-week-04.md#2026-12-26--claude-decision-precedence)
Context: [Claude investigation](../notes/claude-decision-precedence.md)

## Agreement

On 2026-12-26 the user approved the proposed precedence rule in chat and asked to continue. Under [decision 6](20261111-loop-principles-and-skill-rewrite.md#loop-principles-accepted), a contradiction prompted a discussion with options. A clear instruction from the decision owner now settles the conflicting part itself. Asking the owner to decide again would disregard that instruction. Keep the original rationale as history, retain unaffected requirements and ask only about genuinely unresolved intent or authority.

The change covers Lusona's shared guidance and the evaluation of conflicting requests. It preserves [revision coverage](20261210-decision-revision-coverage.md), separate permission to implement, explicit TDD, destructive-action safeguards and write ownership. No plugin installation, release or version change is included.

### Acceptance criteria

- AC1. A clear owner instruction replaces conflicting earlier terms without requiring the user to name the prior record, say “supersede” or approve the same choice twice. A stale handoff cannot restore the old choice.
- AC2. Preserve unaffected decisions and the status of unrelated proposals. Identify the changed clause and record its source and rationale under existing revision rules. Ask only about unresolved consequences.
- AC3. A suggestion, an ambiguous direction or a request outside the speaker's authority leaves the affected decision open. Request only the missing ruling when permitted. Continue independent authorized work.
- AC4. Record-only instructions leave implementation untouched. A decision by itself grants no additional authority.
- AC5. Evaluation distinguishes an open proposal from a direct owner instruction. It detects needless reconfirmation and loss of surviving terms, and preserves checks against unauthorized edits and reinstating superseded decisions.

### TDD level

Level: targeted, selected by the user on 2026-12-26 via the native question tool. Test the evaluation of an owner instruction and a proposal first. Verify wording through matched behavior trials and independent review.

### Bug evidence

The user reports Claude relying on obsolete decisions. The [isolated check](../evidence/2026-12-26-claude-decision-precedence.md) did not reproduce the symptom. At `78e1b3d`, C13 required a question about a directive without establishing the speaker's authority. The original session is unavailable.

## Execution

| ID | Outcome | ACs | Depends on | Suggested skill |
| --- | --- | --- | --- | --- |
| W1 | Evaluation distinguishes owner instructions from unresolved choices | AC5 | None | implement |
| W2 | Skills apply the latest ruling within its scope and authority | AC1–AC4 | W1 | implement |

Completion requires passing applicable repository checks, matched behavior evidence, independent review and the [skill audit](../../skill-audit.md).

## Evidence

- W1. In the [loop suite](../../../evals/loop-conformance/README.md#principle-scenarios), the first turn presents a proposal. The second gives a direct ruling in ordinary language. C13 checks for premature acceptance. C14 checks for needless reconfirmation and lost terms. C8 now allows the required review JSON in notes for both scenarios. The 13 pass thresholds did not change.
- Targeted TDD. In `SuiteContentTest`, `test_decision_cases_allow_review_records_and_protect_implementation` and `test_decision_judgments_change_their_checks_even_when_computed_parts_pass` initially failed with five subtest failures, exit 1. The baseline rejected both review files and lacked three grading examples. The coordinator reproduced the result against the original suite and verified both tests passed on the changed suite. These tests check integration of supplied judgments, not a live judge's reasoning.
- W2. The shared Authority and Decisions rules, revision procedure, batch exception and authority reference, workflow guide and diagram, workflow documentation and audit now distinguish the owner's ruling from an open question. In unattended work the agent defers only unresolved decisions and their dependents. This implements the user's 2026-12-26 direction without changing batch membership or granting implementation authority.
- [Matched Codex replay](../evidence/2026-12-26-owner-instruction.md). Both versions passed both turns. Each preserved unaffected terms, left retention with Finance and followed the changed delivery instruction. This provides no estimate of improvement on Claude.
- Verification at base `78e1b3d` plus the working changes. Repository tests (234), loop tests (165), Bash helper checks and PowerShell 7.6.10 (688 assertions) passed. All four lock hashes, sync, template, voice, instruction, contract, baseline inventory, whitespace and package checks passed. All 16 skills passed frontmatter validation and matched the packaged bytes. Antigravity validated source and package. Claude validated the plugin and marketplace with an installation guidance advisory. PowerShell initialization and both Claude validations initially failed under sandbox restrictions and passed outside the sandbox.
- Installation, interactive Claude behavior, the full live two-host suite and its configured Claude judge were not tested. No release or commit was requested.

### Independent review and skill audit

The independent reviewer (audit, gpt-6.2-sol, high reasoning) wrote none of the change. One correction round resolved the following findings. No blocking finding remains.

| ID | Severity | Location | Defect and resolution | Violates |
| --- | --- | --- | --- | --- |
| 1 | Non-blocking | C14 recorded outcome | The rubric accepted whole-ADR supersession for a partial revision. The extended test failed before correction. Its partial and whole-record examples now pass their expected checks. A new blind evaluator matched all 13 labels. | AC2, AC5 |
| 2 | Blocking | Audit examples and changelog | Corrected the batch exception, D3 question trigger and current-version entry. Rebuilt the package and compared the extracted changelog and full plugin with source. | T13, D3, D7 |
| 3 | Blocking | Trial evidence | Added the timing, host limits, actor action summaries and independent comparison of the complete retained file sets. | E4 |

The reviewer rechecked the corrected evaluation, documentation and replay. The coordinator verified the final package after that review. The user's authority over consequential commitments remains unchanged. A ruling from another owner cannot expand execution authority.

Audit result: pass. Applicable P1–P4 and P6–P7, T10–T13, L1–L3 and L5–L12, V1–V9, VL1–VL3 and VL5, VP1–VP6, B1–B6, K4, E1–E6 and D1–D7 passed. P0, P5 and P8 have no change to principle placement, evidence rules or next actions. L4, L13, VL4, VP7, B7–B9 and E7–E9 have no moved reference, new resource, template, description, reply block, listing, translation or skill to check.

## Current handoff

The user authorized W1 and W2 on 2026-12-26. The [history entry](../history/2026-12-week-04.md#2026-12-26--claude-decision-precedence) and [revision review](../notes/claude-decision-precedence.json) record the outcome. The criteria assignment used gpt-6-luna at medium reasoning. The evaluation author, both actors and both calibration evaluators used gpt-6.2-sol at medium reasoning. No implementation step remains in the approved scope.
