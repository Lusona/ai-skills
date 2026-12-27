# Revision commands

Read before writing a revision review file or running `revision-inventory` or `revision-check`, including on resume.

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
