# Decision revision coverage

## 2026-12-10 — Can a change of direction leave an obsolete instruction in current use?

### Evidence

At ai-skills revision `902d986`, the [shared decision trigger](../../../shared/every-task.md) applies when an agent recognizes a conflict with an accepted decision. The [revision procedure](../../../plugins/lusona/references/revisions.md) preserves rationale, requires a user ruling on consequential changes and calls for finding dependent records. It gives no inventory or completion test for that search. The [purge inventory](../../../plugins/lusona/skills/purge/SKILL.md) records coverage for a requested cleanup. An ordinary revision does not trigger it. Current [conformance cases](../../../evals/loop-conformance/rubric.md#decision-revised) already exercise partial revision and a superseded choice.

Read-only case inspection used the sibling svc-lusona.ai working tree at HEAD `0a399dc77`, including untracked ADRs. Paths below are relative to that checkout. Git HEAD alone will not reproduce the snapshot.

- The Dec 9 detection ADR was the tenth in this series. The Dec 10 application split was a subsequent change. In `docs/lusona/notes/pqc-migration-discovery-product.md:845–923` the project reports 23 items, amendments to eight of the original nine ADRs, then 16 further conflicts and another three in independent review. These are the project's reported results. I did not rerun those reviews.
- Tested whether the latest text of the tenth ADR directly links every affected Dec 7 ADR. Enumerated the nine `docs/lusona/adr/20261207-*.md` files and matched their basenames to inline Markdown link destinations in the Dec 9 ADR. Five matched. Two omitted files carry amendments from that register in their own text (entry points, item 21, line 80 and Java method references, item 22, line 220). This tests direct outgoing links in the current copy only.
- Tested the current handoff against the authoritative files. The product notes still list “the nine proposed ADRs” and ask the founder to decide each one (lines 1013–1014). Counting the nine Dec 7 files by their Status headers yields five proposed, three accepted and one superseded. The later split ADR explicitly retires the proposed portal API while carrying one unresolved tenancy decision forward. Following the handoff literally would reopen settled work. This is a current contradiction even if all 23 original resolutions were correct.
- Scope matters. The checkout contains 147 top-level ADR Markdown files and 195 top-level spec Markdown files. Mandatory rereading of all of them for every conversational turn would be a different proposal. No runtime trials, timing measurements or comparison to other tools were performed.

### Conclusion and proposed correction

The workflow specifies what to do with a known conflict. It cannot establish which documents an agent omitted. The observed handoff contradicts the decision owners. The case does not establish context length as the cause.

1. Start a revision when a requirement, constraint, ownership boundary or accepted direction changes, including when earlier work is still proposed. Write the prior and proposed claims and identify the decision owner. Keep the new direction proposed until its authority is established.
2. Generate a sorted inventory from the working tree, including untracked records, legacy paths and specs regardless of age or queue state. Include ADRs, decision-bearing specs and notes, product, queue, current handoffs, and other project-designated contract sources such as accepted visual references. Exclude the archive. Include accountable external owners for known references outside this boundary. Links and search terms prioritize review. An unlinked or unclassified record stays in the candidate set until reviewed or explicitly scoped out with a reason.
3. Review in batches. For each record record its path, content fingerprint and disposition: unaffected (reason), historical only, affected (passage and action), or unresolved (owner and dependency). For a mixed ADR, identify the particular clause and what still applies. Correct derived instructions under existing authority. Take genuinely changed commitments to the user together. Keep former decisions and rationale visibly historical. Continue unaffected work.
4. Before resuming dependent work, regenerate the inventory and compare it to the saved review. New or edited records require examination of their current text, including whether edits introduce further dependencies. A changed direction invalidates coverage for the old question. An omitted, unreadable or unresolved dependency keeps affected work open. A later session resumes from these records. The helper can certify coverage and freshness. Whether two passages conflict still requires judgment.

### 2026-12-10 experiment and current handoff

The [paired replay](../evidence/2026-12-10-decision-revision-coverage/runs/001/README.md) supports a mechanical coverage and freshness check on a bounded set of records. It showed equal document accuracy for the two procedures. At the time of this trial, the broader inventory design and its operating cost in mature projects were open questions. The user authorized this trial. The user accepted the direction on 2026-12-10. The [change spec](../specs/20261210-decision-revision-coverage.md) owns the agreement and current handoff.
