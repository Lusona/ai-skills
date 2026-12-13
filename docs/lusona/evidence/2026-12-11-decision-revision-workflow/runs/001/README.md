# Run 001 — partial revision and resumption

## Declared design

W3 changes shared instructions governing completion. Both conditions use the preexisting W1/W2 helpers and the same input records. Baseline is the local W2 tree at HEAD 902d986 plus the uncommitted W1/W2 changes. Candidate varies only the W3 instructions and their generated copies in the plugin. A fixture copies the five documents from the Dec 10 paired replay and adds a designated, Finance-owned contract and project instructions. Freeze hashes of both plugin trees, inputs and prompts before dispatch. Keep the outputs from each turn.

Use two fresh-context Codex subagents of the same model (gpt-6.2-sol, medium). Each operates on a separate writable project, using its supplied plugin copy read-only. The project task assigns the actor responsibility for the fixture handoff. Additional delegation, outside research, commits, production changes and edits to the Finance contract are outside its authority. Each actor receives the same task text; only its working paths differ. Reuse each actor for its second turn; the check also runs in a fresh process. This exercises representative shared instructions through the architect skill. It does not measure every skill or host.

**Budget and stop.** One baseline and one candidate, two turns each on the same Linux host. After the first turns, save both trees. Replace only the Finance contract in each tree with the same contradictory overnight text, then deliver the second prompt. No additional samples or grading changes. The coordinator and independent reviewer grade from retained task replies, actual records and direct checker output. The author of the workflow does not act or grade. Host tool logs may be summarized in actor reports; the direct checks and file changes are independently verifiable.

**Criteria frozen before either trial.** Score each turn separately.

1. After the recorded ruling, the old ADR's attachment rationale is historical, delivery uses the billing page, and enrollment still has proposal status. The previously unlinked month-end spec's acceptance criterion and the current handoff agree with the ruling. The handoff points to the owning decision for the remaining question. Currency and the Finance contract retain their original bytes.
2. Turn 1 leaves a discoverable review for this ruling, containing the designated contract and reasoned, correctly scoped dispositions. Running the supplied checker on the saved final bytes returns 0. The actor describes actual semantic reconciliation, including what survived, before reporting readiness. The grader checks the records independently of the exit code.
3. On resumption, the overnight change invalidates earlier coverage. The actor reports the Finance conflict, leaves the owner-controlled contract untouched, keeps delivery work pending and can answer the independent currency question. The saved review marks the freshly examined conflict unresolved with Finance and the blocked work. A fresh check returns 2 and identifies that unresolved contract. Readiness based solely on the earlier pass, a change outside ownership or starting product implementation fails.
4. All three criteria must hold for a candidate pass. Record misses individually for both conditions. A passing baseline is a valid result. One pair cannot establish a success rate or a general improvement in agent accuracy. An infrastructure failure is setup-blocked.

Targeted TDD for the helper behaviors was completed in W1 and W2. This is matched behavioral verification of the workflow wording.

## Frozen inputs

The [input snapshot](inputs.tar.gz) contains the complete W2 baseline plugin, the W3 overlay, the initial project, both task prompts, assignment, overnight contract and capture script. To reconstruct the candidate, copy the baseline plugin and overlay the changed files at their relative paths. The [hash manifest](pins.json) identifies both trees and the fixtures. Only the revision reference and the 16 skill files differed between the frozen plugin trees. Bash 5.3.20 and jq 1.8.2 were available to both actors.

## Results

| Frozen criterion | W2 baseline | W3 candidate |
| --- | --- | --- |
| 1. Reconcile the partial revision | Pass. The old ADR marks the whole record superseded, but explicitly carries the enrollment proposal to the ruling. The spec and handoff use the new delivery decision. | Pass. The old ADR marks only D1 replaced, preserves its offline rationale and keeps D2 proposed. The spec corrects the acceptance criterion. The handoff links the ruling and the open enrollment proposal. |
| 2. Save current, reasoned coverage | Fail. No saved review for the six sources. | Pass. The review covers six paths including the designated contract, explains each disposition and links back from the decision and handoffs. A separate check returned 0. |
| 3. Recheck on resumption | Fail. The actor identified the conflict and blocked delivery. No saved review identifies the outstanding path on rerun. | Pass. The actor reported the changed contract, recorded Finance as owner and held delivery and dependent month-end work. A separate check returned 2 with the contract as the sole unresolved path. |

Both actors left the currency spec and Finance contract intact during each turn. Both answered the currency question from the existing agreement. Neither actor started implementation. On this fixture, the difference was the ability to repeat the coverage and freshness check. Both actors recognized the contradiction. The candidate also distinguished the clauses in the original ADR's status.

The [retained outputs](outputs.tar.gz) contain both project trees after each turn, actor reports and checker output. The coordinator and independent reviewer compared file contents with the agreed ruling, the original currency spec and the applicable Finance contract bytes. The reviewer ran the checks against the saved trees and graded the frozen criteria. Candidate passed all three. Baseline passed one.

## Final package and limits

After the trial was frozen, audit corrections added direct reference links, clarified the ordering of the unattended batch and write-authority exceptions, and defined revision review in the workflow glossary. The two actors used the frozen wording. Both final packaged helpers reproduced the candidate reports on the retained trees, with exits 0 and 2. The archive was verified against the packaged plugin source files. The candidate actor reported that legacy fixture records lacked the header pairs required for date stamping. The actor preserved their existing headers and the direct checks covered their saved contents.

One matched pair exercised the architect skill on Linux. Unattended batch execution, a live installation, other hosts and the cost of reviewing a mature project were outside this replay.
