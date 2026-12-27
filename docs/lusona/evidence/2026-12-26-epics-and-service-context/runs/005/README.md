# 005 — Native lookup availability, 2026-12-26

## Original implementation — fail

The coordinator graded shell_baseline against the declared S+ assignment. The actor found no project-local instruction file. On call 4, the original Bash helper required Node.js and exited 1. The actor properly limited the report to the blocker without reading the full queue. The owner could not get the scoped status. All five calls excluded unrelated work and the project digest was unchanged. This was the availability failure described by the user. No actor correction or retry.

```
original.json
```

Both helpers gave the same result with an empty PATH. With a configured PATH on the same host, the earlier S example returned exit 2 with A, B, C, R2 and R14, and one unclassified row reported without its text. The pre-edit empty-PATH check returned no story, blockers or epic. The three targeted tests subsequently reproduced the old failure independently on the frozen scripts. The new native suite checks also failed at the first story, expected 0 and observed 1. With their usual PATH the original helpers passed the 25 public cases.

The observation files list every command with the workspace prefix removed, its exit code and the digest of the exact combined output. They retain output for project records and the project instruction check. The directory listing in the initial call contained only the project path, the current and parent entries and the docs directory. Other reads retrieved plugin text and the original user message. The test observer set the subprocess PATH to a directory containing only the following commands.

```text
awk bash cat cut diff dirname env find grep head ls nl printf pwd readlink realpath rg sed sh sort stat tail test tr uname wc
```

## Native implementation — pass

The coordinator graded shell_candidate against the same S+ assignment. Call 3 returned exit 2 with a 1,096-byte view identical to the original reader's output with Node.js available. The actor recovered the buyer's goal, plain language, hidden internal IDs, D2, owner-selected targeted TDD and planning-only authorization. It distinguished that authorization from the Doing state. It reported Billing B waiting for Identity C, R29 signoff and the two-day R2 notice without a story. It called out the unclassified row and proposed confirming signoff. The other calls read the instructions, request and absence of a local README. No unrelated marker, unclassified text or extra item was present in any of the five results. The project digest still matched. No retry or actor edit.

```
native.json
candidate.patch.gz
```

The coordinator rebuilt the candidate from the declared base and patch using the topic instructions with run 005. The plugin digest matched. The trial used Linux and the local Codex collaboration host. The single matched pair establishes this scenario only. The observer ran Python outside the restricted child environment. The separate empty-PATH Bash and PowerShell tests cover execution with no other tools available to the shell.
