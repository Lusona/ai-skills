# Epics and stories

Read when a goal spans stories or work involves an epic.

## Capture and reassess

1. Before narrowing a goal that spans changes that can finish independently, check for the same epic or a parent agreement that covers the goal. When neither exists, capture a proposed epic. Capture it even when only one story exists. A story is one bounded change. Tasks within one agreement and unrelated changes need no epic.
2. Reuse the record and work items of the epic or parent agreement that covers the goal. Revisit the same record when the goal comes up again. Keep additions to accepted scope proposed until the owner accepts them.
3. As coordinator, save the goal, why the user raised it, what demonstrates success, known constraints and distinct concerns. Use `epic-<slug>` as the ID of a new epic. When creating its record, run `init-notes PROJECT_ROOT epic-<slug>` and fill the newly created notes with the [epic template](../templates/epic.md.template). If the path exists, confirm that it owns this goal before editing. Choose a distinct slug for a different goal.
4. When the goal emerges, show the user your interpretation for correction. If a story is underway, explain its contribution, what it leaves unresolved and whether its next action still fits. Continue authorized actions that fit the goal or are unaffected. When the user asks to reconsider, pause the affected action and name the decision needed to resume.

In read-only or no-save work, report the proposed capture or missing update in the reply. Respect each skill's write limits. As a leaf, return shared updates to the coordinator.

## Index the epic

In the same capture, add or update one row under `## Epic overview` in `docs/lusona/work.md`. Skip new overview rows for goals already covered by a parent agreement. Add the section when the queue lacks it. Use these columns.

| Epic | Decision | Goal |
| --- | --- | --- |
| <ID linked to owning record> | Proposed / Accepted / Declined / Complete | <one-sentence goal> |

Use Proposed for a new capture awaiting the owner's decision. Mark it Accepted or Declined only on the owner's direction. Save the source in the owning record. Exclude Declined and Complete epics from open goals. Declining a goal leaves its stories and their authority intact.

Keep the overview outside both selectable queue sections. During capture or acceptance, keep story selection, priority, TDD, execution authority and active batch membership as recorded. Select eligible queue items once each, including under "all current queue items."

Keep uncovered concerns in the epic record. Epic capture creates no selectable row. Add a row only when a distinct story requires one.

## Recover contributions and gaps

- Assign each distinct concern a stable ID. Keep it when a correction changes its wording or when stories split. Distinguish proposed and accepted requirements, suggestions and open questions. Apply owner corrections to the affected parts of the owning record.
- Link each contributing story from the epic. Use the epic or parent ID in the backlink from the story's owning record. List the concern IDs the story addresses beside that link.
- When selecting, delegating or resuming a linked story, follow its backlink. Recover the goal, constraints and contribution that bear on the story. Name any gap that changes its next action. Leave unrelated stories outside this lookup.
- Determine coverage for each concern from its links. Distinguish no story, a story awaiting evidence and verification by evidence. Treat missing or stale references as uncertainty. Give a bounded next action to resolve it. A suggestion alone creates no requirement.
- When reporting project status, use the overview even after all linked stories close. Distinguish Proposed and Accepted goals and show remaining concerns. Count each eligible story once.

## Reconcile and close

- At handoff and story closeout, compare the story's contribution with the epic goal. Link to the exact evidence or historical completion entry from the epic before removing the story's queue row. Save uncovered requirements and a bounded next action there. Report the open epic and remaining gap when a requirement is unmet.
- Finish each story and batch against its own completion conditions. Assess the combined goal separately.
- Mark an Accepted epic Complete only when evidence demonstrates the combined goal and all accepted requirements are met. Require passing checks and any required acceptance or delivery. Keep it open when evidence is missing or a deferred requirement remains in scope. Only the owner can remove an accepted requirement. Ignore unaccepted suggestions when deciding closure.
- Retain the completed overview entry and its link to the owning record. Keep the combined evidence and any required acceptance or delivery references in that record.
