# Verification of optional epic adoption

2026-12-26. The coordinator compared the 3.4.0 working tree before adoption with the updated setup workflow. The trial design, input reconstruction, results and plugin patches are recorded in the adjacent evidence index and four run directories. The current plugin content digest is `f4383b27efa1a57b35efd6ea9667b7295d07e32624d7f6b9a08e6251c7b04854`. Each patch rebuilt the corresponding frozen tree byte for byte.

## Repository checks

| Check | Observed result |
| --- | --- |
| Shared source, skill template, voice, instructions and contract | Passed. The first voice check found three imprecise qualifications. Replaced them with conditions, then the checks passed. |
| Rule inventory and skill validation | 22 files, 1,141 content lines, 1,167 inventory rows, no gaps. All 16 skills passed quick validation. |
| Test discovery and package tests | 264 repository tests passed, including package coverage. All 19 package tests also passed in isolation. The extended resource test had failed against the original setup because the local adoption reference was missing. |
| Conformance | 165 tests passed. The duplicate trial diagnostic is expected by the negative test. These suite tests do not run agent trials. |
| Bash and PowerShell | Bash behavioral checks passed. PowerShell 7.6.10 passed 732 assertions on Linux. Bash parsing, ShellCheck of the Bash scoped reader and PowerShell parsing passed. |
| Archive and links | The extracted 3.4.0 plugin matched the source. Package links and identity checks passed. The five READMEs, install guide, usage guide and changelog had 102 resolvable local file links. The adoption fragment also resolved. |
| Native validation | Claude plugin and marketplace passed. The CLI advised including a one-step marketplace install example in the plugin README. Installation guidance is separate. Antigravity strict validation passed on both source and extracted plugin. |
| Scope after adoption | Extracted Bash and PowerShell helpers returned identical service and story outputs. Orders retrieved S1, C1, C2, its goal, TDD choice and blocker without the unrelated markers. The other service had its own story and no refund content. |
| Project state | Matched every saved initial trial state to its snapshot and every final tree to its input plus recorded changes. Checked local link targets, history headings, scope comments, approval limits and unchanged unrelated bytes. |
| Boundaries inspected in the instructions | First use still creates the initial queue through the helper. A decline selects no grouping. Legacy-only setup still asks before directory creation. A missing queue in a preview is only proposed. The shared scoping rule still filters before the agent reads content. |

The coordinator ran these checks on Linux. Installation, live interactive host invocation, native Windows or Windows PowerShell 5.1, a real consuming-project migration and native-speaker review of translations were not tested. No claim about their behavior follows. The trials use simulated owner sessions and exact file comparisons. They do not estimate reliability across models or hosts. The approved scope includes no commit or publication.


## Independent review and skill audit

**Pass for 004.** The technical reviewer adopt_technical and skill auditor adopt_audit used gpt-6.2-astra high. Neither authored the change. They independently verified the source, scope, recorded trial results and repairs. This audit covers the existing setup skill, its local reference, the workflow guide, listings, translations, changelog and the extension of an existing package test. The owning agreement identifies the decision and source lines for each rule change. The source names below correspond to these paths in order.

```
docs/lusona/specs/20261112-add-setup-skill.md
plugins/lusona/skills/setup/SKILL.md
plugins/lusona/skills/setup/references/epic-adoption.md
docs/usage.md
```

| ID | Severity | Location | Defect | Violates |
| --- | --- | --- | --- | --- |
| A1 | Blocking | Original agreement 36, 71–73, 147–150, 422–424 in 002 | The initial revision left the original queue-only restrictions in force for approved adoption. | D3 |
| A2 | Non-blocking | Usage 60–62 in 002 | The guide required fresh approval for outstanding work even when already authorized. | No audit item. AC4 and AC6 |
| R1 | Non-blocking | Setup 97–99 in 002 | An existing indexed epic suppressed the offer for other stories. | No audit item. AC1 |
| R2 | Non-blocking | Adoption 10–12 in 002 | An empty queue provided no explicit route to earlier closed stories. | No audit item. AC2 |
| A3 | Non-blocking | Adoption 29, 34–35 and 41 in 003 | M2 proposed backlinks in completion history. M3 added them. | No audit item. AC5 |

All five findings blocked completion until addressed. A1 now distinguishes the original ordinary setup rules from optional adoption. Both agreements preserve the earlier rationale and legacy protections. A2 now distinguishes a valid pending approval from a changed proposal. R1 and R2 were corrected and rechecked in 003. M1 recovered the offer. M2 had previously recovered the goal without an explicit history instruction. The 003 audit remained undecided because of A3. In 004, M2 proposed one-way links and M3 preserved all historical bytes. Both reviewers confirmed the correction and no remaining findings. Each finding required one correction round with zero consecutive rounds without progress.

| Items | Disposition | Check or reason |
| --- | --- | --- |
| P0–P8 | Pass | Optional routing, earlier decisions, approval, observed evidence, continuation and next actions. The setup exception delays capture until approval. |
| T10–T14 | Pass | Size and ordered inputs, read triggers and local saving exception. Its authority and date are recorded. |
| L1–L3, L5–L13 | Pass | The new procedure has a single skill consumer. Direct links, triggers, catalog, references and packaged paths resolve. |
| L4 | Not applicable | No shared resource moved between one consumer and multiple consumers. |
| V1–V9, VL1–VL3, VP1, VP3–VP7 | Pass | Instructions and voice checks cover the revised triggers, outputs and exceptions. One local procedure owns adoption. The shared epic format remains authoritative. |
| VL4, VL5, VP2 | Not applicable | No template, example-dialogue exception or change involving the defined qualifiers. |
| E1–E8 | Pass | Targeted tests, wording review, matched trials, reviewer independence, disclosed limits, unchanged skill count and five README listings. |
| E9 | Not applicable | No new skill. The existing setup discovery and linked-resource tests ran. |
| D1–D7 | Pass | Owning agreement and queue, decision and clause inventory, revision check, preserved rules, canonical sources and current 3.4.0 entry. No publication. |
| T1–T9, B1–B9, K1–K7, G1–G5 | Not applicable to this change | No new skill, shared block, helper command, contract change or template. Sync, contract, helper, template and package checks still ran. |

No open findings, omitted required checks or unresolved interpretations.
