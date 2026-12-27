# Record names, headers and helper commands

Read before creating, updating or renaming a spec, plan, ADR, notes or history record, or before running the work-record helper.

## Record names

- New specs and ADRs use `YYYYMMDD-functional-name.md`, for example `specs/20260926-add-python-support.md` or `adr/20260926-python-runtime.md`.
- The complete basename is the record ID.
- The prefix is the creation date in the local timezone. It is not a sequence or a priority.
- Preserve the ID and filename on later edits.
- An existing spec and its execution record keep their shared basename.
- Do not create an execution record for a new change.
- Choose a descriptive functional slug. Normalize a title into a slug with `slug`.
- Reuse an item's existing slug.

## Creating a spec or ADR

Create each spec with `init-change` and each ADR with `init-adr`. The helper generates the name, checks the destination and creates the record from its template. Both commands accept an optional `YYYY-MM-DD` creation date; without one, they use today's date in the local timezone. They return one JSON object on stdout with `status`, `path` and `message`:

| Status | Exit code | Agent action |
| --- | --- | --- |
| `created` | 0 | Use the returned absolute path; fill the title and the template sections the work has content for. |
| `conflict` | 3 | Inspect the existing path. Resume only if it is the intended existing record and ownership permits it; for distinct work choose a more specific functional slug and retry. |
| `error` | 1 | Correct the reported input or filesystem problem before retrying; `path` is empty if no destination was resolved. |

- Choose the next action from the returned status and exit code. Do not use the `message` text to choose it.
- Creation never overwrites or silently resumes an existing path, including a symlink or directory.
- Identical inputs resolve to the same path. There is no automatic numeric or random suffix, and no shared counter.
- Independent records can be created concurrently without a shared allocator.
- Exclusive creation stops two writers from claiming the same path in one filesystem. Isolated branches can still create the same basename.
- Before integration, reconcile record identity, ownership and affected links. Do not combine unrelated records automatically.
- As a leaf, return queue updates and shared handoff changes to the coordinator. Do not edit files that another writer owns.
- After initialization, fill the template sections the work has content for, within the existing work authority.

## Headers

- The helper fills the record ID and the initial Created and Updated dates.
- After an edit that changes a record's content, run `stamp-header FILE [YYYY-MM-DD]`. Created never changes; only Updated changes.
- `stamp-header` requires exactly one `Created:` and one `Updated:` field, each holding a valid date or `<YYYY-MM-DD>`.
- `stamp-header` rejects invalid headers and dates that move backwards.
- Do not stamp a record you only read.
- Record completion dates only in history. Do not repeat the queue state in spec or plan headers.
- An ADR keeps its decision status, scope, authority and supersession references.

## Existing and legacy records

- Existing filenames and headers remain valid, including execution records.
- Do not invent a number or creation date for an old record.
- Rename existing records or adopt the new headers only in an authorized migration that preserves dates, evidence and links.
- Use `next-change` and `next-adr` only for existing numbered workflows. Never use them to name a new record.
- Legacy sequence commands are read-only, ignore dated records and reserve nothing. They keep their existing sequence validation.
- Legacy numbered filenames use `NNNN-lowercase-slug.md`. `README.md` is ignored.
- Change scans ignore legacy filenames unless they begin with a digit.
- A legacy spec and its execution record with matching basenames share a number. Conflicting slugs are rejected.

## Running the helper

- Use [Bash](../scripts/work-record.sh) in a Bash environment. Use [PowerShell](../scripts/work-record.ps1) in a native Windows PowerShell environment.
- Choose by the shell the agent runs in, not by the operating system alone. A Windows WSL session uses Bash.
- Resolve the helper from the loaded plugin, never from the consuming project's current directory. Use the absolute path of the linked script.
- Both helpers use the same commands, arguments, statuses and exit codes.
- Bash `help` prints a short reminder. PowerShell `help` prints usage.
- Pass absolute project paths in the executing shell's filesystem. PowerShell returns native absolute paths.
- History paths are project-relative and use `/`.
- PowerShell emits UTF-8 output, including JSON paths. A subprocess caller decodes it as UTF-8.
- Do not pass a Windows drive path to a WSL helper. Do not reinterpret returned paths in another shell.
- The PowerShell helper targets Windows PowerShell 5.1 and PowerShell 7. For PowerShell 7, use `pwsh` in place of `powershell.exe`.
- Follow the host's script execution policy. When execution is blocked, do not change the policy; report the blocked command and the required environment.
- The helpers use bundled templates and do not require Python.
- Run `context` in the same shell. It needs no extra tools.

```bash
bash /resolved/plugin/scripts/work-record.sh slug 'Add invitation expiry'
```

```powershell
powershell.exe -NoProfile -File "C:\resolved\plugin\scripts\work-record.ps1" slug 'Add invitation expiry'
```

## Commands and arguments

Pass a command followed by its arguments to the resolved helper. Quote titles and paths that contain spaces. `DATE` is `YYYY-MM-DD` and defaults to today in the local timezone.

| Command | Arguments | Result |
| --- | --- | --- |
| `slug` | `TITLE` | Print a lowercase ASCII change slug |
| `history-path` | `[DATE]` | Print the project-relative weekly history path |
| `init-history` | `PROJECT_ROOT [DATE]` | Create a weekly history file if absent |
| `init-notes` | `PROJECT_ROOT SLUG` | Create an item's notes file if absent |
| `init-queue` | `PROJECT_ROOT` | Create the work queue if absent |
| `init-change` | `PROJECT_ROOT SLUG [DATE]` | Create a new `YYYYMMDD-slug` spec |
| `init-adr` | `PROJECT_ROOT SLUG [DATE]` | Create a new `YYYYMMDD-slug` ADR |
| `next-adr` | `PROJECT_ROOT` | Legacy: print the next four-digit ADR number |
| `context` | `PROJECT_ROOT story ID [service NAME ...]` or `PROJECT_ROOT service NAME [NAME ...]` | Read the selected work, prerequisites, epic concerns and scoped records as JSON |
| `next-change` | `PROJECT_ROOT` | Legacy: print the next change number, including execution records |
| `revision-inventory` | `PROJECT_ROOT [CONTRACT_FILE ...]` | List the records to review for a decision revision |
| `revision-check` | `PROJECT_ROOT REVIEW_FILE` | Check saved reviews against the ruling and current records |
| `stamp-header` | `FILE [DATE]` | Initialize Created and update Updated |
| `help` | None | Show help; `-h` and `--help` are aliases |

- Weeks are month-local: 01 covers days 1–7, 02 covers 8–14, through 05 for 29–end.
- `init-history`, `init-notes` and `init-queue` print the absolute path and preserve existing regular files.
- Initialization never overwrites or merges records.

For `context`, exit 0 means the lookup completed. Exit 2 returns a partial view with issues.
Exit 1 means invalid arguments or a failed lookup. Read stderr and resolve the failure before relying on the result.

## Revision inventory

When collecting records for a revision, run `revision-inventory` with the project root.
It lists regular `.md` files under `docs/lusona/` and `docs/agent/`, including untracked files.
It skips each root's immediate archive, evidence and visuals directories before traversal, ignoring ASCII case.
Pass any contract files the project designates as additional arguments, including binding evidence or visual references.
Use the on-disk spelling and `/` separators. Omit leading slashes, drive prefixes, empty components, `.` and `..`.
Archives stay excluded. Discovery skips symbolic links. Supply regular contract files without symbolic-link path components.
Use UTF-8 names. On Unix, a literal backslash in the project root, a record name or a traversed directory prevents a portable inventory.

Success returns exit 0 and a JSON array of unique project-relative paths in UTF-8 byte order.
An empty inventory returns `[]`. A discovery error or invalid contract path returns exit 1 without an inventory.

## Checking a saved revision review

When checking review coverage, pass a project-relative `.json` review file to `revision-check`.
Use the same path rules as for an explicit contract file. The command only reads files.
The Bash command uses jq 1.6 or later and either sha256sum or shasum. PowerShell uses its native tools.

Start the file with the ruling and the project's designated contract paths. For example:

```json
{
  "version": "1",
  "id": "invoice-delivery",
  "previous": "Send invoices as attachments.",
  "direction": "Deliver invoices on the billing page. Enrollment remains proposed.",
  "authority": "Founder, 2026-12-11, project chat",
  "contracts": [],
  "reviews": []
}
```

Save one UTF-8 JSON object. Use unique member names. The checker uses the last value of a repeated member.
The maximum nesting depth is 100, counting the root as level zero. Keep the ID stable across sessions.
Required text fields reject NUL and must contain a character other than a space, tab, carriage return or line feed.
Include each designated contract in `contracts`. Keep the review file out of both arrays.
For example, save the file as `docs/lusona/notes/invoice-delivery.json` and run:

```bash
bash /resolved/plugin/scripts/work-record.sh revision-check "$PWD" docs/lusona/notes/invoice-delivery.json
```

Read the ruling in the review file and inspect each outstanding source. For each reviewed version, add one object to `reviews`:

| Field | Content |
| --- | --- |
| `path` | The exact inventory path |
| `ruling_sha256` | The reported fingerprint for the ruling reviewed |
| `sha256` | The reported fingerprint for the file bytes reviewed |
| `disposition` | `reconciled`, `unaffected`, `historical` or `unresolved` |
| `reason` | Why that disposition applies. For a partial revision, identify the replaced clause and what survives. |
| `owner`, `blocks` | For an unresolved dependency, who owns it and which work waits |

Use the hashes from the version you examined. If you edit a record, check its new bytes before recording their hash.
Keep one entry per path. On a rename, review the new path and confirm removal of the old one.
Remove a departed path's entry once its removal is reconciled. Keep historical rationale in the owning record.

The result contains `ruling_sha256` and an `outstanding` array sorted by path in UTF-8 byte order.
Each item has `path`, `reason` and `sha256`. Removed paths have a null hash.
The first applicable reason wins in this order: `removed`, `missing-review`, `changed-ruling`, `changed-content`, `unresolved`.
An unresolved item also includes `owner`, `blocks` and the saved reason in `detail`. Check again after resolving the reported issue.

| Exit | Meaning |
| --- | --- |
| 0 | All current records have fresh, resolved reviews |
| 2 | At least one path needs attention. Use its reason to resume review. |
| 1 | Invalid review data or inspection failure. Read the diagnostic and correct the input before relying on coverage. |

Changing the ID, previous assumption, direction or authority invalidates reviews made under the earlier ruling.
The file hash covers raw bytes. The ruling hash covers those four UTF-8 strings in order, with one NUL byte between strings.
