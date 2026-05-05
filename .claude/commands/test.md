---
description: Add missing unit tests for a specified function (SUT). Additive only — never duplicates existing tests, refuses if the SUT is unclear or already fully covered.
argument-hint: <function name in object> [— optional scenario / what to test]
---

# /test

Add unit tests for the function identified in `$ARGUMENTS`. **Additive only.** Never delete or rewrite existing tests; only add tests that cover currently-uncovered independent paths of the named SUT.

This command **operates on AL code** in this project. It is governed by the project's existing skills — `tdd`, `writing-unit-tests`, `using-mocks`, `writing-mocks`, `writing-al-code` — and the verification agents listed in `CLAUDE.md`. Do not restate their rules; load and apply them.

## Stage 1 — Parse the input. Refuse if the SUT is unclear.

Read `$ARGUMENTS`. Extract:

- **SUT object** — the codeunit, table, page, etc. that owns the function. Must be unambiguous (a quoted name, a fully-qualified identifier, or a single matching object in the project).
- **SUT function** — the procedure under test, by name. Must exist on the SUT object.
- **Optional scenario** — anything after `—` / `:` / `with` / `when`, telling you *which path or behaviour* the user wants exercised. Treat as supplementary; do not invent.

Refuse and stop — do **not** scaffold anything — when any of these hold:

- The arguments are empty, or do not name a function.
- The function name does not resolve uniquely (multiple objects expose a procedure of that name and the user did not pin the object).
- The named procedure is a trivial overload per `writing-unit-tests` rule 3 (it forwards to a testable internal overload with default dependencies).
- The named procedure exists on a non-codeunit object (table, page, …). Per `writing-al-code` rule 1, logic lives only on Logic codeunits — point the user at the corresponding Logic codeunit's procedure and ask them to re-run.
- The procedure exists but has no real logic per `writing-unit-tests` rule 2 (no branch, loop, validation, mutation, or decision). Report this and stop.

When you refuse, say which condition tripped and what the user can supply to unblock you. **Never** guess the SUT.

## Stage 2 — Locate the existing test file (or determine where it must live).

The project rule (per `writing-unit-tests` rule 4) is **one test codeunit per source codeunit**, with the test path mirroring the source path under `test/src/` instead of `app/src/`.

1. Compute the expected test path by mirroring the SUT file's path: replace `app/src/` with `test/src/` and replace the source-file suffix (`.Logic.Codeunit.al`, `.Codeunit.al`, etc.) with the test suffix that the existing project uses for that flavour of source — e.g. `<Name>.Logic.Test.al` for a Logic codeunit, `<Name>.Test.al` for a doublet codeunit. When in doubt, look at a sibling test under `test/src/` for the same kind of source object and copy its filename shape.
2. **Verify the SUT is not already tested elsewhere.** Search `test/src/` for any test codeunit that already exercises the SUT (Glob `<SutFilenameStem>*.Test.al` and Grep for `Codeunit "<Sut Object Name>"` and for the function name). If a test file already exists — even at a path that does not match the mirrored layout — **that** is the file you add to. Do not create a parallel test file.
3. If no test file exists, the new file goes at the mirrored path you computed in step 1. Create it with the standard header (per existing test files in this project) and the `Subtype = Test` codeunit declaration, then proceed.

Report the resolved test-file path before going further so the user can object if step 2 picked a file they didn't expect.

## Stage 3 — Determine what is missing. Stop early if nothing is.

Spawn the `verify-coverage` agent against the (SUT, test) pair to enumerate uncovered independent paths. Pass it the SUT path and the test path resolved in Stage 2. The agent's output drives every decision below:

- **`Verdict: covered`** — the SUT is at 100% cyclomatic-complexity coverage. **Stop and report**: there is nothing to add, the SUT is fully covered, and no further tests can be justified by coverage alone. The user must either point at a specific scenario / mutation they want exercised, or accept that the suite is complete. Do **not** invent a test "for completeness" or "for safety" — duplicate coverage violates the additive-only contract of this command.

  Exception: if `$ARGUMENTS` already supplied a specific scenario (Stage 1's optional clause), evaluate whether that scenario is genuinely a new independent path or a paraphrase of an existing one. If new, proceed. If a paraphrase, report that the scenario is already covered by `<existing test name>` and stop.

- **`Verdict: gaps`** — the agent's report lists every uncovered path with concrete trigger data, the discriminating assertion, and the mock dependencies. Continue to Stage 4 with that list as your spec.

If the user supplied an explicit scenario in Stage 1, cross-check it against the gap list. Prefer the user's framing for the test name and Arrange shape, but the test must still target an actually-uncovered path. If the scenario the user described is already covered, say so and stop.

## Stage 4 — Write the missing tests, one per uncovered path.

Apply the existing skills — do not reproduce their rules here. In particular:

- **`tdd`** governs the order of work. Because Stage 3 already named the missing tests and you are adding to existing production code, you are starting at the boundary of Stage 1 (any contract gap?) → Stage 2 (red) → Stage 3 (green is already there because the SUT exists and behaves correctly — confirm by running the suite). The new tests must initially fail when the production behaviour they pin is mutated; Stage 5 mutation testing applies to them.
- **`writing-unit-tests`** governs the shape of every new test — meaningful (rule 1), Arrange/Act/Assert with bare markers (rule 8), discriminating names (rule 7), temporary records (rule 5), one independent path per test (rule 6), and respect for AL field-length limits.
- **`using-mocks`** governs Factory injection when the path under test crosses a Factory-injected interface. Use the existing mock for that interface.
- **`writing-mocks`** governs authoring a mock — but **only** when no mock yet exists for an interface the new tests must substitute. If a mock already exists, do not touch it.

Add each test to the file resolved in Stage 2, in a sensible position (next to existing tests of the same procedure if any, otherwise grouped by procedure). Do not reorder or edit existing tests.

After each test is written, build (`mcp__al__al_build` / `mcp__al__al_compile`) and run the whole suite (`mcp__al__al_run_tests`) — every pre-existing test must stay green and every new test must pass.

## Stage 5 — Mandatory verification.

Per `CLAUDE.md`, after AL changes run the verification agents as **sub-agents in parallel**, in a single message with multiple `Agent` tool calls:

- `verify-coverage` for every (SUT codeunit, test codeunit) pair you touched — to confirm the gaps from Stage 3 are now closed.
- `verify-mock` for every `<Name>.Mock.al` you authored or modified.
- `verify-wrapper` for every wrapper you authored or modified (rare for `/test`, but covers the case where a path under test required wrapping an external call per `writing-wrappers`).

The change is **not done** until every spawned agent reports `Verdict: covered` (for `verify-coverage`) or `Verdict: conformant` (for `verify-mock` / `verify-wrapper`). Address any reported gap or violation and re-run the affected agent before reporting completion.

## Output

Report concisely:
- The resolved SUT (object + procedure) and the resolved test file path.
- The number of tests added and their names.
- The `verify-coverage` verdict (`covered`) confirming the gap is closed.
- If you stopped early (refusal in Stage 1, fully-covered in Stage 3), say which stage and why.

Do not narrate the rules of the underlying skills back to the user — they're already in the repo.
