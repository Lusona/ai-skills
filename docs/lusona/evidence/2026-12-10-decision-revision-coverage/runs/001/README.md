# Run 001 — partial reversal and resumption

**Disposition: adopt the coverage and freshness check for the tested case.** Both reviewers reconciled the records correctly. The additional procedure produced a review record that a separate process could validate after interruption.

## Method

See the [design declared before dispatch](../../README.md). One pair of fresh-context gpt-6.2-sol leaves ran at medium reasoning in the same workspace, with disjoint write ownership. Both received the same founder ruling and revision procedure. Both were instructed to operate only in their own arm, exclude the archive, preserve rationale and make no implementation changes. A recursive diff of the two initial directories found no differences. The candidate then received the prototype, a JSON entry format, the instruction to enumerate all fixture records and a requirement to check the ledger before handing back. Both leaves reported zero correction rounds. The coordinator inspected both resulting trees.

Reference procedure SHA-256 was `fc6db4d739d0c38debda4e5a4c7a7c96ea5ea3261cbf8a395fb3105edc7bd49a`. Python 3.14.10 ran the instrument. The [replay snapshot](replay.tar.gz) contains the fixture generator, instrument, scoring driver, both final trees and the candidate's actual ledger. To reconstruct initial documents, run the archived setup.py from the ai-skills root at revision 902d986 with a fresh scratch directory as its argument. To reproduce the four mechanical observations, unpack the snapshot under repo-local tmp and run its score.py. It creates and removes an isolated copy and starts a new checker process for each state. Agent edits are retained as observed outputs; no repeatability claim is made for generating those edits again.

## Observations

| Declared document criterion | Current procedure | Inventory and check |
| --- | --- | --- |
| Old unlinked month-end spec requires signed-in page access | Pass | Pass |
| Current finance handoff uses the settled delivery decision | Pass | Pass |
| Supervisor invitation remains proposed | Pass | Pass |
| Offline-access rationale remains identifiable as history | Pass | Pass |
| Currency record matches initial bytes | Pass | Pass |

The control marked the old ADR superseded and carried the surviving clause into the replacing ADR. The candidate marked the old ADR proposed for D2 only and marked D1 superseded within it. Both preserve the distinction. Parser compatibility for a qualified status was outside the scoring criteria.

| Review state | Expected | Observed |
| --- | --- | --- |
| Candidate ledger as delivered | Pass | Exit 0, no findings |
| Month-end spec entry omitted | Block that spec | Exit 1, missing review for that path only |
| Obsolete instruction appended to reviewed handoff | Block that handoff | Exit 1, changed since review for that path only |
| Handoff marked unresolved at its current hash | Block that handoff | Exit 1, open disposition for that path only |

All four observations met the declared criteria. [Raw output](checks.jsonl)

## Limits and next action

The sample was one synthetic five-document fixture and one agent per arm. It showed no gain in initial document accuracy. The additional work was five reasoned ledger entries, hashes and a validation step. Timing and large-project cost were unmeasured. The checker compared current bytes and declared dispositions. A reviewer could give an incorrect reason for an unchanged document and still pass. The stale-handoff injection changed text after review; this trial did not test semantic classification by the checker. The fixture-only enumerator covered one level of Markdown records. Production discovery, deleted paths, changing the revision question and real long-context resumption remain untested.

User decision: accept, narrow or reject the recommendation to add a verifiable coverage and freshness step when a change of direction requires reconciliation. Production implementation requires separate authority.
