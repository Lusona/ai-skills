# Instruction refactoring opportunities

## 2026-12-27 — Lusona 3.4.0 at 1acd019

**Start with the duplicate template table.** All 13 targets have other links in the plugin. Removing the table saves 328 tokens on each full read of the record guide. Resolve the feasibility routing conflict separately so an agent gets one next action.

The user requested a review and list only. These are proposals. No instruction, queue, or accepted decision changed. The installed refactor skill was 3.3.0. The findings concern the 3.4.0 checkout.

Status on 2026-12-27: all 12 items below were applied in commits `a299c9b` to `290edb0`. The [decisions spec](../specs/20261227-clarify-workflow-decisions.md) and the [reference reads spec](../specs/20261227-reduce-workflow-reference-reads.md) own the results. The proposals and the proposed first change below are historical.

### Token costs

The 16 skill files contain 41,638 tokens. Each includes 640 tokens of shared task rules and 479 of reply instructions. The two sources account for 17,904 tokens across the files (43.0%), excluding marker comments. **One skill carries 1,119 shared tokens.** Moving unchanged text between generated regions does not reduce the cost of reading it.

For one illustrative refactor with no revision and no remaining action, count the skill plus one full read each of delegation, retention, files, naming and completion. The six texts total 10,986 tokens. Applying proposals 1–3 to that selection leaves 9,218 tokens, a difference of 1,768 (16.1%). This comparison excludes new trigger text, tool output, caching and repeated reads. It measures source text only. A host that still loads entire files will not realize the section savings.

| Priority | Proposed change | Tokens excluded in this example | Constraint |
| --- | --- | ---: | --- |
| 1 | Remove the Templates heading and table from the record guide. | 328 | Keep the path table, compatibility sentence and direct links at each use. |
| 2 | Read the revision inventory and saved-review schema only for those commands. | 944 | Keep command discovery, shell selection and naming instructions available. A revision still needs both procedures. |
| 3 | Read the completion introduction and the example matching the reply. | 496 | The example for complete work with no next action takes 86 of 582 tokens including the introduction. Keep all five examples available and preserve the inline reply form. |

Source locations for 1–3, in order

```text
plugins/lusona/references/files.md:29-47
plugins/lusona/references/naming.md:3,80-108,121-178
shared/final-reply.md:1-19
plugins/lusona/references/completion.md:3-55
```

**4. Specify what to reread after a delegated result.** The guide calls for reading it after each result and also permits reusing unchanged instructions. For a routine return after dispatch, the Assignment results, Evaluate results and Task lifecycle sections total 1,237 of 2,455 tokens. Reading those sections would avoid 1,218 tokens per full reread replaced. Recheck routing, ownership or review requirements whenever their inputs change. Keep lifecycle reconciliation after every result. No savings apply when the agent already reuses the text.

```text
shared/every-task.md:1,19
plugins/lusona/references/delegation.md:3,9,38,92-167
```

**5. Merge only equivalent read triggers.** All 16 skills repeat a local record lookup trigger. Ten have the same 31-token bullet. Eight have the same 23-token follow-up revision bullet. The shared Records sentence covers only scoped work, epics and revision reviews for lookup. First cover general lookup and legacy records there and name changed objectives in Decisions. Then remove redundant bullets. Keep distinct product, legacy feature map and conflict-reporting cases. The shared block has 397 of 400 allowed words. Replace wording before adding any. Do not count all 18 bullets as savings on one invocation.

```text
shared/every-task.md:5,9
plugins/lusona/references/files.md:3
plugins/lusona/references/revisions.md:3-4
plugins/lusona/skills/refactor/SKILL.md:54-55
plugins/lusona/skills/map-capabilities/SKILL.md:52
plugins/lusona/skills/purge/SKILL.md:47,73
```

**6. Remove the queue table's Owning skill column.** It names review where reviewers can only recommend a state, and lists only implement for Doing although refactor also enters Doing. Removing the column saves 85 tokens. Keep state meanings, transition conditions and the coordinator's exclusive write authority. Check whether readers depend on the column for routing before removal.

```text
plugins/lusona/references/queue.md:12-18,25-30,49-52
plugins/lusona/references/delegation.md:18
```

### Conflicts and ambiguous instructions

**7. Give technical feasibility one route.** Architect directs unknown feasibility to investigate, then offers experiment or investigate. Experiment excludes feasibility. Use “For unknown feasibility, ask investigate to test one bounded question. Use experiment to evaluate an intervention or compare alternatives.” A diagnostic probe can still be part of an investigation.

```text
plugins/lusona/skills/architect/SKILL.md:61,71,116
plugins/lusona/skills/experiment/SKILL.md:3,58
plugins/lusona/references/workflow-guide.md:59-61
```

**8. Specify when a second evidence record is required.** The retention table implies every investigation needs one. The evidence guide exempts routine probes. Keep routine results with the task. For material decision evidence, save methods and observations once, then link the exact run from the owning record and explain the decision there. Preserve the experiment's pre-trial declaration.

```text
plugins/lusona/references/retention.md:30-39,76-81
plugins/lusona/references/evidence.md:9-11,18-19,68-77
plugins/lusona/skills/investigate/SKILL.md:78-83
plugins/lusona/skills/measure/SKILL.md:76-78
plugins/lusona/skills/experiment/SKILL.md:71-77
```

**9. Name the actions that require an explicit TDD level.** “Only define and plan” can interrupt a standalone review. The opening sentence names implementation and omits refactoring. Require a selected level before implementing or refactoring. A standalone review can report missing evidence without requesting a new selection. Preserve the selection needed for Ready and the batch deferral rule. The queue already flags the refactoring ambiguity.

```text
shared/every-task.md:11
plugins/lusona/references/tdd.md:7-13,33-38
plugins/lusona/references/queue.md:38-40
plugins/lusona/skills/review/SKILL.md:51-53
plugins/lusona/skills/refactor/SKILL.md:117
plugins/lusona/skills/batch/references/authority.md:35-38
docs/lusona/work.md:14
```

**10. Define the refactoring baseline before changing production code.** “Before the first edit” conflicts with adding missing characterization coverage first. Run existing checks, add required missing coverage against unchanged behavior, then record the passing baseline before the first production edit. If an existing defect blocks verification, pause dependent edits and propose separate work. The refactoring assignment does not authorize a bug fix.

```text
plugins/lusona/skills/refactor/SKILL.md:39-41,67-70,76-78
plugins/lusona/references/tdd.md:27,33-38
```

**11. Make the spec requirement unambiguous for coordinated writers.** Multiple coordinated writers require independent review. The words “what it affects” leave the spec requirement unclear when coordination is the sole trigger. The earlier rule explicitly included this case. Use “Require a spec if the change would require independent review even without a user or repository mandate.” Keep the list of triggers in delegation. Confirm that interpretation before changing the rule.

```text
plugins/lusona/references/delegation.md:71-74
plugins/lusona/references/retention.md:48-53
docs/lusona/notes/rule-inventory-34186da.md:877
docs/lusona/notes/skill-rewrite-drafting/reference-destinations-a.md:157
```

**12. Put the closeout exception in the commit rule.** One sentence prohibits follow-up commits solely for workflow records. The next requests one after later review, acceptance or delivery. Combine them into one rule permitting a single authorized closeout commit for those late updates. Preserve repository prohibitions and separate delivery authority.

```text
plugins/lusona/references/commits.md:7-10,21-27
```

### Verification and next action

Counted each UTF-8 source independently with tiktoken 0.14.0, `o200k_base`, using `encode_ordinary`. Counted shared sources without generation markers. Compared exact local bullets outside generated regions, including the bullet and newline. Resolved every template table target against other skill and reference links. Three read-only reviews covered policy, records and skill text. The coordinator checked the cited rules and counts against the checkout.

Shared synchronization, skill template, voice, instruction, contract and historical rule inventory checks passed. Packaging 3.4.0 passed, including link and manifest checks. These checks cover the original sources. No candidate was installed, tested interactively or measured in a live session.

**Proposed first change** — With implementation authority and a selected TDD level, start with item 1. Use targeted checks for the 13 links, record lookup, compatibility and packaging. Changes to shared rules or mandatory reads need a recorded decision. Preserve explicit TDD, question handling, scoped delegation and required next actions.

```text
docs/skill-audit.md:195-203,259-266
```
