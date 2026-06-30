# Exercise 7: Verification Loop

Work in teams of 5. Discuss, decide, build, and run the loop together.

## Goal

Build a **verification loop** — an automated feedback loop that does not just write
code, but proves that the code does what it was asked to do — and then put it to
work on a real change.

## Before you start

1. **Install the test framework.** Make sure the **Application Test Library**
   app (id `d852d5d2-a39d-4179-baeb-f99a19e32510`) is installed in your sandbox.
   The test app depends on it, and your tests will not run without it.

2. **Stamp the solution for your team.** All teams deploy to the same
   environment, so each team must give its app a unique identity and object ID
   range first. From the solution root, run the setup script with **your team
   number**:

   ```powershell
   .\Setup-TeamApp.ps1 -Team 1   # team 1
   .\Setup-TeamApp.ps1 -Team 2   # team 2
   .\Setup-TeamApp.ps1 -Team 3   # team 3
   # ...and so on
   ```

   This renames the apps, assigns fresh app IDs, and renumbers all objects into
   a range reserved for your team. Rebuild both apps afterwards (the old symbols
   are now stale).

## Part 1 — Set up the verification loop

Your loop must contain **four verifiers**. Each answers one question:

1. **Plan coverage** — Is every item in the test plan actually covered by a test?
2. **Test-to-code coverage** — Does the test code exercise the functional code?
3. **Code-to-plan match** — Does the functional code do what the plan says (no more, no less)?
4. **Path coverage** — Is every logical path through the code covered by a test?

## Part 2 — Set up the implementation flow

Set up an implementation flow that **separates three concerns**:

- **Write** — produce the functional code and the tests.
- **Build** — compile and confirm it builds.
- **Verify** — run the four verifiers above.

## Part 3 — Execute a change

Apply the loop to a real feature:

1. **Create a plan** from the feature description in
   [`requirements/exercise7.md`](requirements/exercise7.md).
2. **Apply your implementation flow** to implement that plan — writing, building,
   and verifying until all four verifiers pass.

The requirement is intentionally rough. Turning a vague business request into a
clear plan — and into a meaningful test plan — is part of the exercise.

## Design hint

Before you build, decide as a team:

- What is an **agent**?
- What is a **skill**?
- What is a **prompt / command**?
- What should run in **parallel**?

There is no single right answer — the point is to make these decisions deliberately
and see how they hold up when the loop runs.
