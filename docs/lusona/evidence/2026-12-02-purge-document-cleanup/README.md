# Evidence: purge document cleanup, 2026-12-02

Owning record: [spec 20261202](../../specs/20261202-purge-document-cleanup.md). It holds the
trial declaration, the criteria, the grades and the limits.

| File | Content |
| --- | --- |
| `fixture-935aa87.tar.gz` | The 17-file trial project used by T1–T4, without its `.git` directory. Each actor worked on its own copy. |
| `t3-applied.diff` | `git diff` of the T3 project copy after the five approved edits. |
| `independent-audit.md` | The reviewer's first report on SKILL.md `33f3397c…`. |
| `independent-audit-reverification.md` | The reviewer's summary after the corrections, on SKILL.md `ec31e220…`. |

Not retained: the four actor reports of T1–T4. They exist only in the transcript of the Claude
Code session that ran them. The grades in the spec were written from them. The frozen plugin
copies and the project copies are in repo-local `tmp/purge-doc-trial/`, which is not committed.
