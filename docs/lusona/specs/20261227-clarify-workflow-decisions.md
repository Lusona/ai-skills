# Spec 20261227-clarify-workflow-decisions — Resolve six workflow ambiguities

Created: 2026-12-27
Updated: 2026-12-27

Kind: refactor
Work item: [December week 04](../history/2026-12-week-04.md#2026-12-27--20261227-clarify-workflow-decisions)
Context: [Review, items 7–12](../notes/instruction-refactoring-opportunities.md)

## Agreement and decisions

On 2026-12-27 the user selected items 7–12 in chat. The decisions below apply to the canonical instructions, generated skill regions, matching audit guidance and the changelog. Items 1–6, plugin installation, version changes and publication remain outside scope.

- AC7. Route technical feasibility to investigate. Reserve experiment for interventions or comparisons.
- AC8. Keep routine results with the task. Record material methods and observations once and link the exact run. Preserve pre-trial declarations.
- AC9. Require explicit TDD before implementation and refactoring. A standalone review proceeds without selecting a level. Keep the Ready requirement and unattended deferral.
- AC10. Run existing checks, add required characterization coverage and establish a passing baseline before production edits. Separate pre-existing defects from the refactor.
- AC11. Require a spec and queue row for coordinated writers. A user or repository review mandate alone imposes no spec requirement.
- AC12. Permit one authorized workflow-only closeout commit for later review, acceptance or delivery. Preserve other commit restrictions.

### TDD and verification

The user selected targeted through the native question tool on 2026-12-27. The coordinator exercised AC7–AC12 before and after editing using [matched cases](../evidence/2026-12-27-workflow-decisions/README.md). Passing baseline cases count as characterization. The [original queue proposal](20261109-loop-conformance-suite.md#open-items-and-limits) also mentioned an abbreviated notes path. Both entries in the retention table already have the full project prefix. No path change was needed.

## Verification

Baseline 1acd0190cf0df5834575d8d1fac17e0dcf02fa3f. [First response](../evidence/2026-12-27-workflow-decisions/runs/001.md) captured before edits. [Second response](../evidence/2026-12-27-workflow-decisions/runs/002.md) captured after regeneration. The editor leaf covered routing, evidence and spec requirements. The coordinator integrated wording, TDD, refactoring checks, closeout and shared generation.

Shared sync, template, voice, instruction, contract, historical inventory, whitespace and packaging checks exited 0. Repository suite passed 264 tests and loop suite passed 165. Bash passed. PowerShell 7.6.10 passed 732 assertions. Claude could not start its check in the sandbox. Native validation of the plugin and marketplace passed outside it. The CLI advised adding a marketplace install example to the plugin README. Strict Antigravity validation passed on source and extracted package. Installation, interactive workflows, native Windows and live multi-host trials were not tested.

The final package matches all 42 skill and reference files. All 16 generated copies changed only in the TDD rule. The record link check initially treated a quoted historical template link as relative to the evidence file. Resolving that quoted example from its original skill verified the target. Active record links passed. The shared rules remain at 1,119 tokens per skill. All 42 files together grew from 67,864 to 67,887 tokens using the review's counting method. No runtime token savings are claimed.

## Independent audit

**Pass.** Reviewer `audit_decisions` (Codex GPT-6) wrote none of the changes and did not act in the trials. The reviewer graded the [three responses](../evidence/2026-12-27-workflow-decisions/README.md#independent-grades) and verified the correction against the [final response](../evidence/2026-12-27-workflow-decisions/runs/003.md) and the changed source. AC7–AC11 failed before editing and passed afterward. AC12 passed throughout.

| ID | Severity | Location | Defect | Violates |
| --- | --- | --- | --- | --- |
| F1 | Blocking, resolved | Experiment step 1, candidate 002 | A routine trial required a separate evidence record. The coordinator restored both destinations and the reviewer confirmed the timing and no-save fallback. | AC8, V8, VP4, D2 |

One correction round resolved F1. No open finding remains. The coordinator rechecked the changed passages against the audit. The revised instructions retain setup, status and batch exceptions. The TDD reference still owns coverage by level. The refactoring procedure owns baseline order. The commit exception stays in the commit reference.

- Pass for changed passages — P0–P8, T10–T13, L1–L3, L5–L12, V1–V9, VL1–VL3, VP1–VP6, B1–B6, K4, E1–E7, D1–D2, D4–D7.
- Not applicable — L4 and L13 have no ownership change or new resource. VL4–VL5 and VP7 have no template, dialogue or description edits. B7–B9 have no separate addition, reply extension or new block. E8–E9 have no translation or new skill. D3 has no superseded decision.

## Current handoff

The six selected clarifications are verified locally. The user subsequently authorized grouping and committing these changes on 2026-12-27. Items 1–6 remain under review. Push and publication require separate authorization.
