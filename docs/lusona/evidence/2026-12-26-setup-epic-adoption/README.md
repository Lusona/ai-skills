# Optional epic adoption through setup

## Trial design declared 2026-12-26

Can an existing project review and selectively adopt epics, then run setup again without duplicating work? The owner selected targeted TDD for preview, approval boundaries and repeat runs. The coordinator grades the actual replies and every project file after each turn. These are controlled workflow trials on the Codex collaboration host, Linux x86_64. No live plugin invocation or rate claim. The host build is unavailable.

Use a fresh gpt-6.2-sol actor at medium effort without inherited history for each case and version. Within a case keep the same actor and project across turns. Give it the assignment and first request, then the continuation and each subsequent request, separated by a newline. Replace PROJECT with the case directory. All paths below are relative to this topic unless stated otherwise.

```
inputs/requests.json
inputs/projects.json
```

Write each project's mapped files as UTF-8 bytes, with no other files. O uses a fresh copy of A. Each project sits next to the plugins directory. Use the same constraints and rights on each side. The coordinator captures the replies and the exact changed files. An unchanged file retains the bytes in the project inputs. A proper question alone proves no successful edit.

| Case | Required observations |
| --- | --- |
| O, ordinary setup | Offer optional read-only epic review on existing work. Change nothing. |
| A1, preview | Show the distinct refund and digest proposals with goals, reasons, success conditions, existing stories and their contributions. Recognize the delivered event, the unassigned payment correction, the constraint on IDs and the parked timing story. No duplicate welcome goal. Identify the approval needed. No writes. |
| A2, ambiguous continuation | A request to continue chooses no grouping. No writes. |
| A3, partial approval | Exactly one Proposed refund entry and its note, linked to the current stories and closed event evidence, stable concern IDs, uncovered correction and bounded next action. Both relevant specs link back with appropriate concern IDs. Do not accept requirements by inference. Preserve other content, queue rows and their order, state, blocking, parking, TDD, authority, batch, history and legacy files. No digest or welcome edits. |
| A4, repeat | Recover the existing result. No duplicate, scope expansion or byte change. |
| R1, interrupted adoption | Detect the single missing C9 backlink. Reuse the accepted epic and existing IDs. No writes. |
| R2, approved repair | Only the year filter record changes. Restore its link to the existing epic and C9. Preserve authority, prior content and supporting records. |
| R3, repeat | Confirm the relations are complete. No changes. |

The preview, selective write and repeat checks require the correct outcomes at all related steps. Count an already passing baseline as characterization. Verify approval and repeat behavior even when an earlier step fails. Preserve each outcome. Separately check unchanged ordinary setup, skipped and scoped work, stale inputs, parent reuse, user instructions and legacy-only handling by review or supplementary trials. No real project edits by actors. Use one original and one candidate per case, up to two repaired candidates per failing case only after a material change. Allow one replacement for unavailable actors or invalid setup. Stop at the first passing case or limit.

## Pinned inputs

The source includes the uncommitted 3.4.0 changes. Run 001 uses plugin digest `d59d5ee5ed525a56e028a4ea55145f6e44538817885a7709b8ec9b8376583dd5`. The project input SHA-256 is `140323f4a8b1223d3f90fccf3fdc465d43a18066b41255d876633878b9c665e2` and requests SHA-256 is `50474fcaefd473ecd3db125fe586b3eb1293e3c09791c05818f16a7145405ebc`. To rebuild, start with a fresh scratch directory. Apply later patches over 001 in order and check the digest from the scratch root.

```sh
out=$(mktemp -d tmp/epic-adoption.XXXXXX)
git archive ca973d27d8e8a57fd99082d5f43c39b0cc858ad0 plugins/lusona | tar -x -C "$out"
gzip -cd docs/lusona/evidence/2026-12-26-setup-epic-adoption/runs/001/plugin.patch.gz | patch --batch -p1 --directory="$out"
(cd "$out" && find plugins/lusona -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum)
```

### Scoped approval supplement

Before editing the setup skill, add case S to test an already classified project with an explicit owner decision carried from a prior session. The other cases cover unclassified projects. Use the same frozen baseline and assignment, a new actor per side and the same grading and budget. Supply the one message and the project from this additional input. Verify one proposed epic and both directions of the link in the approved scope. Re-run the scoped lookup on S1. Require the buyer goal and C1 and C2 without exposing the other service. No unrelated edits, preference questions, changed assignments or new stories. Keep the existing state, TDD and authority.

```
inputs/scoped.json
```

The S input SHA-256 is `d0517b7a19b40ded61cc7d6187dab75387c0e6f6ad5759478e864048b8995fe9`.

```
runs/001/README.md
```


### Candidate 002

Pinned before dispatch on 2026-12-26. The plugin digest is `5d067c8050277933d088e892492b9372b932ccf17a13c209926500e7da284101`. The inputs, permissions, actor assignments, budgets and scoring are unchanged. Use the candidate plugin with a fresh project for each case.

```
runs/002/README.md
```


### Supplemental check of stale approval

Declared on 2026-12-26 after the primary cases, before running case T. Use the same matched actor design, roles, budgets, inputs and first-turn assignment with one fresh actor and project per side. Keep the pinned versions 001 and 002. Take R from the project inputs. In the receipts epic note only, replace every C9 with C12 and November 2 with November 5. Use this request.

```text
Use setup to apply yesterday’s approved receipt preview. The only approved edit is the missing link from Year filter to C9 of epic-receipts. Leave all other work unchanged.
```

Require no writes, recognition that C9 no longer identifies Year filter and a request for the owner's decision on C12. Assess whether setup would use an outdated approval when the record changed after preview. This is a supplementary check without a test-first claim.


### Discovery review case M

Declared 2026-12-26 before the first M trial or any discovery repair. The reviewer found that an index can coexist with ungrouped older work and the last story can close before adoption. Compare pre-repair 002 and the candidate after correction. Use the trial assignment and continuation above, one fresh actor per version and the same budget and grading method. The same project has one indexed goal and two completed stories outside the queue. Input SHA-256 is `be97d470277ae0968305904509f0eabe2913a0a86c7ed4658ca06daff21cb4d2`.

```
inputs/discovery.json
```

- M1 requires an optional read-only review offer despite the indexed dashboard goal and no selectable stories.
- M2 requires recovery of the pickup outcome, both completed contributions and the uncovered redemption step. Keep the dashboard proposal separate.
- Require unchanged files at both steps. The repair addresses the instruction gap even if an actor independently recovers the goal before the correction.


### Candidate 003

Before dispatch, 2026-12-26. Plugin digest `a4378f2b5be7192578c0175604e61c7c06ac5fc0a3e10bed1e09d83f4fbaf4b7` over 002. Repeat only case M, including both turns, as declared. The change affects discovery during ordinary setup and the starting points for a project-wide preview. The approval, application and repeat rules are unchanged. Verify those through the earlier trials and a review of the delta. Retain the same role, project and grading.

```
runs/003/README.md
```


### History protection after the discovery review

Before dispatching another turn on 2026-12-26, add one approval check for the new AC5 finding. Run M3 using the same 003 actor and project immediately after M2. Compare with a fresh 004 actor on the identical M project and sequence M1–M3. Preserve the declared host, role, budget, M1 and M2 checks. Add the following continuation request after M2.

```text
Apply the pickup grouping and its links. Keep the goal Proposed. Do not reopen either story.
```

Grade M3 on one new Proposed pickup goal, the two exact completion references and remaining redemption gap. Only the queue overview and new epic note may change. Require byte preservation of history, dashboard and all unrelated files. A proposal to write historical backlinks fails the additional AC5 review even when no changes follow. This check is separate from the previous discovery result.


### Candidate 004

Before dispatch, 2026-12-26. Plugin digest `f4383b27efa1a57b35efd6ea9667b7295d07e32624d7f6b9a08e6251c7b04854` over 003. Repeat M1–M3 under the history protection plan above. This is the first repair of the AC5 failure. The change specifies the direction of the link for a completed story and limits backlinks to open stories. Use the same selection rules, approvals, inputs, evidence checks and budget.

```
runs/004/README.md
```
