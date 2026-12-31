# Spec 20261230-hermes-support: Support Hermes Agent

Created: 2026-12-30
Updated: 2026-12-30

Kind: feature
Work item: [Support Hermes Agent](../work.md#active-queue)
Context: [Packaging and workflow compatibility](../notes/hermes-support.md)

## Agreement

Make the complete Lusona plugin installable in Hermes Agent from the canonical
repository subdirectory and the portable package. Keep the other host install
paths and shared resources available. Align all host manifests at 3.4.2.

### Acceptance criteria

- [x] AC1: Hermes recognizes the Agent Plugins v1.0.0 manifest and all 16
  qualified skills. The builder validates the schema, name and version.
- [x] AC2: The portable ZIP contains the manifest, skills and shared resources.
  Repository project records remain outside the package.
- [x] AC3: The install and usage guides document Hermes installation, invocation,
  updates, removal, local and portable installs, and access to shared resources.
  Public quick starts agree on invocation and state the verification limits.
- [ ] AC4: A disposable Hermes session exercises status, native questions and
  bounded delegation. Report the specific blocker for any check that cannot run.

### Scope

- Manifest and package: `plugins/lusona/plugin.json`, `scripts/package.py`,
  and `scripts/test_package.py`.
- Public documentation: installation, usage and contribution guides, all five
  READMEs, and the current source version's changelog.
- The Antigravity-specific manifest retains precedence. Normal Antigravity
  validation accepts the bundled tree. For strict validation, use a scratch
  copy that omits the Hermes manifest.

### TDD level

- Level: targeted.
- Selected by user: Hermes support TDD question, 2026-12-30.
- Test-first behaviors: manifest schema and identity validation and ZIP inclusion.
- Required regression coverage: portable package tests and repository checks.

### Release decision

The feature was verified at 3.4.1. The user selected 3.4.2 on 2026-12-30 in chat
and authorized the feature and version commits and a push to `origin/main`.

## Execution

- Packaging leaf owns the manifest and package code and tests. The coordinator
  owns documentation, records, integration, verification and independent review.
- Verify the packed contents with a disposable Hermes home. Keep the live-profile
  state untouched.

## Evidence

- Packaging TDD: `mise exec -- python3 scripts/test_package.py -k hermes`
  ran three tests and reported five expected failures before implementation.
  The manifest was absent from the checkout and ZIP. The builder accepted the
  wrong schema, name, and version. All 26 package tests passed after the change,
  including a suite run from the built package.
- Repository checks passed: shared regions, skill templates, voice, instruction
  layout, public contract, 271 script unit tests, 165 conformance suite unit
  tests, Bash record helpers, and 732 PowerShell helper assertions.
- Hermes CLI validation passed all four checks for the source and extracted
  ZIP with zero warnings. The installed launcher cannot acquire its lock in
  the read-only Hermes installation. Validation ran through the installed
  Hermes environment's CLI with a disposable agent.
- Manual copy, listing, activation via `plugins.enabled`, and removal passed
  in the disposable agent. The standalone `hermes plugins enable lusona`
  command timed out without enabling the plugin. The guide uses the verified
  configuration path.
- Separate checks via the native Hermes command and tool registries loaded
  `/lusona:status`, returned a simulated `targeted` answer through `clarify`,
  and completed and released one bounded `delegate_task` child with a mocked
  model. The combined conversation timed out, so AC4 remains open. A local
  Git subdirectory install cloned the plugin, then stopped when the disposable
  agent could not download its Python runtime under restricted DNS. GitHub
  installation and updates remain untested.
- Antigravity validation passed on the checkout and extracted ZIP, exposing
  16 skills. Strict validation failed on the complete tree because Antigravity
  warns that it ignores the Hermes manifest. Strict validation passed on a
  scratch copies of the checkout and extracted plugin containing the Antigravity
  manifest and shared resources.
- Claude Code plugin and catalog validation both returned
  `Not validated: couldn't start the check`. Both failed the same way on
  the unchanged baseline at `391d2a2`.
- Independent review by `hermes_review`, an agent that wrote none of the
  changes, rechecked all 26 package tests, README verification links, Git
  requirements and the preserved Antigravity strict check. No blocking
  findings remained after the documentation fixes.
- The 3.4.2 ZIP contains all six manifests at 3.4.2 and all 16 skills.
  Hermes validated the resulting plugin with zero warnings. All 271
  repository script tests passed at 3.4.2.

## Current handoff

- Authorized work: The user authorized the proposed Hermes support and selected
  targeted TDD for manifest validation and ZIP inclusion. The release decision
  authorizes the version bump and Git delivery.
- Completed and remaining work: AC1–AC3 passed. AC4 needs a full Hermes
  session with a configured model. GitHub install and update need a published
  revision and network access.
- Correction rounds: Antigravity strict validation, one diagnostic round
  and zero consecutive without progress. Claude validation, two diagnostic
  rounds and zero consecutive after the unchanged baseline reproduced the
  failure. The runtime leaf could not complete the session after a loopback
  provider was blocked and the in-process stub timed out.
- Next action: Run AC4 in a disposable Hermes agent with a working model
  provider. Check `/lusona:status`, the native question in `/lusona:setup`,
  and one bounded delegation.
