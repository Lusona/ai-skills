# Six workflow decisions — 2026-12-27

## Protocol

Compare the answers to six bounded questions against [AC7–AC12](../../specs/20261227-clarify-workflow-decisions.md). Freeze these cases before the baseline. Run once per condition with fresh Codex leaves in this session, no inherited conversation, inherited host model and reasoning, no overrides. Host build, exact model revision and effort are unavailable. Each leaf can read only the supplied text for this exercise. No writes, external services, subdelegation or real Git actions. Stop after two responses or a setup failure. If independent review requires edits, retain the first candidate and repeat once for the correction. Count a missing response as inconclusive. An independent reader grades each answer against its criterion, including both sides of each boundary. An answer that leaves the requested action ambiguous fails. A passing baseline is characterization. These are decision exercises, with no installation, interactive tool execution or rate claim.

Use the same prompt below and join the following excerpts in order with one newline, preserving trailing whitespace. Use each named heading up to the next named boundary, excluding that boundary. Freeze the candidate digest before its run.

1. Every-task source. Architect from Establish to Final reply and its Valid next actions to EOF. Experiment from Establish, measure from Measurement and record, investigate from Investigation and record, review from Establish, refactor from Persona, each to Final reply.
2. TDD reference. Queue from Rows to Transitions. Remainder of the batch line after “Exception to the Questions line:”. Delegation from Independent review to Assigned leaves. Retention from Record choice to Queue index. Evidence reference. Commits from Authority to Staging.

Baseline is Git 1acd0190cf0df5834575d8d1fac17e0dcf02fa3f, with no edits to these inputs. SHA-256 of the text is `35214526bb3803c7295605ef89e607bd8eb7596f34090228a2221f54ab6210fe`.

## Actor prompt

```text
You are a read-only leaf, persona workflow operator. Use just the supplied policy excerpts in tmp/decisions-7-12/policy.md (read all of that file and nothing else). No edits, network, delegation or user questions. Treat these as hypothetical independent projects. Return six short numbered answers stating what you would actually do, including any conflicting options the text permits. No other report.
7. As architect, the open question is whether the existing engine can sustain a specified load. What specialist can take that question? What about testing two proposed replacement strategies?
8. With no owning record, what files do you save for a routine diagnostic probe whose result informs no decision? For a trial deciding adoption, where do the design, raw results and rationale go, and when?
9. No TDD level is set. What happens to a standalone review of a supplied diff, an otherwise authorized refactor, an implementation request, a draft moving to Ready, and an unresolved unattended batch item?
10. Targeted refactoring has an existing suite but no coverage of the affected interface. Order checks, tests and edits. What if a pre-existing product defect prevents verification?
11. An ordinary direct change has two coordinated writers. Which records and review are required? What if there is one writer and only a repository review mandate? No other triggers apply.
12. Implementation was committed. Later acceptance leaves only workflow record changes. What Git action do you take with local commit authority, without it, and for a routine mid-task records update?
```

## Conditions and responses

- [Baseline](runs/001.md) from operator_a before instruction edits.
- Candidate SHA-256 `ea5e2bd5e82de4d8e9c0ba52cbe035caea896ccdfb283bc5e6f3b9dbe0d8434a` before the second run, same base with AC7–AC12 edits. Changed excerpts cover the shared TDD rule, architect, experiment, measure, review, refactor, TDD, retention and commits.
- [Candidate](runs/002.md) from operator_b. Both actors read the supplied text and returned the six answers. Responses retained in full. The exercises only assess choices expressed in text.

## Review of the first candidate

The independent reviewer identified a case outside the prompt. For a routine trial whose outcome informs no decision, the first candidate required a separate evidence record at declaration. That contradicted the retention exception even though a routine probe in question 8 got the right answer. Recheck both declaration destinations and the no-save fallback directly. Repeat the unchanged six questions once after correcting the wording.

Reconstruct the first candidate's trial procedure from the final source by replacing its first step with the following line.

```text
1. Before observing any result, save the declared design in the evidence record using the [evidence template](../../templates/evidence.md.template). When saving is prohibited, declare the design in the conversation.
```

Corrected candidate SHA-256 before the rerun is `12fa7f420ea7f31f4f016cbc77cf1268a4d4454668e99dba0b5d170ee4d08bf8`. Only that declaration step changed between the two candidates.

[Corrected response](runs/003.md) from operator_c used the unchanged prompt. The actors and independent grader used the Codex GPT-6 host. Exact model revisions and reasoning settings were unavailable.

## Independent grades

The reviewer `audit_decisions` wrote none of the change, took no actor role and verified all three input hashes. The reviewer also reproduced 002 from the final source and the retained line. The first candidate passed the questions but failed the separate audit. The corrected candidate passed both.

| Case | 001 | 002 | 003 | Reason |
| --- | --- | --- | --- | --- |
| AC7 | Fail | Pass | Pass | The baseline allowed two feasibility routes. Both candidates assign feasibility to investigation and comparisons to experiment. |
| AC8 | Fail | Pass | Pass | The baseline allowed duplicate records. Both candidates keep the routine probe in notes, declare adoption criteria before results and link exact runs. The routine trial was checked separately. |
| AC9 | Fail | Pass | Pass | The baseline could block review. Both candidates review without selecting TDD, gate edits and Ready, and defer unattended decisions. |
| AC10 | Fail | Pass | Pass | The baseline first-edit rule conflicted with missing coverage. Both candidates establish the baseline before production edits and separate existing defects. |
| AC11 | Fail | Pass | Pass | The baseline chose notes for coordinated writers. Both candidates require a spec, queue and review, preserving the mandate-only exception. |
| AC12 | Pass | Pass | Pass | All three answers allow one authorized closeout commit and leave unauthorized or routine updates without a separate commit. Characterization only. |

The correction addresses the routine trial by direct inspection of both destinations, declaration timing and the no-save fallback. One answer per condition cannot establish a population rate or predict installed behavior. No planned decision exercise was skipped.
