# Spec 20261227-reduce-workflow-reference-reads — Reduce workflow reference reads

Created: 2026-12-27
Updated: 2026-12-27

Kind: refactor
Work item: [December week 04](../history/2026-12-week-04.md#2026-12-27--20261227-reduce-workflow-reference-reads)
Context: [Instruction review, items 1–6](../notes/instruction-refactoring-opportunities.md)

## Agreement

The user requested implementation of items 1–6 on 2026-12-27. Keep the rules for implementation, TDD, review, delegation, lifecycle, records and replies. Only the amount and placement of text read at existing triggers changes. Preserve the direct resource links and shared-source generation in the [layout decision](../adr/20261111-skill-file-layout-and-shared-sources.md). Include canonical sources, affected links, package tests, change records and changelog. No new runtime, release, installation or commits.

## Accepted decisions and checks

- AC1. Remove the template catalog from the record lookup guide. Preserve the paths, legacy compatibility and access to all 13 templates elsewhere.
- AC2. Keep helper discovery and shell rules in naming. Load both revision procedures before writing a review file or running either revision command, including on resume. Preserve the schema, helper behavior and existing link destinations.
- AC3. Before a coordinator reply, read the introduction and only the example matching its status and next action. Preserve five examples, the reply form and leaf routing.
- AC4. After each routine result, read only Assignment results, Evaluate results and Task lifecycle. Recheck applicable guidance when inputs change. Preserve reconciliation after every result.
- AC5. Make general and legacy lookup and changed objectives explicit in the shared triggers. Remove equivalent local repetitions. Preserve narrower product, feature map, decision and conflict cases.
- AC6. Remove the queue's skill column. Preserve state meanings, transitions, routing and coordinator-only writes.

## Execution

Targeted TDD selected by the user through the native question tool on 2026-12-27. Exercise the packaged lookup, schema separation, shared triggers and state table before editing (AC1, AC2, AC5, AC6). Check actual example and delegation reads in matched scenarios (AC3, AC4). The [trial protocol](../evidence/2026-12-27-reference-reads/README.md) defines the controls and positive cases.

After the baseline, delegate the record and queue reference changes. Integrate shared triggers and examples, regenerate the skills, and check the resulting package against all six criteria. Require passing repository checks and an independent audit. No runtime or billing claim follows from counting text.

## Verification

At 1dd9775, the four package tests failed on the extra template links, embedded schema, repeated local links and third state column. The same tests passed on both candidates. The [trial record](../evidence/2026-12-27-reference-reads/README.md) links the responses and fetch logs for the [baseline](../evidence/2026-12-27-reference-reads/runs/001.md), [first candidate](../evidence/2026-12-27-reference-reads/runs/002.md) and [corrected candidate](../evidence/2026-12-27-reference-reads/runs/003.md).

The repository suite passed 268 tests and the loop suite passed 165. The Bash helper checks and 732 PowerShell assertions passed on Linux. Shared sync, skill template, voice, instructions, contract, baseline rule inventory, packaging, whitespace, Claude plugin and marketplace checks and strict Antigravity source and extracted package validation passed. Claude suggested adding an installation line to the plugin catalog README. Installation, live interactive behavior, native Windows and Windows PowerShell 5.1 were outside this text change and untested.

### Source checks

- AC1–AC2. All 13 former table entries retain callers. The plugin catalog lists all 16 templates. A scratch check initially equated those counts. After correcting that assumption, all links and three moved anchors resolved. The two procedures match the original bytes. Shell guidance and helper discovery remain in naming.
- AC3–AC4. The five example bodies, reply form and coordinator and leaf duties remain intact. The original result validation, malformed and blocked returns, changed-input verification and cleanup rules remain. Recheck relevant sections on changed inputs.
- AC5–AC6. Removed 13 equivalent lookup clauses and eight objective clauses. Other local instructions match the baseline, including product, legacy feature, decision and conflict cases. The shared block has 400 words. The state table lost only the third column. Routing, transitions and the coordinator's write authority remain unchanged.

### Independent audit

The independent reviewer `audit_reads` checked the diff from 1dd977520f46b6ac18b89e7594a54b70301f69df, untracked resources, trial artifacts and verification evidence under the [skill audit](../../skill-audit.md). Scope includes existing skills, both shared regions, moved and changed references, the plugin catalog and changelog. AC1–AC6 record the user's decisions on scope and read triggers. Other edits shorten the wording without changing the rules. The setup, status and batch exceptions still apply.

| ID | Severity | Location in first candidate | Defect | Violates |
| --- | --- | --- | --- | --- |
| F1 | Blocking, resolved | A line 1 and B line 115 | Restricting every result to three sections prevented rechecks when inputs changed. | VP4, D2, AC4 |
| F2 | Blocking, resolved | A line 9 and C line 3 | The lookup rule covered all reuse but left creation and maintenance implicit. | L6, VP4, D2, AC5 |

Locations A–C in order

```text
shared/every-task.md
plugins/lusona/references/delegation.md
plugins/lusona/references/files.md
```

Result after one correction round — **pass**. The reviewer checked the regenerated skills, changed triggers, TDD wording and third trial. No open findings. The three sections apply after each result. Changes to routing, ownership or independent review inputs trigger additional reads. Record creation, maintenance and legacy use are explicit.

- Pass for changed scope — P0–P8, T10–T13, L1–L3, L5–L13, V1–V9, VL1–VL3, VL5, VP1–VP6, B1–B6, B8, K1–K7, E1–E8, D1–D7.
- Not applicable — T1–T9, T14, VP7 and E9 have no new skill, exception or description. L4 has no reference crossing the one-skill threshold. VL4 and G1–G5 have no template or helper edits. B7 and B9 have an existing shared block change.

## Current handoff

The six changes are verified locally. The corrected trial passed all four cases. The [fixed comparison](../evidence/2026-12-27-reference-reads/README.md#fixed-text-comparison) saved 1,762 tokens for the specified routine read. The matched trial including a revision used 28 more tokens. Each audit finding and the scratch count assumption took one correction round, zero consecutive rounds without progress. The user subsequently authorized grouping and committing these changes on 2026-12-27. Push and publication require separate authorization.
