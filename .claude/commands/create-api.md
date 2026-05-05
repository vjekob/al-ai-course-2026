---
description: Create an idiomatic BC API page over a table, exposing full CRUD with the project's library-publisher metadata.
argument-hint: <table name>
---

# /create-api

Create an idiomatic BC API page over the table named in `$ARGUMENTS`. The page must expose **full CRUD** (GET / POST / PATCH / DELETE) and follow the project's structural rules — load and apply `writing-al-code`; do not restate its rules here.

## Stage 1 — Parse and validate the input. Refuse if unclear.

Read `$ARGUMENTS`. Extract a single table reference. Refuse and stop — do **not** scaffold anything — when any of these hold:

- The arguments are empty, or do not name a table.
- The name does not resolve uniquely to one table under `app/src/` (a Glob over `**/*.Table.al` and a Grep for `^table \d+ ` should return exactly one hit; if zero or multiple, ask the user to disambiguate).
- The named table is a virtual / `TableType = Temporary` / system / setup-cue table whose CRUD over an external API is meaningless. If unsure, ask before generating.

Never guess the table.

## Stage 2 — Resolve placement and ID.

All API pages in this project live under **`app/src/api/`**, regardless of where the source table itself sits in the tree. The API surface is its own concern — grouping all API pages in one place keeps the contract surface visible at a glance, separate from each entity's internal layout.

Each API page still gets its own subfolder per `writing-al-code` rule 4 (one source object = one folder named after it). Concretely:

1. Target folder: `app/src/api/<Entity> API/`. **Example**: for table `Author`, the new folder is `app/src/api/Author API/`. The folder is created if it does not already exist; it is **not** placed next to the table's triplet.
2. File inside: `<Entity>API.Page.al` (no spaces in the file name; use the table name with spaces stripped, suffixed with `API`). The page object's name is `"<Table Caption> API"` with normal spacing.
3. Pick an **unused page id** inside the project's id range from `app/app.json` (currently `50100..50999`). Grep `app/src/` for `^page \d+ ` to enumerate used ids; choose the lowest free id. Do not reuse and do not pick outside the range.

Report the resolved folder, file path, and chosen id before writing the file.

## Stage 3 — Author the API page.

The page must be **purely declarative redirection** (per `writing-al-code` rule 1). All field bindings go straight to `Rec.<FieldName>`; CRUD semantics ride on the table's existing `OnInsert` / `OnDelete` / `OnValidate` triggers, which already forward to Logic. **Do not** add page-level triggers, actions, or business code. If the user later needs custom API behaviour, that is a separate change that introduces a triplet for the page per `writing-al-code` rule 2; this command does not do it.

### Page-level metadata (every API page in this project uses the same values)

- `PageType = API;`
- `APIPublisher = 'vjeko';`
- `APIGroup = 'library';`
- `APIVersion = 'v1.0';`
- `EntityName = '<entityName>';` — singular, lowerCamelCase from the table's caption (e.g. `Author` → `'author'`, `"Book Journal Line"` → `'bookJournalLine'`, `"Posted Loan Header"` → `'postedLoanHeader'`).
- `EntitySetName = '<entitySetName>';` — plural, lowerCamelCase (e.g. `'authors'`, `'bookJournalLines'`, `'postedLoanHeaders'`). Use English plural rules; for irregulars (`person` → `people`, `entry` → `entries`) prefer the natural plural the BC base app would use. If the natural plural is ambiguous, prefer the simple `+s` form and surface the choice in the report so the user can rename.
- `Caption = '<entitySetName>', Locked = true;` — Locked because the API caption is a stable URL segment, not a translatable label.
- `SourceTable = <Table>;`
- `DelayedInsert = true;` — required for POST to populate all fields before the table's `OnInsert` fires.
- `ODataKeyFields = SystemId;` — expose the stable system id as the OData key so consumers don't depend on the natural primary key changing.
- `Editable = true;`
- `Extensible = false;` — API contracts in this project are non-extensible by default; flip later if a deliberate extensibility decision is made.

Do not add `ApplicationArea` or `UsageCategory` to API pages — those are UI properties; API pages don't surface in the UI.

### Layout — single repeater, fields only

```al
layout
{
    area(content)
    {
        repeater(General)
        {
            field(<jsonFieldName>; Rec.<TableFieldName>) { Caption = '<jsonFieldName>', Locked = true; }
            ...
        }
    }
}
```

Every field on the API page follows this shape:
- The **AL field name** in the page is the same lowerCamelCase token that appears in the JSON. E.g. `field(no; Rec."No.")`, `field(authorNo; Rec."Author No.")`, `field(birthYear; Rec."Birth Year")`.
- `Caption = '<jsonFieldName>', Locked = true;` — Locked because the JSON property name is a stable contract, not a translatable label.
- No `ApplicationArea` on API-page fields.

### Which fields to include — and how

Map every persisted, end-user-meaningful field on the source table. For each field, decide whether it is **writable** or **read-only** based on the table:

- A `FlowField` or computed field → `Editable = false;` on the page field. The API surfaces it as a read-only attribute.
- A field declared `Editable = false` on the table (typical for `No. Series`, populated by Logic on insert) → mirror with `Editable = false;` on the page field. Consumers see it; they cannot set it. **Do not omit `No. Series`-style fields silently** — they are part of the row and the consumer may want to read them.
- All other fields are writable; no extra property needed.

Skip only fields that are genuinely not part of the external contract — internal flags whose meaning is purely a Logic implementation detail. When in doubt, include and mark read-only; surface the decision in the report.

### Mandatory standard fields

Every API page in this project includes these two fields, in this position, with these names — they are the BC API conventions consumers expect:

- **First** field in the repeater:
  ```al
  field(systemId; Rec.SystemId)
  {
      Caption = 'systemId', Locked = true;
      Editable = false;
  }
  ```
- **Last** field in the repeater:
  ```al
  field(lastModifiedDateTime; Rec.SystemModifiedAt)
  {
      Caption = 'lastModifiedDateTime', Locked = true;
      Editable = false;
  }
  ```

Between them, list the table's own fields in the order they appear on the table.

### File header

The file begins with the same `namespace` declaration the table uses (`namespace Vjeko.Demos.Library;` for everything currently in this project). Add `using` statements only if a referenced type is in another namespace; for the typical case (table and page in `Vjeko.Demos.Library`), no `using` is needed.

## Stage 4 — Build.

Compile the project with `mcp__al__al_build` (or `mcp__al__al_compile`). The build must succeed with no errors and no warnings introduced by the new file. Address any diagnostics the AL compiler returns before reporting completion.

API pages do **not** need test coverage from this command — there is no logic on the page to test (per Stage 3, the page is pure redirection, and the table's logic is already covered by its existing tests). If the user later adds custom logic to the API page, that change goes through `/test` and the project's TDD workflow.

## Output

Report concisely:
- Resolved table, target folder and file path, chosen page id.
- Resolved API metadata (`APIPublisher`, `APIGroup`, `APIVersion`, `EntityName`, `EntitySetName`).
- Field count surfaced, which fields are read-only and why, which fields (if any) you skipped and why.
- Build status.
- The resulting OData URL shape so the user can hit it directly:
  `…/api/vjeko/library/v1.0/companies({id})/<entitySetName>`.
