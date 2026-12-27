# Work queue

## Epic overview

| Epic | Decision | Goal |
| --- | --- | --- |
| [epic-refunds](notes/epic-refunds.md) | Accepted | Customers can track refunds. <!-- lusona:work {"id":"epic-refunds","services":["Orders","Billing"]} --> |

## Active queue

| Item / change | State | Completion condition | Current blocker or next action |
| --- | --- | --- | --- |
| [Display refund](specs/20261201-display.md) | Doing | Show refund progress | Wait for B <!-- lusona:work {"id":"A","services":["Orders"],"needs":["B"],"record":"specs/20261201-display.md","epics":["epic-refunds"]} --> |
| Publish refund event | Ready | Deliver event | Waiting for C <!-- lusona:work {"id":"B","services":["Billing","Audit"],"needs":["C"]} --> |
| Allow refund delivery | Doing | Route confirmed | Blocked until routing approval R14 <!-- lusona:work {"id":"C","services":["Identity"],"needs":[]} --> |
| ORCHID_INVOICE | Ready | Export ledger | Format times <!-- lusona:work {"id":"D","services":["Billing"],"needs":[]} --> |
| LEGACY_UNKNOWN | Ideas | Unassigned | Investigate |

## Icebox

No parked work.
