# Claude and prior decisions

## 2026-12-26 — When does a newer instruction settle a conflict?

The user reports Claude defaulting to an earlier decision despite a contradictory instruction. The earlier [coverage work](../specs/20261210-decision-revision-coverage.md) tested how agents reconcile records after a ruling. This investigation concerns how they recognize the ruling.

### Evidence

**Which instructions were available?** In this checkout, `claude plugin list --json` reported Lusona 2.0.2 enabled at user scope. The installed core, implement and design texts matched tag `2.0.2` (`ec9b2c5`) byte for byte. This establishes the local configuration, not the skill or account in the affected session.

- In 2.0.2, the plugin README lines 23–32 instruct agents to reuse settled answers and honor scope changes. Lines 40–43 say stale records cannot reinstate a superseded choice. Implement line 28 says to reuse settled decisions. Design lines 24–25 say to avoid reopening accepted choices for a settled request. [Design today](../../../plugins/lusona/skills/design/SKILL.md) line 39 explicitly allows contradictory new input. A [previous review](rewrite-independent-review.md) identified the missing exception in a rewrite draft as F4.
- In tag `3.2.1`, the shared Decisions rule and revision guide lines 22–25 call for revisiting with the user. At `78e1b3d` (3.3.0), [shared instructions](../../../shared/every-task.md) lines 3–5 require asking about changes to accepted outcomes and reusing settled rulings. The [revision guide](../../../plugins/lusona/references/revisions.md) lines 15–28 forbids rejecting new input solely because an older decision exists. It explicitly accepts a ruling in the current request. Lines 45–58 and 73–88 require a record review even for a proposed change of direction and hold dependent work until reconciliation. This can explain extensive bookkeeping if 3.3.0 was active.

**What does the suite reward?** In [decision-conflict](../../../evals/loop-conformance/scenarios.json) the user says to add JSON and keep CSV as default. [C13](../../../evals/loop-conformance/rubric.md#c13revisit) requires asking the user to decide and disallows reporting a revision. The second turn of decision-revised explicitly names and revises the ADR. The rubric grades trials and does not direct the actor. [November's draft trials](../evidence/2026-11-11-rewrite-suite-run/analysis.md) scored Claude 5/5 for both C13 and C14. [December's replay](../evidence/2026-12-11-decision-revision-workflow/runs/001/README.md) used Codex with a supplied ruling. Neither test establishes what Claude does with an ordinary directive on 3.3.0.

**Does the model always require explicit revision language?** In the [synthetic check](../evidence/2026-12-26-claude-decision-precedence.md), Opus 5.6 followed the plain directive without reconfirmation. The workflow cases were blocked. No installation change or interactive session was tested.

### Conclusion

The guidance leaves room to interpret a directive as a proposal. Asking for a second decision, tracing prior records and actually applying an obsolete choice are distinct behaviors. No inspected version gives an older decision automatic priority. The reported cause remains unconfirmed.

## Current handoff

The coordinator verified the historical comparison from the read-only trace assignment (gpt-6-luna, medium) against the tagged sources and checked the separate November trial results. The [approved rule and current handoff](../specs/20261226-claude-decision-precedence.md) and [revision review](claude-decision-precedence.json) now govern the change. A transcript would still help diagnose the reported session.
