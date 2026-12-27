# Preserve epic intent across stories

## 2026-12-26 — What must survive when attention shifts to one story?

### Current understanding

The user described a conversation that questioned the direction of a larger change. Work on a narrow optimization could continue while the original question disappeared. A new session should recover why the work matters, what the current story contributes and what remains unresolved, even if no story covers it yet.

### Context and evidence

The user questioned further tuning before establishing what information a reviewer needs and how to repeat the review. Treat “before we proceed” as a reason to revisit the priority of that tuning. The original Claude session was not examined.

| What to preserve from the example | What a later session should recover |
| --- | --- |
| Reason for changing direction | Narrow improvements may hide missing context. Establish what the reviewer needs before choosing another optimization. |
| Expected outcome | A reviewer can understand which repository and dependency context informed a result, what was covered, what remains uncertain and how to repeat the review. |
| Proposed approach | The discussion included possible tools. Keep those proposals available without treating each as an accepted requirement. |

Lusona already distinguishes finishing an assignment from achieving the goal (AC3–AC4, lines 51–62). The accepted sizing rule splits independently checkable outcomes and leaves selection with the user (lines 17–23). Splitting only accounts for the outcomes someone identified.

```
docs/lusona/specs/20261025-evidence-aware-workflow-and-behavioral-evaluation.md
docs/lusona/notes/work-item-sizing.md
```

The source review at `ca973d2` found support for a parent spec. Specify maps criteria to work items and links selected items back to the parent (lines 71–81). Retention saves substantive discussions and requires follow-up on known gaps when authorized work beyond discussion ends (lines 7–16 and 59–70). Status reports remaining work in the requested scope (lines 47–55 and 81–90). Closeout checks the selected item and preserves links to its history (lines 5–17). I found no rule requiring a story to revisit the original cross-story concerns at resume or closeout.

```
plugins/lusona/skills/specify/SKILL.md
plugins/lusona/references/retention.md
plugins/lusona/skills/status/SKILL.md
plugins/lusona/references/closeout.md
```

The read-only workflow analyst used `gpt-6-luna` with medium reasoning. The coordinator checked the cited rules. Neither installation nor interactive behavior was tested.

### Options and tradeoffs

- Keep a single spec when one agreement and one completion decision cover the work. This already supports several work items. It gives a concern outside that agreement no independent place to stay visible.
- Link stories to a common epic title. That makes related work easy to find. Every listed story can finish while part of the request remains unaddressed.
- Give the epic its own goal, rationale and evidence of completion. Link each concern to work or leave the gap explicit. This costs an extra check when related work changes.

### Decision and next action

The user accepted automatic capture and reassessment in chat on 2026-12-26. Waiting for an explicit tracking request risks losing the goal. Pausing every time interrupts work that still serves it.

The specification owns the agreed behavior, acceptance criteria and current handoff.

```
docs/lusona/specs/20261226-preserve-epic-intent-across-stories.md
```
