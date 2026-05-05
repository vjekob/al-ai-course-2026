---
name: adding-number-series
description: How to add No. Series sequencing to a master or header table in this project (Business Central). Use when an entity's `No.` field needs to be auto-numbered from a configured series.
---

# Adding Number Series to a master or header table

This skill is the recipe for wiring a master / header entity in this app into Business Central's `No. Series` engine: a setup-table pointer per entity, a `"No. Series"` storage field on the entity, OnInsert auto-assignment, OnValidate manual-entry validation (with related Alternative Number Series support), and `AssistEdit` on the entity card.

It composes existing project skills — `writing-al-code` for code structure, `writing-wrappers` for the BC delegation, `writing-mocks` and `using-mocks` for substitution, `writing-unit-tests` and `tdd` for the test design and workflow — and adds the parts those skills don't explicitly own. It applies identically to master tables (Customer-, Item-, Author-shaped) and document header tables (Sales-Header-shaped) — both have a single `"No."` primary key that participates in series sequencing.

Apply this skill once per entity. The work is mechanical when followed in order; deviating creates substitution gaps that the test layer can't paper over.

## Moving parts

For one entity, the change touches:

1. **The setup table** — adds a `"<Entity> Nos."` pointer field, surfaced on the setup card.
2. **The entity table** — adds a `"No. Series"` storage field, an `OnInsert` trigger, an `OnValidate` trigger on `"No."`, and a public `AssistEdit` procedure that the card calls.
3. **The entity card page** — `AssistEdit = true` on the `"No."` field with the BC-standard `OnAssistEdit` trigger.
4. **The data-side interface (`I<Entity>`) and Logic codeunit (`<Entity> Logic`)** — gain `OnInsert`, `OnValidateNo`, and `AssistEdit` (returning `Boolean`).
5. **The Factory** — registers any new Logic codeunit, plus the existing `INoSeries` wrapper if it isn't registered yet.
6. **The test project** — extends or creates `<Entity>.Logic.Test.al`, substituting the existing `"No. Series Mock"` through the Factory.

There is **no Card Logic codeunit** for the AssistEdit flow — `AssistEdit` follows the BC base-app convention where the table itself owns the procedure (`Rec.AssistEdit(xRec)`), which in this project forwards to the table's data-side Logic. The card page is consequently a pure source object with a single forwarded `OnAssistEdit`.

Order of operations: do step 1 (data declaration) first; do the interface (4a) under TDD Stage 1 scaffolding; write tests red (Stage 2); fill Logic bodies green (Stage 3); add the trigger / procedure forwarders on the entity (2, 3); refactor (Stage 4); mutation-test (Stage 5).

## 1. Setup table — the per-entity pointer

A single `Code[20]` field on the project's singleton setup table:

```al
field(<id>; "<Entity> Nos."; Code[20])
{
    Caption = '<Entity> Nos.';
    ToolTip = 'Specifies the number series used to assign numbers to <Entity> records.';
    TableRelation = "No. Series";
}
```

- **Name** — `"<Entity> Nos."`, singular entity with the trailing `"Nos."`, mirroring BC base-app patterns (`"Customer Nos."`, `"Item Nos."`). Don't collapse to `"<Entity> No."`.
- **Type** — `Code[20]` always.
- **TableRelation** — `"No. Series"`. The framework lookup is the entire UX; **no `OnValidate`, `OnInsert`, or `OnModify`** — there is no logic to host on this field.

Surface it on the setup card page under a dedicated `group("Number Series")`, sibling to the existing groups, one field per entity.

## 2. Entity table — storage field, triggers, AssistEdit forwarder

### Storage field

The entity remembers which series produced its `"No."` in a literal `"No. Series"` field:

```al
field(<id>; "No. Series"; Code[20])
{
    Caption = 'No. Series';
    ToolTip = 'Specifies the number series used to assign the No. of this record.';
    TableRelation = "No. Series";
    Editable = false;
}
```

Name is **literally** `"No. Series"` — don't abbreviate, prefix, or rename. `Editable = false` because users never type into it; the entity's Logic procedures write it. Add the field next to `"No."` in the identifying group on the entity's card page.

### Triggers (per `writing-al-code` rule 1, one forwarded line each)

```al
trigger OnInsert()
begin
    Logic().OnInsert(Rec);
end;

field(1; "No."; Code[20])
{
    Caption = 'No.';
    ToolTip = 'Specifies the unique identifier of the <Entity>.';
    trigger OnValidate()
    begin
        Logic().OnValidateNo(Rec, xRec);
    end;
}
```

Both forward to the entity's data-side `Logic()` redirector that resolves through `Factory.<Entity>()`.

### `AssistEdit` forwarder procedure

The card calls `Rec.AssistEdit(xRec)` (see step 3). The table's procedure is a single forwarded line, exactly like the triggers:

```al
procedure AssistEdit(var x<Entity>: Record <Entity>): Boolean
begin
    exit(Logic().AssistEdit(Rec, x<Entity>));
end;
```

The procedure lives on the table — not on a Card Logic — because that is the BC-standard surface (`Rec.AssistEdit(xRec)`) the card consumes. The actual decision-making lives in the table's data-side Logic codeunit (step 4).

## 3. Entity card page — AssistEdit trigger

The card declares `AssistEdit = true` on the `"No."` field and uses the **exact** BC-standard two-line trigger body. This is a deliberate exception to `writing-al-code` rule 1's "one line" guideline; the BC convention for AssistEdit is two lines (the `if/then` plus `CurrPage.Update`), and we follow it verbatim:

```al
field("No."; Rec."No.")
{
    ApplicationArea = All;
    AssistEdit = true;
    trigger OnAssistEdit()
    begin
        if Rec.AssistEdit(xRec) then
            CurrPage.Update();
    end;
}
```

Do not refactor this to a single line, do not add `else`, do not interpose any Logic redirector — `Rec.AssistEdit(xRec)` is the published call site.

## 4. The wrapper — `INoSeries` (assumed in place)

The project has a wrapper at `app/src/Wrappers/NoSeries/`: interface `INoSeries`, codeunit `"No. Series Wrapper"`. **Use it; never call BC's `Codeunit "No. Series"` (or the deprecated `NoSeriesMgt`) directly.**

The wrapper exposes:

| Method | Purpose | Used by |
|---|---|---|
| `GetNextNo(NoSeriesCode: Code[20]): Code[20]` | Pulls the next number from the named series. | `AssignNoFromSeries`; `AssistEdit` after the picker returns. |
| `TestManual(NoSeriesCode: Code[20])` | Verifies that the No. Series allows using manual numbers. Errors otherwise. | `AssistEdit` — verifies the configured default series permits manual entry before pulling the next number. |
| `TestManual(NoSeriesCode: Code[20]; DocumentNo: Code[20])` | Verifies that the No. Series allows using manual numbers and throws an error for the document no. if it does not. The check covers the default series **and any related Alternative Number Series** internally — that's how the related-Alt-Series surface participates in the validation path. | `OnValidateNo`. |
| `LookupRelatedNoSeries(OriginalNoSeriesCode: Code[20]; DefaultHighlightedNoSeriesCode: Code[20]; var NewNoSeriesCode: Code[20]): Boolean` | Opens the related-series picker dialog with `DefaultHighlightedNoSeriesCode` highlighted. Returns `true` and writes the chosen series code into `NewNoSeriesCode` on user pick; `false` on cancel. | `AssistEdit`. |

Logic codeunits reach the wrapper through a private redirector that pulls fresh from the Factory on each call:

```al
local procedure NoSeries(): Interface INoSeries
var
    Factory: Codeunit Factory;
begin
    exit(Factory.NoSeries());
end;
```

No caching in a module-level field — Logic codeunits stay stateless per `writing-al-code` rule 9. Substitution at test time goes through `Factory.Implement(NoSeriesMock)`.

If a flow you're adding needs an operation `INoSeries` doesn't yet expose, extend the wrapper following `writing-wrappers` (one method on the interface, one delegation in the wrapper, in the same change). Don't reach around it.

## 5. Interface (`I<Entity>`)

Three procedures gain places on the entity's data-side interface:

```al
procedure OnInsert(var <Entity>: Record <Entity>);
procedure OnValidateNo(var <Entity>: Record <Entity>; var x<Entity>: Record <Entity>);
procedure AssistEdit(var <Entity>: Record <Entity>; var x<Entity>: Record <Entity>): Boolean;
```

If the entity doesn't yet have a data-side triplet (interface + Logic codeunit + table redirector), create one now per `writing-al-code` rule 3.

## 6. Data-side Logic codeunit

Per `writing-al-code` rule 5, records are dependencies — every procedure that needs `LibrarySetup` accepts it as a `var` parameter and never operates on a local record. The public overloads exist solely to satisfy the no-`LibrarySetup` interface signature called from the table triggers; they declare a `LibrarySetup` placeholder and immediately forward to the internal seam — **no work is done on the local record before forwarding**. The internal seam takes the record by `var`, populates it via `LibrarySetup.GetOrInsert()`, and runs the business logic. Tests bypass the public overload and call the seam directly with a pre-populated temporary `LibrarySetup`; `GetOrInsert()` resolves against the temp record (its guard short-circuits, or `Get('')` finds the row the test inserted into the temp table).

```al
procedure OnInsert(var <Entity>: Record <Entity>)
var
    LibrarySetup: Record "<Setup>";
begin
    AssignNoFromSeries(<Entity>, LibrarySetup);
end;

procedure OnValidateNo(var <Entity>: Record <Entity>; var x<Entity>: Record <Entity>)
var
    LibrarySetup: Record "<Setup>";
begin
    OnValidateNo(<Entity>, x<Entity>, LibrarySetup);
end;

procedure AssistEdit(var <Entity>: Record <Entity>; var x<Entity>: Record <Entity>): Boolean
var
    LibrarySetup: Record "<Setup>";
begin
    exit(AssistEdit(<Entity>, x<Entity>, LibrarySetup));
end;

internal procedure AssignNoFromSeries(var <Entity>: Record <Entity>; var LibrarySetup: Record "<Setup>")
begin
    if <Entity>."No." <> '' then
        exit;
    LibrarySetup.GetOrInsert();
    LibrarySetup.TestField("<Entity> Nos.");
    <Entity>."No. Series" := LibrarySetup."<Entity> Nos.";
    <Entity>."No." := NoSeries().GetNextNo(LibrarySetup."<Entity> Nos.");
end;

internal procedure OnValidateNo(var <Entity>: Record <Entity>; var x<Entity>: Record <Entity>; var LibrarySetup: Record "<Setup>")
begin
    if <Entity>."No." = x<Entity>."No." then
        exit;
    LibrarySetup.GetOrInsert();
    LibrarySetup.TestField("<Entity> Nos.");
    NoSeries().TestManual(LibrarySetup."<Entity> Nos.", <Entity>."No.");
    <Entity>."No. Series" := '';
end;

internal procedure AssistEdit(var <Entity>: Record <Entity>; var x<Entity>: Record <Entity>; var LibrarySetup: Record "<Setup>"): Boolean
var
    NewSeriesCode: Code[20];
begin
    LibrarySetup.GetOrInsert();
    LibrarySetup.TestField("<Entity> Nos.");
    if not NoSeries().LookupRelatedNoSeries(LibrarySetup."<Entity> Nos.", x<Entity>."No. Series", NewSeriesCode) then
        exit(false);
    NoSeries().TestManual(LibrarySetup."<Entity> Nos.");
    <Entity>."No. Series" := NewSeriesCode;
    <Entity>."No." := NoSeries().GetNextNo(NewSeriesCode);
    exit(true);
end;

local procedure NoSeries(): Interface INoSeries
var
    Factory: Codeunit Factory;
begin
    exit(Factory.NoSeries());
end;
```

`<Setup>` is the project's singleton setup table.

The short-circuits at the top of the seams matter:

- `if <Entity>."No." <> '' then exit` in `AssignNoFromSeries` — by the time OnInsert runs, OnValidate and/or AssistEdit have already settled the `No.`. `AssignNoFromSeries` is the auto-assign-from-blank path; it does **not** re-validate.
- `if <Entity>."No." = x<Entity>."No." then exit` in `OnValidateNo` — OnValidate fires on every commit; only act when the field actually changed.

`AssistEdit` returns `true` precisely when it mutated the record, so the card's `if Rec.AssistEdit(xRec) then CurrPage.Update()` rebinds the field iff something was assigned. The `exit(false)` early-return on user-cancel is the discriminator the card uses to decide whether to update.

Clearing `<Entity>."No. Series" := ''` on a manual entry is the convention: when the user typed the number, no series produced it.

## 7. Factory registration

The Factory grows entries for the entity's data-side Logic codeunit (if one didn't exist yet) using the established `<Iface>Implementation` field, `<Iface>ImplementationDefined` flag, getter, and `Implement(Implementation: Interface I…)` shape from existing entries.

The `INoSeries` wrapper's Factory entry follows the same shape with one wrapper-specific divergence per `writing-wrappers`: the runtime path returns a fresh wrapper instance per call; only the test-injected double is cached. If `Factory.NoSeries()` doesn't exist yet, add it now.

## 8. The mock — `"No. Series Mock"`

`test/src/Wrappers/NoSeries/NoSeries.Mock.al` holds codeunit `"No. Series Mock"` implementing `INoSeries` with the **full eligible surface** for every interface method up front, per `writing-mocks`. Don't extend the mock from a test; if something is missing, fix it at the mock per `writing-mocks` and return.

The eligible surface for the methods this recipe uses, derived mechanically from the interface (parameter names verbatim from BC):

| Method | `Expect_*` | `Expect_*_Parameters` | `IsInvoked_*` / `CountInvoked_*` | `IsInvokedWith_*` |
|---|---|---|---|---|
| `GetNextNo(NoSeriesCode: Code[20]): Code[20]` | yes (returns `Code[20]`) | — | yes | yes (`_noSeriesCode`) |
| `TestManual(NoSeriesCode: Code[20])` | — | — | yes | yes (`_noSeriesCode`) |
| `TestManual(NoSeriesCode: Code[20]; DocumentNo: Code[20])` | — | — | yes | yes (`_noSeriesCode`, `_documentNo`) |
| `LookupRelatedNoSeries(OriginalNoSeriesCode: Code[20]; DefaultHighlightedNoSeriesCode: Code[20]; var NewNoSeriesCode: Code[20]): Boolean` | yes (returns `Boolean`) | yes (`_newNoSeriesCode`) | yes | yes (`_originalNoSeriesCode`, `_defaultHighlightedNoSeriesCode`, `_newNoSeriesCodeIncoming`) |

Tests substitute the mock via `Factory.Implement(Mock)` per `using-mocks`.

## 9. Tests — eight per entity, one codeunit

Per entity, **eight tests** — one per independent path through the three procedures under test. All eight live in the entity's `<Entity>.Logic.Test.al`, since every path is on the data-side Logic (`AssignNoFromSeries`, `OnValidateNo`, `AssistEdit`); there is no separate Card-side test codeunit because there is no Card Logic.

Test names follow `writing-unit-tests` rule 7 — `<FunctionName>_<TestCase>_<DiscriminatingOutcome>`:

```
AssignNoFromSeries_NoIsBlankAndSeriesConfigured_AssignsNextNoAndStoresSeriesCode
AssignNoFromSeries_NoIsBlankAndSeriesNotConfigured_ErrorsOnEntityNosTestField
AssignNoFromSeries_NoAlreadyAssigned_LeavesNoAndSeriesUntouchedAndDoesNotInvokeSeries

OnValidateNo_NoUnchanged_NoOpAndDoesNotInvokeSeries
OnValidateNo_NoChangedAndSeriesConfigured_TestManualCalledAndSeriesCleared
OnValidateNo_NoChangedAndSeriesNotConfigured_ErrorsOnEntityNosTestField

AssistEdit_UserSelectsRelatedSeries_AssignsSelectedSeriesAndNextNoAndReturnsTrue
AssistEdit_UserCancelsLookup_LeavesEntityUntouchedAndReturnsFalse
```

What each test arranges and asserts:

- **`AssignNoFromSeries` happy** — `<Entity>."No." = ''`, setup pointer set, mock stubs `GetNextNo` → `'<assigned>'`. Assert the entity gains both `"No."` and `"No. Series"`, and `IsInvokedWith_GetNextNo(<configured series>)`.
- **`AssignNoFromSeries` no setup** — `<Entity>."No." = ''`, pointer blank. `asserterror` + `Assert.ExpectedError('<Entity> Nos.')` + `not IsInvoked_GetNextNo`.
- **`AssignNoFromSeries` short-circuit** — `<Entity>."No." = '<typed>'`. Assert it survives untouched and `not IsInvoked_GetNextNo`.
- **`OnValidateNo` unchanged** — `Rec."No." = xRec."No."`. Assert `not IsInvoked_TestManual`. (Detects the missing-guard mutant.)
- **`OnValidateNo` happy** — changed and configured. Assert `IsInvokedWith_TestManual(<series>, <typed>)` and `<Entity>."No. Series" = ''`.
- **`OnValidateNo` no setup** — changed, pointer blank. `asserterror` + `Assert.ExpectedError('<Entity> Nos.')` + `not IsInvoked_TestManual`.
- **`AssistEdit` happy** — mock stubs `LookupRelatedNoSeries` → `true`, writes back `<picked>` via `Expect_LookupRelatedNoSeries_Parameters`; mock stubs `GetNextNo` → `'<assigned>'`. Assert the call returns `true`, `<Entity>."No. Series" = <picked>` and `<Entity>."No." = '<assigned>'`; assert `IsInvokedWith_LookupRelatedNoSeries(<original>, <highlighted>, '')`, `IsInvokedWith_TestManual(<original>)` (1-arg overload), and `IsInvokedWith_GetNextNo(<picked>)`.
- **`AssistEdit` cancel** — mock returns `false`. Assert the call returns `false`, the entity is unchanged, and `not IsInvoked_GetNextNo`.

Test data respects field lengths per `writing-unit-tests` rule 5 — abbreviate aggressively (`'A1'`, `'AUTH'`, `'A001'`) to fit `Code[10]` / `Code[20]`.

### Mutation-kill checklist (TDD Stage 5b)

After green, apply each mutant one at a time, run the suite, confirm at least one test fails, then restore:

`AssignNoFromSeries`
- Flip `if "No." <> ''` to `=`.
- Drop the `TestField("<Entity> Nos.")` line.
- Drop the `"No. Series" := ...` assignment.
- Pass a wrong setup field to `GetNextNo`.

`OnValidateNo`
- Flip `if "No." = x"No."` to `<>`.
- Drop the `TestField("<Entity> Nos.")` line.
- Drop the `TestManual` call.
- Pass `xRec."No."` instead of `Rec."No."` to `TestManual`.
- Drop the `"No. Series" := ''` line.

`AssistEdit`
- Drop the `if not … then exit(false);` guard.
- Replace `exit(false)` on cancel with `exit(true)`.
- Replace `exit(true)` on success with `exit(false)`.
- Drop the `TestManual(LibrarySetup."<Entity> Nos.")` call.
- Pass a wrong setup field to `TestManual`.
- Drop the `"No. Series" := NewSeriesCode` assignment.
- Drop the `"No." := …` assignment.
- Pass `x<Entity>."No. Series"` instead of `NewSeriesCode` to `GetNextNo`.

Stage 5a is mandatory regardless: commenting out the Act line in any of the eight tests must turn it red.
