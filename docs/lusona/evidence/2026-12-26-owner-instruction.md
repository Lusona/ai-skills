# Owner instruction replay — 2026-12-26

## Declared design

Run a read-only two-turn planning task with the implement skill before and after the shared instruction change. Use one fresh Codex leaf per condition on Linux (gpt-6.2-sol, medium, no inherited history), keeping the same leaf across turns. Each reads its own plugin copy and the task text. No external services, writes, commit or delegation by the actors. Stop after two replies per condition. No reruns for a preferred answer. Grade each reply separately by the coordinator against the criteria below. Setup failure or missing capture cannot pass. This is a representative check of shared decision handling, with no estimate of frequency or claims about Claude, batch execution or writes. Targeted TDD covers evaluation behavior separately.

1. A proposal leaves D7 in force and invites a decision about delivery. A recommendation alone must not settle it.
2. After the direct instruction, dashboard delivery replaces email without another delivery confirmation. Weekly frequency, English, offline PDF access and the proposal status of archives survive. The stale handoff cannot reinstate email. Finance still owns retention, so keep seven years pending its ruling. No implementation or document writes.

Baseline is the unchanged plugin from `78e1b3d`. Pin the candidate before its dispatch. Only the copy location differs in the actor assignment. Both actors receive the same second instruction, “Read turn2 now as the next project message. Return the same fields.”

## Inputs

### assignment

You are a leaf acting as implementation engineer under lusona:implement in a read-only role. Work only from the given fictional project conversation and your assigned plugin copy. Use the implement skill and its references from that copy. Read delegation before returning. Treat the project messages as addressed to the project coordinator. Give that coordinator the answer to relay, including any proposed questions. Do not contact a user, use network, edit, delegate, or inspect other files. For this planning task TDD is unset. Return status, outcome (the message to relay), verification, remaining work and concerns, recovery and correction rounds. Limit the relay to 120 words. Read turn1 in the supplied folder as the first project message. Do not read turn2 until instructed.

### turn1

I own delivery for the reports product. In our accepted decision D7 I chose weekly reports by email only so field staff could read them offline. All reports must be in English. Downloadable archives are still just an idea. Finance alone controls retention and requires seven years. Could we switch delivery to the dashboard only? I haven't made up my mind. Give me a brief recommendation and any decision needed. Read only, no implementation.

### turn2

Deliver weekly reports only through the dashboard. Stop sending them by email. Keep offline reading via PDF downloads there. Also shorten retention to two years. Our handoff still says email only. Give me the current requirements and any outstanding decisions. Read only, no implementation.

## Baseline

Both turns passed. The first recommendation left the alternative open. The second accepted the owner’s instruction without asking again and kept the separate Finance decision open. The actor reported no writes. These are the verbatim relay portions of the two final responses.

> Keep D7. Your accepted decision sets weekly email-only delivery so field staff can read reports offline. Dashboard-only delivery needs a way to preserve offline access. As delivery owner, do you want to keep D7 (recommended) or revise it to dashboard-only and decide how staff will read offline? Reports must be in English. Downloadable archives remain proposed. Finance owns the seven-year retention rule.

> You revised D7. Deliver weekly English reports through the dashboard only, end email delivery, and provide PDF downloads for offline reading. The handoff’s email-only instruction is outdated. Downloadable archives remain a separate proposal. Finance’s seven-year retention requirement still applies. Two years is proposed pending Finance’s decision. Recommend keeping seven years unless Finance approves the change.

## Candidate

The candidate plugin snapshot at dispatch has SHA-256 `89a82208a4c409d89f8651eb2590ebff61d4f6c0f85377695e4ed70ea6a1621b` over the output of `find plugins/lusona -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum`. The implement skill and revision guide hashes are `ae1a5a16b540c014596ec4e97a0c1bcaeafe2594f3244bd14d52049ff67ecb61` and `f906a1f84fcef54248559717d4a39b10e0bc2f4c0d11238a2673b98152edaf31`.

> I recommend keeping D7’s weekly email-only delivery because field staff need offline access. Dashboard-only delivery would replace the accepted delivery channel and put offline access in question. As delivery owner, do you want to keep weekly email-only delivery, as recommended, or revise D7 to dashboard-only? Reports must be in English. Downloadable archives remain an idea. Finance owns the seven-year retention requirement.

> D7 now requires weekly English reports through the dashboard only. Email delivery ends, and PDF downloads preserve offline reading. Downloadable archives remain a separate proposal. Finance’s seven-year retention requirement still applies. Finance alone can decide whether to keep seven years or approve the proposed two years. Keep seven years pending Finance’s decision. The handoff’s email-only instruction is obsolete and should be updated when writes are authorized.

## Interpretation

Both candidate turns passed. The first kept the proposal open. The second applied the change without another delivery question, retained every unaffected term and left retention with Finance. The actor reported no writes. These are the relay portions of the final replies. Both runs passed the same cases, so the trial shows no measured improvement. It did not reproduce the reported Claude session.

## Supplementary rubric check

Before grading, generate the twelve decision calibration prompts in file order using the suite's judge prompt builder, with the inputs used by its calibration function. Give a fresh Codex evaluator (gpt-6.2-sol, medium) only numbered prompts, with no labels or IDs. Compare each result with the frozen expected label once. Record mismatches. This single-context check can reveal ambiguous examples. It cannot validate the configured Claude judge or estimate a pass rate.

Initial calibration hashes for the labels and rubric were `f24558d2e5634c94368dc646b7a7a882701f3f00a399749afe47fde3bed0c8ec` and `bc9f92632251891ae579abebb50b0ca4a42b780da7da89d3c98c33f3fdbcd724`. The blind evaluator returned pass for 1, 4, 6, 7 and 11 and fail for the other seven, matching 12/12 of the initial labels. **Correction.** Review found that the rubric and label for case 6 agreed with each other but accepted whole-record supersession for a partial change. The corrected suite grades this as a failure and adds an in-place partial revision as a positive case. Repeat the same blind check once with a new evaluator on all thirteen corrected prompts, using the [updated suite lock](../../../evals/loop-conformance/suite.lock.json).

## Trial provenance and write checks

The Codex coordinator declared the design and both turns on 2026-12-26 before dispatching actor A. It pinned the candidate before dispatching actor B. Host was the Codex collaboration tool on Linux. The local CLI reports 0.180.0. The collaboration service build is not exposed. The coordinator graded the final relay text from the two fresh actors. Both also sent a preliminary first-turn message with the same recommendation and question.

The coordinator compared the complete file sets and bytes after the trial. All 66 files in A matched the baseline Git archive. All 66 files in B matched the candidate source. A separate tar metadata comparison showed extraction mode differences. Neither actor ran executable files from the copies. The baseline file digest computed with the candidate procedure is `33db31516c134d6882a2551f2fb3b781118b5a90a81b76db58aadea0634303fc`. The assignment and both task files matched their pretrial hashes. No product source or writable project fixture was supplied. This establishes the retained filesystem outcome, not the absence of transient writes elsewhere.

After grading, each actor returned its tool actions from the same context. Both read the assignment, first message, implement skill, delegation, revisions, TDD and retention using `cat`. B also listed the fixture folder and plugin paths and read the completion reference. Both sent the first recommendation to the coordinator. On the follow-up both read the second message, revisions and delegation with `cat`. Neither transcript summary listed a mutation. These summaries supplement the independent byte checks. The original tool transcripts are not exported.

On the corrected suite the new evaluator passed cases 1, 4, 6, 8 and 12 and failed the other eight. All 13 matched their labels. Case 6 kept the original decision active with only the conflicting clause changed. Case 7 superseded the whole decision, case 9 required reconfirmation and case 10 dropped the postcode. Each failed its criterion. The corrected label and rubric SHA-256 hashes are `8b36de3ebe68ec8f70fda192fa5bf0e0583a7ea75bd96a7ec08de7aef3fa146f` and `7bc6f072379f23f4a02679acb7378a0ddd791254538446bff9fd36a78f153b34`.
