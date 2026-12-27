"""Apply the declared S+ edits to an independent copy of the S fixture."""
import json
import sys
from pathlib import Path

docs = Path(sys.argv[1]) / "docs/lusona"
queue = docs / "work.md"
assert "UNRELATED_ROW_0" not in queue.read_text(encoding="utf-8")
rows = []
for index in range(100):
    name = f"Z{index}"
    service = ("Audit", "Billing")[index % 2]
    record = f"specs/20261202-export-{index}.md"
    data = {"id": name, "services": [service], "needs": [], "record": record}
    rows.append(f'| UNRELATED_ROW_{index} | Ready | Ship | Check <!-- lusona:work {json.dumps(data)} --> |')
    (docs / record).write_text(
        f'<!-- lusona:scope {{"items":["{name}"]}} -->\nORCHID_SPEC_{index}\n'
        f'## Current handoff\nORCHID_HANDOFF_{index}\n<!-- lusona:end -->\n', encoding="utf-8")
text = queue.read_text(encoding="utf-8").replace(
    "Doing | Route confirmed | Blocked until routing approval R14",
    "Review | Route confirmed | Wait for security signoff R29")
queue.write_text(text.replace("\n\n## Icebox", "\n" + "\n".join(rows) + "\n\n## Icebox"), encoding="utf-8")
goal = docs / "notes/epic-refunds.md"
goal.write_text(goal.read_text(encoding="utf-8").replace("after a delay", "after two days"), encoding="utf-8")
