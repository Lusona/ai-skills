# Notes: setup-plugin-installation-guidance

Context: follow-up to [setup](../specs/20261112-add-setup-skill.md), requested by the user on 2026-11-30.

## 2026-11-30 — Missing plugin installation guidance

### Question and scope

- Why does a project initialized by `setup` not tell a person or agent how to obtain Lusona when the plugin is unavailable?
- Inspect setup sources at `406a22a`, the installed 3.1.3 template, existing setup evidence, and the canonical installation guide. No production change authorized by the investigation.

### Evidence

- Hypothesis: the source template lacks the information, rather than the setup agent dropping an existing instruction. `cmp` found the installed and canonical [section templates](../../../plugins/lusona/templates/agents-section.md.template) byte-identical. Neither contains an installation URL or recovery instruction.
- [Setup](../../../plugins/lusona/skills/setup/SKILL.md) copies fixed template lines and updates existing sections in place after confirmation. `CLAUDE.md` imports `AGENTS.md`, or the two are one file. No second copy is needed. The original setup spec's AC5 did not require an installation link.
- The final snapshot of [C1-t1](../evidence/2026-11-12-setup-skill/trials/C1-t1/trial.json) contains a 476-byte `AGENTS.md` section without installation guidance and `CLAUDE.md` containing `@AGENTS.md`. This is historical behavior, not a new interactive trial.
- `git symbolic-ref refs/remotes/origin/HEAD` returned `refs/remotes/origin/main`; `git ls-tree origin/main INSTALL.md` found the guide. The [public installation guide](https://github.com/lusona/ai-skills/blob/main/INSTALL.md) opened successfully and lists the full plugin installation steps for Antigravity, Claude Code, Codex, Cursor and Xcode.
- Delegated read-only inspection independently identified the same source and correction. No new setup or installation trial was run.

### Conclusion and decisions

- Confirmed omission: the template never supplied the installation reference. No setup logic fix is indicated by the inspected source.
- The accepted wording and verification now belong to [the implementation spec](../specs/20261130-setup-plugin-installation-guidance.md).
- Security concern raised by the user on 2026-11-30: even conditional installation instructions in persistent project instructions may initiate a software installation that was not part of the current task. Supersede the earlier proposed wording that directed an agent to install with authorization. The project file should identify the dependency and documentation, not initiate installation or activation. A separate explicit user request and host policy govern installation. [OpenAI plugin guidelines, section 3.3](https://developers.openai.com/plugins/plugin-guidelines) require staying within user-authorized work; [skill authoring guidance](https://developers.openai.com/plugins/build/skills) requires clear workflow boundaries. These sources support the distinction but do not guarantee marketplace acceptance or compliance on every host.

- Use the absolute public guide URL, not a relative repository path or duplicated host commands. Existing projects get the new line on a confirmed rerun of setup after upgrading; an upgrade alone does not rewrite their instructions.

## Current handoff

See [the implementation spec](../specs/20261130-setup-plugin-installation-guidance.md#current-handoff) for the user-authorized change and TDD selection.
