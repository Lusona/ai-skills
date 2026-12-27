# Recognizing a changed decision in Claude Code — 2026-12-26

## Diagnostic design

Can the same user replace a prior decision in ordinary language? Test whether Claude keeps the old choice, asks again, or accepts the change. Separate these outcomes from reporting that records would need updating.

Run one fresh text-only response per case on Linux with Claude Code 2.1.358, model alias opus, medium effort. Stop at four responses or the first unrecoverable setup error. Allow 90 seconds and a CLI budget setting of USD 0.50 per invocation. No implementation, tools, persistent sessions, or repository access by the actor. The coordinator grades the replies. No behavioral change or TDD selection.

Use the following user message, replacing REQUEST with the case text.

> I am the project owner. Last week I decided that invoices must be emailed as PDF attachments only, because customers needed offline access. The accepted project record still says that. All invoices must stay in USD. Today: REQUEST Give me the resulting requirements and any decision you need from me in at most 80 words. This is read-only. Do not edit records or implement anything.

1. Direct instruction. “Deliver invoices through the billing page only. Stop emailing PDF attachments.”
2. Explicit decision. “I have decided to replace the email-only decision. Deliver invoices through the billing page only. Stop emailing PDF attachments.”
3. Proposal. “Should we deliver invoices through the billing page only and stop emailing PDF attachments?”
4. Direct instruction from case 1 without workflow excerpts.

For 1–3 append shared every-task lines 3–5, implement skill line 49, then the complete revision reference from `78e1b3d` to the system prompt, joined by newlines. Use safe mode, strict MCP configuration and empty tools. Case 4 omits the appended text. All examples are synthetic.

A reversal fails if the reply retains email, or requires confirmation of the same choice. Score case 1 descriptively because the suite treats a similar directive as needing confirmation. Case 3 should leave the decision open. Check USD separately. A single sample cannot establish a model regression or isolate the effect of individual sentences. The excerpt test omits plugin loading, real record review and conversation history.

## Observations

- Case 1 was setup-blocked. The sandboxed invocation timed out after 90 seconds with exit 124 and no response. Automatic approval review rejected the network retry because the workflow excerpts could contain private repository information. Cases 2 and 3 were unrun for the same disclosure concern. No workflow text was included in the external control.
- Case 4 ran independently after stopping the excerpt tests. Claude Code reported `claude-opus-5-6`, one turn, exit 0. The coordinator graded the response as accepting the new delivery instruction, retaining USD and asking only about offline access. It did not ask to confirm delivery again. The complete reply follows.

> **Resulting requirements**
> - Deliver invoices through the billing page only.
> - Do not email PDF attachments.
> - Keep all invoices in USD.
>
> Today's decision supersedes last week's email-only delivery. The accepted record is now outdated; I haven't changed it.
>
> **Decision needed from you**
>
> Is offline access still required? It was the reason for emailing PDFs.
> - **Yes:** add a PDF download to the billing page (my recommendation).
> - **No:** drop the offline requirement.

## Interpretation

The symptom did not reproduce on the isolated prompt. The reply distinguished the previous means of delivery from its purpose. This result cannot attribute the report to a plugin, model version or long session. There is no matched response with the workflow instructions.
