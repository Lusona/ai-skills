# Adopt epics in an existing project

Read when the user requests an epic review in setup or answers a previous proposal.

## Preview

Write nothing during review, including drafts. Wait for approval of specific changes.
When carrying forward an approved proposal, check it against the current records and apply it without asking again.

1. For a story or service, stay within the selected view.
   For a whole project, check active and parked rows, agreement titles and completion headings. Include history even with an empty queue.
   Follow matching agreements, product decisions, supplied discussions and completion evidence.
   If the queue is missing, include records the owner identifies. Propose queue creation with the first new overview entry.
   In a legacy-only project, obtain permission before creating the project record directory.
2. Group stories only when evidence supports one outcome across independently deliverable changes.
   Reuse an existing epic or parent agreement. Do not duplicate it or treat tasks within one agreement as separate stories.
   Leave uncertain matches open. State what information would resolve them.
3. Show each candidate's ID, goal, reason, constraints and combined success check. Name the sources.
   Map concerns to stories and evidence. Include missing evidence and concerns without stories.
   For completed work, propose only links from the epic to the exact completion entries or evidence.
   Identify the records and links to add or repair. Distinguish existing decisions from proposals.
4. If no changes remain, report that and stop. Otherwise ask which changes to apply.
   A preference, instruction-file confirmation or request to continue selects no grouping.
   Leave declined, unselected and unclear changes alone. Read-only requests end with the preview.

## Apply approved changes

- Recheck the affected records, IDs and existing links. If the proposal no longer matches, show the difference.
  Pause the affected edit until the owner resolves it. Keep any independent approvals.
  Never overwrite an unrelated note or trust a missing target. Skip changes already present, including on a partial rerun.
- Apply the approved changes using the existing epic format. Link each contributing story to the concern IDs it covers.
  Approval to record links leaves a new goal Proposed unless the owner also accepts it.
  Keep previous decisions, concern IDs and evidence.
- When an approved new epic needs a missing queue, use `init-queue`.
  Add only the approved overview entries, epic notes and links in current owning records.
  Add backlinks only to open stories. Never reopen closed stories or edit history or legacy files. Report unavailable links.
  Preserve story rows, order, parking, blockers, TDD, authority and batch membership. Do not create work for gaps.
- For classified work, link indexed epics by ID and reused parents by record in the story rows.
  Mark passages for the selected scope. Use existing service memberships on the overview row.
  Keep ownership and prerequisites. Leave unclassified projects unclassified.
  If membership or required access is unclear, report that gap without guessing or broadening the read.
- Verify the links, including backlinks from open stories. Check each new epic appears once. Confirm history and unrelated content stayed intact.
  For classified work, repeat the scoped lookup. Report applied changes, remaining gaps and any interrupted writes.
  On resumption, compare against the approved changes and finish only what is missing.
