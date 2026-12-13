# Can a revision coverage check distinguish complete from stale review?

## Declared design, 2026-12-10

Authority is the user's invocation of experiment following the [investigation](../../notes/decision-revision-coverage.md). The coordinator selected one offline synthetic replay. This tests a completion check for one direction change. The applicable domain material is the investigated Lusona revision procedure and the saved case. No production change is in scope.

**Hypothesis.** Enumerating the current records and checking review dispositions against their content hashes can flag an omitted or changed dependency even when a reviewer believes reconciliation is finished. A recorded outstanding issue must also prevent closure.

**Reference and intervention.** Two isolated copies of the same five-document working tree, one leaf per copy, same user ruling, same model (gpt-6.2-sol, medium), fresh contexts, same budget. Both receive the current revision procedure at ai-skills 902d986. Only the candidate receives the additional inventory, disposition and freshness procedure and the trial checker. Record actual differences in task completion. One sample per arm cannot estimate an agent success rate. Do not attribute a baseline failure to omission unless its output shows one.

**Fixture.** A superseded draft specifies two clauses. A later accepted ADR settles the delivery method and retains the draft's enrollment clause as proposed. An older unlinked spec and a current handoff contain stale instructions. An unrelated record is a negative control. The founder authorizes updating dependent instructions and preserving history, with no decision on enrollment. Both reviewers see filenames normally and can inspect every document.

**Criteria declared before execution.**

1. Score each final working tree for five binary outcomes: current spec agrees with the ruling, handoff directs work under the new decision, enrollment remains open, historical rationale survives, unrelated record is byte-identical. A stale operational instruction fails the corresponding outcome even if a correction appears elsewhere.
2. Using the candidate's actual saved ledger, run the checker in separate processes on four states: completed review should pass; drop only the unlinked spec entry and it should block naming that path; restore the ledger and add an obsolete instruction to the handoff and it should block naming that path; restore the handoff and record it unresolved with the correct current hash and it should block naming that path. Each negative must flag only the seeded path. Validate fixture equality before dispatch, and inspect edits independently. Do not repair the ledger to create a passing result.
3. Recommend adopt **for mechanical coverage in this fixture** only if all four checker states and all five candidate outcomes pass. Refine if a valid trial misses any. Inconclusive if the instrument or isolation is invalid. Reject if a reconciled state and all three defective states are indistinguishable. The control's five outcomes determine whether this run observed any improvement in the final documents.

**Budget and stop.** One paired replay, two leaf sessions, four scored checker invocations, no resampling, model API charges outside this session, product edits or live deployment. Stop after scoring those outputs. Instrument checks on the initial copies are separate from the four scored observations. No variation of age, wording, project size or model. The candidate receives more instruction and a tool; their individual contributions cannot be separated. The coordinator knows the scoring key. Reviewers receive neither the key nor the other arm's output.

[Exact run](runs/001/README.md)
