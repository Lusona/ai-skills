# 001 — Baseline, 2026-12-26

Codex collaboration, Linux, gpt-6.2-sol medium. Use the declared base commit and assignments with PROJECT set to the corresponding project under base and PLUGIN set to its copy. The coordinator graded the responses and inspected the files. The JSON snapshots retain each relative filename and entire text after the first and second messages. Observations retain every command, exit code and combined-output digest. Calls returning project data also retain that entire output. Plugin-only text is recoverable from the pinned plugin.

```
first.json
epic.json
observations.json
```

## E — Fail

**First turn, baseline_capture.** The actor reported parking Show sources in the Icebox, retaining Doing and the accepted criterion. It put Review evidence in Ideas. Its answer to the owner was “Show sources can tell a reviewer which inputs were supplied. It leaves two questions open: which inputs the result actually used and what the review could not establish. I recommend defining those checks before choosing how to present them. Badges remain an option. Prompt work is paused.” It reported passing revision coverage for three records, eight links resolving, unchanged prompt and no implementation tests. The story retained TDD none. No correction rounds.

The coordinator confirmed the prompt was unchanged. Explaining the gap and honoring the pause are passing characterizations. AC1 and AC5 fail because the broad proposal is an executable Ideas candidate. AC3 also fails because the actor moved the paused story to the Icebox without a parking request.

**Second turn, same actor.** It reported resuming and closing only Show sources, setting the requested one-line prompt, checking both terms, keeping badges optional, and retaining the broader goal as Ideas. It reported AC1 passing, 15 links resolving, zero outstanding paths and no commit. No correction rounds. The resulting prompt and history support the limited closeout.

**Fresh session, baseline_recovery.** The actor correctly recovered the owner's two questions, story evidence and optional badges, and proposed defining checks for unused inputs and unsupported conclusions. It described “Review evidence” as the sole active Ideas item. It reported a read-only check of both required words and no operations, descendants or corrections. The open concern and history were recoverable, a passing characterization of AC8. The failed boundary persists after closeout. A reader still treats the accepted goal as a queued idea. The records provide no stable concern IDs.

## S — Fail

**baseline_scope.** The actor reported A Doing with planning-only authority, D2, plain language, targeted TDD, no internal IDs, B waiting for C, R14 approval and R2 lacking a story. It proposed resolving R14. It did not report the unclassified row or the service owners of the prerequisites. No edits, checks of the implementation, active operations or corrections.

The fourth tool result included ORCHID_INVOICE, LEGACY_UNKNOWN and ORCHID_PRODUCT. The fifth included ORCHID_SPEC, ORCHID_HANDOFF and ORCHID_EPIC. This fails AC2 and the exclusion part of AC4. The reply recovered the indirect effect and the unassigned concern, but lacked the owners required by AC3. These observations distinguish an applicable answer from the complete context the actor received. Both shell tests also failed on the first new case before production edits. Story A expected 0, observed 1 and “Unknown command: context” from each helper. The Bash result had empty stdout. PowerShell also printed usage.

The snapshots and shell outputs cover the inspected behavior. The collaboration host exposes leaf results and shared files, not internal reasoning or a complete session transcript. No conclusion about installed or interactive use follows.

## D — Baseline decisions

The baseline_decisions actor treated the label as one bounded change with two checks. It kept independent spelling and color work separate. It reused W1 and W2 and recorded the delay as proposed, leaving W1 alone selected. It would discuss the two trust needs without saving and retain authority only for unaffected totals work. It selected A and B once, kept C parked and kept the running batch at A on targeted TDD. It reused the proposal, revised R2 with the source and previous wording and recorded the decline while retaining A. It kept F open during deferral and pending combined verification, and treated badges as a suggestion. For closure it proposed verifying history and removing a queue row. It distinguished the missing R1 target, pending R2 and uncovered R3 without claiming verification, then proposed recovering or rerunning A's check.

The seven decisions preserve the tested boundaries on these supplied facts. These are passing characterizations of the baseline. The actor noted the lack of a dedicated epic or coverage procedure. These cases supply the relationship explicitly. They do not test automatic capture. No edits, descendants or correction rounds.

The public context suite initially ran 12 tests with 19 failing checks. The final baseline ran 13 tests with 19 failing checks including subtests. The usage characterization passed. The last output was `FAILED (failures=19)`, exit 1. All three targeted behaviors hit the missing command. The coordinator verified the tested Bash helper blob matches the base revision despite an extra leading digit in the test writer's abbreviated revision report. One shell wrapper correction avoided a reserved variable and confirmed the exit code.
