---
description: Forbid the AL `Option` type; every option-like field must use an `enum` object instead. Active for any AL file in this project.
paths:
  - "app/**/*.al"
  - "test/**/*.al"
---

# No `Option` types — use `enum`

The AL `Option` type is **not used in this project**. Anywhere a developer would reach for `Option`, declare an `enum` object and use it instead. **Non-negotiable.**

This applies to every place an option-like value can appear:
- table fields (`field(N; Foo; <Type>)`)
- variable declarations (`Foo: <Type>`)
- procedure parameters and return types
- page/report/query/xmlport properties
- record values used in `case`, comparisons, `if`, `Validate`, etc.

## What to write — and not write

**Forbidden:**
```al
field(8; Status; Option)
{
    OptionMembers = Open,Released;
    OptionCaption = 'Open,Released';
}
```

**Required:**
```al
field(8; Status; Enum "Loan Document Status") { }
```

with the enum declared in its own object:
```al
enum 50105 "Loan Document Status"
{
    Extensible = true;
    value(0; Open) { Caption = 'Open'; }
    value(1; Released) { Caption = 'Released'; }
}
```

## Enum object conventions

- Each enum is its own AL object in its own file: `<Name>.Enum.al`.
- The enum lives in the folder that **owns the concept**:
  - if exactly one triplet uses it, the enum file sits inside that triplet's folder (it is a sub-object of that triplet — see `writing-al-code` skill);
  - if multiple triplets share it, the enum file sits in the nearest parent folder common to all consumers — unless that parent is the project source root (`app/src/`), in which case the enum lives in the folder of the **canonical owner** (typically the ledger or master record that defines the meaning, while other triplets just refer to it).
- Mark every enum `Extensible = true` unless there is a concrete reason to forbid extension; record the reason in a single-line comment if you set `Extensible = false`.
- Each `value(...)` carries an explicit numeric id and a `Caption`.
- Do not write `OptionCaption` anywhere — captions live on the enum values.

## When you encounter existing `Option`

Treat any pre-existing `Option` field, variable, or parameter as a defect to fix on sight when you touch the surrounding code. Replace it with the appropriate enum and update every reference (table fields, page fields, variable types, comparisons) accordingly. Do not "blend in" with legacy `Option` usage.
