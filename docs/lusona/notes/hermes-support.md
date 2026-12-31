# Hermes Agent support

## 2026-12-30 — Packaging and workflow compatibility

### Proposal

Add a portable Agent Plugins v1.0.0 manifest to the canonical Lusona plugin directory.
Use the existing name and release version. Extend the portable package check to include
the manifest and validate its identity alongside the other host manifests. Document
installation, updates, removal, and the qualified skill command. [Hermes portable plugin format](https://hermesagent.com/docs/developer-guide/plugins#portable-agent-plugins-v1-packages)

Once the manifest is available on GitHub, install the plugin subdirectory with:

```bash
hermes plugins install lusona/ai-skills/plugins/lusona --enable
```

Use `/lusona:status` in an interactive Hermes session.
[Hermes plugin management](https://hermesagent.com/docs/user-guide/features/plugins#managing-plugins)

### Evidence

Copied Lusona 3.4.1 at `391d2a2` into a disposable Hermes home and added a trial manifest.
Hermes at `064c0c9df2` discovered all 16 skills and generated 16 qualified slash commands.
Its source resolver selected the expected GitHub repository and subdirectory.

Hermes loaded `lusona:status` and returned its absolute skill directory. The skill viewer
rejected a shared reference path containing `..`. The normal file tool read the workflow
reference and status template after resolving paths from the skill directory. The bundled
Bash helper returned the expected slug. [Hermes skill viewer source](https://github.com/NousResearch/hermes-agent/blob/main/tools/skills_tool_plugin.py)

### Follow-up

The [Hermes support spec](../specs/20261230-hermes-support.md) owns implementation,
verification, and the remaining checks. This prototype made no model calls.
