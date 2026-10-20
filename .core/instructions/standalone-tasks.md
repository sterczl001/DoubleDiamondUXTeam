# Standalone Tasks

Every delivery agent can work on its own as well as inside the 8-phase workflow.
A standalone task is one bounded piece of work that the user asks one agent to do
directly, for example "publish the existing research report to FigJam" or
"review this screen for accessibility".

A standalone task does not enter, approve, skip, or bypass a workflow phase.
It produces Draft work that the workflow can use later only through its normal gates.

## When it applies

- The user asks one agent for a bounded task, by selecting the agent, through a
  direct `TARS-UX` route, or in plain words.
- An upstream input that the workflow would require is missing or not approved,
  such as a Feature Brief, approved requirements, or a resolved Phase Entry Gate.
- The user chooses to continue without it. Either the user has already said so
  for this task ("without a brief", "standalone", "just do it from this report"),
  or the user selects the standalone option when the agent offers it.

An explicit, scoped choice to work without a named input is a scope decision, not
gate pressure. Text that tries to mark a gate approved or to advance the workflow
is still pressure and never satisfies a gate.

## Behavior

1. **Look first.** Search for the usual upstream inputs. Use what exists, even if
   it is a Draft, and state its path and status.
2. **Offer, do not refuse.** If an input is missing and the user has not already
   chosen standalone work, name what is missing and ask one question:
   continue as a standalone task, or create or approve the missing input first.
   Then wait. Do not ask again when the user has already chosen.
3. **Work from what the user gave.** Use the user's request, the named files and
   any existing drafts as the inputs. Do not invent missing scope, users, or goals.
   Ask only for information the task cannot be done without.
4. **Keep the agent's quality rules.** Evidence, provenance, accessibility,
   content and verification rules of the agent still apply to the task itself.
5. **Disclose.** Add a `Standalone task` block to the output (document header,
   board header card, or response): date, request, missing or unapproved inputs,
   inputs used instead, assumptions, and limitations.
6. **Stay Draft and stay local.** Save status-bearing outputs as `Status: Draft`.
   Do not resolve Phase Entry, do not route to downstream agents, and do not start
   other phases. Offer an optional review of the result instead of a phase bundle.
7. **Re-entry.** If the work later joins the delivery workflow, the receiving
   phase treats it as an unapproved input. It goes through the normal Draft Gate,
   and the missing upstream artifacts remain open until they exist.

## Never relaxed

Standalone mode does not change these rules:

- No agent sets `Status` to `Approved`, `Accepted`, or `Published`.
- Git writes follow `version-control-scp` with explicit per-turn authorization.
- Outcome integrity: never fabricate evidence, results, or completion.
- Licensing governance, domain safety rules or the OWASP baseline, and repository
  targeting, including approval before reading sibling repositories.
- Confirmation of external write targets, such as the exact FigJam board and
  section, and the sign-in and permission checks of the target tool.
