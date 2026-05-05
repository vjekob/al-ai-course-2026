---
name: writing-al-code
description: How to write AL code in this project (Business Central). Use when writing or editing `.al` files.
---

# Writing AL code

These rules govern how AL code is structured in this project. They override generic AL examples you may have seen elsewhere (Microsoft samples, blog posts, the BC base app). When existing code in a project violates these rules, do not "blend in" — flag it and follow these rules for new/changed code unless the user explicitly says otherwise.

## 1. Only codeunits hold functional code

All other objects — tables, pages, reports, queries, xmlports, enums — contain **only redirection**. They forward every trigger and procedure body to a Logic codeunit through an interface.

A table trigger or procedure body is one line: `Logic.SomeMethod(Rec, ...);`. A page action's `OnAction` is one line. A field's `OnValidate` is one line. Never put `if`, `case`, loops, or multi-statement logic in non-codeunit objects.

This is non-negotiable: if you find yourself wanting to write logic in a table or page, that's the signal to add a method to the interface and put the body in the Logic codeunit instead.

## 2. The source → interface → implementation pattern (for code-behind)

When a source object (table, page, report, etc.) needs functional behavior, that behavior is housed in a **triplet**:

- **Source object** (table, page, etc.) — exposes public procedures and triggers, each forwarding to `Logic.X(...)`.
- **Interface** (`IFoo.Interface.al`) — declares every operation the source needs. `Access = Internal;`.
- **Logic codeunit** (`Foo.Logic.Codeunit.al`) — `implements IFoo`. Contains the actual code.

The source resolves its Logic implementation through a `Logic()` factory method that pulls from a single global Factory codeunit:

```al
var
    _logic: Interface IFoo;
    _logicInitialized: Boolean;

local procedure Logic(): Interface IFoo
var
    Factory: Codeunit Factory;
begin
    if not _logicInitialized then begin
        _logic := Factory.Foo();
        _logicInitialized := true;
    end;
    exit(_logic);
end;
```

This pattern makes sure that each instance of a record variable holds exactly one instance of the code-behind, and that all callers — whether production code or tests — go through the same factory method to get to the behavior. The Factory codeunit is the single place that knows how to construct the code-behind, and it is the single place tests can hook into to inject a mock.

The Factory codeunit is `SingleInstance = true` and holds, for each dependency, (a) an interface variable, (b) a "defined" boolean, (c) a getter that lazy-defaults to the production codeunit, and (d) an `Implement(Implementation: Interface IFoo)` overload that tests call to inject a double:

```al
var
    FooImplementation: Interface IFoo;
    FooImplementationDefined: Boolean;

internal procedure Foo(): Interface IFoo
var
    DefaultFooImplementation: Codeunit Foo;
begin
    if not FooImplementationDefined then
        Implement(DefaultFooImplementation);
    exit(FooImplementation);
end;

internal procedure Implement(Implementation: Interface IFoo)
begin
    FooImplementation := Implementation;
    FooImplementationDefined := true;
end;
```

When a Logic codeunit needs to call another Logic codeunit, it does so through the same factory pattern — never `Codeunit.Run()` or a direct codeunit variable on a sibling Logic codeunit.

If the codeunit you need is **not** code-behind for any source object — a domain service, a calculation, an integration helper, anything you would otherwise create as a plain codeunit — the same Factory machinery applies but the source object drops out. See rule 3 for the doublet shape.

## 3. Standalone codeunits use a doublet — interface + codeunit

A codeunit that is **not** code-behind for a source object — a domain service, a calculation, an integration helper, anything you would normally just create as a plain codeunit — is still split into two files: an **interface** plus a **codeunit that implements it**. This pair is the *doublet*.

There is no new machinery here. A doublet is just a regular codeunit with a mandatory public face (its interface). No source object, no `Logic` suffix, no extra ceremony — only the discipline that callers reach the codeunit through its interface, and that the interface comes from the Factory.

### Same Factory discipline as triplets

Everything from rule 2 about the Factory applies unchanged: the Factory holds the interface slot, getter, defined-flag, and `Implement(...)` overload; the concrete codeunit name appears **only** inside the Factory; tests inject doubles via `Factory.Implement(...)`.

### Variables hold the interface, never the codeunit

Outside the Factory itself, no code declares `var Foo: Codeunit Foo`. Variables, parameters, and return types use `Interface IFoo`. The only concrete-codeunit type that appears outside the Factory is `Codeunit Factory`, which callers need in order to reach the factory methods at all.

### Resolve at the entry point, inject into the logic

Don't sprinkle `Factory.Foo()` calls throughout a procedure that does real work. Resolve the dependency once in a thin, trivial entry-point overload, and dependency-inject it into the overload that contains the actual logic:

```al
procedure DoTheThing(Input: Integer): Integer
var
    Factory: Codeunit Factory;
begin
    exit(DoTheThing(Input, Factory.Foo()));
end;

internal procedure DoTheThing(Input: Integer; Foo: Interface IFoo): Integer
begin
    // real logic — exercised by tests with an injected Foo
end;
```

The no-arg overload is a trivial wiring shim that is not unit-tested. The `Interface IFoo`-taking overload is the testable seam — tests call it directly, passing a mock. The same shape applies when a doublet codeunit itself needs to call another doublet (or triplet) codeunit: its public method takes no interface parameter and resolves the dependency from the Factory; its internal worker overload takes the interface as a `var` parameter so tests can inject a mock for that collaborator.

This mirrors rule 6 (records as by-ref parameters): hoist the dependency to a parameter so tests can supply their own.

### Naming and files

- Interface file: `<Name>.Interface.al`, declaring `interface <Prefix> I<Name>`.
- Codeunit file: `<Name>.Codeunit.al`, declaring `codeunit <id> <Prefix> <Name> implements <Prefix> I<Name>`. **No `.Logic.` infix** — that infix is reserved for triplets, where it signals code-behind for a source object.

The two files live together in their own folder, grouped with related triplets and doublets under feature-named parents per the hierarchy rules in rule 4.

## 4. One source object = one Logic codeunit = one interface = one folder, grouped by feature

### Each source object owns its own triplet

A Logic codeunit is **code-behind** for exactly one source object — the same way an `.xaml.cs` belongs to one `.xaml`, or a controller belongs to one view. Two source objects never share a Logic codeunit. Two source objects never share an interface. A page and a table are two source objects, even if they "belong together" conceptually — each gets its own (source, interface, Logic codeunit) triplet.

A Logic codeunit also **implements exactly one interface** — its own. Not `implements IFoo, IBar`. If a Logic codeunit feels like it needs two interfaces, it is doing the work of two source objects and must be split.

**Wrong** — page and table sharing one interface and one Logic codeunit in one folder:
```
Setup/
    LibrarySetup.Interface.al
    LibrarySetup.Logic.Codeunit.al
    LibrarySetup.Page.al
    LibrarySetup.Table.al
```
The page and the table each need their own triplet.

### Each triplet (and doublet) lives in its own subfolder, named after it

The subfolder is named **after the source object** (for triplets) or **after the codeunit** (for doublets), never after the object type. A triplet folder contains exactly its three files; a doublet folder contains exactly its two files. Either may also contain sub-objects that legitimately belong only to that unit (an enum it defines, an RDLC layout for the report, etc.). It never contains unrelated source objects or codeunits.

Folder names like `Tables/`, `Pages/`, `Codeunits/` that bucket many unrelated objects together are **always wrong**, at any depth.

### Group triplets and doublets by feature; nest as deep as the domain requires

Triplets and doublets that belong to the same source table, entity, or feature live under a **parent folder named after that source/entity**. Flat structure is wrong. Being a slave to a fixed two- or three-level layout is wrong. The hierarchy is as deep as the domain logically organizes itself. **Be flexible. Be logical. Go deep when it helps.**

**Wrong** — flat, every triplet is a sibling at the top level:
```
src/
    Author/
    AuthorCard/
    AuthorList/
    Book/
    BookCard/
    BookList/
```

**Right** — each entity's triplets grouped under a parent named after the entity:
```
src/
    Author/                       ← parent folder for the Author entity
        Author/                   ← table triplet
        Author Card/              ← card page triplet
        Author List/              ← list page triplet
    Book/                         ← parent folder for the Book entity
        Book/                     ← table triplet
        Book Card/                ← card page triplet
        Book List/                ← list page triplet
```

The hierarchy goes deeper when the feature is richer. A sales document with a header, lines, and pages over both:
```
src/
    Sales Order/                              ← the document feature
        Header/
            Sales Header/                     ← header table triplet
            Sales Order Card/                 ← card page triplet
            Sales Order List/                 ← list page triplet
        Lines/
            Sales Line/                       ← line table triplet
            Sales Order Subform/              ← subform page triplet
```

Nest further whenever a sub-feature (Setup, Posting, Approval, Statistics, Reporting, Integration, …) has its own triplets or doublets and benefits from being grouped. There is no fixed maximum depth; the rule is "logical, and as deep as the feature needs."

The rule of thumb: if you can name a parent concept that two or more triplet/doublet folders both belong to, that parent **must** exist as a folder. Sibling folders that share a parent concept but lack a parent folder are a smell to fix on sight.

### Cross-triplet communication

The data-side Logic codeunit (e.g. the table's) handles data concerns (field validations, filtering, default assignment, lifecycle triggers). The UI-side Logic codeunit (e.g. the card page's) handles UI concerns (action handlers, dialog flow, confirmation prompts, navigation). If they need to talk, they do so through the table's public interface — never by sharing a Logic codeunit.

### When you encounter a violation

Flag it and **do not "blend in."** Either restructure into proper triplet/doublet subfolders grouped by feature before adding new code, or surface the violation clearly so the user can decide.

## 5. Patterns to avoid

These two patterns appear in some existing code but **must not be used in new code, and must not be referenced in suggestions**:

- **Controller pattern** — having a Logic codeunit inject `this` (or another interface) into its own methods so it can override a sub-step in tests. This goes too deep on London-style indirection. Don't introduce these interfaces.

If asked to follow either pattern, push back and propose the simpler approach from these rules.

## 6. Records are dependencies — inject them by-ref

Instead of declaring a `Record` as a `local var` inside a procedure, accept it as a `var` parameter. This lets tests pass a temporary record (`Rec.Init(); ... Rec.Insert();` against a temp-table variable) without touching the database.

**Bad:**
```al
procedure UpdateAllCustomers()
var
    Customer: Record Customer;
begin
    if Customer.FindSet() then
        repeat
            Customer."Some Field" := ComputeValue(Customer);
            Customer.Modify();
        until Customer.Next() = 0;
end;
```

**Good:**
```al
procedure UpdateAllCustomers()
var
    Customer: Record Customer;
begin
    UpdateAllCustomers(Customer);
end;

procedure UpdateAllCustomers(var Customer: Record Customer)
begin
    if Customer.FindSet() then
        repeat
            UpdateCustomer(Customer);
        until Customer.Next() = 0;
end;

internal procedure UpdateCustomer(var Customer: Record Customer)
begin
    Customer."Some Field" := ComputeValue(Customer);
    Customer.Modify();
end;
```

The no-arg overload is the convenience entry point; the `var Customer` overload is the testable seam. Tests call the latter with a temporary record.

This applies to every Record the procedure interacts with, not just the "main" one.

## 7. Separate data retrieval from business logic

Don't mix "go get the data" with "decide what to do with the data" in the same procedure. The retrieval is trivial and not worth testing (`Customer.Get`, `Customer.FindSet`, etc. are framework code — they work). The decision is what you actually want to test.

Split a method that does both into:
- a thin retrieval procedure that returns/populates a record, and
- a business-logic procedure that takes that record by `var` and operates on it.

Tests target the second one with a temporary record holding the exact scenario being tested.

## 8. Loop bodies are their own procedures

Anything that happens inside `repeat ... until`, `for`, `foreach`, or a `while` loop is extracted into its own procedure that takes the loop variable (and any context) as parameters. The loop itself contains exactly one call.

This makes the per-iteration logic independently testable without standing up a multi-row dataset.

## 9. Pure functions whenever possible

Prefer procedures that take inputs and return outputs without reading or writing global/database state. When a procedure must touch state, push the state-touching to the edges and keep the core decision logic pure.

A pure-ish helper that takes a `Record` (even by `var`) and returns a value or only mutates that record's in-memory fields — without `Get`, `FindSet`, `Insert`, `Modify`, or calling other state-touching code — is the goal. Save the `Modify()` for the caller.

## 10. Functional codeunits are stateless

No functional codeunit — Logic codeunit (triplet) or implementation codeunit (doublet) — may declare global `var` state. No fields, no caches, no `SingleInstance`, no "current" record kept between calls. Every method takes everything it needs as parameters and returns or mutates by-ref what it produces.

**Why:** global state makes a codeunit's behavior depend on call order. That forces tests into setup-and-teardown ceremony and turns bugs into "only reproducible after the exact prior sequence." A stateless codeunit is just a collection of functions of their inputs — trivially testable, trivially reasoned about.

The **Factory codeunit is the only exception**: it holds the registered implementations and is therefore `SingleInstance = true`. No other codeunit gets this exception — not Logic codeunits, not doublet implementations, not helpers, not "managers."

If you find yourself wanting a global var on a functional codeunit, the data belongs in a `Record` passed by-ref, in a return value, or it's accidental coupling that should be removed.

## 11. Error messages: name only deterministic, useful values

An error message is a tool to help the user recover. Specificity in an error is justified only when the specific value is **(a) deterministically known** to the procedure at that point **and (b) represents what the user actually needs to know**. If either test fails, drop the value and emit a generic message that names only what is determinate and useful.

### Provenance — every value must come from a known source

Every value an error message interpolates must come from a parameter, a return value, or a record this procedure explicitly positioned via `Get`, `FindFirst`, `FindLast`, or a `FindSet`/`Next` iteration. Never interpolate a field whose value is left over in a record buffer from a `SetRange` + `IsEmpty` / `Count` check, from the caller's pre-call state, or from any other source the procedure didn't deliberately load. Filter operations and existence checks do not position the record — the field values you read from such a buffer are caller state, not query results.

### Usefulness — specificity must help, not mislead

Even when a value passes the provenance test, naming it is **wrong** when:
- it could be one of many equally-blocking instances — naming one implies it is the cause, when removing only that one wouldn't unblock the user;
- it commits the procedure to a more expensive query than the decision required (a `FindFirst` to name a child row when `IsEmpty` had already answered the decision question);
- it implies a single root cause where the situation is a class.

### Example — blocked-delete check on a parent

**Wrong** — fails both tests:

```al
Book.SetRange("Genre Code", Genre."Code");
if not Book.IsEmpty() then
    Error('You cannot delete Genre %1 because it is used on Book %2.', Genre."Code", Book."No.");
```

`Book."No."` is leftover state from the caller's buffer — it has no relationship to what the filter matched (provenance fail). And even if the procedure had added `Book.FindFirst()` to make the value real, naming one book out of potentially many that block the delete misleads the user (usefulness fail).

**Right** — generic and correct:

```al
Book.SetRange("Genre Code", Genre."Code");
if not Book.IsEmpty() then
    Error('You cannot delete Genre %1 because it is used on one or more Books.', Genre."Code");
```

The message names the parent (deterministic from the input parameter; useful because the user is operating on it) and acknowledges the blocking relationship without committing to a specific child. The user can filter Books by Genre Code themselves if they want particulars.

### The default question

Before adding a value to an error message, ask: **what does the user need to know to recover?** If the answer is "the relationship is blocking them," a generic message is enough. Reach for specificity only when there is exactly one offending entity **and** the user genuinely needs its identity to act.

## 12. Object names: quote only when they contain whitespace

AL only requires double quotes around an object name when the name contains a space (or another character invalid in a bare identifier). Single-word names — `Author`, `IAuthor`, `Factory`, `Foo` — must be written **unquoted**. Never wrap a single-word name in quotes "for consistency" or to mimic style seen elsewhere — `"Author"` and `"IAuthor"` are wrong.

Unquoted (correct):
```al
codeunit 50100 Factory
codeunit 50101 Author implements IAuthor
local procedure Logic(): Interface IAuthor
var
    Book: Codeunit Book;
```

Quoted (correct — names contain whitespace):
```al
codeunit 50100 "DEM Factory"
codeunit 50101 "DEM Author Extension" implements "DEM IAuthor Extension"
```

This rule applies everywhere an object name appears: object declarations, `implements`, variable declarations (`Codeunit X`, `Interface IX`, `Record X`), return types, parameter types, and `Codeunit::X` / `Database::X` references.

## File and naming conventions

- Interface file: `<Name>.Interface.al`, declaring `interface <Prefix> I<Name>` (quote the whole name only if `<Prefix> I<Name>` contains whitespace — e.g. `"DEM IAuthor"` is quoted, plain `IAuthor` is not).
- Triplet Logic codeunit file: `<Name>.Logic.Codeunit.al`, declaring `codeunit <id> <Prefix> <Name> implements <Prefix> I<Name>` (same quoting rule). The `.Logic.` infix marks the codeunit as code-behind for a source object.
- Doublet codeunit file: `<Name>.Codeunit.al`, declaring `codeunit <id> <Prefix> <Name> implements <Prefix> I<Name>` (same quoting rule). No `.Logic.` infix, since a doublet is not code-behind for anything.
- The source (table/page/etc.) lives alongside its interface and Logic codeunit in the same folder.
- Pick up the existing object-name prefix (e.g. `DEM`, `XYZ`) from the project's other objects — don't invent one.

A single triplet looks like this on disk:

```
Book/
    Book.Table.al
    IBook.Interface.al
    Book.Logic.Codeunit.al
```

A single doublet looks like this on disk:

```
Pricing Service/
    IPricingService.Interface.al
    PricingService.Codeunit.al
```

When the entity has multiple source objects (e.g. a table plus its Card and List pages), all of its triplets — and any doublets that belong to the same feature — live under a single feature-named parent folder. See rule 4 for the full grouping rules and the deeper-hierarchy examples (documents, sub-features).

## When in doubt

Default to answering, not acting (per project CLAUDE.md). If a request is ambiguous about which codeunit owns a behavior, or whether a new interface is warranted, ask before generating code.
