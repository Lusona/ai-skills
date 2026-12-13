"""Behavioral fixture invoked by test-work-record.sh."""

import copy
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

helper, scratch = sys.argv[1:]
project = Path(scratch) / "revision project"
ledger_path = "docs/lusona/notes/review.json"
ledger_file = project / ledger_path
ledger_file.parent.mkdir(parents=True)
contents = {
    "AGENTS.md": b"# Instructions\n",
    "reference [*].dat": b"\x00\xff\r\n",
    "contract literal\n": b"binding",
    "docs/lusona/work.md": b"# Work\n",
    "docs/lusona/notes/quoted\"\nfile.md": b"# Note\n",
    "docs/lusona/archive\ncurrent.md": b"Lookalike archive name.\n",
    "docs/lusona/line\nA:file.md": b"Interior drive lookalike.\n",
}
for name, content in contents.items():
    (project / name).write_bytes(content)
ledger = {
    "version": "1", "id": "delivery", "previous": "Mail PDF.\n",
    "direction": "Use billing page. 中", "authority": "Founder, Dec 11.",
    "contracts": ["AGENTS.md", "reference [*].dat", "contract literal\n", 'docs/lusona/notes/quoted"\nfile.md'],
    "reviews": [],
    "unrelated": {"ignore": True},
}

def ruling_digest(value):
    data = "\x00".join(value[field] for field in ("id", "previous", "direction", "authority"))
    return hashlib.sha256(data.encode("utf-8")).hexdigest()


def content_digest(content):
    return hashlib.sha256(content).hexdigest()


def entry(path, disposition="reconciled"):
    review = {
        "path": path, "ruling_sha256": ruling_digest(ledger),
        "sha256": content_digest(contents[path]),
        "disposition": disposition, "reason": "Reviewed.",
    }
    if disposition == "unresolved":
        review.update(owner="Billing team", blocks="Invoice change")
    return review


def issue(path, reason, content=None, **extra):
    return dict(path=path, reason=reason, sha256=None if content is None else content_digest(content), **extra)


ledger["reviews"] = [entry(path) for path in contents]
ledger["reviews"][0]["disposition"] = "unaffected"
ledger["reviews"][1]["disposition"] = "historical"
baseline = copy.deepcopy(ledger)
failures = []

def check(name, value, expected_status, outstanding=(), env=None, path=None, diagnostic=None):
    if path is None:
        path = ledger_path
    data = json.dumps(value, ensure_ascii=False).encode("utf-8") if isinstance(value, dict) else value
    ledger_file.write_bytes(data)
    result = subprocess.run(["bash", helper, "revision-check", str(project), path],
                            capture_output=True, env=env)
    try:
        assert result.returncode == expected_status, (result.returncode, result.stderr.decode(errors="replace"))
        if expected_status == 1:
            assert not result.stdout and result.stderr, result
            if diagnostic:
                assert diagnostic.encode("utf-8") in result.stderr, result.stderr
        else:
            expected = {
                "ruling_sha256": ruling_digest(value),
                "outstanding": sorted(outstanding, key=lambda item: item["path"].encode("utf-8")),
            }
            assert json.loads(result.stdout) == expected, (result.stdout, expected)
        assert ledger_file.read_bytes() == data
    except (AssertionError, ValueError) as error:
        failures.append(f"{name}: {error}")

check("unchanged reviewed inventory", baseline, 0)
changed_ruling = copy.deepcopy(baseline)
changed_ruling["direction"] = "Use mobile billing. 😀"
check("changed ruling", changed_ruling, 2, [issue(path, "changed-ruling", data) for path, data in contents.items()])
work = "docs/lusona/work.md"
updated_work = b"# Work\nNew content.\n"
(project / work).write_bytes(updated_work)
check("changed content", baseline, 2, [issue(work, "changed-content", updated_work)])
check("ruling precedes changed content", changed_ruling, 2, [
    issue(path, "changed-ruling", updated_work if path == work else data) for path, data in contents.items()
])
(project / work).write_bytes(contents[work])
new_paths = ["docs/lusona/\ue000.md", "docs/lusona/😀.md", "docs/lusona/.hidden.md"]
for path in new_paths:
    (project / path).write_bytes(b"new")
check("new records", baseline, 2, [issue(path, "missing-review", b"new") for path in new_paths])
for path in new_paths:
    (project / path).unlink()
renamed = "docs/lusona/renamed.md"
(project / work).rename(project / renamed)
check("renamed record", baseline, 2, [issue(work, "removed"), issue(renamed, "missing-review", contents[work])])
(project / renamed).rename(project / work)
(project / work).unlink()
check("removed record", baseline, 2, [issue(work, "removed")])
acknowledged = copy.deepcopy(baseline)
acknowledged["reviews"] = [review for review in acknowledged["reviews"] if review["path"] != work]
check("acknowledged deletion", acknowledged, 0)
(project / work).write_bytes(contents[work])
unresolved = copy.deepcopy(baseline)
unresolved["reviews"] = [entry(work, "unresolved") if review["path"] == work else review for review in unresolved["reviews"]]
check("unresolved current record", unresolved, 2, [
    issue(work, "unresolved", contents[work], owner="Billing team", blocks="Invoice change", detail="Reviewed.")
])
(project / work).write_bytes(updated_work)
check("changed content precedes unresolved", unresolved, 2, [issue(work, "changed-content", updated_work)])
(project / work).write_bytes(contents[work])
omitted = copy.deepcopy(baseline)
omitted["reviews"] = [review for review in omitted["reviews"] if review["path"] != work]
check("omitted record", omitted, 2, [issue(work, "missing-review", contents[work])])

# A historical path is not a designated source. Do not inspect its filesystem target.
outside = Path(scratch) / "outside-record.md"
outside.write_bytes(b"outside")
(project / "linked").symlink_to(outside)
historical = copy.deepcopy(baseline)
historical["reviews"].append(dict(baseline["reviews"][0], path="linked"))
check("historical path not hashed", historical, 2, [issue("linked", "removed")])
historical["reviews"].append(dict(baseline["reviews"][0], path="agents.md"))
check("literal case-distinct historical path", historical, 2, [issue("linked", "removed"), issue("agents.md", "removed")])
missing_source = copy.deepcopy(baseline)
missing_source["contracts"].append("missing-contract.dat")
check("missing explicit source", missing_source, 1, diagnostic="missing-contract.dat")
bad_values = []
for field, value in [
    ("version", "2"), ("version", 1), ("version", 1.0), ("id", " \t\r\n"), ("id", "with\x00nul"),
    ("direction", None), ("contracts", None), ("contracts", ["AGENTS.md", "AGENTS.md"]),
    ("contracts", [ledger_path]), ("contracts", ["../escape"]), ("contracts", ["DOCS/LUSONA/ARCHIVE/no.md"]),
    ("reviews", {}), ("reviews", baseline["reviews"] + baseline["reviews"][:1]),
]:
    bad = copy.deepcopy(baseline)
    bad[field] = value
    bad_values.append((f"invalid {field}: {value!r}", bad))
for field, value in [
    ("path", ledger_path), ("path", ""), ("path", "docs/lusona/notes/../work.md"), ("path", "/absolute"),
    ("path", "path\\ambiguous"), ("path", "docs/agent/archive/record.md"),
    ("sha256", "A" * 64), ("ruling_sha256", "0" * 63),
    ("disposition", "closed"), ("disposition", ["reconciled"]), ("reason", "\t \r\n"), ("reason", "bad\x00"),
]:
    bad = copy.deepcopy(baseline)
    bad["reviews"][0][field] = value
    bad_values.append((f"invalid review {field}: {value!r}", bad))
bad = copy.deepcopy(unresolved)
for review in bad["reviews"]:
    if review["path"] == work:
        del review["blocks"]
bad_values.append(("unresolved missing blocks", bad))
for name, value in bad_values:
    check(name, value, 1)
for data in [b"", b"[]", b"{", b"{} {}", b'{"version":1,"id":"\xff"}']:
    check(f"invalid JSON {data!r}", data, 1)
encoded = json.dumps(baseline).encode("utf-8")
for token in (b"01", b"1.", b"+1", b"NaN", b"Infinity"):
    check(f"invalid number token {token!r}", encoded.replace(b'"unrelated": {"ignore": true}', b'"unrelated": ' + token, 1), 1)
check("unpaired surrogate escape", encoded.replace(b'"delivery"', b'"\\udc00"', 1), 1)
check("missing ledger", baseline, 1, path="missing.json")
(project / "linked-ledger.json").symlink_to(ledger_file)
check("symlink ledger", baseline, 1, path="linked-ledger.json")
(project / "ledger.txt").write_text(json.dumps(baseline), encoding="utf-8")
check("ledger suffix", baseline, 1, path="ledger.txt")
invalid_name = os.fsdecode(b"bad-\xff.json")
try:
    (project / invalid_name).write_bytes(encoded)
except OSError:
    # Some filesystems cannot store ill-formed UTF-8 names.
    pass
else:
    check("invalid UTF-8 ledger path", baseline, 1, path=invalid_name)
find_env = dict(os.environ, PATH=str(Path(scratch) / "inventory-bin") + os.pathsep + os.environ["PATH"])
check("discovery failure", baseline, 1, env=find_env)
file = project / work
file.chmod(0)
try:
    if not os.access(file, os.R_OK):
        check("record hash read failure", baseline, 1, diagnostic=work)
finally:
    file.chmod(0o600)

# Empty and single-record ledgers use the same result shape.
empty_project = Path(scratch) / "empty revision project"
empty_project.mkdir()
empty = dict(baseline, contracts=[], reviews=[])
project, ledger_path, ledger_file = empty_project, "review.json", empty_project / "review.json"
check("empty inventory", empty, 0)
for depth, expected in [(100, 0), (101, 1)]:
    nested = "leaf"
    for _ in range(depth - 1):
        nested = [nested]
    check(f"depth {depth}", dict(empty, ignored=nested), expected)
too_deep = json.dumps(dict(empty, ignored=nested))[:-1] + ', "ignored": null}'
check("depth limit also applies to an overwritten member", too_deep.encode(), 1)
(project / "single.dat").write_bytes(b"single")
single = dict(empty, contracts=["single.dat"])
check("singleton inventory", single, 2, [issue("single.dat", "missing-review", b"single")])
assert not failures, "\n".join(failures)
