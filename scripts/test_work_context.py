"""Exercise scoped work-record context. Set LUSONA_TEST_PWSH=1 to compare both shells."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
from unittest.mock import patch


ROOT = Path(__file__).resolve().parents[1]
HELPERS = ROOT / "plugins/lusona/scripts"
DISPLAY = "specs/20261201-display.md"
EPIC = "notes/epic-refunds.md"
ORDER_PRODUCT = "Show progress in plain language."
ORDER_HANDOFF = "A waits on B. Planning only. Decision D2 keeps the timeline in order."
REFUND_GOAL = "Customers must be able to follow their refund. Never show internal IDs."
DELAY_CONCERN = "R2: Show a pending notice after a delay. No story covers R2."
TABLE = (
    "| Item / change | State | Completion condition | Current blocker or next action |\n"
    "| --- | --- | --- | --- |\n"
)


def row(text, **metadata):
    return f"| {text} <!-- lusona:work {json.dumps(metadata)} --> |\n"


def scope(text, **selector):
    return f"<!-- lusona:scope {json.dumps(selector)} -->\n{text}\n<!-- lusona:end -->\n"


class WorkContextTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        bash = shutil.which("bash")
        if not bash:
            raise RuntimeError("Bash is required for the scoped context tests.")
        cls.bash = [str(Path(bash).absolute()), str(HELPERS / "work-record.sh")]
        cls.pwsh = None
        if os.environ.get("LUSONA_TEST_PWSH") == "1":
            pwsh = shutil.which("pwsh")
            if not pwsh:
                raise RuntimeError("LUSONA_TEST_PWSH=1 requires pwsh on PATH.")
            cls.pwsh = [str(Path(pwsh).absolute()), "-NoProfile", "-NonInteractive",
                        "-File", str(HELPERS / "work-record.ps1")]

    def setUp(self):
        scratch = ROOT / "tmp"
        scratch.mkdir(exist_ok=True)
        temporary = tempfile.TemporaryDirectory(prefix="work-context-", dir=scratch)
        self.addCleanup(temporary.cleanup)
        self.project = Path(temporary.name)
        self.active = {
            "A": row(
                f"[Display refund]({DISPLAY}) | Doing | Show refund progress | Wait for B",
                id="A", services=["Orders"], needs=["B"], record=DISPLAY, epics=["epic-refunds"],
            ),
            "B": row(
                "Publish refund event | Ready | Deliver event | Waiting for C",
                id="B", services=["Billing", "Audit"], needs=["C"],
            ),
            "C": row(
                "Allow refund delivery | Doing | Route confirmed | Blocked until routing approval R14",
                id="C", services=["Identity"], needs=[],
            ),
            "D": row(
                "ORCHID_INVOICE | Ready | Export ledger | Format times",
                id="D", services=["Billing"], needs=[],
            ),
        }
        self.write_queue()
        self.write("product.md", scope(ORDER_PRODUCT, services=["Orders"]) + scope(
            "ORCHID_PRODUCT", services=["Audit"],
        ))
        self.write(DISPLAY, scope(
            "# Display refund\nAC1 Show refund progress to the buyer. TDD targeted by owner.\n"
            f"## Current handoff\n{ORDER_HANDOFF}", items=["A"],
        ) + scope("ORCHID_SPEC\n## Current handoff\nORCHID_HANDOFF", items=["D"]))
        self.write(EPIC, scope(f"# Track refunds\n{REFUND_GOAL}", all=True) + scope(
            f"R1: A displays the status. {DELAY_CONCERN}", services=["Orders"],
        ) + scope("ORCHID_EPIC", services=["Billing"]))

    def write(self, name, contents):
        path = self.project / "docs/lusona" / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(contents, encoding="utf-8")

    def replace(self, name, old, new):
        contents = (self.project / "docs/lusona" / name).read_text(encoding="utf-8")
        self.assertIn(old, contents)
        self.write(name, contents.replace(old, new))

    def write_queue(self, *, extra="", parked=""):
        self.write(
            "work.md",
            "# Work queue\n\n## Epic overview\n\n"
            "| Epic | Decision | Goal |\n| --- | --- | --- |\n"
            + row(
                f"[epic-refunds]({EPIC}) | Accepted | Customers can track refunds.",
                id="epic-refunds", services=["Orders", "Billing"],
            )
            + "\n## Active queue\n\n" + TABLE + "".join(self.active.values()) + extra
            + "\n## Icebox\n\n" + (TABLE + parked if parked else "No parked work.\n"),
        )

    def context(self, code, *selection):
        arguments = ["context", str(self.project), *selection]
        environment = {**os.environ, "PATH": ""}

        def invoke(command):
            return subprocess.run(
                command + arguments, capture_output=True, check=False, timeout=15, env=environment,
            )

        result = invoke(self.bash)
        if self.pwsh:
            other = invoke(self.pwsh)
            for field in ("returncode", "stderr", "stdout"):
                self.assertEqual(getattr(other, field), getattr(result, field), (selection, field))
        self.assertEqual(result.returncode, code, (selection, result.stderr.decode("utf-8")))
        if code == 1:
            self.assertEqual(result.stdout, b"")
            return result, None
        payload = json.loads(result.stdout)
        for key in ("items", "blockers", "epics", "issues"):
            self.assertIsInstance(payload[key], list)
        for item in payload["items"]:
            self.assertIsInstance(item["parked"], bool)
        self.assertEqual(bool(payload["issues"]), code == 2)
        self.assertTrue(all(isinstance(issue, str) and issue for issue in payload["issues"]))
        return result, payload

    def assert_excluded(self, result, *markers):
        for marker in markers:
            self.assertNotIn(marker.encode("utf-8"), result.stdout + result.stderr)

    def test_story_payload_is_invariant_under_unrelated_growth(self):
        baseline, payload = self.context(0, "story", "A")
        self.assertEqual([item["id"] for item in payload["items"]], ["A"])
        for text in (ORDER_PRODUCT, "Show refund progress to the buyer", "TDD targeted by owner",
                     ORDER_HANDOFF, REFUND_GOAL, "R1: A displays the status"):
            self.assertIn(text.encode("utf-8"), baseline.stdout)
        self.assert_excluded(baseline, "ORCHID_")

        extra_rows = []
        extra_product = []
        for index in range(100):
            item = f"Z{index}"
            service = ("Billing", "Audit")[index % 2]
            record = f"specs/20261202-export-{index}.md"
            extra_rows.append(row(
                f"[ORCHID_ROW_{index}]({record}) | Ready | Ship | Check",
                id=item, services=[service], needs=[], record=record,
            ))
            extra_product.append(scope(f"ORCHID_PRODUCT_{index}", services=[service]))
            self.write(record, scope(
                f"ORCHID_SPEC_{index}\n## Current handoff\nORCHID_HANDOFF_{index}", items=[item],
            ))
        self.write_queue(extra="".join(extra_rows))
        self.replace("product.md", "ORCHID_PRODUCT", "ORCHID_PRODUCT_CHANGED")
        with (self.project / "docs/lusona/product.md").open("a", encoding="utf-8") as product:
            product.writelines(extra_product)
        self.replace(DISPLAY, "ORCHID_HANDOFF", "ORCHID_HANDOFF_CHANGED")

        expanded, _ = self.context(0, "story", "A")
        self.assertEqual(expanded.stdout, baseline.stdout)
        self.assert_excluded(expanded, "ORCHID_")

    def test_cross_service_blockers_follow_transitive_updates_and_missing_items(self):
        result, payload = self.context(0, "story", "A")
        self.assertCountEqual(
            [(entry["id"], entry["state"], entry["owner"]) for entry in payload["blockers"]],
            [("B", "Ready", "Billing"), ("C", "Doing", "Identity")],
        )
        self.assertIn(b"Blocked until routing approval R14", result.stdout)
        self.assert_excluded(result, "ORCHID_INVOICE")

        self.active["C"] = self.active["C"].replace(
            "Doing | Route confirmed | Blocked until routing approval R14",
            "Review | Route confirmed | Wait for security signoff R29",
        )
        self.write_queue()
        result, payload = self.context(0, "story", "A")
        self.assertCountEqual(
            [(entry["id"], entry["state"], entry["owner"]) for entry in payload["blockers"]],
            [("B", "Ready", "Billing"), ("C", "Review", "Identity")],
        )
        self.assertIn(b"Wait for security signoff R29", result.stdout)
        self.assert_excluded(result, "routing approval R14")

        del self.active["C"]
        self.write_queue()
        _, payload = self.context(2, "story", "A")
        self.assertEqual([entry["id"] for entry in payload["blockers"]], ["B"])
        self.assertRegex("\n".join(payload["issues"]), r"\bC\b")

    def test_corrected_epic_concern_survives_a_fresh_lookup(self):
        result, payload = self.context(0, "story", "A")
        self.assertEqual([epic["id"] for epic in payload["epics"]], ["epic-refunds"])
        self.assertIn(DELAY_CONCERN.encode("utf-8"), result.stdout)
        corrected = "R2: Show a pending notice after two days. No story covers R2."
        self.replace(EPIC, DELAY_CONCERN, corrected)

        resumed, payload = self.context(0, "story", "A")
        self.assertEqual([epic["id"] for epic in payload["epics"]], ["epic-refunds"])
        self.assertIn(REFUND_GOAL.encode("utf-8"), resumed.stdout)
        self.assertIn(corrected.encode("utf-8"), resumed.stdout)
        self.assert_excluded(resumed, DELAY_CONCERN, "ORCHID_EPIC")

    def test_service_without_an_epic_still_loads_its_items(self):
        result, payload = self.context(0, "service", "Identity")
        self.assertEqual([item["id"] for item in payload["items"]], ["C"])
        self.assertEqual(payload["epics"], [])
        self.assert_excluded(result, REFUND_GOAL, DELAY_CONCERN)

    def test_unicode_story_selection_is_independent_of_the_host_character_database(self):
        # U+16EA0 is a letter in Unicode 17. Some host libraries classify it as unassigned.
        story = "\U00016ea0-1"
        record = "notes/été 01.md"
        self.active[story] = row(
            "Verify totals | Ready | Totals match | Review", id=story,
            services=["Orders"], needs=[], record=record,
        )
        self.write(record, scope("Compare monthly totals.", items=[story]))
        self.write_queue()
        for selector in (story, record):
            with self.subTest(selector=selector):
                _, payload = self.context(0, "story", selector)
                self.assertEqual([item["id"] for item in payload["items"]], [story])
                self.assertEqual(payload["items"][0]["records"][0]["excerpts"], ["Compare monthly totals."])

    def test_escaped_unicode_and_punctuation_in_service_names_match_exactly(self):
        for item, service in (("E", 'Orders "東京📦"; $HOME'), ("F", 'orders "東京📦"; $HOME')):
            self.active[item] = row(
                "Dispatch | Ready | Deliver package | Check carrier", id=item, services=[service], needs=[],
            )
            self.write_queue()
            with self.subTest(service=service):
                _, payload = self.context(0, "service", service)
                self.assertEqual([(entry["id"], entry["services"]) for entry in payload["items"]],
                                 [(item, [service])])

    def test_story_is_narrower_than_service_and_active_priority_precedes_icebox(self):
        self.active = {
            "A2": row(
                f"[Refund date]({DISPLAY}) | Ready | Show the refund date | Check order records",
                id="A2", services=["Orders"], needs=[], record=DISPLAY, epics=["epic-refunds"],
            ),
            **self.active,
        }
        self.write_queue(parked=row(
            "Refund timezone | Ready | Display timezone | Parked until localization",
            id="P", services=["Orders"], needs=[],
        ))
        self.replace(DISPLAY, scope("ORCHID_SPEC\n## Current handoff\nORCHID_HANDOFF", items=["D"]),
                     scope("Refund date agreement.", items=["A2"]))

        story, payload = self.context(0, "story", "A")
        self.assertEqual([item["id"] for item in payload["items"]], ["A"])
        self.assert_excluded(story, "Refund date agreement.", "Refund timezone")
        service, payload = self.context(0, "service", "Orders")
        self.assertEqual(
            [(item["id"], item["parked"]) for item in payload["items"]],
            [("A2", False), ("A", False), ("P", True)],
        )
        self.assertIn(b"Refund date agreement.", service.stdout)

    def test_shared_state_change_appears_once_in_each_view(self):
        def assert_views(state):
            for selection, expected in (
                (("Billing",), [("B", state), ("D", "Ready")]),
                (("Audit",), [("B", state)]),
                (("Billing", "Audit"), [("B", state), ("D", "Ready")]),
            ):
                with self.subTest(selection=selection, state=state):
                    _, payload = self.context(0, "service", *selection)
                    self.assertEqual([(item["id"], item["state"]) for item in payload["items"]], expected)
                    shared = next(item for item in payload["items"] if item["id"] == "B")
                    self.assertCountEqual(shared["services"], ["Billing", "Audit"])
                    self.assertEqual(shared["needs"], ["C"])

        assert_views("Ready")
        self.active["B"] = self.active["B"].replace("| Ready |", "| Doing |")
        self.write_queue()
        assert_views("Doing")

    def test_unclassified_queue_rows_report_partial_coverage_without_leaking(self):
        for entry in (
            "| ORCHID_UNCLASSIFIED | Ideas | Unassigned | Investigate |\n",
            row("ORCHID_UNCLASSIFIED | Ideas | Unassigned | Investigate", id="E", needs=[]),
            '| ORCHID_UNCLASSIFIED | Ideas | Unassigned | Investigate <!-- lusona:work '
            '{"id":"E","services":["Billing"],"services":["Orders"],"needs":[]} --> |\n',
        ):
            with self.subTest(entry=entry):
                self.write_queue(extra=entry)
                result, payload = self.context(2, "story", "A")
                self.assertEqual([item["id"] for item in payload["items"]], ["A"])
                self.assert_excluded(result, "ORCHID_UNCLASSIFIED")

    def test_missing_needs_are_distinct_from_an_explicit_empty_list(self):
        _, complete = self.context(0, "story", "C")
        self.assertEqual(complete["items"][0]["needs"], [])

        self.active["C"] = row(
            "Allow refund delivery | Doing | Route confirmed | Check routing",
            id="C", services=["Identity"],
        )
        self.write_queue()
        _, partial = self.context(2, "story", "C")
        self.assertEqual([item["id"] for item in partial["items"]], ["C"])
        self.assertNotEqual(partial["items"][0]["needs"], [])
        self.assertRegex("\n".join(partial["issues"]), r"\bC\b")

    def test_unknown_story_reports_partial_coverage_without_broadening(self):
        result, payload = self.context(2, "story", "unknown-story")
        self.assertEqual(payload["items"], [])
        self.assertEqual(payload["blockers"], [])
        self.assertEqual(payload["epics"], [])
        self.assert_excluded(result, ORDER_PRODUCT, ORDER_HANDOFF, REFUND_GOAL, "ORCHID_")

    def test_missing_story_argument_is_a_usage_error(self):
        self.context(1, "story")

    def test_action_ending_in_backslash_keeps_its_last_character(self):
        self.write_queue(extra=row(
            "Mount data | Ready | Volume available | Inspect volume D:\\",
            id="V", services=["Storage"], needs=[],
        ))
        _, payload = self.context(0, "story", "V")
        self.assertEqual(payload["items"][0]["action"], "Inspect volume D:\\")
        with patch.dict(os.environ, BASH_COMPAT="3.2"):
            _, compatible = self.context(0, "story", "V")
        self.assertEqual(compatible, payload)

    def test_conflicting_dependency_records_report_partial_coverage(self):
        self.write_queue(extra=row(
            "Conflicting refund delivery | Ready | Route confirmed | No blocker",
            id="C", services=["Identity"], needs=[],
        ))
        _, payload = self.context(2, "story", "A")
        self.assertRegex("\n".join(payload["issues"]), r"\bC\b")

    def test_invalid_dependency_shape_cannot_hide_a_duplicate_story(self):
        nested = "[" * 110 + '"B"' + "]" * 110
        self.write_queue(extra=(
            '| Another story | Ready | Write | Check <!-- lusona:work '
            '{"id":"A","services":["Orders"],"needs":' + nested + '} --> |\n'
        ))
        result, payload = self.context(2, "story", "A")
        self.assertEqual(payload["items"], [])
        self.assert_excluded(result, "Another story", ORDER_HANDOFF, REFUND_GOAL)

    def test_dependency_cycle_reports_partial_coverage(self):
        self.active["C"] = row(
            "Allow refund delivery | Doing | Route confirmed | Wait for B",
            id="C", services=["Identity"], needs=["B"],
        )
        self.write_queue()
        _, payload = self.context(2, "story", "A")
        self.assertCountEqual([entry["id"] for entry in payload["blockers"]], ["B", "C"])

    def test_malformed_marked_record_content_is_never_exposed(self):
        for malformed in (
            "<!-- lusona:scope {bad json} -->\nORCHID_MALFORMED\n<!-- lusona:end -->\n",
            '<!-- lusona:scope {"items":["A"]} -->\nORCHID_MALFORMED\n',
        ):
            with self.subTest(opening=malformed.splitlines()[0]):
                self.write(DISPLAY, scope(ORDER_HANDOFF, items=["A"]) + malformed)
                result, _ = self.context(2, "story", "A")
                self.assert_excluded(result, "ORCHID_MALFORMED")

    def test_indented_markdown_examples_never_select_work(self):
        for prefix in ("    ", "\t"):
            with self.subTest(indent=repr(prefix)):
                example = scope("ORCHID_EXAMPLE", all=True)
                self.write(DISPLAY, scope(ORDER_HANDOFF, items=["A"]) + "\n" +
                           "".join(prefix + line for line in example.splitlines(keepends=True)))
                self.write_queue(extra="\n" + prefix + row(
                    "ORCHID_ROW | Doing | Ship | Check", id="X", services=["Orders"], needs=[],
                ))
                result, payload = self.context(0, "service", "Orders")
                self.assert_excluded(result, "ORCHID_")
                self.assertEqual([item["id"] for item in payload["items"]], ["A"])

    def test_legacy_title_or_record_collision_requires_explicit_id(self):
        self.write_queue(extra=(
            "| [Display refund](specs/legacy.md) | Ready | ORCHID_LEGACY | Wait |\n"
            f"| [Other]({DISPLAY}) | Ready | ORCHID_LEGACY | Wait |\n"))
        for selector in ("Display refund", DISPLAY, f"docs/lusona/{DISPLAY}"):
            with self.subTest(selector=selector):
                result, payload = self.context(2, "story", selector, "service", "Orders")
                self.assertEqual(payload["items"], [])
                self.assert_excluded(result, "ORCHID_", ORDER_HANDOFF, REFUND_GOAL)
        result, payload = self.context(2, "story", "A")
        self.assertEqual([item["id"] for item in payload["items"]], ["A"])
        self.assert_excluded(result, "ORCHID_")

    def test_missing_indirect_owning_record_prevents_readiness(self):
        self.active["C"] = row(
            "[Routing](specs/route.md) | Done | Route accepted | Verified",
            id="C", services=["Identity"], needs=[],
        )
        self.write_queue()
        _, partial = self.context(2, "story", "A")
        self.assertRegex("\n".join(partial["issues"]), r"\bC\b")
        self.write("specs/route.md", scope("ORCHID_BLOCKER_BODY", all=True))
        result, _ = self.context(0, "story", "A")
        self.assert_excluded(result, "ORCHID_BLOCKER_BODY")

    def test_reused_parent_keeps_its_goal_without_duplicate_epic_tracking(self):
        parent = "specs/20261201-statements.md"
        self.write(parent, scope("Customers can inspect monthly totals.", all=True) +
                   scope("W1 verifies the displayed amount.", items=["W1"]) +
                   scope("ORCHID_OTHER_WORK", items=["W2"]))
        self.write("notes/display.md", scope("Display confirmed totals.", items=["W1"]))
        self.active["W1"] = row(
            "Display totals | Doing | Show amount | Verify imports",
            id="W1", services=["Billing"], needs=[], record="notes/display.md", records=[parent],
        )
        self.write_queue()
        result, payload = self.context(0, "story", "W1", "service", "Billing")
        self.assertEqual(payload["epics"], [])
        self.assertIn(b"Customers can inspect monthly totals.", result.stdout)
        self.assertIn(b"W1 verifies the displayed amount.", result.stdout)
        self.assert_excluded(result, "ORCHID_", REFUND_GOAL)

    def test_shared_story_in_one_service_uses_only_that_services_excerpts(self):
        self.active["B"] = row(
            "Publish event | Doing | Publish | Wait for C", id="B", services=["Billing", "Audit"],
            needs=["C"], record="notes/event.md", records=["adr/20261201-event.md"],
        )
        self.write_queue()
        self.write("notes/event.md", scope("B plans only.", items=["B"]) +
                   scope("Use the ledger.", services=["Billing"]) +
                   scope("ORCHID_EVENT", services=["Audit"]))
        self.write("adr/20261201-event.md", scope("Decision D7", all=True))
        result, payload = self.context(0, "story", "B", "service", "Billing")
        self.assertEqual([item["id"] for item in payload["items"]], ["B"])
        self.assertEqual([item["id"] for item in payload["blockers"]], ["C"])
        for phrase in ("B plans only.", "Use the ledger.", "Decision D7"):
            self.assertIn(phrase.encode(), result.stdout)
        self.assert_excluded(result, "ORCHID_")
        mismatch, payload = self.context(2, "story", "B", "service", "Orders")
        for key in ("items", "product", "epics", "blockers"):
            self.assertEqual(payload[key], [])
        self.assert_excluded(mismatch, "ORCHID_", "B plans only.", "Decision D7")

    def test_fresh_session_resolves_a_unique_title_or_handoff_path_only(self):
        expected, _ = self.context(0, "story", "A")
        for selector in ("Display refund", DISPLAY, f"docs/lusona/{DISPLAY}"):
            actual, _ = self.context(0, "story", selector)
            self.assertEqual(actual.stdout, expected.stdout)
        self.write_queue(extra=row(
            f"[Another story]({DISPLAY}) | Ready | Show dates | Check",
            id="A2", services=["Orders"], needs=[], record=DISPLAY,
        ))
        ambiguous, payload = self.context(2, "story", DISPLAY)
        self.assertEqual(payload["items"], [])
        self.assert_excluded(ambiguous, ORDER_HANDOFF, "Another story")

    def test_service_keeps_epic_gaps_after_the_last_story_leaves_the_queue(self):
        del self.active["A"]
        self.write_queue()
        result, payload = self.context(0, "service", "Orders")
        self.assertEqual(payload["items"], [])
        self.assertEqual([epic["decision"] for epic in payload["epics"]], ["Accepted"])
        self.assertIn(DELAY_CONCERN.encode(), result.stdout)
        self.assert_excluded(result, "ORCHID_", ORDER_HANDOFF)

    def test_disjoint_or_unrecognized_epic_is_not_a_source_of_context(self):
        for old, new in (("Accepted", "Uncertain"), ('["Orders", "Billing"]', '["Audit"]')):
            with self.subTest(new=new):
                self.write_queue()
                self.replace("work.md", old, new)
                result, payload = self.context(2, "story", "A")
                self.assertEqual(payload["epics"], [])
                self.assert_excluded(result, REFUND_GOAL, DELAY_CONCERN)

    def test_partial_coverage_does_not_open_unclassified_or_out_of_tree_records(self):
        self.write("notes/outside.md", scope("ORCHID_OUTSIDE", all=True))
        self.write(DISPLAY, "ORCHID_LEGACY\n")
        result, _ = self.context(2, "story", "A")
        self.assert_excluded(result, "ORCHID_")
        for path in ("specs/../notes/outside.md", "archive/old.md",
                     "notes/missing.md", "../outside.md", "/outside.md"):
            with self.subTest(path=path):
                self.write_queue()
                self.replace("work.md", DISPLAY, path)
                result, _ = self.context(2, "story", "A")
                self.assert_excluded(result, "ORCHID_")

    @unittest.skipUnless(os.name == "posix", "A backslash separates directories on Windows.")
    def test_literal_backslash_root_uses_only_the_requested_project(self):
        literal = self.project / r"plain\project"
        nested = self.project / "plain" / "project"
        for root in (literal, nested):
            shutil.copytree(self.project / "docs", root / "docs")
        self.project = nested
        self.replace("work.md", "Display refund", "ORCHID_OTHER_PROJECT")
        self.project = literal
        result, payload = self.context(0, "story", "A")
        self.assertEqual([item["title"] for item in payload["items"]], ["Display refund"])
        self.assertIn(ORDER_HANDOFF.encode("utf-8"), result.stdout)
        self.assert_excluded(result, "ORCHID_OTHER_PROJECT")

    def test_symlinks_never_supply_project_content(self):
        docs = self.project / "docs/lusona"
        self.write("notes/other.md", scope("ORCHID_OTHER", all=True))
        try:
            (docs / "notes/link.md").symlink_to("other.md")
        except (OSError, NotImplementedError) as error:
            self.skipTest(f"Cannot create a test symlink here: {error}")
        self.replace("work.md", DISPLAY, "notes/link.md")
        result, _ = self.context(2, "story", "A")
        self.assert_excluded(result, "ORCHID_")
        (docs / "work.md").rename(docs / "copy.md")
        (docs / "work.md").symlink_to("copy.md")
        self.context(1, "story", "A")

    @unittest.skipUnless(hasattr(os, "mkfifo"), "Named pipes require a POSIX filesystem.")
    def test_named_pipes_are_rejected_before_reading(self):
        docs = self.project / "docs/lusona"
        os.mkfifo(docs / "specs/pipe.md")
        self.replace("work.md", DISPLAY, "specs/pipe.md")
        result, _ = self.context(2, "story", "A")
        self.assert_excluded(result, ORDER_HANDOFF, "ORCHID_")
        (docs / "work.md").rename(docs / "copy.md")
        os.mkfifo(docs / "work.md")
        self.context(1, "story", "A")

    def test_examples_and_damaged_markers_do_not_classify_text(self):
        self.write(DISPLAY, scope(ORDER_HANDOFF, items=["A"]) +
                   "~~~markdown\n" + scope("ORCHID_EXAMPLE", all=True) + "~~~\n")
        result, _ = self.context(0, "story", "A")
        self.assert_excluded(result, "ORCHID_")
        for damaged in (
            '<!-- lusona:scope {"items":["A"]} -->\n<!-- lusona:end broken -->\n',
            '<!-- lusona:scope {"items":["D"],"items":["A"]} -->\n',
            '<!-- lusona:scope {"all":true} -->\n<!-- lusona:scope {"items":["D"]} -->\n',
        ):
            with self.subTest(damaged=damaged):
                self.write(DISPLAY, damaged + "ORCHID_PRIVATE\n<!-- lusona:end -->\n")
                result, _ = self.context(2, "story", "A")
                self.assert_excluded(result, "ORCHID_")


if __name__ == "__main__":
    unittest.main()
