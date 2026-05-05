---
name: tdd
description: Project's TDD workflow for AL code in Business Central. Use when adding, changing, or removing executable AL code (codeunits, triggers, actions, validations); skip for pure layout or UI-only changes.
---

# Test-Driven Development

This is the workflow for any change that adds, removes, or modifies **executable AL code** in this project. It runs above the structural rules in `writing-al-code` and the test-design rules in `writing-unit-tests` — those skills say *how* to write each artifact; this skill pins the *order* in which you write them.

## When to apply

Apply to:
- New features, bug fixes, refactors that touch executable code.
- Adding or removing a codeunit, an interface, a Logic procedure, a table trigger, a page action, a field validation — anything that runs.
- Deleting executable code (deletion is still a behavioural change and needs tests proving the absence).

Do not apply to:
- Pure UI/layout changes (page field positions, group captions, action ordering with no logic change).
- Pure report-layout work (RDL / Word layouts).
- Resource-only edits (translation files, captions, permission XML).

If the change has *both* a layout and a logic component, apply this workflow to the logic part only.

## How to run tests

When this workflow says "run the tests", invoke the project's `runTests` tool (the AL MCP server exposes it as `mcp__al__al_run_tests`). That tool is the only supported way to run tests in this project — do not invent a CLI invocation, do not call the AL build/publish tools and infer test results from them, do not ask the user to run tests manually.

If `runTests` is not available in this conversation, and no other skill in scope explains a different way to run tests, **do not attempt to run tests**. Stop and tell the user the test step cannot proceed; do not improvise.

## Always run the full test suite

Every time this workflow says "run the tests" — Stage 2's red, Stage 3's green, every iteration in Stage 4, every mutant in Stage 5 — run **all** tests, not a targeted subset. Even when `runTests` can execute a single test codeunit or a single method, do not use that capability here.

A targeted run only proves the tests you picked still behave as expected. A full run also proves the change did not break anything elsewhere — which is half the point of having a suite. TDD's safety net is the *whole* net; running a corner of it defeats the workflow.

## The five stages

A change moves through these stages **in order**. Do not skip; do not interleave.

### Stage 1 — Scaffold contracts

Before any test can be written, the **shapes** the tests will call must exist. A contract is the *signature* of every procedure the change introduces or modifies — interfaces, public/internal procedures on Logic codeunits, their parameter lists — with **empty bodies**.

For a new triplet (per `writing-al-code`):
- Declare the interface (`I<Name>.Interface.al`) with every operation.
- Create the Logic codeunit that `implements` it, with each procedure body as `begin end;`.
- Wire the source object to forward to `Logic.X(...)`.
- Register the default implementation in the `Factory` codeunit.

For a change to an existing codeunit:
- Add the new signatures (or change the existing ones) with empty / unmodified bodies.
- Update the interface accordingly.

For each Factory-injected interface the Stage 2 tests will substitute, **check whether a mock already exists** at `test/src/<Entity>/<Source>/<Name>.Mock.al` (the codeunit name is `"<Source> Mock"`):

- **If a mock exists**, do not modify it. Plan the test against its existing surface and follow `using-mocks` when writing the test. Don't open `writing-mocks` — it is only for authoring a new mock.
- **If no mock exists**, build it now per `writing-mocks` before advancing. The mock must implement the **complete eligible surface** for every method on the interface, not just the methods the upcoming test exercises (mocks are reusable, not per-test).

The output of Stage 1 is **code that compiles and does nothing** — production scaffolding plus, where applicable, a complete mock for every interface the tests will inject. That is exactly what's needed to compile and link the tests written in Stage 2.

### Stage 2 — Red: write all the tests; confirm every one fails

Imagine every test the change requires (per `writing-unit-tests` rule 6: at least one test per independent path of the eventual behaviour). Write them all. Run the suite. **Every test must fail.**

A test that passes at the red stage is, by definition, **vacuous** — it cannot be exercising functional code, because no functional code exists yet. Per `writing-unit-tests` rule 1, a vacuous test must not be shipped. If a test passes here, fix it (the Arrange satisfies the Assert, the Assert checks something the procedure under test cannot influence, the seed is empty, etc.) until it fails for the right reason.

Before predicting how each test should fail at this stage, picture the failure: which assertion line, which value, which message. If the test fails for an unrelated reason (a compile gap, a missing dependency), that's a Stage 1 omission, not a real red.

Do not advance to Stage 3 until you have run the test suite and observed every relevant test failing.

### Stage 3 — Green: write functional code until every test passes

Fill in the empty bodies from Stage 1 with the simplest implementation that makes the tests pass. Build, run, iterate. Continue until **every test in the suite is green**.

Don't extend the design beyond what the tests require — that's Stage 4's job.

### Stage 4 — Refactor

With a green suite, look once at the code and the tests:
- Do the procedures obey `writing-al-code` (records by-ref, retrieval separated from logic, loop bodies extracted, error messages calibrated, etc.)?
- Do the tests obey `writing-unit-tests` (meaningful, temp-record-isolated, bare Arrange/Act/Assert markers, discriminating names)?
- Is anything obviously redundant?

Refactor where it helps. After every refactor, re-run the suite — it must stay green. If a refactor breaks a test, the test was depending on incidental detail, not contract; fix the test or revert the refactor.

### Stage 5 — Mutation testing

A green suite proves the code passes the tests. It does **not** prove the tests would catch a bug. Mutation testing is how we verify that.

#### 5a — Mutate each test's Act (must always kill)

For every test, comment out the `Act` line — the single call to the procedure under test. Run the test. **It must fail.**

If a test still passes with `Act` removed, the test is broken: the assertion is satisfied by Arrange alone, or it is checking something the procedure cannot influence. This is `writing-unit-tests` rule 1 enforced operationally. Fix the test until it fails with `Act` gone, then restore `Act`.

This mutation is **mandatory for every test**. It is one mutation that catches the widest class of test-design errors with the least effort, and it must always kill its mutant. Do this **before** any functional-code mutation in 5b — there is no point mutating production code while broken tests are in the suite.

**`asserterror` tests need a clean error state.** AL keeps the last error in a global state that survives across tests in a run, and `asserterror` will consume *any* error in that state — not just one produced by `Act`. With `Act` removed, the assertion can still pass on a leftover error from an earlier test, and the 5a mutant survives for the wrong reason. The risk is highest when the error assertion is absent (bare `asserterror` with no message check) or asserts the same message as another test in the run. Every `asserterror`-style test must therefore call `ClearLastError()` in its `Arrange`; without that, a green 5a result on such a test cannot be trusted, and any 5b kill that depends on it is also suspect. If 5a fails this way, fix the `Arrange` first, then re-run 5a before continuing to 5b.

#### 5b — Mutate the functional code from the requirement

For each test, ask: *given the requirement this test came from, what is a plausible wrong implementation?* Apply that mutation to the production code and run the suite. **At least one test must fail (kill the mutant).** Then restore the code.

Derive mutations from **the requirement**, not from reading the existing implementation. Looking at the implementation biases you toward mutations the existing code already discriminates against — those are easy kills and prove nothing about the tests. Looking at the requirement forces you to derive mutations that target the *intended* behaviour, which is what the tests must actually be defending.

Mutants must be **meaningful** — plausible bugs a developer could realistically introduce. Examples:
- A boolean condition flipped (`=` ↔ `<>`, `and` ↔ `or`, `not` added or removed).
- A filter omitted (`SetRange(...)` deleted).
- A wrong field referenced (`"Author No."` → `"No."`).
- An off-by-one in a loop bound or a date range.
- A `Modify` / `Insert` / `Delete` call skipped.
- A guard removed so an error path no longer fires.
- An assignment using a stale or unloaded record (per `writing-al-code` rule 10's failure mode).

Trivial mutations (renaming a local var, adding a no-op statement) are out of scope — they change no behaviour and prove nothing about the tests.

If a mutant **survives** — the suite stays green under a meaningful bug — the suite has a gap. Add a new test, or strengthen an existing one, until that mutant is killed. Then restore the production code and move on.

## When the change is done

The change is done only when **all of these hold**:
1. Every test required by Stage 2 exists and passes.
2. Every test from 5a fails when its `Act` is removed.
3. Every requirement-derived mutant from 5b is killed by at least one test.

Anything less is incomplete coverage; the change must not be reported as done.

## When in doubt

Per project `CLAUDE.md`: default to answering, not acting. If the boundary between "logic change" and "layout change" is unclear, or you cannot enumerate the tests Stage 2 requires from the requirement alone, ask before scaffolding.
