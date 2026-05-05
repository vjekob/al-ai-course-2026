---
name: writing-wrappers
description: How to wrap external code in this project (Business Central). Use whenever the call target is defined outside this app's own AL source.
---

# Writing wrappers

## The rule

This project never calls external code directly. Anything declared outside this app's own AL source — the **Business Central base app**, the **system app**, or any **other AL extension this app depends on** — is reached through a **wrapper** registered with the Factory. A wrapper is a pair: an interface that declares the operations we use, and a codeunit that implements the interface as one-line pass-throughs to the wrapped target.

This rule has no exceptions. If the wrapper for a target object doesn't exist yet, write the wrapper first and only then write the call site. A direct `Codeunit "Sales-Post"` variable, a direct `Codeunit::"NoSeriesMgt".GetNextNo(...)` reference, a direct `Customer.SetAutoCalcFields(...)` from non-wrapper code — all violations of this skill.

## Why we wrap

External code is **not ours to test**. Our test suite must run without involving BC posting routines, system app email senders, third-party app endpoints, or any other behaviour we don't control. The wrapper interface is the **substitution seam**: production code resolves the real wrapper through the Factory; tests resolve a double through the same Factory. The interface exists for the test, not for the runtime — at runtime the indirection is free, but the indirection is what makes the test possible.

A wrapper that contains logic destroys this seam: the substituted double can no longer fully replace the real thing, because the logic the wrapper added isn't in the test's substitute. Keep wrappers thin.

## Anatomy of a wrapper

A wrapper lives under `app/src/Wrappers/<TargetName>/` as exactly two files:

- `I<Name>.Interface.al` — the interface, `Access = Internal`, declaring exactly the operations our code needs from the target.
- `<Name>.Wrapper.Codeunit.al` — the wrapper codeunit, `Access = Internal`, `implements I<Name>`. Each procedure body is a one-line delegation to the wrapped object.

`<TargetName>` names the wrapped target (e.g. `NoSeriesManagement`, `SalesPost`, `IsolatedStorage`). It does not name a feature of this app — wrappers belong to the target, not to the consumer.

Example:

```al
// app/src/Wrappers/NoSeriesManagement/INoSeriesManagement.Interface.al
namespace Vjeko.Demos.Library;

interface INoSeriesManagement
{
    Access = Internal;

    procedure GetNextNo(NoSeriesCode: Code[20]): Code[20];
    procedure TestManual(DefaultNoSeriesCode: Code[20]);
}
```

```al
// app/src/Wrappers/NoSeriesManagement/NoSeriesManagement.Wrapper.Codeunit.al
namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

codeunit 50140 NoSeriesManagement implements INoSeriesManagement
{
    Access = Internal;

    var
        NoSeries: Codeunit "No. Series";

    procedure GetNextNo(NoSeriesCode: Code[20]): Code[20]
    begin
        exit(NoSeries.GetNextNo(NoSeriesCode, WorkDate()));
    end;

    procedure TestManual(DefaultNoSeriesCode: Code[20])
    begin
        NoSeries.TestManual(DefaultNoSeriesCode);
    end;
}
```

## Surface only what you call

The interface declares only the operations the rest of this app **actually calls today**. Don't pre-emptively expose every public procedure of the wrapped object "in case we need it later" — that produces unused interface methods, which become dead surface area no test exercises.

When a new caller needs a new operation from the same target, **add one method to the interface and one delegation to the wrapper** in the same change. Not before.

## Preserve signatures exactly — verbatim

When you add a method to the interface, copy the wrapped procedure's signature verbatim. **This rule is critical and has no exceptions.** The interface and wrapper use the **exact identifiers** the wrapped target declares — character-for-character, casing-for-casing.

- **Method name** — **verbatim**. The interface procedure's name is the wrapped procedure's name, with no rename, no prefix, no suffix, no "more descriptive" alternative. `GetNextNo` stays `GetNextNo`; `TestManual` stays `TestManual`; `LookupRelatedNoSeries` stays `LookupRelatedNoSeries`. We **never** wrap a method under a different name. A renamed wrapper method is a defect — call sites must read 1:1 against the BC documentation, and "more readable" / "clearer to us" rationalisations are not a justification to deviate. If a wrapped name is awkward, it's still the name.
- **Parameter names** — **verbatim**. Each parameter is named exactly as the wrapped target names it. No localising (`No.` → `Number`), no abbreviating, no fixing typos, no clarifying (`OldCode` → `PreviousCode`), no shortening (`DefaultHighlightedNoSeriesCode` → `DefaultCode`). Renaming obscures the mapping at the call site, makes future BC upgrades harder to track, and breaks the principle that the wrapper boundary should disappear at the call site.
- **Types** match exactly — `Code[20]` stays `Code[20]`, `Record "Sales Header"` stays `Record "Sales Header"`. Don't substitute "close enough" types.
- **`var` modifiers** are preserved end-to-end. A `var` parameter on the wrapped procedure must be `var` on both the interface declaration and the wrapper procedure, so out/inout semantics survive the indirection. Dropping `var` silently changes the contract.
- **Return type** matches.
- **Attributes** — `[TryFunction]`, `[Obsolete(...)]`, etc. — appear on both the interface declaration and the wrapper procedure.

The cross-check is mechanical: open BC's signature for the wrapped procedure (or this skill's preferred lookup tool, `al_symbolsearch`) and copy each token across. If you find yourself typing a different identifier than the one BC declares, stop. The wrapper exists to be invisible at the call site — making it visible by renaming or retyping defeats the abstraction.

## Overloads — declare each one verbatim

**AL interfaces support overloaded procedure names.** A single interface can declare two or more procedures with the same name as long as their parameter lists differ — exactly like overloading on a codeunit. Older guidance (including earlier revisions of this skill) said the opposite; that was wrong. Disregard it.

Combined with the verbatim-name rule above, the consequence is straightforward — **when the wrapped target has overloads we use, each lives on the interface under its same wrapped name, with its own verbatim parameter list**. There is no need to invent disambiguating names, and the verbatim rule forbids it.

Example. BC's `Codeunit "No. Series"` declares two `TestManual` overloads:

```al
procedure TestManual(NoSeriesCode: Code[20])
procedure TestManual(NoSeriesCode: Code[20]; DocumentNo: Code[20])
```

A wrapper that needs both surfaces them on the interface under the **same name**, parameter lists copied verbatim from BC:

```al
interface INoSeries
{
    Access = Internal;

    procedure TestManual(NoSeriesCode: Code[20]);
    procedure TestManual(NoSeriesCode: Code[20]; DocumentNo: Code[20]);
}
```

The wrapper codeunit implements each as a one-line delegation to the matching BC overload. Call sites disambiguate by parameter list, exactly as they would against BC directly. Mocks declare both overloads too (codeunits also support overloading in AL, so the mock's interface implementation and its `Expect_*` / `IsInvoked_*` / `IsInvokedWith_*` API surfaces handle each overload separately under the same root name — see `writing-mocks` for the mock side).

What is still forbidden — none of these are excused by the existence of overload support:

- **Don't rename to disambiguate.** `TestManual_Single` / `TestManualWithNo`, `GetNextNo_AtDate` / `GetNextNoToday`, `LookupRelatedNoSeries` / `LookupRelatedNoSeriesWithDefault` — all wrong. Renaming violates the verbatim rule, and now there is no excuse to do it: the interface supports the overload directly. Wrap each overload under its real wrapped name, full stop.
- **Don't fold overloads into one parameterised method.** AL doesn't support optional parameters anyway, and the merged signature would no longer match any of the wrapped overloads verbatim.
- **Don't mismatch the body.** Each interface entry calls **its own** matching BC overload, parameter-for-parameter. Lifting one overload's signature onto the interface and routing its body to a different overload of the same name is a violation — the verbatim rule applies to the body's call site as well as the interface declaration.

"Surface only what you call" still applies — declare only the overloads our callers exercise today, and add new ones when a new caller needs them. The point of the verbatim rule is that **whenever** an overload is exposed, it is exposed under its wrapped name with its wrapped parameter list.

## State

A wrapper holds the wrapped object as a variable. This is the **one place outside the Factory** where a non-Logic codeunit may legitimately carry state, because the wrapped object's lifecycle is exactly what the wrapper is exposing.

- **Stateless wrapped target** (e.g. `Codeunit "No. Series"`, `Codeunit "Lines Instruction Mgt."`): declare the wrapped object as a **module-level `var`**. One instance for the lifetime of the wrapper.
- **Stateful wrapped target** (e.g. `Codeunit "Sales-Post"`, `Codeunit "Sales-Quote to Invoice"` — these accumulate state across `Run`/getter pairs): declare the wrapped object as a **local `var` inside each procedure**. A fresh instance per call. This avoids leaked state between wrapper invocations and matches how the BC code is intended to be used.

If you're not sure which category a target falls into, treat it as stateful and instantiate per call — that is always safe; the reverse is not.

## Nothing else lives in a wrapper

A wrapper procedure body is a single delegation. Specifically, none of the following belong inside a wrapper:

- Decision logic (`if`, `case`).
- Loops.
- Validation, retries, fallbacks, or error translation.
- Logging, telemetry, or auditing.
- Default-value injection — if the wrapped procedure takes a parameter, the interface takes that same parameter; don't quietly fill it from `WorkDate()` or anywhere else inside the wrapper. (One narrow exception: passing `WorkDate()` to a target that always wants today's working date and where the caller never has a different one to supply. Apply sparingly; when in doubt, expose the parameter on the interface.)

If a behaviour belongs near the wrapped target — telemetry around posting, validation before sending an email — it belongs in the **calling Logic codeunit**, not in the wrapper. The wrapper is the boundary; the policy lives on the inside of the boundary.

## Factory integration

Wrappers register with the Factory using the same shape as any other dependency in this project — see `writing-al-code` rule 2 for the snippet. Wrappers are not a special case at the Factory boundary: they get an interface variable, a `<defined>` boolean, a `<Name>()` getter that lazy-defaults to the wrapper codeunit, and an `Implement(Implementation: Interface I<Name>)` overload that tests use to substitute a double.

Wrapper factory methods must always return a new instance of runtime codeunit. Only at test time do we return the implemented double (shared instance). This allows callers to control the lifecycle of the wrapper.

Where this project's existing dependencies inject Logic codeunits, wrappers inject the wrapper codeunit. The Factory does not distinguish between the two — and it shouldn't, because to a consumer they're both "the implementation behind interface I<Name>".

## Consumption

A Logic codeunit that needs the wrapped behaviour resolves it through the same `Factory.<Name>()` indirection used everywhere else in the codebase. Specifically:

```al
var
    _noSeriesManagement: Interface INoSeriesManagement;
    _noSeriesManagementDefined: Boolean;

local procedure NoSeriesManagement(): Interface INoSeriesManagement
var
    Factory: Codeunit Factory;
begin
    if not _noSeriesManagementDefined then begin
        _noSeriesManagement := Factory.NoSeriesManagement();
        _noSeriesManagementDefined := true;
    end;

    exit(_noSeriesManagement);
end;
```

This pattern makes sure that the consumer retrieves one instance of the wrapper and reuses it for the lifetime of the consumer, which is important if the wrapper holds stateful references to the wrapped object. If there is a need for multiple wrapper instances, then they should be retrieved from the Factory at the point of use rather than stored in a module-level variable.

There is no path from a Logic codeunit (or any first-party code) to a BC or third-party object that doesn't go through a wrapper interface. Direct codeunit variables, `Codeunit::X` references that reach into wrapped territory are violations.

A first-party `Record` variable for a BC table is **not** a wrapper violation by itself — declaring `Customer: Record Customer` is fine. But calling a method on that record that triggers behaviour we want to substitute in tests (e.g. `Customer.SetAutoCalcFields`, `SalesHeader.Validate("Currency Code")`, `SalesHeader.SetWorkDescription`) does need a wrapper, because that's where external behaviour begins.

This applies to invoking `Record.Validate(<Field>)` as well — if the validation logic is in this app's own code, call it directly; if the validation logic is in BC, wrap it and call through the wrapper. The wrapper boundary is "where the code lives that we don't control".

## Wrappers don't get unit tests

A wrapper has no decision logic — there is no path through it that a unit test could discriminate. Signature preservation between interface and wrapper is enforced by the AL compiler (the wrapper wouldn't compile if the interface declared a different shape). Behavioural correctness depends on the wrapped target, which is **explicitly** outside the test boundary.

This narrows the `tdd` skill for the specific case of wrappers: the change is type-checked rather than red-test driven. The rest of the TDD workflow continues to apply — wrappers exist to make the **caller's** tests possible, and those tests follow the standard red/green/refactor/mutation flow against the caller's Logic codeunit, with the wrapper substituted at the Factory seam.

## When you find a violation

A direct reference to a BC or third-party object outside `app/src/Wrappers/` is a violation. Don't blend in. Either:

1. Move the call behind a wrapper — write the interface, write the wrapper, register with the Factory, redirect the caller — before adding new code in the same area, or
2. Surface the violation to the user and ask before proceeding.

The cost of leaving one violation in place is that every test of the surrounding code now either runs the real external call or pretends it isn't there. Both options are worse than fixing the violation.
