# Decision revisions

Read when input contradicts an accepted decision or changes a requirement, constraint, ownership boundary or direction, including a proposal.
Also read before applying a follow-up that changes the objective, or resuming work under a recorded revision.

## Follow-up input

- Treat a follow-up request as a scope change to the current objective, not as a new objective. Preserve progress and apply the change.
- A follow-up replaces the objective only when it cancels or replaces it explicitly, or requests an incompatible one.

## State the conflict

New input includes a requirement, a specification, a measurement or an experiment result.

- Do not reject the new input because an accepted decision exists.
- Do not continue as if the decision did not exist.
- State the previous claim, its status and source, the new direction, the conflict and the affected assumptions.
- Write the same statement in the reply and in the owning record. When saving is prevented, state it in the reply only.
- As a leaf, return the statement to the coordinator. Do not ask the user.

## Revisit with the user

1. Identify who can change each affected clause. Use the conversation and existing authority.
2. Treat the owner's latest instruction as the ruling when it specifies the new outcome. Replace only conflicting terms. Do not require the owner to cite the old decision or confirm the change again.
3. Treat suggestions, requests for advice and new evidence as inputs to a decision. If intent or authority remains unclear, keep that part proposed. Record the question and who can decide it.
4. Ask only for the missing decision, with options and a recommendation. In an unattended batch, defer the affected item and its dependents instead.
5. Record whether the decision is kept, revised in part or superseded. A ruling alone does not authorize implementation. Continue unaffected work within existing authority.

For example, the schedule owner chose Monday. “Send it on Friday instead” changes the day. “Should we send it on Friday?” invites a recommendation.

## Record the outcome

Record every outcome in the record that owns the decision: the decision list of a spec, an ADR for a consequential architecture decision, or notes.

| Outcome | Record |
| --- | --- |
| Kept | The decision, the conflicting input, the date and the source of the answer. |
| Revised in part | The changed clause, new text, date and source. Keep the replaced text and its rationale, marked as revised. Identify surviving clauses and their status. |
| Superseded | Mark the old decision superseded, with the date, source and a link to the replacing decision. Keep its rationale. |

- The source names who decided, when and through which channel, for example "user, 2026-11-11, native question tool".
- Do not delete superseded text or rationale.
- Preserve surviving proposals as proposed. Do not mark a proposal accepted without authority.
- For a partial ADR revision, mark only the replaced clauses. Do not mark the entire ADR superseded.
- For a full ADR replacement, set `Status: superseded` on the old ADR and fill `Superseded by`. In the replacing ADR, fill `Supersedes`.
- Record the outcome before work that depends on the decision continues.

## Review coverage

Start a revision review when a direction changes or such a change remains proposed.
Skip the inventory for a clarification that changes no assumption and needs no reconciliation.
Do not run it for unrelated work without a revision.

1. As coordinator with write authority, save one review file at `docs/lusona/notes/<revision-id>.json` using the schema in the revision commands reference that the skill's Records rule links. Use a distinct ID per revision. Keep the path and ID when resuming.
2. Link that review from the owning decision and each affected current handoff. Record the previous claim, new direction and source of authority. State when authority remains pending.
3. Declare the project's designated contract files. Use `revision-inventory` and `revision-check` to identify the records and current fingerprints. Include unlinked, untracked and legacy records regardless of age or queue state. Exclude the archive.
4. Inspect the current contents of each outstanding path. Use links and searches to prioritize, not to exclude records. Identify passages that depend on the changed assumption, including dependencies introduced by edits.
5. Reconcile the records and assignments within existing authority and write ownership. Correct derived instructions within that authority. Refer new commitments to the decision owner. Keep queue, batch record and shared handoff changes with the coordinator.
6. For each path record the disposition, reason and fingerprints from the version inspected. If you edit it, inspect the resulting content and get its new fingerprint before attesting. Do not use a fingerprint alone as review evidence.

| Disposition | When to record |
| --- | --- |
| `reconciled` | Current instructions agree with the ruling. Name the affected passage and action taken. For a partial revision, identify replaced and surviving clauses. |
| `unaffected` | The record has no dependency affected by this revision. Explain why. |
| `historical` | The record retains history, not an instruction for current work. Check that readers cannot mistake its old claim for a current decision. |
| `unresolved` | A dependency needs a decision, correction or missing input. Name its owner and the work it blocks. |

- When the proposed direction lacks required authority, mark its owning record unresolved in the review.
- Record known dependencies outside the inventory in the owning record. Use `unresolved` in its review until the dependency is reconciled.
- A surviving proposal need not block revision coverage unless its answer blocks reconciliation. Hold work that requires the proposal's acceptance.
- As a leaf, return review findings and needed corrections outside your ownership to the coordinator. The coordinator maintains the review file.
- In read-only work, report conflicts and needed corrections rather than editing records. When saving is prohibited, report what remains unverified and who must record it.

## Verify and resume

1. As coordinator, compare the resulting instructions with the owning decisions, including the status of retained proposals. Check meaning separately from the mechanical check.
2. Point each affected handoff to the decision owners for current status and unanswered questions. Do not repeat obsolete decisions or ask again for settled answers.
3. Finish record edits, header stamps and handoff edits. Run `revision-check` again. Reinspect any paths whose reviews the final edits invalidate.
4. Before resuming dependent work, run the saved review again even after a previous pass. When the ruling or source scope changes, update the review and resolve the resulting outstanding paths.

| Check exit | Next action |
| --- | --- |
| 0 | Coverage and freshness pass. Resume dependent work only when meaning is reconciled and the work is authorized. |
| 2 | Review outstanding paths, correcting or recording blockers. Confirm removals and review new paths after renames. |
| 1 | Correct the reported input or inspection failure, or report why the check cannot run. |

When a record still states a superseded decision, follow the revision and correct or report that record.
Until reconciliation passes, hold dependent work. Report the unresolved paths, owners, blocked work and next actions.
Continue unrelated authorized work when its independence is established.
