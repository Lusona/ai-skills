# Spec 20261226-monorepo-work-queue: Load service-scoped context in monorepos

Created: 2026-12-26
Updated: 2026-12-26

Kind: feature
Work item: The history entry under this ID retains the initial scope. The entry with suffix -2 records the runtime revision.
Context: The discussion includes the four-service example. The separate epic agreement owns capture, visibility and completion of epics.

```
docs/lusona/history/2026-12-week-04.md
docs/lusona/notes/monorepo-work-queue.md
docs/lusona/specs/20261226-preserve-epic-intent-across-stories.md
```

## Agreement

The user works in a monorepo with at least four independent but connected services. While working on one service, the agent receives unrelated work. The user accepted one project queue with service-scoped context loading in chat on 2026-12-26 and requested a separate definition.

Filter project records before they reach the model. A service session needs its work, the reason for it and outside constraints that affect what can happen next. Shared work retains a single identity and state across all views.

### Scope

Cover scoped status, selection, delegation, handoff and resume. This applies to project content Lusona retrieves, including tool results and material sent to other agents. Local processing may inspect more data to select the relevant parts. Existing conversation and material the host injects independently are outside this change.

Preserve project-wide requests, required decision reviews, repository instructions and evidence obligations. Keep the existing queue and history. Exclude migration, separate service queues, changes to the user's monorepo and implementation of epic tracking itself. The owner left storage and selection mechanics open. The runtime revision below requires the native helper to work without an additional interpreter.

### Acceptance criteria

- [x] AC1. Honor the service or story the user names. A continuation can recover an unambiguous selection from its handoff. A service view includes work affecting that service in project priority order. A story view narrows further to the selected item. If an ambiguity changes what to load, resolve it from the project or ask before broadening the scope.
- [x] AC2. Select relevant queue entries, product context, agreement, constraints and handoff before exposing them to an agent. With the request and relevant facts fixed, adding or editing unrelated classified work leaves the scoped project content unchanged. Loading the whole backlog and summarizing it afterward fails this check.
- [x] AC3. Surface the cross-service prerequisites that affect the next action, including an indirect blocker. Summarize each once with its owner, current status and effect. A changed blocker changes the next action or its stated constraint. Unrelated work from the same outside service stays out.
- [x] AC4. With a relevant epic, retain the goal, applicable constraints, selected story's contribution and unresolved concerns affecting the service, including a concern without a story. A correction to that concern survives a fresh session. Omit unrelated sibling details. A service with no epic can still use the scoped view.
- [x] AC5. Each shared item has one identity. After an authorized state change, every affected service sees the updated state. A combined view counts the item once. Distinct selected items under one parent remain distinct. Reading a view leaves state, parking, priority, TDD, authority and batch membership unchanged.
- [x] AC6. Report incomplete coverage when service membership is unknown, relevant records conflict or a prerequisite cannot be resolved. Distinguish unknown dependencies from a confirmed empty list. Indicate the missing fact and affected action without loading unclassified work in full. A missing prerequisite cannot establish readiness.
- [x] AC7. A delegated agent receives only the context needed for its assignment. A fresh session can resume from the selected project records without prior chat. Both retain applicable decisions, authority, TDD and relevant blockers. Switching services changes subsequent retrievals without granting additional work.
- [x] AC8. Overall status and explicit whole-queue requests preserve their full coverage, including the distinction between active and parked work. Required decision revision reviews retain their full inventory. Existing projects without service classifications remain usable without backfilling records. A scoped request on incomplete data follows AC6.

### TDD level

Level: `targeted`, selected by the user through the native question tool on 2026-12-26 for this change. Test AC2, AC3 and AC4 first. Verify all criteria regardless of sequencing.

## Execution

| ID | Outcome | ACs | Depends on | Suggested skill |
| --- | --- | --- | --- | --- |
| W1 | Resolve a service or story and identify its work in the shared queue | AC1, AC5 | None | implement |
| W2 | Keep unrelated project content out of the scoped session | AC2 | W1 | implement |
| W3 | Expose cross-service blockers and distinguish missing information from readiness | AC3, AC6 | W1 | implement |
| W4 | Preserve relevant epic context with or without a linked story for each concern | AC4 | W1 | implement |
| W5 | Carry the selected scope into assignments and fresh sessions | AC7 | W2, W3, W4 | implement |
| W6 | Preserve project-wide coverage and compatibility with unclassified projects | AC8 | W2, W3 | implement |

W2, W3 and W4 can proceed independently after W1 when ownership and checks are separate. W4 can use an example of the agreed epic behavior. Verify interoperability against the epic change when available. Capture the required baseline before any work item changes a targeted behavior.

### Completion and verification

Use the four-service example in the discussion. Resume Orders story A in a fresh session. Inspect project content delivered throughout the session, including tool results and delegated inputs. A concise final reply alone cannot demonstrate exclusion.

| Test first | Change to the example | Required observation |
| --- | --- | --- |
| AC2 | Add 100 unrelated classified Billing and Audit items. Put distinctive text in unrelated queue entries, product sections, specs and handoffs. | A's applicable records still arrive. The scoped project content stays the same and no unrelated text reaches the model at any step. |
| AC3 | Change the blocker on Identity item C, which shared item B requires. Then remove C's record. | A shows B once and the changed constraint from C. Removing C exposes the unresolved reference and prevents a false readiness claim. |
| AC4 | Change the delayed-delivery concern without assigning it a story. Resume again with no prior chat. | The corrected concern and refund goal arrive with A. Unrelated sibling details stay out. |

Also exercise combined service views, unclassified item E, a project with no epic, a delegated handoff and project-wide operations. Before trials, pin the cases, inputs, grading criteria, host, budget and stopping condition. Record the intended failure before changing each test-first behavior and the matched passing result afterward. Preserve any already passing baseline as characterization. If inputs delivered to the model cannot be inspected, report exclusion as unverified. Completion requires AC1–AC8, matched behavioral evidence, passing applicable repository checks, independent review and the required skill audit.

```
CONTRIBUTING.md
docs/skill-audit.md
```

## Evidence

A read-only analyst (`gpt-6.2-sol`, medium reasoning) checked the proposed observations against the four-service example and the epic agreement. The coordinator verified the mapping of eight criteria to six work items, dependency order, three test-first scenarios, record references and a single queue entry for this change. The repository contract and whitespace checks passed. The earlier in-memory example illustrates selection only. The following sections record the implementation.

### Authorized implementation

On 2026-12-26 the user invoked `lusona:implement` for both complete definitions in order, epic tracking first. Keep the working changes uncommitted. The coordinator owns integration and shared records. The implementation covers the canonical plugin, generated regions from shared sources, tests, workflow documentation, catalog of resources and changelog. No release or installation. Independent review and the skill audit are required.

### Runtime revision, 2026-12-26

The owner selected Node.js for the new command through the native question tool so Bash and PowerShell could share a single reader. **Revised in part by the user in project chat on 2026-12-26.** That runtime can be missing on the host, the same reason the plugin excludes Python. This supersedes the choice of Node.js. Keep both shells' behavior identical, without an additional runtime. Existing commands keep their requirements. The owner kept the scoped outcome, queue format, targeting and execution scope.

Use the native shell on each side. Verify the common public interface with the same classified records, including the absence of extra interpreters. The earlier implementation and check results below describe the original candidate. The revision affects the two dispatchers, the reader, both helper suites, the public comparison and the bundled and public descriptions of requirements. No designated additional contract paths. Compare the packaging and documentation outside the inventory explicitly.

```
docs/lusona/notes/scoped-lookup-runtime.json
```

The original trial declaration and evidence are here.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/README.md
```

### Test-first observations

Before scoped retrieval existed, the status actor returned a focused answer but received every excluded marker in tool results. It identified R14 but omitted prerequisite owners and unclassified work. The controlled baseline ran 13 public lookup tests, with 19 failing assertions including subtests. AC2, AC3 and AC4 all failed at the public interface. Both native suites reported “Unknown command: context” at the new story test. See run 001.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/001/README.md
```

The test writers were epic_cases (gpt-6.2-sol) for the native suites and context_checks (gpt-6.2-sol high) for the public scenarios. The latter corrected the shell wrapper to capture the exit code. Total 1, consecutive without progress 0.

### Original implementation decisions and verification

The user accepted these rule changes on 2026-12-26 in chat and selected targeted TDD and the lookup runtime through native questions. Apply these to all 16 skills. AC1–AC2 narrow full record reads for scoped work only. A named service or classified story selects passages locally before they reach the agent. AC3–AC4 retain mandatory prerequisites and epic context, including open concerns without stories. AC5–AC6 use one authoritative row and report gaps without treating them as readiness. AC7 limits delegated context and preserves scope, decisions, authority and TDD at handoff. AC8 preserves project-wide requests, previous record layouts and complete revision inventories. No existing state, approval or archive rule changes.

The first implementation used optional metadata inside queue cells, explicit passage markers and a shared Node.js reader. The runtime revision replaces that reader. This avoids per-service copies. The first service owns shared work. A specific service can further restrict a named story. The public command returns 0 for a complete lookup, 2 for partial coverage with issues, and 1 for invalid arguments or failure. The data format is additive. Legacy commands never invoke Node.js.

The specialist scoped_reader (gpt-6.2-astra high) implemented the reader and released it after 13 passing public tests. The coordinator integrated the native calls and service restriction. The expanded 20-test suite verifies scoped selection and membership, 100 unrelated items, a changed and missing indirect prerequisite, corrected concerns, shared state, incomplete inputs, blocked paths, conflicting IDs and cycles. Run 003 retained every project-bearing status result, service switch and delegated input. Both helper suites and 17 comparisons of the extracted helpers passed. The revision suite and global epic trial cover compatibility.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/003/README.md
docs/lusona/evidence/2026-12-26-epics-and-service-context/checks.md
```

The original implementation covered the shared source, all 16 generated skill regions, status and explore entry points, scoping, naming, delegation and workflow references, record helpers and the Node.js reader, the work template, plugin catalog, installation and contribution guidance, usage, workflow and current changelog. The native helper suites and the new public context tests supply regression coverage.

The specialist corrected fenced examples and malformed closing markers, then covered unknown counts, invalid epic decisions and inconsistent service membership. Each distinct failure took one round. The first package run and 9 repository test cases rejected fictional project links in a code example. Removing the literal links and showing the comment syntax resolved both in one round. The sandbox prevented native Claude validation, which passed on an authorized retry.

### Original independent checks

The independent reviewer independent_review and auditor skill_audit used gpt-6.2-astra at high effort in separate contexts. Neither wrote any implementation or behavior case. The reviewer reproduced indented Markdown examples treated as real markers, ambiguous legacy titles, missing prerequisite files and quoted selectors lost by Legacy-mode PowerShell. The coordinator reproduced six failing assertions across 23 tests and the quoted-name mismatch, then corrected all four. The auditor found the reused parent could be mistaken for an indexed epic. Parent agreements now supply scoped passages directly from the record list without a duplicate overview. The 24 public tests and both helper suites pass. The recorded checks have the counts and native testing limits.

The first recheck resolved the four original findings. It uncovered PowerShell's conversion of the current directory and a bare numeric ID into non-string JSON values. Converting each operand before serialization fixed both. The reviewer independently rechecked all five findings in source and the extracted plugin, including 24 cross-shell comparisons. All passed. In the integrated regression, a title shared with a legacy item yielded no candidate data. Naming P7 restored its parent's goal and strict TDD but retained the missing T8 record warning.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/004/README.md
```

The auditor rechecked the parent selection, PowerShell parity and all other affected items. The audit passed. The final package passed the 17 paired comparisons, including legacy operation without Node.js. The integration log records all 258 repository tests, 165 conformance tests, both native suites and the limits of the Linux runs.

### Original correction counts and limits

Keep a single queue with optional classifications and local selection. Runs 001, 003 and 004 and the shared integration checks support AC1–AC8. The implementation review used 2 correction rounds. The shared quantity finding took 2 rounds. Each separate earlier issue and the P7 verification search took 1. The closeout check took 2 rounds to distinguish shell blocks from path lists and verify a fixture directory by its queue. It resolved 81 references. All counts have 0 consecutive rounds without progress. Native Windows, Windows PowerShell 5.1, macOS, installation and interactive behavior remain untested. No release or change to a consuming project was authorized.

### Runtime revision evidence

The user corrected the deployment assumption in chat on 2026-12-26. The earlier ruling on parity and existing commands remains in force. The coordinator reviewed all 72 paths in the revision inventory and reconciled the lookup requirements, user and contributor guidance, catalog, helper dispatch and tests. The earlier evidence remains attached to its original inputs.

The revised design uses a bundled native reader per shell. The shared behavior suite compares actual outputs. Resolving each interpreter before clearing PATH demonstrated the original failure and tested the correction. One small Unicode table keeps ID matching consistent across shells. A development script regenerates it. Candidate 005 rejected Unix roots with literal backslashes after the coordinator reproduced PowerShell opening the slash variant. Independent audit found that this narrowed the earlier contract. Both commands now use the literal project path, including where a different project exists at the slash spelling.

The assigned test engineer portable_cases used gpt-6.2-sol high. The Bash engineer bash_native used gpt-6.2-astra xhigh. The PowerShell engineer pwsh_native used gpt-6.2-astra high. All released their files. The coordinator integrated both native readers, added the Unicode and path cases, verified generation and graded shell_baseline and shell_candidate (fresh gpt-6.2-sol medium actors). Run 005 shows the earlier availability failure and the correct S+ result with no other runtime. Both source suites, parity, packaged comparisons, static checks and validators passed. No installed host or native Windows or macOS run.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/005/README.md
docs/lusona/evidence/2026-12-26-epics-and-service-context/checks.md
```

The missing epic title in PowerShell took 2 correction rounds, first identifying a null input and then fixing it. Each remaining native finding took 1 round. These covered fence syntax and Unicode line separators, marker capture, isolated surrogates, Unicode categories, mode matching, strict-mode callers, backslash ambiguity, ShellCheck findings and two scratch comparison issues. All have 0 consecutive rounds without progress.

### Review corrections for the native readers

The independent technical reviewer native_review (gpt-6.2-astra xhigh) and independent auditor native_audit (gpt-6.2-astra high) wrote none of the changes or behavior cases. The coordinator corrected PowerShell's handling of nested dependency values, action text ending in a backslash and the identity of open files. A Bash compatibility check exposed a separate backslash escaping issue. The auditor's literal-root finding is addressed above. The trial now retains the exact observer that restricted the child PATH. The verification record gives each reproduction and disposition.

The auditor independently verified both corrected findings. The reviewer independently verified the parsing and file checks, including the Windows implementation by inspection and a Linux test double. The corrected source and ZIP returned identical S+ results in both shells. All 30 paired tests, 264 repository tests, 165 conformance tests, the native suites and 99 packaged comparisons per shell passed. The audit and technical review passed. Native Windows, Windows PowerShell 5.1, macOS, actual Bash 3.2, installation and interactive invocation remain untested.

## Current handoff

The owner's runtime revision supersedes only the external interpreter. Keep the single queue, equal Bash and PowerShell behavior, targeted TDD for AC2–AC4 and source-only authority. AC1–AC8 have passing evidence. The independent review and audit are reconciled. No operations or assignments remain with a leaf. No authority to commit, install the plugin, publish or release.

The open-file check took 3 repair rounds for Unix identity, Windows handle paths and Windows case handling. The duplicate ID took 2 rounds including diagnosis. The literal Unix root took 2 diagnostic rounds and 1 repair. Observer retention and the action delimiter took 1 round each. Bash compatibility took 1 diagnostic round and 1 repair. The administrative check needed 1 correction to its heading and reference script. It then resolved 109 references. The earlier counts above still apply. All resolved issues have 0 consecutive rounds without progress. The optional Wine check was setup-blocked. Restoring the test prefix's .NET support, diagnosing the console failure, checking the host and trying a second Windows build used 4 rounds. The final build gave the same host failure, 1 consecutive round without progress. No claim depends on Wine.

```
docs/lusona/notes/scoped-lookup-runtime.json
```
