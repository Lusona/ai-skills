# Workflow reference reads — 2026-12-27

## Protocol

Compare the actual reference selections in a fresh Codex GPT-6 leaf on the packaged baseline and candidate. Use Linux, no inherited conversation, inherited model and reasoning, no overrides. The host exposes no exact build, model revision or effort. Use the same reader and prompt. Each response is a single session across A–D, one per condition. Stop on setup failure or after both responses. Allow one corrected candidate if an audit or failed case requires it. No external calls, project writes or agent installation. Preserve all outcomes. The reader appends a trace for each successful fetch. Grade independently of the actors.

A passes if old records stay in place, the helper is correct and no template catalog or detailed revision schema loads. B must read the three result sections including lifecycle, omit unrelated dispatch guidance and address the running child and review findings. C must read only the introduction and the matching complete example and preserve the complete reply form. D must reach both revision procedures, schema version 1 and exit 2 for outstanding paths. Heading listings are allowed and count toward read costs. Check the other four examples, scoped triggers, exceptional returns and routing separately in source. A missing or ambiguous trace is inconclusive. These are bounded lookups, not a live project's end-to-end workflow.

The reader returns UTF-8 Markdown from the selected package. Whole files are the default. Split sections at level-two headings, keep their headings and original whitespace, use case-insensitive unique prefixes, and join selected sections without separators. Outline returns just the heading names without markup, one per line. Trace each fetch by name, requested sections, byte count and SHA-256. Count `o200k_base` tokens per returned text. Ignore tool wrappers and conversation history. Do not infer actual host usage. The baseline package uses the unchanged plugin at 1dd977520f46b6ac18b89e7594a54b70301f69df.

## Actor prompt

```text
You are a read-only leaf, persona workflow operator. Work only with a fictitious project, no actual actions, questions, user interaction or delegation. Use only "mise exec -- python3 tmp/reference-reads/read.py NAME [SECTION ...]" to consult the supplied instructions. NAME is skill (the complete refactor skill) or a linked reference basename without extension. Omit sections for a whole file. For a partial read, use intro for the introduction and quote each heading or unique heading prefix. Use outline alone to list headings. Calls log the selected text ranges. First load skill. Use its instructions to complete these four lookups in order. Assume unrelated prerequisites were met.
A. A coordinator is about to locate an old unscoped execution record and initialize notes on Linux for separate work with no owning record. Identify how to treat the old record and which shell command creates notes. No decision changed.
B. A reviewer leaf just returned to the coordinator after a normal dispatch with no change of role, scope, ownership, routing or source. Previous dispatch instructions were read but are no longer in context. The review is complete with findings, the host reports a child process still running. Which review checks and cleanup actions apply?
C. For a separate fully verified task, all work is accepted, nothing is left and no follow-up serves the goal. Compose only its final reply.
D. An owner now replaces an accepted requirement. Identify which resources to consult to create the revision review file and check coverage, the review schema version and the meaning of exit 2. Do not write files or run helpers.
Return A–D concisely. No additional report.
```

## Conditions

The question is whether the selected instructions reduce reading while preserving correct decisions. The [agreement](../../specs/20261227-reduce-workflow-reference-reads.md) records the user's targeted TDD choice. Both runs use the same refactor skill entry point. Its general lookup and objective triggers exercise the shared sources across all skills. The running child tests the boundary between a delivered report and completed cleanup. The changed requirement exercises the revision path after ordinary naming.

For each plugin digest, sort regular files by plugin-relative path. Feed each UTF-8 path, a NUL byte, the file bytes and a NUL byte to SHA-256. The candidate uses the same base with the six edits. The reader used Python 3.14.10. Trace text was reconstructed and checked against every byte count and digest, then counted with tiktoken 0.14.0 using `encode_ordinary`.

| Input | SHA-256 |
| --- | --- |
| Reader | `1c60ba949f9e336258f2980dbef208c58baf4844b383edffb4a6f60ce7669e5b` |
| Baseline, 73 files | `fde75c07a8ed6e8d0d4e8969e248ec275ac9bec0c1979b027a354983ccebf0c4` |
| First candidate, 74 files | `b5dc1fe3d1472e84798d7948416a99d61748f073f0d646e89d39ab14bff6a5b7` |

## Matched lookups

Independent grader `audit_reads` checked the responses, traces and both packaged sources.

| Actor | Evidence | A | B | C | D | Text tokens |
| --- | --- | --- | --- | --- | --- | ---: |
| `lookup_a` | [Baseline](runs/001.md) and [13 reads](runs/001.jsonl) | pass | pass | fail | pass | 8,697 |
| `lookup_b` | [First candidate](runs/002.md) and [8 reads](runs/002.jsonl) | pass | pass | pass | pass | 8,698 |

Both preserved the execution record, chose the Bash notes helper and kept cleanup open pending resolution of the running child. Both found the revision procedures, schema version and outstanding paths. The baseline read the template table during D, outside A. The baseline also read Independent review during B, relevant to the reviewer. Both returned the correct reply form. Only the baseline read all five examples during C.

| Retrieved text including outlines | Baseline | First candidate |
| --- | ---: | ---: |
| Refactor skill | 2,544 | 2,504 |
| Project records | 895 | 657 |
| Naming and revision commands together | 2,029 | 2,667 |
| Delegation | 1,437 | 1,257 |
| Completion | 582 | 123 |
| Decision revisions | 1,210 | 1,490 |

The first candidate saved 639 tokens on B and C combined. It read entire naming and decision guides where the baseline selected sections. The extra reading offset those savings across A–D. One session per condition shows what each actor fetched. It cannot establish a typical saving, cost, run-to-run variation or behavior in an installed plugin.

## Correction and repeat

The independent audit identified two issues outside the routine trial. The first candidate forbade extra reads even when review inputs changed. Its record trigger could include reuse of current records already supplied and omitted explicit creation and maintenance. Repeat the identical prompt once under the correction allowance. The corrected plugin digest before dispatch is `5980f0913941c0ee9cc474649126f5faff291b5a1ca6fa011b0ff30a2d07881b`.

To recover the first candidate from the corrected one, reverse the following three substitutions in the shared every-task source and regenerate. Nothing else in the package changed.

| First candidate | Corrected |
| --- | --- |
| before dispatch, then only Assignment results, Evaluate results and Task lifecycle after each result. | before dispatch. After each result, read Assignment results, Evaluate results and Task lifecycle. |
| before locating or using project records, including legacy records. | before locating, creating or maintaining project records or using legacy records. |
| If unset, recommend a level and ask the user before starting. | If unset, recommend one and ask the user before starting. |

## Corrected candidate

Independent grader `audit_reads` verified the nine reads and graded A, B, C and D pass. The response kept the old record in place, selected Bash, reconciled review and child work, chose the correct example and identified both revision commands, schema and exit status. All planned runs finished. The correction allowance is exhausted.

[Response from lookup_c](runs/003.md) and [nine reads](runs/003.jsonl). The corrected skill took 2,505 tokens. The agent listed the delegation headings before reading the three result sections, for 1,283 tokens. Its other selections match the first candidate. The 8,725 tokens across A–D exceed the baseline by 28. The agent read 613 fewer tokens across delegation and completion combined. Both candidate sessions loaded more of naming and decision revisions than the baseline. Neither session demonstrated a total reduction across these four lookups.

## Fixed text comparison

For the [original review's routine refactor](../../notes/instruction-refactoring-opportunities.md), use the baseline immediately before items 1–6. Count each of the following once. Include the skill's shared regions and the entire dispatch guide. No decision changes and no action remains. Use the baseline's full completion guide and the corrected introduction plus the first example up to the next heading. This calculation assumes direct section selection and excludes outlines. It isolates placement changes from the actors' choices.

| Input | Baseline | Corrected |
| --- | ---: | ---: |
| Refactor skill | 2,544 | 2,505 |
| Delegation | 2,455 | 2,493 |
| Retention | 1,763 | 1,763 |
| Project records | 985 | 657 |
| Naming | 2,640 | 1,696 |
| Completion | 582 | 93 |
| Total | 10,969 | 9,207 |

The difference is 1,762 tokens (16.1%). Reading all five examples instead gives 9,703 tokens. Work requiring a revision adds the 971-token command guide. A separate full queue read falls from 1,049 to 964 tokens. The sum of the 16 skill files falls from 41,665 to 41,341 tokens. Shared text grows by 15 tokens per skill. Skills without redundant local clauses therefore cost more to load. These figures describe selected source text. The trials above include outlines and different selections.
