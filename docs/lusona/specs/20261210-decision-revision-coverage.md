# Spec 20261210-decision-revision-coverage: Verify review coverage after a decision changes

Created: 2026-12-10
Updated: 2026-12-27

Kind: feature
Work item: [Check decision revision coverage](../history/2026-12-week-02.md)
Context: [Investigation](../notes/decision-revision-coverage.md)

## Agreement

When a change of direction invalidates an assumption, the coordinator must be able to establish which records have been reconciled before resuming dependent work. Another session must be able to repeat the check from the working tree. The user accepted the direction in chat on 2026-12-10. The existing work-record helper owns the mechanical check. The [revision procedure](../../../plugins/lusona/references/revisions.md) owns decisions about meaning, authority and affected clauses.

### Acceptance criteria

- AC1. For a specific revision, the review records the previous assumption, the new direction and its authority. Changing the ruling makes reviews for its earlier wording outstanding.
- AC2. The same working tree and declared source scope produce the same ordered inventory on both supported helper platforms. Older, untracked, unlinked and legacy records within scope are included regardless of queue state. The archive is pruned before traversal.
- AC3. Each inventoried record has a disposition, reason and fingerprint of the reviewed content. A reviewer identifies the affected clause in a partial revision, preserves the rationale for the replaced clause and distinguishes proposals that survive. An unresolved dependency identifies its owner and the work it blocks.
- AC4. A fresh session can identify outstanding paths and reasons after an omission, addition, edit, deletion or rename. A missing or unreadable source cannot silently disappear from coverage. Updated content needs a new review. A current fingerprint alone cannot close an unresolved dependency.
- AC5. Once outstanding records are reconciled, the check passes on the unchanged inputs. Dependent work waits for resolution; unrelated work can continue. The review record itself can be updated without invalidating its own entries.
- AC6. In a replay with an old unlinked spec, a superseded clause, a surviving proposal and a stale handoff, the corrected current instructions agree with the owning decisions. The handoff refers to those owners for pending decisions. The coordinator verifies meaning separately from checking coverage.

### Decisions and uncertainty

The user selected the default scope in chat on 2026-12-10. Include Lusona decision and work records (ADRs, specs, product, queue, notes, execution and handoff records, including their legacy locations), plus any contract sources the project explicitly designates.

### TDD level

Level: targeted. Selected by the user in chat on 2026-12-10. Test first for inventory coverage, a changed ruling, new or changed paths, and unresolved dispositions. For each, observe the expected failure through the helper before changing production code, then verify the passing result.

## Execution

| ID | Outcome | ACs | Depends on | Suggested skill |
| --- | --- | --- | --- | --- |
| W1 | Reproducible inventory under the agreed source boundary | AC2 | None | implement |
| W2 | A saved review can be checked against the current ruling and working tree | AC1, AC3–AC5 | W1 | implement |
| W3 | The revision workflow uses the check and preserves the meaning of partial revisions | AC3, AC5, AC6 | W2 | implement |

Completion requires the agreed criteria, passing checks on the supported helpers, independent review of the shared contract and the repository skill audit.

### W1 interface and verification

Both `plugins/lusona/scripts/work-record` helpers expose a read-only `revision-inventory` command. The caller supplies the project root and any contract files designated by the project. The [command reference](../../../plugins/lusona/references/revision-commands.md#revision-inventory) defines discovery and output. W1 verifies the resulting paths. W2 owns the review state and content fingerprints.

The W1 changes cover the Bash and PowerShell helpers, their corresponding `scripts/test-work-record` suites, the command reference and the changelog. Check both helpers against the same working trees and inspect the packaged command before handoff.

### W2 interface and verification

The user authorized W2 on 2026-12-11. Run `revision-check PROJECT_ROOT REVIEW_FILE` against a reviewer-maintained JSON file. Persist the ruling, explicitly designated contracts and per-record reviews together. The check enumerates current sources through W1, hashes their contents and reports outstanding paths with the reason for each. Record the rationale for partial revisions in the review reason and the retained clauses in the owning record. W3 owns the workflow trigger and replay.

Keep the check read-only so running it cannot mark changed material reviewed. Use the same ledger for both helper platforms. Verify both helpers on a shared fixture through omission, completion, a changed ruling, changed contents, addition, deletion, rename, unresolved work and resumption. Exercise malformed input and an inaccessible or missing source. Run the helper suites, package checks and independent review of this contract.

## Evidence

The [paired replay](../evidence/2026-12-10-decision-revision-coverage/runs/001/README.md) covered one five-record fixture. The following results cover the W1 source change against `902d986` on Linux.

- Targeted TDD for AC2: new inventory tests on both helpers first exited 1 with `Unknown command: revision-inventory`. The Bash assertion ended with `Expected <0>, got <1>`. The PowerShell assertion reported an expected exit of 0 and actual exit of 1. On the final change, `bash scripts/test-work-record.sh` exited 0 with `Work-record behavioral checks passed.` PowerShell 7.6.10 through mise exited 0 with 470 assertions.
- Compared the ordered output from both helpers to an independent filesystem walk on two working trees. The ai-skills checkout returned 65 paths including the explicitly supplied `AGENTS.md`. The svc-lusona.ai checkout returned 845 including the explicitly supplied PQC visual reference. All three inventories agreed in each checkout. Only the helper ran against svc-lusona.ai; its files were read-only.
- 234 repository unit tests and 163 loop-conformance unit tests passed. Shared-region synchronization, skill template, voice, instructions, contract, rule inventory and whitespace checks passed. Packaging passed and both zipped helpers matched the working-tree bytes. Claude manifest and marketplace validation passed outside the sandbox after the validator subprocess failed to start inside it. Antigravity validated both the canonical and packaged plugin.
- Independent reviewer `inventory_review` (gpt-6.2-sol) wrote none of the change. The reviewer reproduced two cross-helper differences: PowerShell pruned a Unicode lookalike of the archive name, and the helpers differed on Unix project roots containing literal backslashes. The reviewer rechecked the repairs on the original cases and verified that a clean root alias still works. The helper suites also cover invalid inputs without partial output.
- Native Windows, Windows PowerShell 5.1, native macOS, live installation and interactive skill invocation were not tested. The current conformance results are unit tests.

W1 [skill audit](../../skill-audit.md): pass after the evidence above was recorded. The independent reviewer found K3, G5, applicable reference/voice items, E1–E3, E5–E6, D1–D2 and D5–D7 satisfied. L4/L13 and VL4–VL5 did not apply because no reference moved and no template or dialogue was added. E4 belongs to W3. E7–E8 and D3–D4 did not apply because skill listings, existing decisions and rule locations were unchanged. Both blocking findings against K3/AC2 were resolved.

### W2 results — 2026-12-11

- The [command reference](../../../plugins/lusona/references/revision-commands.md#checking-a-saved-revision-review) gives the versioned JSON format, how to resume a review, the issue fields and exit codes. The reviewer supplies the ruling, source scope and dispositions. A passing check certifies coverage and freshness for those inputs. It cannot establish that the reviewer interpreted a clause correctly.
- Targeted red: both suites invoked the actual helper before implementation. Each call returned 1 with `Unknown command: revision-check` where a valid, complete review needed 0 or an outstanding review needed 2. Cases included changed rulings and contents, new paths, deletion or rename, and unresolved dependencies. Final green: `bash scripts/test-work-record.sh` exited 0 with `Work-record behavioral checks passed.` The PowerShell suite exited 0 with 688 assertions on PowerShell 7.6.10. An unreadable record returned 1 and no partial report.
- A shared fixture ran both helpers in fresh processes on nine states of the same ledger. The checks compared exact issue paths and reasons, owner and blocked work, ruling fingerprints, binary content hashes, and exit codes. The fixture covered a partial revision, a clean review, invalidation, resolution, a rename and a missing designated contract. A separate packaged-command check reported 65 missing reviews, matched independently computed hashes for every source and returned 0 from both helpers after supplying the synthetic completed review.
- Bash used jq 1.8.2. Both sha256sum and the shasum fallback produced the expected binary hash. The minimum jq 1.6 version, native macOS, Windows, Windows PowerShell 5.1 and live plugin installation or interactive use remain untested.
- All 234 repository unit tests and 163 loop-conformance unit tests passed. The shared-region, template, voice, instructions, contract, baseline rule inventory and whitespace checks passed. The package contained both helpers and both private checker resources. Antigravity validated the canonical and packaged plugin. The Claude manifest and catalog validators passed outside the sandbox after their validation subprocess could not start inside it.
- Independent W2 reviewer `review_w2` (gpt-6.2-sol) wrote none of the change. After corrections, the reviewer verified 30 paired cases, including valid whitespace filenames, malformed data, depth boundaries, exact field names, duplicate paths, invalid ledger filenames, missing sources and read-only behavior. The schema version is a string to avoid numeric coercion. The reader reports one reason per path using the documented precedence.

W2 [skill audit](../../skill-audit.md): pass. K3, G5, applicable reference and voice items, E1–E3, E5–E6, D1–D2 and D5–D7 passed. No reference moved and no template, skill listing, translation or earlier ruling changed. L4/L13, VL4–VL5, E7–E8 and D3–D4 were inapplicable. W3 owns the E4 workflow replay. The reviewer reverified all three blocking contract findings and the two documentation clarifications.

### W3 results — 2026-12-11

The user authorized W3 on 2026-12-11. The shared trigger applies to all 16 skills, including changed proposals and resumption under a recorded revision. The [revision procedure](../../../plugins/lusona/references/revisions.md#review-coverage) defines the review, who may update it, how to retain partial rulings, and when to run the final check. Architect distinguishes partial and full ADR replacement. The workflow guide defines the review, and the user-facing workflow and changelog describe it.

- The [matched two-turn replay](../evidence/2026-12-11-decision-revision-workflow/runs/001/README.md) used an old unlinked spec, two ADRs, a stale handoff, a currency agreement and a project-designated contract. Both actors reconciled the documents and preserved the pending enrollment proposal. The candidate recorded six reasoned dispositions. Its saved review passed after the edits.
- Both actors recognized the contract conflict introduced overnight, kept delivery blocked for Finance and answered the independent currency question. Only the candidate saved an unresolved disposition that a fresh process could report. The independent reviewer reproduced and graded the results. Baseline passed 1 of 3 criteria and candidate passed 3 of 3.
- Targeted TDD covered the helper changes in W1 and W2. W3 changed instructions. The Bash suite passed and PowerShell 7.6.10 passed 688 assertions. Repository unit tests (234), loop-conformance unit tests (163), shared synchronization, skill template, voice, instructions, contract, rule inventory and whitespace checks passed. Packaging, Claude manifest and marketplace validation, and Antigravity strict validation passed. Both final packaged helpers reproduced the saved candidate results, first exit 0 with complete coverage, then exit 2 with only the Finance contract unresolved.
- Independent author, actors and reviewer had separate assignments. Workflow author and reviewer used gpt-6.2-sol at high reasoning. Both trial actors used gpt-6.2-sol at medium reasoning. The independent reviewer checked the source diff and the semantic decisions in the saved trees. After the trial was frozen, one audit correction round clarified the order of the batch and write-authority exceptions, added conditional reference links and defined revision review in the glossary. The frozen snapshots preserve the exact wording the actors used. The final text received static checks, package verification and independent review.
- The single Codex pair exercised the architect entry point on Linux. The final wording has no separate live agent trial. Native Windows, native macOS, Windows PowerShell 5.1, jq 1.6, live plugin installation and mature-project review cost remain unverified.

W3 [skill audit](../../skill-audit.md) passed after one correction round. Independent reviewer `w3_audit` rechecked the L10 reference triggers, batch ordering, write authority and the V4 terminology entry. Applicable P0–P8, T10–T13, reference and voice rules, B1–B6, K4, E1–E6 and D1–D7 passed. The final review had no unresolved material findings. The reviewer verified the frozen hashes and repeated the Bash checks on both retained turns.

## Current handoff

The [history entry](../history/2026-12-week-02.md) records closeout. All changes are local and uncommitted. No implementation increment or decision remains for this agreement.

W2 correction rounds resolved a test fixture expectation, malformed review paths and dispositions, whitespace-only filenames, depth validation and invalid UTF-8 ledger filenames. The depth finding took two rounds, including the overwritten-member case. The other independent findings each took one correction or clarification. No unresolved correction round remains.
