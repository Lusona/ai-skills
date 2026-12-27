#!/usr/bin/env bash
# Behavioral checks; all generated project data stays in repository-local tmp/.
set -euo pipefail
repository=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
helper=$repository/plugins/lusona/scripts/work-record.sh
mkdir -p "$repository/tmp"
scratch=$(mktemp -d "$repository/tmp/work-record-test.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT

equal() {
  [[ $1 == "$2" ]] || { printf 'Expected <%s>, got <%s>\n' "$2" "$1" >&2; exit 1; }
}
reject() {
  if bash "$helper" "$@" > "$scratch/rejected.out" 2>&1; then
    printf 'Unexpected success: %s\n' "$*" >&2
    exit 1
  fi
}

for pair in 01:01 07:01 08:02 14:02 15:03 21:03 22:04 28:04 29:05 30:05; do
  equal "$(bash "$helper" history-path "2026-09-${pair%:*}")" "docs/lusona/history/2026-09-week-${pair#*:}.md"
done
for pair in 2024-02-29:2024-02-week-05 2000-02-29:2000-02-week-05 2026-12-31:2026-12-week-05 2027-01-01:2027-01-week-01; do
  equal "$(bash "$helper" history-path "${pair%:*}")" "docs/lusona/history/${pair#*:}.md"
done
for invalid in '' 2026-02-29 1900-02-29 2026-04-31 2026-00-10 2026-13-10 2026-09-00 2026-09-31 0000-01-01 26-09-01 tomorrow; do
  reject history-path "$invalid"
done
equal "$(bash "$helper" slug '  JS/TS path aliases!  ')" 'js-ts-path-aliases'
equal "$(bash "$helper" slug $'Rust\n\nbackend')" 'rust-backend'
reject slug '!!!'
reject unknown
reject init-notes "$scratch" '../escape'
reject init-notes "$scratch" 'MixedCase'
reject init-history "$scratch/missing" 2026-09-10

# Inventory includes current, legacy, hidden and untracked records, with literal paths.
inventory_project="$scratch/inventory project"
mkdir -p "$inventory_project/docs/lusona/"{archive,evidence,visuals,.hidden,history,nested/archive,legacy}
mkdir -p "$inventory_project/docs/agent/"{Archive,Evidence,Visuals,unknown}
mkdir -p "$inventory_project/contracts" "$inventory_project/outside"
mkdir -p "$inventory_project/docs/lusona/folder.md"
touch "$inventory_project/docs/lusona/"{work.md,.md,.hidden.md,.hidden/unlinked.md,history/old.md,legacy/old.md,nested/archive/current.md,folder.md/inside.md}
touch "$inventory_project/docs/agent/unknown/unlinked.md" "$inventory_project/docs/agent/legacy.md"
touch "$inventory_project/docs/lusona/"{archive/archived.md,evidence/evidence.md,visuals/diagram.md,ignored.MD,ignored.md.bak}
touch "$inventory_project/docs/agent/"{Archive/archived.md,Evidence/evidence.md,Visuals/diagram.md}
touch "$inventory_project/contracts/"'space [*].txt' "$inventory_project/contracts/"$'quoted"\t\nfile.json'
touch "$inventory_project/docs/lusona/"$'line\n.md' "$inventory_project/docs/lusona/lineA.md"
touch "$inventory_project/docs/lusona/中.md" "$inventory_project/docs/lusona/ß.md" \
  "$inventory_project/docs/lusona/"$'\xee\x80\x80.md' "$inventory_project/docs/lusona/😀.md"
touch "$inventory_project/outside/outside.md"
ln -s "$inventory_project/outside" "$inventory_project/docs/lusona/linked-directory"
ln -s "$inventory_project/outside/outside.md" "$inventory_project/docs/lusona/linked.md"
ln -s "$inventory_project/contracts" "$inventory_project/contract-link"
ln -s "$inventory_project/contracts/space [*].txt" "$inventory_project/linked-contract.txt"
extras=('contracts/space [*].txt' $'contracts/quoted"\t\nfile.json' 'docs/lusona/work.md' 'docs/lusona/evidence/evidence.md' 'contracts/space [*].txt')
inventory_status=0
inventory_output=$(bash "$helper" revision-inventory "$inventory_project" "${extras[@]}") || inventory_status=$?
equal "$inventory_status" 0
python3 - "$inventory_output" <<'PYTEST'
import json
import sys

expected = [
    "contracts/space [*].txt", 'contracts/quoted"\t\nfile.json',
    "docs/lusona/work.md", "docs/lusona/.md", "docs/lusona/.hidden.md",
    "docs/lusona/.hidden/unlinked.md", "docs/lusona/history/old.md",
    "docs/lusona/legacy/old.md", "docs/lusona/nested/archive/current.md",
    "docs/lusona/folder.md/inside.md", "docs/agent/unknown/unlinked.md",
    "docs/agent/legacy.md", "docs/lusona/evidence/evidence.md",
    "docs/lusona/line\n.md", "docs/lusona/lineA.md",
    "docs/lusona/中.md", "docs/lusona/ß.md", "docs/lusona/\ue000.md", "docs/lusona/😀.md",
]
assert json.loads(sys.argv[1]) == sorted(expected, key=lambda path: path.encode("utf-8"))
PYTEST
equal "$(bash "$helper" revision-inventory "$inventory_project" "${extras[@]}")" "$inventory_output"
# A pruned archive need not be readable to inventory the rest of the tree.
chmod 000 "$inventory_project/docs/lusona/archive"
inventory_status=0
pruned_output=$(bash "$helper" revision-inventory "$inventory_project" "${extras[@]}") || inventory_status=$?
chmod 700 "$inventory_project/docs/lusona/archive"
equal "$inventory_status" 0
equal "$pruned_output" "$inventory_output"
empty_inventory="$scratch/empty inventory"
mkdir "$empty_inventory"
equal "$(bash "$helper" revision-inventory "$empty_inventory")" '[]'
[[ ! -e $empty_inventory/docs ]]
inventory_reject() {
  local status=0
  bash "$helper" revision-inventory "$@" > "$scratch/inventory.out" 2> "$scratch/inventory.err" || status=$?
  equal "$status" 1
  [[ ! -s $scratch/inventory.out && -s $scratch/inventory.err ]]
}
inventory_reject
inventory_reject "$scratch/missing-project"
# A literal backslash in the exposed project path is ambiguous.
backslash_root="$scratch/"$'backslash\\project'
mkdir -p "$backslash_root/docs/lusona"
touch "$backslash_root/docs/lusona/current.md"
inventory_reject "$backslash_root"
ln -s "$backslash_root" "$scratch/root-alias"
equal "$(bash "$helper" revision-inventory "$scratch/root-alias")" '["docs/lusona/current.md"]'
(
  cd "$scratch"
  equal "$(bash "$helper" revision-inventory root-alias)" '["docs/lusona/current.md"]'
)
ln -s "$inventory_project" "$scratch/"$'backslash\\alias'
inventory_reject "$scratch/"$'backslash\\alias'
(
  cd "$backslash_root"
  inventory_reject .
)
# Only ASCII case variants of reserved names are pruned.
lookalike_project="$scratch/lookalike project"
mkdir -p "$lookalike_project/docs/lusona/viſuals"
touch "$lookalike_project/docs/lusona/viſuals/current.md"
equal "$(bash "$helper" revision-inventory "$lookalike_project")" '["docs/lusona/viſuals/current.md"]'
touch "$inventory_project/docs/lusona/"$'backslash\\.md'
inventory_reject "$inventory_project"
rm "$inventory_project/docs/lusona/"$'backslash\\.md'
mkdir "$inventory_project/docs/lusona/"$'backslash\\dir'
inventory_reject "$inventory_project"
rmdir "$inventory_project/docs/lusona/"$'backslash\\dir'
touch "$inventory_project/contracts/"$'backslash\\.json'
for invalid in '' '/contracts/space [*].txt' './contracts/space [*].txt' \
    'contracts/../contracts/space [*].txt' 'contracts//space [*].txt' \
    'contracts/space [*].txt/' 'contracts/SPACE [*].txt' 'contracts' \
    'C:contracts/space [*].txt' 'contracts/backslash\.json' \
    'missing.txt' 'contract-link/space [*].txt' 'linked-contract.txt' \
    'docs/lusona/archive/archived.md' 'docs/agent/Archive/archived.md' \
    'DOCS/LUSONA/ARCHIVE/archived.md'; do
  inventory_reject "$inventory_project" 'contracts/space [*].txt' "$invalid"
done
ln -s "$inventory_project/docs" "$empty_inventory/docs"
inventory_reject "$empty_inventory"
rm "$empty_inventory/docs"
mkdir "$empty_inventory/docs"
ln -s "$inventory_project/docs/lusona" "$empty_inventory/docs/lusona"
inventory_reject "$empty_inventory"
rm "$empty_inventory/docs/lusona"
touch "$empty_inventory/docs/agent"
inventory_reject "$empty_inventory"
# A traversal error must not publish even the records discovered before the error.
mkdir "$scratch/inventory-bin"
cat > "$scratch/inventory-bin/find" <<'FIND'
#!/usr/bin/env sh
printf 'docs/lusona/work.md\000'
printf 'Simulated traversal failure\n' >&2
false
FIND
chmod +x "$scratch/inventory-bin/find"
PATH="$scratch/inventory-bin:$PATH" inventory_reject "$inventory_project"
# A real inaccessible nonpruned subtree must fail when permissions apply.
chmod 000 "$inventory_project/docs/lusona/legacy"
if [[ ! -r $inventory_project/docs/lusona/legacy || ! -x $inventory_project/docs/lusona/legacy ]]; then
  inventory_status=0
  bash "$helper" revision-inventory "$inventory_project" > "$scratch/inventory.out" 2> "$scratch/inventory.err" || inventory_status=$?
  chmod 700 "$inventory_project/docs/lusona/legacy"
  equal "$inventory_status" 1
  [[ ! -s $scratch/inventory.out && -s $scratch/inventory.err ]]
else
  chmod 700 "$inventory_project/docs/lusona/legacy"
fi
# Some filesystems refuse ill-formed UTF-8 names rather than storing them.
invalid_utf8="$inventory_project/docs/lusona/"$'bad\xff.md'
if touch "$invalid_utf8" 2>/dev/null; then
  inventory_reject "$inventory_project"
  rm "$invalid_utf8"
fi

# Revision coverage uses the exact ruling and current record bytes, not saved claims.
python3 "$repository/scripts/test-revision-check.py" "$helper" "$scratch"

project="$scratch/project with spaces"
mkdir -p "$project"
history=$(bash "$helper" init-history "$project" 2026-09-10)
equal "$history" "$project/docs/lusona/history/2026-09-week-02.md"
[[ -s $history ]]
# A relocated helper must use its bundled template, regardless of working directory.
bundle="$scratch/relocated plugin"
mkdir -p "$bundle/scripts" "$bundle/templates"
cp "$helper" "$bundle/scripts/work-record.sh"
cp "$repository/plugins/lusona/templates/history.md.template" "$bundle/templates/history.md.template"
printf '\nBundle-specific template content.\n' >> "$bundle/templates/history.md.template"
relocated_history=$(cd "$scratch" && bash "$bundle/scripts/work-record.sh" init-history "$project" 2026-09-15)
expected=$(cat "$bundle/templates/history.md.template")
expected=${expected//\{\{period\}\}/2026-09-week-03}
equal "$(cat "$relocated_history")" "$expected"
cp "$repository/plugins/lusona/templates/notes.md.template" "$bundle/templates/notes.md.template"
printf '\nBundle-specific notes content.\n' >> "$bundle/templates/notes.md.template"
relocated_notes=$(cd "$scratch" && bash "$bundle/scripts/work-record.sh" init-notes "$project" investigation-probe)
expected=$(cat "$bundle/templates/notes.md.template")
expected=${expected//\{\{slug\}\}/investigation-probe}
equal "$(cat "$relocated_notes")" "$expected"
printf 'Existing evidence\n' >> "$history"
cp "$history" "$scratch/history-before"
equal "$(bash "$helper" init-history "$project" 2026-09-14)" "$history"
cmp "$history" "$scratch/history-before"
notes=$(bash "$helper" init-notes "$project" rust-backend)
equal "$notes" "$project/docs/lusona/notes/rust-backend.md"
[[ -s $notes ]]
printf 'Keep this finding\n' >> "$notes"
cp "$notes" "$scratch/notes-before"
bash "$helper" init-notes "$project" rust-backend > /dev/null
cmp "$notes" "$scratch/notes-before"
ln -s "$notes" "$project/docs/lusona/notes/linked.md"
reject init-notes "$project" linked
mkdir "$project/docs/lusona/notes/directory.md"
reject init-notes "$project" directory

# init-queue creates only the bundled work queue and preserves an existing one.
queue_project="$scratch/queue project"
mkdir "$queue_project"
queue=$(bash "$helper" init-queue "$queue_project")
equal "$queue" "$queue_project/docs/lusona/work.md"
cmp "$queue" "$repository/plugins/lusona/templates/work.md.template"
equal "$(find "$queue_project/docs" -mindepth 1 | LC_ALL=C sort)" "$queue_project/docs/lusona"$'\n'"$queue"
printf 'Existing queue content\n' > "$queue"
cp "$queue" "$scratch/queue-before"
equal "$(bash "$helper" init-queue "$queue_project")" "$queue"
cmp "$queue" "$scratch/queue-before"
equal "$(find "$queue_project/docs" -mindepth 1 | LC_ALL=C sort)" "$queue_project/docs/lusona"$'\n'"$queue"
reject init-queue
reject init-queue "$queue_project" extra
reject init-queue "$scratch/missing"
reject init-queue "$queue"
rm "$queue"
ln -s "$scratch/queue-before" "$queue"
reject init-queue "$queue_project"
rm "$queue"
mkdir "$queue"
reject init-queue "$queue_project"
rmdir "$queue"
cp "$repository/plugins/lusona/templates/work.md.template" "$bundle/templates/work.md.template"
printf '\nBundle-specific queue content.\n' >> "$bundle/templates/work.md.template"
relocated_queue=$(cd "$scratch" && bash "$bundle/scripts/work-record.sh" init-queue "$queue_project")
cmp "$relocated_queue" "$bundle/templates/work.md.template"

# Sequence lookup preserves combined-record and legacy split-record identities.
numbered="$scratch/numbered project"
mkdir "$numbered"
equal "$(bash "$helper" next-adr "$numbered")" '0001'
equal "$(bash "$helper" next-change "$numbered")" '0001'
[[ ! -e $numbered/docs ]]
mkdir -p "$numbered/docs/lusona/specs"
touch "$numbered/docs/lusona/specs/0003-combined.md"
equal "$(bash "$helper" next-change "$numbered")" '0004'
[[ ! -e $numbered/docs/lusona/plans ]]
mkdir -p "$numbered/docs/lusona/adr" "$numbered/docs/lusona/plans"
touch "$numbered/docs/lusona/adr/0001-first.md" "$numbered/docs/lusona/adr/0009-later.md"
touch "$numbered/docs/lusona/adr/README.md"
equal "$(bash "$helper" next-adr "$numbered")" '0010'
touch "$numbered/docs/lusona/adr/0009-conflict.md"
reject next-adr "$numbered"
rm "$numbered/docs/lusona/adr/0009-conflict.md"
touch "$numbered/docs/lusona/adr/not-numbered.md"
reject next-adr "$numbered"
rm "$numbered/docs/lusona/adr/not-numbered.md"
touch "$numbered/docs/lusona/adr/9999-last.md"
reject next-adr "$numbered"
touch "$numbered/docs/lusona/specs/legacy-change.md"
touch "$numbered/docs/lusona/specs/0042-shared.md" "$numbered/docs/lusona/plans/0042-shared.md"
touch "$numbered/docs/lusona/plans/0048-standalone.md"
equal "$(bash "$helper" next-change "$numbered")" '0049'
touch "$numbered/docs/lusona/specs/0048-conflict.md"
reject next-change "$numbered"
rm "$numbered/docs/lusona/specs/0048-conflict.md"
touch "$numbered/docs/lusona/specs/49-malformed.md"
reject next-change "$numbered"

# Date-based records need no sequence allocation and preserve legacy files.
cp "$numbered/docs/lusona/specs/0042-shared.md" "$scratch/legacy-before"
for kind in change adr; do
  directory=specs
  [[ $kind != adr ]] || directory=adr
  response=$(bash "$helper" "init-$kind" "$numbered" add-python-support 2026-09-26)
  record=$(python3 -c 'import json,sys; r=json.load(sys.stdin); assert r["status"] == "created"; print(r["path"])' <<< "$response")
  equal "$record" "$numbered/docs/lusona/$directory/20260926-add-python-support.md"
  [[ $(sed -n 's/^Created: //p' "$record") == 2026-09-26 ]]
  [[ $(sed -n 's/^Updated: //p' "$record") == 2026-09-26 ]]
  printf 'Preserve this evidence\n' >> "$record"
  cp "$record" "$scratch/dated-before"
  conflict_code=0
  bash "$helper" "init-$kind" "$numbered" add-python-support 2026-09-26 > "$scratch/conflict.json" || conflict_code=$?
  equal "$conflict_code" 3
  python3 -c 'import json,sys; r=json.load(open(sys.argv[1])); assert r["status"] == "conflict" and r["path"] == sys.argv[2]' "$scratch/conflict.json" "$record"
  cmp "$record" "$scratch/dated-before"
  reject "init-$kind" "$numbered" ../escape 2026-09-26
  python3 -c 'import json,sys; r=json.load(open(sys.argv[1])); assert r["status"] == "error" and r["message"]' "$scratch/rejected.out"
  reject "init-$kind" "$numbered" add-python-support 2026-02-29
  ln -s "$record" "$numbered/docs/lusona/$directory/20260926-linked.md"
  reject "init-$kind" "$numbered" linked 2026-09-26
  bash "$helper" "init-$kind" "$numbered" another-function 2026-09-26 > /dev/null &
  first=$!
  bash "$helper" "init-$kind" "$numbered" independent-function 2026-09-26 > /dev/null &
  second=$!
  wait "$first"
  wait "$second"
  # Racing creators of one path must yield exactly one success.
  (if bash "$helper" "init-$kind" "$numbered" same-function 2026-09-26 > /dev/null 2>&1; then echo yes; else echo no; fi) > "$scratch/race-one" &
  first=$!
  (if bash "$helper" "init-$kind" "$numbered" same-function 2026-09-26 > /dev/null 2>&1; then echo yes; else echo no; fi) > "$scratch/race-two" &
  second=$!
  wait "$first"
  wait "$second"
  equal "$(sort "$scratch/race-one" "$scratch/race-two")" $'no\nyes'
done
cmp "$numbered/docs/lusona/specs/0042-shared.md" "$scratch/legacy-before"
# JSON responses preserve quoted, escaped, and multiline project paths.
unusual="$scratch/"$'quoted"-backslash\\-newline\nproject'
mkdir "$unusual"
response=$(bash "$helper" init-change "$unusual" json-path 2026-09-26)
python3 -c 'import json,sys; r=json.load(sys.stdin); assert r["path"] == sys.argv[1]' "$unusual/docs/lusona/specs/20260926-json-path.md" <<< "$response"
# Defaults use the local creation date and relocated templates stay self-contained.
cp "$repository/plugins/lusona/templates/spec.md.template" "$bundle/templates/spec.md.template"
printf '\nBundle-specific spec content.\n' >> "$bundle/templates/spec.md.template"
response=$(bash "$bundle/scripts/work-record.sh" init-change "$project" default-date)
record=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["path"])' <<< "$response")
equal "$record" "$project/docs/lusona/specs/$(date +%Y%m%d)-default-date.md"
[[ $(tail -n 1 "$record") == 'Bundle-specific spec content.' ]]
# Templates must remain usable after being saved outside the plugin installation.
mkdir -p "$project/docs/lusona/evidence/template-check"
cp "$repository/plugins/lusona/templates/evidence.md.template" "$project/docs/lusona/evidence/template-check/README.md"
cp "$repository/plugins/lusona/templates/work.md.template" "$project/docs/lusona/work.md"
python3 - "$record" "$notes" "$project/docs/lusona/evidence/template-check/README.md" "$project/docs/lusona/work.md" <<'PYTEST'
from pathlib import Path
import re
import sys
from urllib.parse import urlsplit

broken = []
for name in sys.argv[1:]:
    document = Path(name)
    for target in re.findall(r'\[[^\]]*\]\(([^)]+)\)', document.read_text()):
        link = urlsplit(target)
        if link.scheme or link.netloc or not link.path:
            continue
        if not (document.parent / link.path).exists():
            broken.append(f'{document}: {target}')
assert not broken, 'Broken saved-record links:\n' + '\n'.join(broken)
PYTEST
mkdir "$project/docs/lusona/specs/20260926-existing-directory.md"
reject init-change "$project" existing-directory 2026-09-26
python3 -c 'import json,sys; assert json.load(open(sys.argv[1]))["status"] == "conflict"' "$scratch/rejected.out"
reject init-change "$scratch/missing-project" valid-slug
python3 -c 'import json,sys; assert json.load(open(sys.argv[1]))["status"] == "error"' "$scratch/rejected.out"

# A filesystem write failure is an error, not an existing-record conflict.
python3 - "$helper" "$project" <<'PYTEST'
import json, resource, signal, subprocess, sys

def restrict_writes():
    resource.setrlimit(resource.RLIMIT_FSIZE, (0, 0))
    signal.signal(signal.SIGXFSZ, signal.SIG_IGN)

result = subprocess.run(
    ["bash", sys.argv[1], "init-change", sys.argv[2], "write-failure", "2026-09-26"],
    capture_output=True, text=True, preexec_fn=restrict_writes)
assert result.returncode == 1, result
assert json.loads(result.stdout)["status"] == "error", result
PYTEST

# Legacy lookup still works alongside valid dated records.
rm "$numbered/docs/lusona/specs/49-malformed.md" "$numbered/docs/lusona/adr/9999-last.md"
rm "$numbered/docs/lusona/specs/20260926-linked.md" "$numbered/docs/lusona/adr/20260926-linked.md"
equal "$(bash "$helper" next-change "$numbered")" '0049'
equal "$(bash "$helper" next-adr "$numbered")" '0010'

# Header stamping fills templates, preserves Created and body, and rejects stale dates.
for kind in spec adr; do
  record="$scratch/$kind.md"
  cp "$repository/plugins/lusona/templates/$kind.md.template" "$record"
  bash "$helper" stamp-header "$record" 2026-09-10 > /dev/null
  [[ $(sed -n 's/^Created: //p' "$record") == 2026-09-10 ]]
  bash "$helper" stamp-header "$record" 2026-09-12 > /dev/null
  [[ $(sed -n 's/^Created: //p' "$record") == 2026-09-10 ]]
  [[ $(sed -n 's/^Updated: //p' "$record") == 2026-09-12 ]]
  cp "$record" "$scratch/header-before"
  reject stamp-header "$record" 2026-09-11
  cmp "$record" "$scratch/header-before"
done
record="$scratch/body.md"
printf '# Spec 0042: Example\n\nCreated: <YYYY-MM-DD>\nUpdated: <YYYY-MM-DD>\n\n## Body\nLiteral $HOME and `code`.\n\n' > "$record"
tail -n 4 "$record" > "$scratch/body-before"
bash "$helper" stamp-header "$record" 2026-09-10 > /dev/null
tail -n 4 "$record" > "$scratch/body-after"
cmp "$scratch/body-before" "$scratch/body-after"
cp "$record" "$scratch/header-before"
reject stamp-header "$record" 2026-02-29
cmp "$record" "$scratch/header-before"
printf 'Updated: 2026-09-10\n' >> "$record"
cp "$record" "$scratch/header-before"
reject stamp-header "$record" 2026-09-12
cmp "$record" "$scratch/header-before"
reject stamp-header "$scratch/missing.md" 2026-09-12
ln -s "$record" "$scratch/linked-header.md"
reject stamp-header "$scratch/linked-header.md" 2026-09-12
printf '# Plan 0042: Example\nCreated: 2026-09-10\nUpdated: 2026-09-10\n\nNo final newline' > "$scratch/no-newline.md"
printf '# Plan 0042: Example\nCreated: 2026-09-10\nUpdated: 2026-09-12\n\nNo final newline' > "$scratch/no-newline-expected.md"
bash "$helper" stamp-header "$scratch/no-newline.md" 2026-09-12 > /dev/null
cmp "$scratch/no-newline.md" "$scratch/no-newline-expected.md"

# Context selects queue items by story or services without writing project files.
python3 - "$BASH" "$helper" "$scratch/context project" <<'PYTEST'
import json
import os
from pathlib import Path
import subprocess
import sys

shell, helper, project_name = sys.argv[1:]
context_environment = {**os.environ, "PATH": ""}
project = Path(project_name)
queue = project / "docs/lusona/work.md"
queue.parent.mkdir(parents=True)
classified = """## Active queue

| Work | State | Next action | Completion condition |
| --- | --- | --- | --- |
| Orders | Ready | Visible | Check <!-- lusona:work {"id":"A","services":["訂單"],"needs":[]} --> |
| Shared | Doing | Visible | Check <!-- lusona:work {"id":"B","services":["訂單","Shipping"],"needs":[]} --> |
| Shipping | Review | Visible | Check <!-- lusona:work {"id":"C","services":["Shipping"],"needs":[]} --> |
| Outside | Ready | OUTSIDE_CONTEXT_MARKER | Check <!-- lusona:work {"id":"D","services":["Billing"],"needs":[]} --> |
"""
queue.write_bytes(classified.encode("utf-8"))

def context(code, selection, expected=None):
    result = subprocess.run(
        [shell, helper, "context", project_name, *selection],
        capture_output=True, encoding="utf-8", check=False, env=context_environment,
    )
    assert result.returncode == code, (selection, code, result)
    if code in (0, 2):
        assert "OUTSIDE_CONTEXT_MARKER" not in result.stdout
        assert "UNCLASSIFIED_CONTEXT_MARKER" not in result.stdout
        payload = json.loads(result.stdout)
        assert isinstance(payload["items"], list)
        assert isinstance(payload["issues"], list)
        assert bool(payload["issues"]) == (code == 2)
        assert all(item["id"] != "D" for item in payload["items"])
        if expected is not None:
            assert [(item["id"], item["state"]) for item in payload["items"]] == expected

def verify_project(content):
    assert queue.read_bytes() == content.encode("utf-8")
    assert sorted(path.relative_to(project).as_posix() for path in project.rglob("*")) == [
        "docs", "docs/lusona", "docs/lusona/work.md",
    ]

context(0, ["story", "A"], [("A", "Ready")])
context(0, ["story", "B", "service", "Shipping"], [("B", "Doing")])
context(0, ["service", "訂單"], [("A", "Ready"), ("B", "Doing")])
context(0, ["service", "訂單", "Shipping"], [("A", "Ready"), ("B", "Doing"), ("C", "Review")])
verify_project(classified)
incomplete = classified + "| Unknown | Ideas | UNCLASSIFIED_CONTEXT_MARKER | Check |\n"
queue.write_bytes(incomplete.encode("utf-8"))
context(2, ["service", "訂單"])
context(1, ["service"])
verify_project(incomplete)
queue.write_text(classified.replace("訂單", r'Orders \"West\"'), encoding="utf-8")
context(0, ["service", 'Orders "West"'], [("A", "Ready"), ("B", "Doing")])
queue.write_text(classified.replace('"id":"A"', '"id":"7"'), encoding="utf-8")
context(0, ["story", "7"], [("7", "Ready")])
PYTEST

printf 'Work-record behavioral checks passed.\n'
