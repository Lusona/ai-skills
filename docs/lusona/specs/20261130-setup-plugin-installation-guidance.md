# Spec 20261130-setup-plugin-installation-guidance: Setup installation documentation

Created: 2026-11-30
Updated: 2026-11-30

Kind: other
Work item: [Setup plugin installation guidance](../work.md)
Context: [Investigation](../notes/setup-plugin-installation-guidance.md); [original setup](20261112-add-setup-skill.md)

## Agreement

- Problem: generated project instructions omit a source for obtaining the plugin when unavailable.
- Scope: add the user-approved documentation-only item to the canonical section template; bump source version to 3.1.4 in all native manifests and README version notices; add a changelog entry.
- Exclusions: automatic installation or activation, permission escalation, changing setup confirmation or file-writing rules, editing consuming projects, tagging or publishing.
- Completion: correct template and release metadata, repository checks and independent review. Report untested interactive behavior.

### Acceptance criteria

- [x] AC1: The template includes exactly one item after the existing invocation item: “If Lusona skills are unavailable, inform the user. [Lusona installation documentation](https://github.com/lusona/ai-skills/blob/main/INSTALL.md) is available for review. This file does not authorize plugin installation or activation.” All previous items stay unchanged; setup's existing mechanisms copy the new fixed item on new setup and confirmed reruns, without a separate copy for CLAUDE.md.
- [x] AC2: All five version-bearing native manifests and all five source-version README notices state 3.1.4; changelog describes the new item; package reports 3.1.4 and contains it. No catalog identity or unrelated instructions change.
- [ ] AC3: Audit the template and the authority boundary, verify the guide link, native manifests and packaging, run repository checks, and independently review the diff. No installation or activation is executed by this work.

### Decisions and uncertainty

- User, 2026-11-30: chose informational wording instead of agent-directed installation and authorized adding it and bumping version to 3.1.4. Host authorization remains unchanged. The new instruction reports a missing skill; it grants no new authority.
- User approval does not authorize modifying consuming-project files, installing the plugin, or release delivery.
- User, 2026-11-30: authorized grouping and committing the changes locally. Authorization to commit does not resolve the recorded verification gaps.

### TDD level

- Level: `none`, selected by the user through the native question tool on 2026-11-30 (wording and version update; run repository, packaging and review checks).
- Coverage: static template/content and link checks, setup discovery/resource packaging and all applicable audit scripts, independent review of reporting and non-authorization text. The addition does not alter setup's composition or write procedure or permissions. Do not claim live installation or agent behavior from static checks.

## Evidence

Base: `406a22a` (3.1.3). Canonical diff: one template item, five native manifest version fields, five README version notices, one changelog entry. No skill or shared text modified.

- Exact-line comparison: new template equals HEAD with only the approved list item inserted (9 lines); setup source byte-identical to HEAD. All five manifest JSON objects equal their HEAD objects with only the version replaced. All five README notices change only the version. The guide URL was verified publicly in the investigation. The ZIP contains the exact new template bytes and no project records.
- Audit scripts exit 0: `sync_shared.py --source shared plugins/lusona --check`, `check_skill_template.py`, `check_voice.py`, `check_instructions.py`, `check_contract.py`, `git diff --check`; template relative-link audit found no relative links.
- `python3 scripts/package.py --output tmp/lusona-3.1.4-install-guidance` passed, archive `tmp/lusona-3.1.4-install-guidance/lusona-3.1.4.zip`; `python3 -m unittest discover scripts` passed 231 tests; loop-conformance suite passed 163 tests (unit tests, not behavioral agent trials). Bash helper checks passed; PowerShell helper checks passed 203 assertions using the mise-installed 7.6.10 executable directly after `mise exec` failed to write a trust-cache symlink in the read-only home directory. No helper changed.
- Antigravity 1.5.20 strict source and extracted-package validation passed (15 skills each). Claude Code 2.1.333 `plugin validate` for both canonical plugin and root marketplace returned exit 1, “Not validated: couldn't start the check.” A retry with a repository-local `CLAUDE_CONFIG_DIR` failed identically. The installed 3.1.3 baseline returned the same error and JSON reports the command failed internally before directory checks ran. Native Claude validation remains unverified; package and static manifest validation passed. Correction rounds: 2 total, 0 consecutive without material progress (baseline established the failure is not unique to candidate).
- No live setup, missing-plugin invocation, or installation/activation trial was run. The change affects text read from generated instructions; it does not change setup's confirmation/merge rules or actual host permission boundaries. Static checks do not prove agents follow the wording in a live session. No change to the plugin version on GitHub or to installed plugins.

- Independent review: `review_release` (`gpt-6.2-sol`, medium reasoning) wrote none of the change. Reviewed base `406a22a`, actual diff, agreement and coordinator check outputs. Zero confirmed implementation defects; independently verified the template insertion, relative-link check, package template equality, five manifest and README versions, and whitespace. Audit L13, G4–G5, D3–D4 not applicable; VL1/VL4, G1–G3, K4–K6, E1/E5–E8, D1–D2/D5–D7 pass subject to the explicit verification limits above. Native Claude and live behavior are verification gaps; audit result undecided pending user acceptance or completed checks.

## Current handoff

- Authorized work: AC1–AC3 and version bump implemented locally; grouped local commits authorized, no publishing. TDD `none` as recorded above.
- Remaining: user decides whether to accept the unavailable native Claude check and unrun live trials. The source and package checks and independent static review pass.
- Next action: record the acceptance or continue required verification.
