# Service and story context

Read before retrieving project records for a service or story, including a handoff or assignment.

## Select before reading

- Use the user's current service or story. For a continuation, use the unambiguous selection in the continuation directive or handoff. Prefer a named story within a service. Resolve conflicting selections before proceeding.
- Apply the selection to every project read, including skill instructions to read the queue, product, agreements, evidence or diffs. Filter locally **before** returning tool output. Never load the backlog and then summarize it.
- Keep project instructions and standing preferences. Overall status and explicit whole-queue requests still cover the whole project. Keep active and parked items separate. A required revision review still inventories and checks every required path. Keep unrelated review content out of scoped assignments.
- For a story in a project without service classifications, use its existing owning record and queue rules. To detect classifications, test for `lusona:work` in the queue without printing any lines. An explicit service request still needs a scoped lookup.
- If ambiguity changes what to read, resolve it without widening the view. Ask for the missing identifier only when that fails.

## Run the lookup

Resolve the loaded plugin's [Bash](../scripts/work-record.sh) or [PowerShell](../scripts/work-record.ps1) helper. Pass the absolute project root.

```text
context PROJECT_ROOT story S7
context PROJECT_ROOT story S8 service Index
context PROJECT_ROOT service Search
context PROJECT_ROOT service Index Import
```

1. Use the story ID, exact title or owning record path. IDs take precedence. Pass exact service names as separate arguments. When the user names both, include the services after the story. On a switch, run the new selection before reading further.
2. Use the returned items in project order. Keep parked items separate. Count each ID once, even when items share a record.
3. Follow the prerequisite IDs through the blocker summaries. Report each once with owner, state and effect on the next action. A prerequisite grants no authority to work on it.
4. Use the selected product, agreement, decision and handoff excerpts. Recover the epic goal, constraints, contribution and open concerns, including those without stories. Keep sibling details out.
5. On exit 2, use only the supported facts. Report each missing fact, the action it affects and who can resolve it. An unknown prerequisite cannot establish readiness. Continue independent authorized work.
6. On exit 1 or an unavailable reader, report the prerequisite for retry. Never fall back to an unfiltered read. A successful lookup establishes neither authority nor completion.

For checks beyond the returned excerpts, limit tool output to the exact item, evidence or change under assessment. When you cannot isolate it, report the gap.

## Maintain one queue

In projects using service selection, classify work during authorized updates. Keep legacy projects usable without backfilling them. Never infer membership, dependencies or ownership from a directory name alone.

Append a single JSON comment inside the final cell of each classified row. Keep the standard table columns. Use one physical line per row.

```markdown
| Filter results | Ready | Match by region | Wait for S8 <!-- lusona:work {"id":"S7","services":["Search"],"needs":["S8"],"record":"specs/20261201-filter.md","epics":["epic-discovery"]} --> |
| Index regions | Doing | Index all regions | Verify imports <!-- lusona:work {"id":"S8","services":["Index","Import"],"needs":[]} --> |
```

- Give each item a stable, unique `id` using letters, digits, underscores, dots or hyphens. Preserve it across state changes and parking. Give selected work items under one agreement distinct IDs.
- List affected `services` with the owner first. Put the blocker and its effect in the last column. Name prerequisites by ID in `needs`. Use `[]` for confirmed none. Omission means unknown.
- Use `record` for the owning file and `records` for additional agreements, decisions, execution records or batch handoffs. Use Markdown files directly in `specs/`, `notes/`, `plans/`, `batches/` or `adr/` under `docs/lusona/`. Omit absent links.
- When reusing a parent agreement, name it in `record` or `records`. Mark its goal, constraints and selected concerns in place. Reserve `epics` for linked IDs in the Epic overview.
- On an Epic overview row, include its ID and services, even for services with concerns lacking a story. Link the exact ID to `notes/<epic-id>.md` in the Epic cell. Put the comment in the Goal cell.

```markdown
Find nearby events <!-- lusona:work {"id":"epic-discovery","services":["Search","Index"]} -->
```

## Mark the passages to include

Mark passages in the product brief, epic notes and selected records. Put each marker alone on a line. Use one selector per block. Never nest blocks.

```markdown
<!-- lusona:scope {"items":["S7"]} -->
Show events in the chosen region. The owner selected strict TDD.
Check S8 before starting. Implementation awaits authorization.
<!-- lusona:end -->
<!-- lusona:scope {"services":["Search"]} -->
C4 proposes a fallback for regions with no events. No story covers C4.
<!-- lusona:end -->
```

Use `{"all":true}` only for facts applying to every reader of that record, such as an epic's combined goal.
Put story-specific facts under `items`, including its contribution, criteria, authority, TDD source and current handoff.
Unmarked text stays outside the view. Report missing decisions or evidence instead of presuming the excerpts are complete.

## Update and resume

- When authorized, edit the existing row or block by exact identity. Preserve unrelated text, order and batch membership. Recheck the selection after edits. A lookup changes no records.
- When a prerequisite closes, verify its history and evidence before removing its dependency from open work. Keep the evidence reference with the dependent item.
- In the current handoff and continuation directive, name the exact selection. Give each leaf only its assigned excerpts, constraints, decisions, authority, TDD source and blockers. Keep shared updates with the coordinator.
- Recheck current records on resume. A change of view does not change authority, TDD, selection for execution or priority.
