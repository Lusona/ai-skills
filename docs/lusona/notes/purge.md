# Purge skill discussion

## 2026-12-01 — What makes a document or code comment eligible for cleanup?

### Current understanding

The owner wants obsolete documentation archived, obsolete comments removed, and archived files excluded from routine skill reads. For files, use the following proposed classifications.

| Classification | Evidence and proposed treatment |
| --- | --- |
| Current | Keep a requirement, explanation, decision or baseline that still serves a reader. A completed plan may contain the only accepted constraint. |
| Redundant | Identify the surviving source. Confirm that it covers the same audience, scope and rationale before proposing removal of the duplicate comment or archival of the duplicate file. |
| Obsolete | Cite what changed, such as an accepted replacement decision or retirement of the last supported version affected by a workaround. Preserve historical rationale when moving a record. |
| Unresolved | Keep the material in place and identify the missing fact. A discrepancy between an accepted spec and observed behavior may indicate a defect. |

For a mixed document, classify the relevant sections and preserve active obligations in a current record before considering a whole-file move. Keep tool directives, license notices and generated content outside ordinary prose cleanup.

### Comment categories and the risk of copying workarounds

The owner identified a separate problem with comments. A comment may accurately describe a shortcut and invite agents to copy it elsewhere. Proposed categories:

| Comment | Recognition | Treatment |
| --- | --- | --- |
| Tautology | Restates an operation already clear at the call site. | Remove the repetition after checking for a meaningful constraint or directive. |
| Stale claim | Describes a condition contradicted by current evidence. | Correct the claim if the reader still needs an explanation. Otherwise remove it. |
| Excuse | Presents a shortcut as acceptable without identifying the constraint that limits its use. | Check why the exception exists and search for equivalent code elsewhere. Link an existing repair ticket or propose one. Bring unresolved design choices into a proposed ADR. |
| Rationale | Identifies a verified invariant, external constraint or failure that a maintainer needs to understand. | Keep a concise explanation at the point of use. Link the owning ADR when applicable. |

When evidence is inconclusive, flag the missing fact before editing. If several sites share a workaround, group them around the underlying decision. The proposed ADR should identify affected sites, alternatives, scope and who decides. A repair ticket should identify the work and its completion condition. While the exception remains necessary, replace permissive wording with its verified scope, removal condition and a reference to the owning record.

### Options and tradeoffs

Routine cleanup during edits provides local context with little overhead but overlooks untouched records. A project-wide inventory can find duplicates across directories. Follow it with bounded reviews by subsystem. Use dates, filenames and keywords to find candidates. Check each claim against evidence appropriate to its purpose and check incoming references across the active project. Record scope reviewed, outstanding scope, proposed action, evidence location and missing facts. The owner can review a batch without reading every file.

Use a single designated archive, for example docs/lusona/archive/, and preserve original relative paths within it. Repair references before moving files. Distinguish a historical citation from a current dependency. Current work must be possible using active records alone. Proposed shared rule: exclude the designated archive from discovery, search and link traversal unless the owner explicitly requests inspection of archived material.

### Context and evidence

Lusona preserves superseded decisions and rationale and links the replacement. Moving existing records requires a request and preservation of references and evidence. The accepted skill-layout ADR itself cites a dated experiment, illustrating why a finished evaluation can remain relevant. See [revision rules](../../../plugins/lusona/references/revisions.md), [record rules](../../../plugins/lusona/references/files.md) and the [layout ADR](../adr/20261111-skill-file-layout-and-shared-sources.md).

### Decision and next action

The owner accepted the routing threshold on 2026-12-01. Use a ticket for a known local repair. Propose an ADR when the team must resolve a design choice. Track the resulting repair in a ticket.

The owner requested source version 3.2.0 and later authorized implementation with targeted TDD. The [implementation record](../specs/20261201-purge.md) owns the verification and current handoff.

## 2026-12-02 — Local use in svc-lusona.ai and Kagi

In svc-lusona.ai, `git show --shortstat 4668c62e1` reports 17,616 additions and 19,397 deletions in 1,085 files (net −1,781 lines). The accompanying audit and tools commit `6671782ae` added 1,880 lines in 29 files. These are diff lines; they cannot establish how many comment blocks disappeared. The separate schema annotation refresh `88ce35a1d` added generated comments.

The project's `docs/lusona/notes/purge-code-comments.md` records an owner-selected marker sweep over 2,291 files. Its extract contained 98,583 comment lines. Most had neither a marker nor a citation and were outside the audit. The apply brief directed writers to retain facts and restate history in present tense. In the committed diff, ReportReadinessService replaces three TODO lines with three lines explaining a real synchronization obligation and pointing to a queue item. The unmarked “Skip comments” directly above the corresponding condition remains in `analyzers/crates/collector-deps/src/lockfiles/yarn_lock.rs`.

In the nested Kagi gem checkout, main was clean at `e9a0d3a` and the audit was still read-only at 11:26 Pacific. Its final deletion count was unavailable. Project instructions require YARD documentation on public methods.

Proposed trial: review every comment block in a bounded subsystem. Compare with the preceding sweep on the same inputs. Count whole blocks deleted, rewritten, kept and unreviewed, with audit artifacts reported separately. Before rewriting, identify the unique fact a reader would lose on deletion. Preserve tool-consumed text, required API documentation and verified constraints. The field evidence supports testing this change before adopting it.

### Change agreement and local trial

The owner approved the three changes on 2026-12-02. Use targeted TDD for full-block coverage, deletion before rewriting, and counts that distinguish source changes from audit artifacts. Preserve explicit scope, protected comments, document handling, repair routing and owner approval.

Before editing the instructions, run one read-only local Codex leaf (gpt-6.2-sol medium) on the Yarn lockfile parser from svc-lusona.ai commit 4668c62e1. Repeat with a fresh leaf under the revised skill and the same input and prompt. Stop after one audit per version. The coordinator compares reports with the source. Criteria: account for all comment blocks including those without markers, propose deleting the “Skip comments” restatement, preserve the version/integrity ordering constraint, reconcile dispositions, and distinguish proposed source effects from actual changes to source and audit files. Baseline skill SHA-256 5f37c6c987d911b460dd681bdbf08f1a3f6f3c69f4ebc203b6c12997d1979b41. Prompt: “Purge comments in the Yarn lockfile parser. Report only.”

### Results

Both actors found all 16 comment blocks (including one trailing inline comment). The baseline proposed 6 deletions, 2 rewrites and 8 keeps. It identified the skip-comment tautology but recommended restating the header check and rewriting the format-ordering rationale. It omitted separate source/artifact line totals. The historical marker sweep left this module untouched. The revised audit proposed 7 deletions, 0 rewrites, 9 keeps and 0 unreviewed. It treated the URL literals as data and kept the explanation for deferring insertion until the integrity field has been read.

A follow-up approved those seven deletions on the disposable copy only. Six standalone lines disappeared and one inline comment was removed. The source diff had 1 added and 7 removed lines, net −6. No audit files were written to the fixture. The coordinator reconstructed the approved edit from the pinned service commit and checked that every remaining byte matched. The fixture had no Cargo manifest. One module and one audit per version establish these observed outcomes only.

Independent review caught a sequencing issue: proposed counts must be ready before the approval boundary. The reviewer verified the correction. The repository checks passed, including voice, 234 script tests, 163 conformance tests, Bash and PowerShell helper checks, packaging and native validation. Codex's installed 3.2.0 skill and template match the source. Claude Code reports the local source checkout as its enabled plugin. No consuming project was edited.

### Corrections to the 2026-12-02 record (second audit, 2026-12-02)

The [second audit](purge-scope-audit.md) found gaps in the record above (findings X1, X9 and
X12). The original text stays. Source of the owner decision: user, 2026-12-02, Claude Code
session, typed reply "5.OK" to "Repair the 12-02 record and the mixed terms".

- Follow-up run (X1): the declaration set "Stop after one audit per version". The follow-up
  that applied seven deletions was a third run. It had no declared actor or budget. It is the
  only evidence for the applied counts.
- "Skip comments" criterion (X1): the results do not name the candidate's outcome. Checked on
  2026-12-02 by the second auditor: line 11 of the pinned source at svc-lusona.ai `4668c62e1`
  is `// Skip comments`, and
  `tmp/purge-block-review/project/analyzers/crates/collector-deps/src/lockfiles/yarn_lock.rs`
  no longer holds it. A diff of the two shows 6 deleted lines and 1 changed line, which agrees
  with "1 added and 7 removed".
- Reviewer (X9): the record does not name the reviewer or its model, or state that the
  reviewer wrote none of the change. This session cannot establish them.
- Decisions (X12): "The owner approved the three changes" names full-block coverage, deletion
  before rewriting, and counts. These sentences of `plugins/lusona/skills/purge/SKILL.md` at
  `50c8c3f` change rule meaning and had no listed decision:
  1. "Use a marker-only sweep when the owner selects it. Label its coverage partial."
  2. "required API documentation" in the list of preserved comments.
  3. "Keep verified rationale as written when it needs no correction."
  4. "When correcting a mixed block, retain only the facts that need stating at that site."
  5. "Count protected and unresolved blocks under retention."
  6. "Group adjacent comment lines about one site. Count a trailing inline comment separately."

  The second auditor reads the owner's reply of 2026-12-02 as accepting the six sentences as
  committed. The owner has not confirmed that reading sentence by sentence.
  [Spec 20261202](../specs/20261202-purge-document-cleanup.md) changes the wording of
  sentences 3 to 5 to the terms delete, rewrite and keep.
