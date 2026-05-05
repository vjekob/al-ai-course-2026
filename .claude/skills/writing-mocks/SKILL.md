---
name: writing-mocks
description: How to AUTHOR a new mock codeunit for an AL interface (Business Central). Use ONLY when no mock exists yet for the interface and one must be built from scratch. Do NOT use when a test is consuming an already-existing mock — that's `using-mocks`.
---

# Writing mocks

A mock in this project is a **codeunit that implements a Factory-injected interface** and is substituted into the Factory at the start of a test through `Factory.Implement(...)`. Its job is to let the system under test run without touching the real implementation, while letting the test (a) configure what the mock returns and writes back, and (b) inspect what the system under test asked of it.

A mock has two surfaces, in this order:

1. The **interface contract**, which the mock implements method-for-method like any other implementation of the interface.
2. A **public configuration / inspection API** that the test calls — `Expect_*` for stubbing, `IsInvoked_*` / `CountInvoked_*` / `IsInvokedWith_*` for spying.

The configuration API has the **rigid naming and shape defined below**. It is not a suggestion — every mock in this project follows it, so tests read uniformly across the codebase.

## Where mocks live

A mock is test-only code. It lives in the test project, alongside the test that uses it:

```
test/src/<Entity>/<Source>/<Name>.Mock.al
```

The file name parallels `<Name>.Logic.Codeunit.al` (production implementation) — both implement the same interface, both belong to the same source object, but one runs in production and one only in tests. The codeunit itself is named with a `Mock` suffix, e.g. `codeunit X "Author Mock" implements IAuthor`.

A mock has no `Subtype = Test`. It is a plain codeunit. The test codeunit holds a local `var Mock: Codeunit "Author Mock"`, configures it, calls `Factory.Implement(Mock)`, then exercises the system under test.

## File header

Every mock file begins with a two-line block comment, placed above the `namespace` declaration, that identifies the file as a mock and points future readers at this skill:

```al
// Mock for interface I<Name>.
// If changes are required to this, use the `writing-mocks` skill.
```

Substitute the actual interface name for `I<Name>`. The two lines are mandatory and verbatim — the second line is what stops a future reader (or future agent) from hand-editing the mock without re-reading the rules. A mock file that lacks this header is incomplete and is treated as a violation.

## What gets stubbed, what gets spied, what doesn't

For every method on the interface, decide **per parameter** whether it participates in the stub/spy surface:

| Parameter / return shape | Stub? | Spy? |
|---|---|---|
| Return value | Yes — `Expect_<Name>(ReturnValue)` | (return value isn't a parameter — see spy section) |
| `var` parameter, **non-record type** (Decimal, Code, Text, Integer, Boolean, Enum, …) | Yes — `Expect_<Name>_Parameters(...)` | Yes — incoming value captured |
| `var` parameter, **Record type** | **No** | **No** |
| Input (non-`var`) parameter | n/a | Yes — captured |

**Records by reference are dependency injection, not output.** The test owns the record (it created the temporary record, it filtered it, it passes it in), and the test can inspect the record directly after the act phase. The mock does not capture or stub it — `var Record` is simply not part of the mock surface, full stop. There is no opt-in.

## The stub API: `Expect_*`

A method that **returns a value** gets:

```al
procedure Expect_<Name>(ReturnValue: <ReturnType>)
```

A method that has **`var` non-record parameters** gets, additionally:

```al
procedure Expect_<Name>_Parameters(<var-non-record params, listed in order, NOT marked var>)
```

Rules:

- `Expect_<Name>` takes **only the return value** — no other parameters. Setting it overrides whatever the mock would otherwise return for that method on every subsequent invocation.
- `Expect_<Name>_Parameters` takes **only the `var` non-record parameters** of the method, in the same order, with the same names, but **without the `var` modifier** (the configuration is the value the mock will write into the `var` parameter at call time, so the configuration itself is by-value).
- A method that has both a return value and `var` non-record parameters gets **both** procedures.
- A method that has neither gets **no** `Expect_*` procedure — only spies.
- `Expect_*` is **set, not queue**. One call replaces the previous configuration. The mock returns the configured value on every invocation; it does not run down a sequence. Tests that need different values per call must reconfigure between sub-acts (or split into separate tests, which is usually the better answer).
- If `Expect_<Name>` is never called, the mock returns the type's default (`0`, `''`, `false`, the first enum value, …). Same for `Expect_<Name>_Parameters` — uninitialised `var` writes are the type default.

## The spy API: `IsInvoked_*`, `CountInvoked_*`, `IsInvokedWith_*`

Every method on the interface gets these two:

```al
procedure IsInvoked_<Name>(): Boolean
procedure CountInvoked_<Name>(): Integer
```

A method also gets:

```al
procedure IsInvokedWith_<Name>(<input + var-non-record params, listed in order, NOT marked var>): Boolean
```

**only when it has parameters to compare** — that is, at least one input (non-`var`) parameter, or at least one `var` non-record parameter. A parameterless method does not get `IsInvokedWith_<Name>`; the question "was it invoked with these arguments" is meaningless when there are no arguments. A method whose only parameters are `var Record` also does not get `IsInvokedWith_<Name>` by default, because `var Record` parameters are dependency injection and are not part of the spy surface.

Semantics:

- `IsInvoked_<Name>()` — `true` iff the method was invoked at least once during this test. Equivalent to `CountInvoked_<Name>() > 0`, but reads better at call sites that just want existence.
- `CountInvoked_<Name>()` — number of times the method was invoked during this test.
- `IsInvokedWith_<Name>(...)` — `true` iff the **last** invocation's parameters matched the supplied values, parameter-for-parameter, in order.
  - Includes input parameters in their original order.
  - Includes `var` non-record parameters at their **incoming** value (what the system under test passed in, before the mock wrote anything back) — this is what "the parameter value at the call site" means for a `var` parameter.
  - **Excludes** `var Record` parameters by default (they're DI; see above).
  - Returns `false` if the method was never invoked, regardless of supplied values.
  - The procedure must have at least one parameter to compare, otherwise it must not exist on the mock at all.

We capture only the last invocation, deliberately. Tests that need to assert "called with X then Y" are usually a sign that the test is doing two things; split them. If a multi-call assertion is genuinely required, expose a per-test opt-in counter or list — don't bend the canonical API.

## Internal naming

Mocks deliberately diverge from the project's standard identifier conventions: every identifier introduced inside a mock starts with a **leading underscore followed by `camelCase`** (first letter lowercase, subsequent words capitalised), so that mock state, mock parameters, and mock locals are visually distinct from production code at a glance. The same shape applies to all of:

- **State variables** — the codeunit-level `var` block holding stub state and spy state. Examples: `_calculateReturn`, `_calculateOutDiscount`, `_calculateInvocationCount`, `_calculateLastSku`, `_calculateLastDiscountIncoming`, `_resetInvocationCount`.
- **Everything else** — parameters on the interface implementation, parameters on the public stub/spy API, and any local variables inside procedure bodies. Examples: `_returnValue`, `_sku`, `_quantity`, `_discount`.

The form is **always** `_<lowercaseFirstLetter><camelCase>`. Never `_PascalCase`, never `_snake_case`, never `_ALL_CAPS`. Acronyms like `SKU` follow camelCase rules — `_sku` when it's the first word, `_calculateLastSku` when it's an internal word.

Public procedure names retain the prescribed underscore-separated PascalCase form (`Expect_Calculate`, `Expect_Calculate_Parameters`, `IsInvoked_Calculate`, `CountInvoked_Calculate`, `IsInvokedWith_Calculate`) — those are the **API surface**, and identifier-style rules don't apply to procedure names. Object names follow project convention (`"Pricing Calculator Mock"`).

This naming style applies only inside mock codeunits. Production code, including the interfaces being mocked, continues to follow `writing-al-code`. Because AL allows an interface implementer to use different parameter names than the interface declares, the mock's `_camelCase` parameters do not clash with the interface's PascalCase parameter names — the compiler matches by position.

Mocks are stateful by design; the stateless-codeunit rule from `writing-al-code` rule 9 does not apply (the mock exists to record state across invocations within a single test).

## Lifecycle

Each test instantiates its own mock as a local `var`. There is no `SingleInstance`, no `Reset()`, no `[TestInitialize]` hook for clearing mock state. State lives for the duration of the test method, and the next test gets a fresh mock instance with default state.

## Canonical example

Given this interface:

```al
namespace Vjeko.Demos.Library;

interface IPricingCalculator
{
    Access = Internal;

    procedure Calculate(SKU: Code[20]; Quantity: Decimal; var Discount: Decimal): Decimal;
    procedure Reset();
}
```

The mock is:

```al
// Mock for interface IPricingCalculator.
// If changes are required to this, use the writing-mocks skill.
namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99200 "Pricing Calculator Mock" implements IPricingCalculator
{
    var
        // Stub state
        _calculateReturn: Decimal;
        _calculateOutDiscount: Decimal;

        // Spy state
        _calculateInvocationCount: Integer;
        _calculateLastSku: Code[20];
        _calculateLastQuantity: Decimal;
        _calculateLastDiscountIncoming: Decimal;
        _resetInvocationCount: Integer;

    // === IPricingCalculator implementation ===

    procedure Calculate(_sku: Code[20]; _quantity: Decimal; var _discount: Decimal): Decimal
    begin
        _calculateInvocationCount += 1;
        _calculateLastSku := _sku;
        _calculateLastQuantity := _quantity;
        _calculateLastDiscountIncoming := _discount;

        _discount := _calculateOutDiscount;
        exit(_calculateReturn);
    end;

    procedure Reset()
    begin
        _resetInvocationCount += 1;
    end;

    // === Stub configuration ===

    procedure Expect_Calculate(_returnValue: Decimal)
    begin
        _calculateReturn := _returnValue;
    end;

    procedure Expect_Calculate_Parameters(_discount: Decimal)
    begin
        _calculateOutDiscount := _discount;
    end;

    // === Spy ===

    procedure IsInvoked_Calculate(): Boolean
    begin
        exit(_calculateInvocationCount > 0);
    end;

    procedure CountInvoked_Calculate(): Integer
    begin
        exit(_calculateInvocationCount);
    end;

    procedure IsInvokedWith_Calculate(_sku: Code[20]; _quantity: Decimal; _discount: Decimal): Boolean
    begin
        exit((_calculateInvocationCount > 0)
            and (_calculateLastSku = _sku)
            and (_calculateLastQuantity = _quantity)
            and (_calculateLastDiscountIncoming = _discount));
    end;

    procedure IsInvoked_Reset(): Boolean
    begin
        exit(_resetInvocationCount > 0);
    end;

    procedure CountInvoked_Reset(): Integer
    begin
        exit(_resetInvocationCount);
    end;
}
```

Note how the example follows the table:

- `Calculate` returns and has a `var Decimal`, so it gets both `Expect_Calculate(Decimal)` (sets the return) and `Expect_Calculate_Parameters(Decimal)` (sets the value written back to `Discount`).
- `IsInvokedWith_Calculate` takes `SKU`, `Quantity`, and `Discount` — `Discount` here is the **incoming** value the SUT passed in, captured before the mock overwrote it.
- `Reset` returns nothing and has no parameters, so it gets no `Expect_*` and no `IsInvokedWith_Reset` — only `IsInvoked_Reset` and `CountInvoked_Reset`. Generating `IsInvokedWith_Reset()` would ask "was Reset invoked with these arguments" of a method that takes no arguments — meaningless.

## Completeness — the full surface, every time

Mocks in this project are **reusable, complete substitutes for an interface**. The first time a mock is generated, it must contain the entire stub-and-spy surface defined by these rules for **every** method on the interface — including methods that no current test exercises. There is no lazy-add: a future test for an existing interface should always find the procedures it needs already on the mock, ready to call.

For each method on the interface, build the surface mechanically from the rules:

- **Stub surface** — present iff the method is eligible per the table:
  - If the method has a return value → `Expect_<Name>(_returnValue: <ReturnType>)`.
  - If the method has any `var` non-record parameters → `Expect_<Name>_Parameters(<those params>)`.
  - If neither applies → no `Expect_*` for that method.
- **Spy surface** — always present:
  - `IsInvoked_<Name>(): Boolean`.
  - `CountInvoked_<Name>(): Integer`.
  - `IsInvokedWith_<Name>(<input + var-non-record params>): Boolean` iff the method has at least one parameter that participates in the spy surface; otherwise omitted.

A mock is incomplete — a violation of this skill — if any of the following hold:

- An interface method has no procedure body in the mock (the mock fails to implement the interface, which the compiler will catch, but list it for completeness).
- An interface method that **is eligible for** `Expect_<Name>` is missing it.
- An interface method that **is eligible for** `Expect_<Name>_Parameters` is missing it.
- An interface method is missing `IsInvoked_<Name>` or `CountInvoked_<Name>`.
- An interface method that **is eligible for** `IsInvokedWith_<Name>` is missing it.

Conversely, a mock must not generate procedures that are *not* eligible per the rules — `Expect_*` for a void-no-var-params method, `IsInvokedWith_<Name>` for a parameterless method, `Expect_<Name>_Parameters` for a method whose only `var` parameter is a record. Those would also be violations.

The eligibility rules in this skill — including the rule that `var Record` parameters are dependency injection and are **not part of the spy or stub surface** — are absolute. There is no per-test opt-in to extend the surface; a test that genuinely needs to capture or pre-populate a `var Record` is doing something outside the contract of this skill, and should be discussed before adding it.

## When you find a violation

A mock that lacks the mandatory header comment, a mock that doesn't follow the prescribed naming, a mock that omits an eligible `Expect_*` / `IsInvoked_*` / `CountInvoked_*` / `IsInvokedWith_*` for any interface method, a mock that adds an ineligible one, a mock that exposes a `var Record` stub or spy, a mock that declares `SingleInstance`, a mock that defines a `Reset()` or relies on a `[TestInitialize]` hook, a mock that quietly accepts variant overloads of `Expect_<Name>` — these are violations. Fix the mock to match this skill before continuing.
