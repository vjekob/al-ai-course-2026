---
description: Where a table's code-behind interface and Logic codeunit may be declared, referenced, and implemented. Active for any AL file in this project.
paths:
  - "app/**/*.al"
  - "test/**/*.al"
---

# Table code-behind access scope

A table's code-behind triplet is the **table source**, its **`I<Name>` interface**, and its **`<Name> Logic` codeunit** (the codeunit that `implements I<Name>`). Each piece has strict declaration and reference scope.

## `<Name> Logic` codeunit

The Logic codeunit name may appear (as a variable type or `Codeunit::` reference) **only** inside the Factory codeunit, where it is the lazy default for the implementation slot.

It must not appear in:
- the table source
- any other Logic codeunit
- any page, report, query, xmlport, or other source object
- any helper or utility codeunit
- any test or mock codeunit

Furthermore, from test code it is only allowed to access the Logic codeunit as the direct SUT (in the `act` phase of a test). In that case, test code must declare the SUT variable as `SUT: Codeunit "<Name> Logic"`, never as `I<Name>`.

## `I<Name>` interface

The interface name may appear in source-code declarations **only** in:
- the **Factory codeunit** — as the stored implementation slot's type and as the parameter type of its `Implement(...)` overload
- the **table source** — as the return type of the table's `Logic()` factory method
- a **mock codeunit under `test/`** — as the type after `implements` on the mock declaration
- a **test codeunit under `test/`** — only to plumb a mock instance into `Factory.Implement(...)` or to dependency-inject into the SUT when the method collaborates with that interface.

It must not appear in any other production source object, Logic codeunit, helper, or non-test code.

## Implementations of `I<Name>`

The interface may be implemented by:
- the single production `<Name> Logic` codeunit
- one or more mock codeunits under `test/`

No other codeunit anywhere may carry `implements I<Name>`.

## How production callers reach the behavior

Production callers never declare `Interface I<Name>`, never declare `Codeunit "<Name> Logic"`, and never call `Factory.<Name>()`. They reach a table's code-behind **exclusively through the table's record variable** — `Rec.<Method>()` or `<Name>.<Method>()` — using only the public procedures the table itself exposes.

The record acts as the public contract. Its public procedures forward to a `local procedure Logic(): Interface I<Name>` helper inside the table, which is the single hand-off point to the code-behind. Outside the table, no caller is concerned with the interface or the codeunit.

## Where `Factory.<Name>()` and `Factory.Implement(...)` may be called

- `Factory.<Name>()` — the getter that returns `Interface I<Name>` — may be called **only** from the table's `local procedure Logic()`. It must not appear anywhere else: not in any other Logic codeunit, not in pages or other source objects, not in helpers, not in tests, not in mocks. **Non-negotiable.**
- `Factory.Implement(Implementation: Interface I<Name>)` — the overload that registers a mock — may be called **only** from test setup code, to inject a mock before invoking the SUT. It must never be called from production code.
