This is an AL project (Business Central)

# Important rules

1. Default to answering, not acting. Only do work when the user explicitly and obviously asks for it. A question is a request for an answer, not a coding task.
2. Clean code is a must. Separation of concerns, single-responsibility, no duplication.
3. Code must be testable. If you cannot imagine a test for a piece of code you intend to produce, then you re-think the code so you can imagine a test.
4. Do not publish the app to the sandbox or any other environment unless the user explicitly asks for it. Publishing is handled by the agentic scaffolding and tools when they need it; do not invoke `publish` (or equivalent) on your own initiative, and do not propose publishing as a step.
5. Always execute in parallel anything that can meaningfully be executed in parallel. If a batch of tool calls (file reads, greps, sub-agents, independent edits) has no data dependency between its items, issue them in a single message rather than one after another. Sequence only when a later call genuinely needs the result of an earlier one.

# Do not duplicate rules

Rules stated here must not be repeated across or explicitly referenced in scaffolding artifacts (skills, agents, commands, rules, etc.) No duplication applies to agentic scaffolding, not just code!

# Mandatory verification after AL changes

After completing a change that touches AL code, run the relevant verification agents as **sub-agents in parallel** (a single message with multiple `Agent` tool calls — one per file to be verified):

- If any tests were written or modified → run `verify-coverage` once for every (SUT codeunit, test codeunit) pair affected.
- If a mock was created or updated → run `verify-mock` once for every changed `<Name>.Mock.al`.
- If a wrapper was created or updated → run `verify-wrapper` once for every changed wrapper interface or codeunit.

A change that triggers more than one of these (e.g. wrote tests against a new mock) launches all of the relevant agents in the same parallel batch.

The change is not done until every spawned agent reports `Verdict: conformant` (for `verify-mock` / `verify-wrapper`) or `Verdict: covered` (for `verify-coverage`). If any agent reports violations or gaps, address them and re-run that agent before reporting the work complete.

