# Integration checks, 2026-12-26

Linux x86_64. The coordinator used mise with Node.js 26.14.0, Bash 5.3.20, PowerShell 7.6.10 and Python 3.14.10. Base ca973d27d8e8a57fd99082d5f43c39b0cc858ad0. No published version change. The two specifications name the decision sources and correction counts.

## Initial integration

| Check | Observed result |
| --- | --- |
| Shared region synchronization and word limit | Exit 0, 397 words, all 16 generated regions match |
| Skill template, voice, instructions and contract checks | Each exited 0 |
| Original rule inventory | 22 files, 1,141 content lines, 1,167 rows, PASS |
| Skill creator validation | All 16 skills valid |
| Node.js and Bash syntax | Both exited 0 |
| Context through the public helper | First 13 tests gave 19 failing checks including subtests. With the reader, 13 passed. Adding a shared story restricted to one named service initially gave 1 failure across 20 tests, then 20 passed. |
| Broken fixture | The exclusion assertion failed when a disposable copy injected ORCHID_MUTANT into the product output. The unmodified reader passed. |
| Repository unit tests | 254 passed after correcting the linked examples. Two intentional assertion fixtures print findings during the successful run. |
| Loop conformance unit tests | 165 passed, including the intentional duplicate-trial diagnostic. The unit suite runs no host agents. |
| Bash work-record suite | Exit 0, “Work-record behavioral checks passed.” |
| PowerShell work-record suite | Exit 0, “PowerShell work-record behavioral checks passed (724 assertions).” |
| Package and extracted plugin | Built the 3.3.0 catalog and ZIP. Compared every extracted plugin file with its canonical bytes. All matched. |
| Extracted helpers | 17 calls per shell matched on exit, stdout and stderr. Included UTF-8, CRLF, spaces, selected and combined views, incomplete data, missing files and invalid arguments. With Node.js absent, the new lookup failed with exit 1 and the legacy history command still worked. |
| Claude manifest and marketplace | Both passed. The plugin validator gave advisory installation wording. Its initial sandboxed check could not start. The same native validation succeeded outside the sandbox. |
| Antigravity strict validation | Source and extracted plugin passed, each with 16 skills and no hooks. |
| Whitespace | Tracked diff passed. |

## Reproduce

Use the audit's script checks from the project root, a fresh package output directory and the installed PowerShell version. The new helper scenarios and dedicated package check can be run separately.

```sh
mise exec -- python3 -m unittest -v scripts.test_work_context
mise exec -- python3 scripts/test_package.py
mise exec -- bash scripts/test-work-record.sh
mise exec powershell@7.6.10 -- pwsh -NoProfile -NonInteractive -File scripts/test-work-record.ps1
```

The installed plugin was not changed. Native Windows, Windows PowerShell 5.1, installation, discovery and interactive host behavior were not tested. The scripted trials used the local Codex collaboration host and isolated project copies. No claim about the user's services or remote deployment follows.

## Independent review corrections

- The public tests reproduced both space and tab indentation, three ambiguous legacy selectors and an absent linked prerequisite file. The 23-test run reported six failing assertions before the repairs. All 23 passed after them. An additional parent-agreement test brought the passing count to 24.
- PowerShell 7.6.10 in Legacy mode dropped embedded quotes in a service name. The corrected lookup transports its argument vector as UTF-8 JSON. The native helper suites passed, including 728 PowerShell assertions. The standard and Legacy cases selected the same two items.
- Following corrections, all 258 repository tests passed. The shared, skill, voice, instruction, contract, baseline inventory, 16 skill validations and syntax checks passed again. Bash, packaging, both strict Antigravity checks, extraction and all 17 shell comparisons passed again. The conformance runner, its tests and the manifests remain unchanged.
- K3 and K6 exclude runtime Python. In a direct comparison, Python’s `json.loads` with `object_pairs_hook=list` preserved both `items` keys from the damaged selector in the regression test. Plain `JSON.parse` kept only the last key. The bundled reader checks keys independently. It reported partial coverage and withheld the passage. Neither standard library parses Markdown. The regression suite checks the supported subset of tables and marked passages.

## Final PowerShell correction and recheck

After the first implementation review correction, the reviewer found that PowerShell serialized its current directory as an object and a numeric selector as an integer. The coordinator reproduced the warning and exit 1, then converted the entire argument vector to strings before JSON serialization. The exact command returned story 7 and exit 0. The Bash suite passed and the PowerShell suite passed 730 assertions.

The independent reviewer verified all five fixes and matched 24 cases across source and extracted helpers with Standard and Legacy argument passing, including empty positions. The coordinator independently repeated 17 packaged comparisons, 258 repository tests, 165 conformance unit tests, the 19 package tests included in the repository suite, and all static checks. Each passed. The final Claude directory check and strict Antigravity checks passed. Neither manifest nor marketplace changed.

## Independent skill audit and implementation review

**Audit result after recheck — pass.** The implementation reviewer (independent_review) and auditor (skill_audit) used separate fresh contexts with gpt-6.2-astra at high reasoning effort. Neither wrote the change, cases or corrections. All findings below were corrected and independently rechecked. No waiver, unresolved interpretation or missing required check remains.

The auditor compared tracked and untracked work with the base above. The change affects existing skills and their shared text, references, templates, the record helper and a new support program. The specs inventory the associated tests, documentation and project records. Their agreements and implementation decisions give the dated owner decisions, including targeted TDD for each change.

```
docs/skill-audit.md
docs/lusona/specs/20261226-preserve-epic-intent-across-stories.md
docs/lusona/specs/20261226-monorepo-work-queue.md
```

| ID | Severity | Location | Defect | Violates |
| --- | --- | --- | --- | --- |
| A1 | blocking | TDD instruction | A separate unconditional sentence could ask for a level after selection. | P3, P7, VP4, B6, D2 |
| A2 | blocking | Lookup, queue and Story definition | Undefined quantities obscured selection and implied a minimum task count during correction. | V7, VP1, VP3 |
| A3 | blocking | Parent linkage | Treating the existing parent as an indexed epic omitted its goal. | T11, V8, epic AC1 and AC6, scope AC4 |
| A4 | non-blocking | Two new queue rows | Only the IDs were present, without spec paths. | no item |
| A5 | blocking | PowerShell dispatch | Legacy argument passing stripped quotes. | K3, E5 |

Locations on the original audit input, in finding order

```
shared/every-task.md:11
plugins/lusona/references/scoping.md:10,25
plugins/lusona/references/queue.md:10
plugins/lusona/references/workflow-guide.md:93
plugins/lusona/references/scoping.md:46
plugins/lusona/references/epics.md:16,31
docs/lusona/work.md:12–13
plugins/lusona/scripts/work-record.ps1:395
```

- A1 limits both recommendation and selection to a missing TDD level in all 16 skills. A2 states what counts once and defines a story by its completion condition alone.
- A3 uses the existing agreement in `record` or `records`. The auditor reproduced the empty ambiguous view and the selected P7 parent goal, M6, C9 and missing T8 warning. A4 supplied the two exact paths and the auditor resolved each before closeout.
- A5 overlaps the implementation review. The auditor independently matched PowerShell Standard and Legacy with Bash for quoted service names, numeric story IDs, the current location and empty arguments. The implementation reviewer also verified the three Markdown and record selection corrections and the typed-argument repair described above.
- The auditor checked the frozen inputs, recorded tool outputs, delegated context, project snapshots, initial failures and preserved baseline behavior. The independent recheck covered the repairs, the additional parent case and the packaged glossary.

| Items | Result | Basis |
| --- | --- | --- |
| P0–P8 | pass | Owner decisions, authority, bounded next actions, evidence, saving and explicit TDD preserved. Applies to the addition. |
| T10–T13 | pass | Size, operations, available inputs including parent records, local triggers and existing exceptions verified. |
| T1–T9, T14 | not applicable | No new skill, heading structure, frontmatter or shared exception. |
| L1–L3, L5–L13 | pass | Reference openings, triggers, direct links, catalog, routing, locations and package checked. |
| L4 | not applicable | No existing reference crossed the reader-count boundary. |
| V1–V9, VL1–VL4, VP1–VP6 | pass | Terms, quantities, conditions, consistency, voice limits and decision sources checked after repairs. |
| VL5, VP7 | not applicable | No example dialogue in instruction text or changed skill descriptions. |
| B1–B6, B8 | pass | Generated text matches. Shared triggers apply across skills. Existing exceptions and final reply preserved. |
| B7, B9 | not applicable | Existing shared block intentionally edited. No new region. |
| K1–K7 | pass | Commands and parity, layouts, authority, names, versions, runtime and legacy records checked. |
| G1–G3, G5 | pass | Template names, links, size, create-only behavior and read-only lookup checked. |
| G4 | not applicable | No renamed field or heading. |
| E1–E6 | pass | Two owner choices, matched trials, independent grading, rechecks and limits recorded. |
| E7–E9 | not applicable | No change to skill count, root README or translations. No new skill. |
| D1–D2, D4–D7 | pass | Owning records, decisions, rule inventory, documentation, scratch locations and delivery limits checked. |
| D3 | not applicable | No prior owner decision contradicted. |

### Final source check

The only plugin difference from frozen candidate 004 was the Story glossary edit in A2. The final plugin digest using the declared method is `e710258618a628bb0750ed158778aac1b821e8d1527fb8db51bdf5510ae4f436`. The auditor checked the correction in a fresh package. Trial evidence remains attached to the inputs each actor actually saw.

After that edit, all static checks, 16 skill validations, the 258 repository tests, 165 conformance tests, 19 separately repeated package tests, Bash suite and 730 PowerShell assertions passed. The final ZIP extracted to byte-identical plugin files. All 17 shell comparisons, both strict Antigravity validations and the Claude plugin check passed. The unchanged marketplace check passed earlier. The Claude validator suggested adding one-step marketplace installation instructions. This advisory did not change the verdict. The host limits above still apply, including no native macOS run.

## Native runtime revision

The later owner instruction supersedes the earlier Node.js choice. The previous results, including the missing-Node failure, describe the earlier candidate only. Run 005 preserves both sides of the new host trial.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/005/README.md
```

### Tests and integration for candidate 005

On Linux the coordinator resolved Bash 5.3.20 and PowerShell 7.6.10 before running the lookup with an empty PATH. Development checks used Python 3.14.10. The native helpers did not invoke another interpreter.

| Check | Observed result |
| --- | --- |
| Targeted tests on frozen source | All 3 failed on the no-runtime path. Both native suites failed at story A with status 1. With Node.js available the same reader passed the 25 original and expanded public tests. |
| Native command parity | 27 public tests passed with status, stderr and stdout compared for each call. Both shell suites passed, including 730 PowerShell assertions. |
| Scope and input boundaries | Kept legacy collisions, incomplete metadata, examples, indirection, stale records and unrelated content out of unsupported claims. Confirmed byte stability under 100 unrelated classified rows. |
| Independent coordinator comparisons | On the extracted package both shells reproduced each of 99 configured-reference cases with empty PATH, including 38 complete, 49 partial and 12 error responses. Included BOM, CRLF, Unicode, shared ownership, an earlier Icebox, malformed input and dependency chains of 30, 200 and 500 items. A Unix root with a literal backslash was tested separately. The initial rejection of that root was a regression corrected below. |
| Unicode data | Both shells use the same bundled categories. An initial Bash run without those ranges missed four non-ASCII selectors. The original .NET categories also missed U+16EA0. The corrected helpers recovered the expected records. All 85 data rows matched generation from Python 3.15.3's Unicode 17.0.0 library. A deliberately changed boundary failed verification. Regeneration restored the exact file. |
| Repository and package | 261 repository tests including 19 package tests, 165 conformance tests, 16 skill validations, shared synchronization, contract, template, voice, instruction and rule inventory checks passed. ShellCheck 0.12.0 and both syntax checks passed. The ZIP matched the canonical plugin. Claude plugin, marketplace and both strict Antigravity checks passed. The same Claude installation advice remains advisory. |

The tests ran with Linux PowerShell. Windows, Windows PowerShell 5.1, native macOS, Bash 3.2, installation, discovery and interactive invocation were not tested. Bash 5.3 also passed in 3.2 compatibility mode. The readers check for regular files, symlinks and changes around opening. These checks cannot make a concurrent pathname replacement and open atomic. The runtime requirement applies to scoped lookup only. Earlier revision checks retain their own tools.

```sh
LUSONA_TEST_PWSH=1 mise exec powershell@7.6.10 -- python3 -m unittest scripts.test_work_context
mise exec shellcheck@0.12.0 -- shellcheck --shell=bash plugins/lusona/scripts/work-context.sh
mise exec python@3.15 -- python3 scripts/sync_context_unicode.py --check
```

### Native review and audit

The base and owning scope are unchanged. The post-approval runtime revision changes the record helper command and references, with associated plugin and user documentation and tests. It changes no skill body, shared region, template, release, catalog or manifest. Independent reviewers native_review (gpt-6.2-astra xhigh, technical) and native_audit (gpt-6.2-astra high, audit) wrote none of the implementation or behavior cases.

| ID | Severity | Location | Defect | Violates |
| --- | --- | --- | --- | --- |
| NA1 | Blocking | A–D | Candidate 005 rejected a literal Unix backslash in a project root. The configured original returned the right project. | K3, D2, VP4 |
| NA2 | Blocking | E–F | The run 005 recipe pointed to an earlier observation script that inherited the host PATH. | E4 |
| NR1 | Blocking | G | PowerShell could discard an identifiable conflicting ID when a malformed list exceeded the JSON decoder's depth limit. | AC6, shell parity |
| NR2 | Blocking | H | PowerShell checked the path around the open without confirming the handle it read. | File checks and scoped selection |
| NR3 | Blocking | I | A trailing backslash could consume the last cell boundary after PowerShell removed the space before the comment. | AC1, shell parity |
| NC1 | Blocking | J | Under older Bash compatibility settings, a trailing backslash escaped the closing JSON quote. | Public JSON output, shell parity |

Locations A through J refer to the inputs before their respective repairs.

```
plugins/lusona/references/scoping.md:16
plugins/lusona/scripts/work-context.sh:819
plugins/lusona/scripts/work-context.ps1:439
scripts/test_work_context.py:474
docs/lusona/evidence/2026-12-26-epics-and-service-context/README.md:105,114
docs/lusona/evidence/2026-12-26-epics-and-service-context/observe.py:5
plugins/lusona/scripts/work-context.ps1:119
plugins/lusona/scripts/work-context.ps1:266
plugins/lusona/scripts/work-context.ps1:167
plugins/lusona/scripts/work-context.sh:211
```

The coordinator observed both NA1 and NR1 failures in two paired tests before repair. For NA1 the two identically identified stories in separate projects now yield their own titles and excerpts. For NR1 the old PowerShell output included story A despite a competing ID with 110 nested arrays. Both corrected readers withhold both rows and report incomplete coverage. For NR3 the original Node.js implementation and candidate 005 PowerShell returned exit 2. Both native readers now preserve the complete action and return 0. This corrects an earlier omission. The 99-case comparison excludes this additional edge case. In NC1 the paired test caught divergent output. Turning off replacement expansion where available preserves the final backslash in all six compatibility modes exercised by the reviewer.

For NR2 a test copy redirected just the open to a different regular file of the same length. It first returned that file's title and exit 0. The corrected reader returned no data and exit 1. A permanent test also opens two files with identical content. The Unix branch compares the descriptor's device and inode with the pathname observations. The Windows branch checks the canonical names of two open handles using ordinal equality. The .NET Framework branch reuses a noncollectible type. On Linux the reviewer and coordinator exercised the binding with a test double. The first 10 tests exposed the case-folding limitation on case-sensitive directories. The revised 12 cover equivalent aliases, case distinctions, Unicode shares, changed paths, failed calls and excess lengths. This establishes the comparison behavior only. It does not establish actual Windows API behavior or atomicity.

The matched actor evidence belongs to the frozen 005 source. The corrected source digest is `1ef43194432e832acc36707d39b9eda44057eb3f637827e7cae3688b52b3b682`. On that source and its byte-identical extracted package, both helpers returned exactly the retained 1,096 bytes for S+ with status 2. The unclassified row explains the partial status. The coordinator checked the ten recorded commands, statuses and output hashes against the raw trial results. The run-specific observer is byte-identical to the original trial observer and has SHA-256 `fe68d5de150dc95d403703fcfa2b4d9f3598b23ad4791338f0a30b69042b8ed7`. No additional actor trial was run for these file, parsing and evidence corrections.

```
docs/lusona/evidence/2026-12-26-epics-and-service-context/runs/005/observe.py
```

All 30 paired public tests passed on Linux with empty PATH. Both shells matched all 99 packaged comparisons per shell. All 264 repository tests, 165 conformance tests, 19 separately repeated package tests, the Bash suite and 732 PowerShell assertions passed. The 16 skill validations, shared synchronization, rule inventory, template, instructions, voice, contract, syntax, ShellCheck and Unicode checks passed. Claude plugin and marketplace validators passed with the existing installation advisory. Strict Antigravity validation passed for source and extraction. No installation, live discovery or interactive invocation was attempted. This Linux host had no native Windows, Windows PowerShell 5.1, macOS or actual Bash 3.2 runner. Optional Windows PowerShell 7.6.10 and 7.4.22 console checks under Wine were setup-blocked before the helper ran. They count as no Windows evidence.

### Native audit result after recheck — pass

The independent auditor rechecked NA1 with 16 original, 005, corrected and extracted calls. The corrected readers matched the configured original. For NA2 the auditor reproduced the restricted PATH from the retained recipe on a configured host. Both findings passed. The independent technical reviewer rechecked NR1–NR3, the Windows case comparison and binding, and NC1 in the affected sources and checks. No blocking finding remains. That final disposition satisfies the auditor's E5 condition.

| Audit items | Result | Evidence or reason |
| --- | --- | --- |
| K3, D2, VP4 | Pass | The owner replaced the Node.js requirement in chat on 2026-12-26. Naming now runs context in the selected shell without extra tools. Scoping removes the Node.js instruction. Public guides, contributor checks and changelog agree. The Unix root restriction was removed. |
| E1–E4, E6 | Pass | Owner-selected targeted TDD for AC2–AC4, original failures, the verified generator mutation, reviewed wording and corrected matched trial evidence above. Linux coverage and unavailable platforms are explicit. |
| E5 | Pass | Separate non-author audit and technical review, with the final rechecks above. |
| G5, D1, D3–D7 | Pass | Read-only scoped selection, bundled paths, owning record, recorded replacement decision, revision inventory, changelog and source-only authority. |
| L1–L3, L5–L13 | Pass | Skill triggers, reference openings and bundled helper paths checked. All 72 packaged files matched. |
| V1–V9, VL1–VL3, VP1–VP3, VP5–VP6 | Pass | The action, trigger, terminology, direct wording and measurements agree with the revised requirement. |
| L4, VL4–VL5, VP7 | Not applicable | No use-count threshold change, template edit, example dialogue or frontmatter edit in the runtime revision. |
| P0–P8, T1–T14, B1–B9, K1–K2, K4–K7, G1–G4, E7–E9 | Not applicable to this revision | Earlier audit stands for unchanged skill bodies, templates, shared rules, exceptions, manifests, catalog, translations and skill counts. Scoped lookup also preserves the plugin's no-Python requirement. |
