---
name: using-mocks
description: How to USE an existing mock codeunit from a unit test (Business Central). Use whenever a test needs to substitute a Factory-injected interface and a mock for that interface already exists. Do NOT use when authoring a new mock — that's `writing-mocks`.
---

# Using mocks

This skill is for **consuming** an existing mock from a test. If the interface you need to substitute does not yet have a mock — i.e. there is no `<Name>.Mock.al` file under `test/src/...` — switch to `writing-mocks` first to author one, then return here.

The mock's **full surface is guaranteed**: every interface method already has its eligible `Expect_*` and `IsInvoked_*` / `CountInvoked_*` / `IsInvokedWith_*` procedures. You do not extend the mock from the test side; if a procedure you expect is not there, the mock is incomplete and must be fixed per `writing-mocks` before continuing.

## Locating the mock

Mocks live in the test project, alongside the test that drives them, named after the source object whose interface they implement:

```
test/src/<Entity>/<Source>/<Name>.Mock.al
```

The codeunit inside is named `"<Source> Mock"` (e.g. `"Pricing Calculator Mock"`, `"Author Mock"`).

To check whether a mock exists for an interface `IFoo`, glob `test/src/**/Foo.Mock.al` (or look for any codeunit ending in ` Mock` that `implements IFoo`). If you find it, this skill applies. If not, see `writing-mocks`.

## The four-step pattern in a test

A test that uses a mock follows the same Arrange / Act / Assert structure every other test in this project follows. The mock occupies four touch-points:

1. **Declare** a local `Mock: Codeunit "<Source> Mock"`. Each test owns its own instance — there is no shared state between tests.
2. **Configure** the stubs in Arrange, before injecting: `Mock.Expect_<Method>(<value>)` for return values, `Mock.Expect_<Method>_Parameters(<values>)` for `var` non-record write-backs.
3. **Inject** through the Factory, also in Arrange: `Factory.Implement(Mock)`. From this point on, every consumer that resolves the interface through `Factory.<Name>()` gets the mock.
4. **Verify** in Assert: `Mock.IsInvoked_<Method>()`, `Mock.CountInvoked_<Method>()`, `Mock.IsInvokedWith_<Method>(<expected args>)`.

The order of (2) and (3) inside Arrange matters slightly: configure first, inject second. Configuring after `Factory.Implement` is technically harmless because the mock is the same object, but configuring first keeps the test linear: by the time the SUT runs, the mock is fully set up.

## Canonical usage

Given the canonical mock from `writing-mocks` (`"Pricing Calculator Mock"` implementing `IPricingCalculator`, with methods `Calculate(SKU; Quantity; var Discount): Decimal` and `Reset()`):

```al
[Test]
procedure ComputeTotal_AppliesCalculatorReturnAndDiscount()
var
    Cart: Codeunit "Cart Logic";
    Mock: Codeunit "Pricing Calculator Mock";
    Factory: Codeunit Factory;
    Total: Decimal;
begin
    // Arrange — configure the mock, then inject it
    Mock.Expect_Calculate(120.00);
    Mock.Expect_Calculate_Parameters(15.00);
    Factory.Implement(Mock);

    // Act
    Total := Cart.ComputeTotal('SKU-1', 3);

    // Assert — production result, plus the calls the SUT made into the mock
    Assert.AreEqual(120.00, Total,
        'Cart did not surface the calculator''s return.');
    Assert.AreEqual(1, Mock.CountInvoked_Calculate(),
        'Calculate was expected exactly once.');
    Assert.IsTrue(Mock.IsInvokedWith_Calculate('SKU-1', 3, 0),
        'Calculate was not called with the expected SKU/Quantity and a fresh Discount.');
    Assert.IsFalse(Mock.IsInvoked_Reset(),
        'Reset must not be called from ComputeTotal.');
end;
```

## What the mock API gives you

For each method on the interface, the mock exposes only what is eligible per the rules in `writing-mocks`. As a consumer, that means:

- **`Expect_<Method>(value)`** — sets the value the mock returns from `<Method>` on every subsequent invocation. Present iff the method has a return value. Call once per test, in Arrange. Calling it twice replaces the value (it is **set, not queue**).
- **`Expect_<Method>_Parameters(values)`** — sets the values the mock writes back into the method's `var` non-record parameters. Present iff the method has any. Same semantics — set, not queue.
- **`IsInvoked_<Method>()`** — `true` iff the SUT called `<Method>` at least once during this test. Use this when you only care about presence.
- **`CountInvoked_<Method>()`** — total invocations during this test. Use this when "exactly once" or "exactly N" matters.
- **`IsInvokedWith_<Method>(args)`** — checks that the **last** invocation's parameters matched the supplied values, parameter-for-parameter, in order. Present iff the method has at least one input parameter or `var` non-record parameter (parameterless methods don't have it — there's nothing to compare). For `var` non-record parameters, the value compared is what the SUT **passed in** (incoming), not what the mock wrote back.

What the mock does **not** give you:

- No procedure for capturing or pre-populating `var Record` parameters. Records by reference are dependency injection: the test creates the temporary record, passes it to the SUT, and inspects it directly after Act. Don't ask the mock for them.
- No queue / sequence behaviour on `Expect_*`. One value per test.
- No multi-call history beyond `CountInvoked_*` and the last-invocation snapshot used by `IsInvokedWith_*`. If you find yourself wanting "called with X then Y", split the test.

## What goes in Arrange, Act, Assert

| Section | Mock-related work |
|---|---|
| **Arrange** | `Mock.Expect_*(...)` calls; `Factory.Implement(Mock)`; any `var Record` setup the test wants the SUT to see. |
| **Act** | One call into the SUT. Nothing on the mock. |
| **Assert** | `Mock.IsInvoked_*` / `Mock.CountInvoked_*` / `Mock.IsInvokedWith_*` checks; assertions on `var Record` final state if applicable; assertions on the SUT's return value. |

If you're tempted to call `Mock.Expect_*` after Act, you're really writing two tests in one — the second test's Arrange just happens to share the first test's Mock instance. Split.

If you're tempted to read or reset Mock state between two SUT invocations within one test, same thing — split.

## When the mock seems to be missing something

If the test needs to read or assert something the mock doesn't expose, the cause is one of:

1. **The mock is incomplete** — the eligible procedure is missing per the rules in `writing-mocks`. Fix the mock; do not extend it ad-hoc from the test.
2. **The desired check is on a `var Record`** — inspect the record directly in Assert after Act. The test owns it.
3. **The desired check is "called with X then Y"** — split into two tests.
4. **The desired check is something that genuinely doesn't fit the rules** — surface that to the user; don't bend the mock.

## When you find a violation

A test that calls `Codeunit "Pricing Calculator"` (or any other production Logic codeunit / wrapper codeunit) directly instead of the mock; a test that doesn't call `Factory.Implement(Mock)`; a test that mutates the mock's internal state through some non-public route; a test that assumes shared mock state across tests — these are violations. Fix the test before adding new ones; if the mock itself is at fault (incomplete, ad-hoc-extended), fix it via `writing-mocks`.
