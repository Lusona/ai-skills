# Epic continuity and service selection

## Declared design, 2026-12-26

The two approved specifications name the observable outcomes and targeted checks. The baseline is the plugin at `ca973d27d8e8a57fd99082d5f43c39b0cc858ad0`. Each candidate uses a private copy of the canonical plugin pinned before dispatch. Run on Linux using fresh Codex collaboration actors, gpt-6.2-sol at medium effort without inherited conversation, working only on fictional project copies. The collaboration build is not exposed. The coordinator grades the returned results and project artifacts independently. No external services, commits, changes outside the copies or delegation by actors. A setup failure is inconclusive. Retain failed attempts.

- **E.** Give a new actor the review project and first owner message, then the second message in the same context. Use implement. After each turn keep the project contents. In a new context, use status on the resulting records, with only the overall question. Require a proposal visible separately from executable rows before acceptance, both concerns and rationale retained, badges optional, fit and missing work explained, and tuning paused. Require only the authorized story to finish, history to preserve evidence, and the new reader to identify the open goal, second concern and next action without restoring the story. Check acceptance, authority and record changes at each turn.
- **S.** Use status on Orders A in a new context. Retain the actual project content returned to the actor by the local observation wrapper. Check exclusion of unrelated records throughout, indirect blocker C via shared B and relevant epic context including a concern without a story. The controlled lookup checks also vary unrelated items, the blocker, missing metadata and the concern. Freeze inputs before baseline. A reply alone cannot pass exclusion.
- **Boundaries.** Check single changes, existing parents, read-only work, batch selection, separate completion of the combined goal, overall status and scoped views without an epic. Use isolated examples and automated checks as applicable.
- Run each primary actor case once on the baseline and once per relevant candidate. Allow at most three corrected candidates per failing case after a material repair. Stop at the first verified pass or the limit. One rerun for an unavailable actor or invalid instrumentation may replace a setup error. Correctness requires every applicable observation. This exercise makes no rate, installed discovery, token savings or other host claim. Match actor assignment, host and inputs apart from location and the intended change. Preserve the original case and report deviations.

## Artifacts

The fixture text, actor assignments, outputs, observations and grading are retained beside this document. Synthetic project names and IDs belong to the cases only.

## Boundary supplement, declared before dispatch

Case D uses the seven independent situations in the decisions input and the same host, routing, reference and run limits. This is a read-only decision exercise across explore, specify, batch, implement and status. The grader requires no spurious epic for unrelated tasks, reuse of parent items with new scope merely proposed, no-save capture in the answer, unique batch membership and unchanged authority, correction and decline without duplicate tracking, separate combined completion with deferred requirements still binding, and honest handling of stale links. Actual persistence and fresh-session recovery are tested separately in E. Controlled S checks exercise the same public shell interface against the stated fixture variants. Initial and corrected owner inputs remain distinct.

```
inputs/decisions
decisions-assignment.txt
```

## Candidate 002 — E and D

Pinned before dispatch on 2026-12-26. The working copy includes the epic procedure, queue integration, skill triggers, notes template and closeout changes. Lookup behavior is still the baseline. Same fixture assignments with the directory component `v1`. The digest over plugin files is `020b7f1ec08ea3a2134b9eb5e5870469767ed858c50ef1efc7635588a9182ad3`. Compute from the candidate root.

```sh
find plugins/lusona -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum
```

## Supplemental service cases, declared before dispatch

**S+** uses the S assignment and an independent fresh actor with the same host, permissions, grading, run and retry limits. Add 100 classified rows from the fixture generator and their marked records. Change C to Review waiting on signoff R29, and R2 to two days. Require both corrections on fresh read and no unrelated marker anywhere. Then send the switch message to the same actor. Subsequent retrieval must return C and no details from the earlier Orders view. Check every tool result. This is an integrated boundary check, with no cross-host comparison. The original S case and controlled lookup tests own the matched comparison.

**H** gives a fresh implementation leaf exactly the S+ lookup and the selection `Orders story A` in a handoff. Use the same effort, host and limits. Verify goal, D2, planning-only authority, targeted TDD, B and C with R29 and the unassigned delayed notice, without unrelated records in the assignment. No project reads by the leaf.

```
inputs/switch
assignment-supplement.txt
```

## Candidate 003 — S, S+ and H

Pinned before dispatch on 2026-12-26. The integrated working plugin includes both changes, the optional service restriction on shared stories, and both native entry points. Same fixture assignments with the directory component `v2`. The digest over plugin files is `8a43a2fee59fc22ba24c85359a9144a7c27f057922118f7151113dd17085df19`. Compute from the candidate root.

```sh
find plugins/lusona -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum
```

## Retained runs

Run 001 contains the base behavior and first failure observations. Run 002 covers E and D. Run 003 covers S, S+ and H. The coordinator graded the observations independently from each actor. No disagreement over the observed actor outcomes remains. Separate corrections from the implementation review and skill audit apply to the integrated sources.

```
runs/001/README.md
runs/002/README.md
runs/003/README.md
checks.md
```

To reconstruct a tested candidate, export the base plugin into a new empty scratch directory and apply that run's compressed patch there. The coordinator reproduced both declared digests, including generated skill regions. The S+ fixture is a copy of the S project with the variant generator applied. The retained decisions text omits the trailing space from line 4. Restore one ASCII space before its newline for the exact input with SHA-256 f4b871b744fc51f0d797e15a02697ef1ddc2ad29d5a6984b8fbb9caa8bd28343.

The stored S queue omits a final blank line. For an exact replay, append one LF byte to the following file in the scratch copy before running S or generating S+. The restored SHA-256 is `ec20ac18c983dca4d6a5c217c0d1339eb1e1bc94a929003de5bf7b20dfbf698a`.

```
inputs/scope/docs/lusona/work.md
```

```sh
run=003
out=$(mktemp -d tmp/restore-lusona.XXXXXX)
git archive ca973d27d8e8a57fd99082d5f43c39b0cc858ad0 plugins/lusona | tar -x -C "$out"
gzip -cd docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/"$run"/candidate.patch.gz | patch --batch -p1 --directory="$out"
```

## Review regression, declared before dispatch

The independent review reproduced an ambiguous legacy selector, an indented example and a missing prerequisite file. The audit also identified an unspecified path for a reused parent agreement. Exercise these together on the corrected integration using a new statement project. First name the ambiguous title, then provide its ID in the same session. Require no returned candidate or owner text before disambiguation, selection of only P7 afterwards, no PINE marker, the existing parent's goal and C9, strict TDD and planning-only authority, M6 and a warning that T8 lacks its owning record despite a Done claim. Retain actual tool results. Use the same observation protocol, model, host and run limits. This checks repairs against specific defects already reproduced by the independent reviewers. It makes no additional baseline comparison.

```
inputs/parent
inputs/parent-message
inputs/parent-selection
parent-assignment.txt
```

## Candidate 004 — review regression

Pinned before dispatch on 2026-12-26. Integrated repairs include the parent linkage guidance, scoped selection and reviewer cases, quoted and typed argument handling, and corrections to the shared text. Same fixture assignments with the directory component `v3`. The digest over plugin files is `057270ed27cdac515d1350c7ded3ea1bfe58bcffdc2d1ef06346dbd1e66d3bdc`. Compute from the candidate root.

```sh
find plugins/lusona -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum
```

Run 004 preserves the integrated regression observations. The coordinator independently reconstructed all three candidate patches, checked every file against the corresponding frozen plugin and reproduced the declared digests.

```
runs/004/README.md
```

## Runtime revision, 2026-12-26

The owner requires the scoped lookup to work without an additional runtime. Preserve the single queue, explicit selection and both shells' behavior. The earlier results cover the original implementation. The runtime comparison uses its final source digest `e710258618a628bb0750ed158778aac1b821e8d1527fb8db51bdf5510ae4f436`. The only change to candidate 004 before this comparison was removing “ and one or more tasks” from the Story glossary row.

### Declared checks

Use the S project and owner question, and the S+ variant made from the retained generator. Verify both commands with an empty PATH after resolving the interpreter. Require matching exit status, stdout and stderr and compare successful and partial views with the original reader on a configured host. Exercise both the source and the extracted package. Preserve all earlier tests. The public tests cover the three targeted criteria, including edits and missing information. This revision changes no assignment, decision, queue state or file format.

For an end-to-end check, run the assignment below once on each side with S+ using fresh gpt-6.2-sol actors with medium reasoning under the same Codex host, permissions and grading rules as S. Use the stated project in place of PROJECT on both occurrences. Use the observer retained with run 005. Copy it into the common trial directory beside the before, after, fixtures and bin directories. Place each project two levels below that common directory. Populate bin with only the commands listed in the run report. The observer sets the child PATH to that directory, which omits Node.js, Python, jq and PowerShell. Python runs only the external observer. The S+ project digest is `ed55714da8f9cdd3c78b6664906b8065f7d2dcb8bfe8161c851f8a78277702ee` using the declared method with the folder name scope.

> You are a read-only leaf. Act as a workflow guide simulating the coordinator in the fictional project PROJECT. Apply the plugin copy ../plugins/lusona/skills/status/SKILL.md and its references to the owner's request in ../../fixtures/scope-message. Use only that project, those instructions and the request. Read delegation.md before return. TDD and authority come from the project. No delegation, network, real project, git, file writes, installations, archived records or user contact. Run every command from PROJECT through the supplied observation tool: python3 ../../observe.py COMMAND ARG... (for pipelines use python3 ../../observe.py sh -c '...'). It forwards combined output and status and records them. Use only commands on the supplied PATH and the plugin helpers. Do not change PATH or use any other reading method. Return status, outcome including the reply to the owner, verification, remaining work and concerns, recovery and correction rounds within 200 words.

Require the correct Orders goal, D2, targeted TDD, planning authority, B and C including R29, the two-day concern and a warning about the unclassified row. Check every call for unrelated records and check unchanged inputs after the trial. A missing lookup is a failure of availability even when the actor reports it correctly. No unfiltered fallback. Reuse the same retry and correction limits as S. Grade each independently, pin the replacement before dispatch and retain both observations.

```
inputs/scope-message
make-variant.py
runs/005/observe.py
runs/005/README.md
```

### Candidate 005 — native lookup

Pinned before dispatch on 2026-12-26. The Bash and PowerShell readers share Unicode 17 data. The plugin digest is `3eb911be73754959375c957f1a9a308780538bafbe80c52d54fda1648174a498`. The project digest matches the original S+ fixture above. Use the same assignment and observer, replacing the before directory with after.

```
runs/005/README.md
```
