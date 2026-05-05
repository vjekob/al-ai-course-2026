---
name: writing-unit-tests
description: How to write AL unit tests in this project (Business Central). Use when writing or editing test codeunits or anything under `test/`.
---

# Writing unit tests

These rules govern how unit tests are written in this project. They sit on top of the patterns in `writing-al-code` — tests rely on the source→interface→implementation factory seam to inject doubles, and on by-ref `Record` parameters to inject temporary records.

The project's assertion codeunit is named **`Assert`** (declared as `Assert: Codeunit Assert;`). Do not reference `Library Assert` or any other name.

## 1. Every test must be meaningful — it must fail when the bug it targets happens

This is the most important rule. A test exists to **fail when the code under test is wrong**. If you can replace the implementation with an empty body — or with a plausibly wrong implementation — and the test still passes, the test is **vacuous** and must not be written. A vacuous test is worse than no test: it produces a green build over a latent bug.

Before writing any test, run this check in your head:

> *If the production code did the wrong thing — empty body, inverted condition, missing filter, wrong record, off-by-one — would this exact test fail?*

If the answer is "no, it would still pass," the test is broken. Either the **Arrange** step already satisfies the post-condition before `Act` runs, or the **Assert** step is checking something the code under test cannot influence. Fix one or both — don't ship the test as-is without fixing.

### Three corollaries that fall out of this principle

- **Arrange must not satisfy Assert.** The post-condition the test asserts has to become true *because the code under test ran*, never because of how the test was set up. If the assertion would already hold on the empty / fresh / unread state at the end of Arrange, the test is vacuous.

- **The test must understand the logic it is verifying.** Read the production code, identify the decision the procedure makes, and design the data so that any deviation from that decision flips the assertion. A test for a *filtered* operation must seed both records the filter should match **and** records the filter should reject — and assert both halves: matched rows were affected, rejected rows were untouched. A test for a *conditional branch* must drive that condition with data the branch actually evaluates, not with placeholder values that happen to compile.

- **Multiple wrong implementations must fail the same test.** If you can imagine more than one wrong implementation passing the test, the test lacks discriminating power. Strengthen the seed data and the assertions until **only the correct behavior** passes.

### Example — vacuous vs. meaningful

The procedure under test:

```al
internal procedure OnDelete(var Author: Record Author; var Book: Record Book)
begin
    Book.SetRange("Author No.", Author."No.");
    Book.DeleteAll(true);
end;
```

**Vacuous** — the assert is already true at the end of Arrange:

```al
[Test]
procedure OnDelete_AuthorHasNoBooks_DoesNothing()
var
    Author: Record Author temporary;
    Book: Record Book temporary;
    AuthorLogic: Codeunit "Author Logic";
    Assert: Codeunit Assert;
begin
    Author."No." := 'A001';

    AuthorLogic.OnDelete(Author, Book);

    Book.Reset();
    Assert.RecordIsEmpty(Book);
end;
```

This passes if `OnDelete` has an empty body, if it deletes every book in the system, or if it uses the wrong filter — `Book` started empty, so the post-condition holds for any implementation. It detects no bug.

**Meaningful** — seeds rows the filter must distinguish, and asserts the non-target rows survived:

```al
[Test]
procedure OnDelete_AuthorHasNoBooks_LeavesOtherAuthorsBooksIntact()
var
    Author: Record Author temporary;
    Book: Record Book temporary;
    AuthorLogic: Codeunit "Author Logic";
    Assert: Codeunit Assert;
begin
    // Arrange
    Author."No." := 'A001';
    Book."Author No." := 'A002'; Book."No." := 'B001'; Book.Insert();
    Book."Author No." := 'A003'; Book."No." := 'B002'; Book.Insert();

    // Act
    AuthorLogic.OnDelete(Author, Book);

    // Assert
    Book.Reset();
    Assert.RecordCount(Book, 2);
    Assert.IsTrue(Book.Get('B001'), 'A002''s book was wrongly deleted');
    Assert.IsTrue(Book.Get('B002'), 'A003''s book was wrongly deleted');
end;
```

Now the test fails if the filter is wrong, if the procedure deletes everything, or if it does nothing — it pins the behavior down.

### Coverage is the floor, not the ceiling

Rule 6 below requires 100% cyclomatic-complexity coverage. That requirement only earns its keep when **every test in the count** would actually catch a regression. A vacuous test that touches a path is not coverage — it is decoration. Meaningful failure-on-bug is the prerequisite; coverage is bookkeeping.

## 2. What to test

For every source codeunit, test every **public** and **internal** procedure that contains real logic. "Real logic" means anything that branches, loops, validates, mutates state, or makes a decision. If you cannot imagine a meaningful test (per rule 1) for a procedure, that procedure has no logic worth testing — skip it.

## 3. What to skip — trivial overloads

A no-arg / convenience overload that exists only to forward to a testable seam with default dependencies is **trivial** and must not be tested. The internal overload that actually contains the logic is the one that gets tested.

```al
procedure OnDelete(var Author: Record Author)
var
    Book: Record Book;
begin
    OnDelete(Author, Book);          // ← trivial — do not test
end;

internal procedure OnDelete(var Author: Record Author; var Book: Record Book)
begin
    Book.SetRange("Author No.", Author."No.");
    Book.DeleteAll(true);            // ← real logic — test this
end;
```

The trivial overload exists only because tests inject the record from the outside (per `writing-al-code` rule 5). Re-testing it would only re-verify parameter forwarding, which the AL compiler already guarantees.

## 4. One test codeunit per source codeunit

Every source codeunit gets exactly one test codeunit, and every test codeunit corresponds to exactly one source codeunit. No sharing, no merging "related" codeunits into a single test file.

The test codeunit is a `Subtype = Test` codeunit under `test/src/`, mirroring the source object's folder layout under `app/src/`.

## 5. Always use temporary records

When the procedure under test takes a `Record` parameter (which it always should), tests pass a **temporary record variable**. Tests never touch the database.

The seed data must obey rule 1 — populate both rows the code should touch and rows it should not, then assert both halves:

```al
[Test]
procedure OnDelete_AuthorHasBooks_DeletesOnlyThatAuthorsBooks()
var
    Author: Record Author temporary;
    Book: Record Book temporary;
    AuthorLogic: Codeunit "Author Logic";
    Assert: Codeunit Assert;
begin
    // Arrange
    Author."No." := 'A001';
    Book."Author No." := 'A001'; Book."No." := 'B001'; Book.Insert();
    Book."Author No." := 'A001'; Book."No." := 'B002'; Book.Insert();
    Book."Author No." := 'A002'; Book."No." := 'B003'; Book.Insert();

    // Act
    AuthorLogic.OnDelete(Author, Book);

    // Assert
    Book.Reset();
    Assert.RecordCount(Book, 1);
    Assert.IsFalse(Book.Get('B001'), 'A001''s book was not deleted');
    Assert.IsFalse(Book.Get('B002'), 'A001''s book was not deleted');
    Assert.IsTrue(Book.Get('B003'), 'A002''s book was wrongly deleted');
end;
```

Tests run fast because nothing hits SQL, and they don't depend on — or pollute — shared data.

When the procedure under test calls a **sibling Logic codeunit**, the test swaps that sibling via the Factory's `Implement(...)` injection (per `writing-al-code` rule 2). Never construct the sibling directly, never use `Codeunit.Run`.

### Test data must respect AL field-length limits

AL `Code[N]` and `Text[N]` fields cannot hold more than `N` characters. A seeded value that overflows fails at the **arrange** step with a runtime length error before the procedure under test ever runs — and the failure points at the test setup, not at any bug in the production code. Always size test values to the declared field length.

In particular, **every value assigned to a `Code[10]` field must be 10 characters or fewer.** Code[10] is the most common code-field size in BC (table primary keys, `"No."`, `"Code"`, foreign-key fields like `"Genre Code"`, `"Author No."`, etc.) — assume `Code[10]` and verify the field's declared length before going longer.

Test data is **not** end-user-facing. It does **not** need to read like a domain term. Abbreviate aggressively to fit the field — `'FIC'`, `'NF'`, `'A1'`, `'B001'`, `'C42'` are all fine. Save the long descriptive strings for `Description` / `Text[50+]` fields, where length isn't constrained.

```al
// Wrong — 'NON-FICTION' is 11 chars; assignment fails on Code[10] before Act runs
Genre."Code" := 'NON-FICTION';

// Right — abbreviated to fit Code[10]
Genre."Code" := 'NF';
```

The same rule applies to every code or text field the test seeds — `"No."`, `"Code"`, `"Author No."`, `"Genre Code"`, `"Publisher Code"`, etc. When in doubt, count the characters; never let the test fail before reaching `Act`.

## 6. 100% cyclomatic-complexity coverage — one independent path = one test

Aim for **100% cyclomatic-complexity coverage**: every independent path through every tested procedure has at least one dedicated test procedure. A procedure with three independent paths gets at least three test procedures. More is fine; fewer is not. Every test counted toward this floor must independently satisfy rule 1.

"One independent path per test" does **not** mean "one assertion per test" — a single test may assert multiple post-conditions about the same path. It means: one test exercises one path end-to-end.

If a path is unreachable from a test, the procedure is not testable — fix the procedure (apply `writing-al-code` rules: extract the loop body, separate retrieval from logic, push the decision into a pure helper) until every path is reachable.

## 7. Test naming: `<FunctionName>_<TestCase>_<ExpectedOutcome>`

Every test procedure name has three underscore-separated parts:

- **FunctionName** — the procedure under test, exactly as it appears in the source.
- **TestCase** — the scenario / input shape this test covers (which path is being exercised).
- **ExpectedOutcome** — what the test asserts happened. Phrase this as the **discriminating** outcome — the thing that proves the logic worked, not a vacuous restatement of the input.

```al
[Test] procedure OnDelete_AuthorHasBooks_DeletesOnlyThatAuthorsBooks()
[Test] procedure OnDelete_AuthorHasNoBooks_LeavesOtherAuthorsBooksIntact()
```

Compare to a vacuous-named pair like `..._DoesNothing` or `..._DeletesAllBooksForThatAuthor` — those names describe an outcome that would hold even for wrong implementations and are a tell-tale sign of a vacuous test. If you cannot phrase the outcome in a way that *only the correct behavior* would produce, you don't yet understand what the test should be asserting.

Read as a column, the test list reads like a behavioural spec for the procedure: every independent path is named, scenarioed, and outcome-anchored — and every name commits to a discriminating outcome.

## 8. No essay comments in test bodies

The Arrange / Act / Assert structure **is** the comment. A test body needs at most three single-line markers — `// Arrange`, `// Act`, `// Assert` — and **nothing more**. No trailing clauses, no multi-line prose narrating what the seed data is supposed to demonstrate, no notes on insertion order, no narration of what would happen under a wrong implementation. Test code is already readable: the test name (rule 7) names the scenario, the seed data shows the scenario, and the assertions pin the outcome. If a reader can't follow the test from those alone, simplify the test — don't paper over it with a paragraph.

This rule overrides any temptation to "explain the test for clarity." Clarity comes from the name and the data shape, not from a comment block. Verbose Arrange/Assert essays are a smell that the test or its name is doing too little work.

```al
// Wrong — multi-line essay narrating the seed
// Arrange — P001 (target) owns B100. P002 (unrelated) owns B200, and is
// inserted LAST so the in-memory Book record holds B200/P002 going into
// the call. Without the SetRange filter, Book."No." at Error time would
// therefore be 'B200' (P002's book), not 'B100' — a missing-filter
// mutation would name the wrong book in the error and fail the assert.
Publisher."No." := 'P001';
Book."No." := 'B100'; Book."Publisher No." := 'P001'; Book.Insert();
Book."No." := 'B200'; Book."Publisher No." := 'P002'; Book.Insert();
```

```al
// Right — bare marker, the seed speaks for itself
// Arrange
Publisher."No." := 'P001';
Book."No." := 'B100'; Book."Publisher No." := 'P001'; Book.Insert();
Book."No." := 'B200'; Book."Publisher No." := 'P002'; Book.Insert();
```

The same applies to assertion calls: do **not** annotate `Assert.X(...)` with a trailing `// because Y` comment. If the failure-message argument to `Assert` is informative, that is enough. Add a comment only when explaining a non-obvious external constraint (per project `CLAUDE.md`'s default-no-comments rule); never to restate what the next line of code already says.

## When in doubt

Per project `CLAUDE.md`: default to answering, not acting. If a procedure's testability is in doubt, or you cannot decide whether an overload is "trivial," or you cannot phrase a non-vacuous outcome for a candidate test, ask before writing tests.
