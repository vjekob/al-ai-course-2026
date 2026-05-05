---
description: Extract an interface from an existing codeunit and wire it through the Factory, normalising it into a doublet (or a triplet, if it is code-behind). Refuses if the codeunit already has an interface or has no logic worth a seam.
argument-hint: <codeunit name>
---

# /extract-interface

Extract an interface from the codeunit named in `$ARGUMENTS` and wire it through the project's `Factory` so callers reach it through `Interface I<Name>`. The end state is a **doublet** (interface + codeunit) for a standalone codeunit, or a **triplet** (source object + interface + `<Name> Logic` codeunit) for code-behind. Load and apply `writing-al-code`; do not restate its rules here.

## Stage 1 — Parse and validate the input. Refuse if unclear.

Read `$ARGUMENTS`. Extract a single codeunit reference. Refuse and stop — do **not** modify anything — when any of these hold:

- The arguments are empty, or do not name a codeunit.
- The name does not resolve uniquely to one codeunit under `app/src/` (Glob `**/*.al`, Grep `^codeunit \d+ ` for the name; if zero or multiple, ask the user to disambiguate).
- The codeunit **already implements an interface** (Grep `implements ` in the file) — its seam already exists. Tell the user; do not duplicate.
- The codeunit lives under `app/src/Wrappers/` — wrappers are governed by `writing-wrappers` and have their own naming (`.Wrapper.Codeunit.al`). Hand off; do not extract here.
- The codeunit **is** the `Factory` codeunit, or any test mock under `test/src/` — these are infrastructure that must not get an extracted interface.
- The codeunit has no real logic per `writing-unit-tests` rule 2 (no branch, loop, validation, mutation, or decision; only forwarding shims). There is no seam worth extracting.
- The codeunit holds non-Factory `var` state (per `writing-al-code` rule 10, functional codeunits are stateless). State must be removed first; surface this and stop.

Never guess the codeunit.

## Stage 2 — Classify the outcome: triplet or doublet.

A codeunit reached only by Factory callers becomes a **doublet** (interface + codeunit, no `Logic` infix). A codeunit that is code-behind for a source object becomes a **triplet** (source + interface + `<Name> Logic` codeunit). Decide before writing:

1. Search `app/src/` for any source object (table / page / report / query / xmlport) whose triggers, actions, or field events forward to the target codeunit.
2. **No source object forwards to it** → doublet. Names: interface `I<Name>`, files `I<Name>.Interface.al` and `<Name>.Codeunit.al`. The codeunit name does **not** change.
3. **Exactly one source object forwards to it** → triplet. Names: interface `I<Name>`, files `I<Name>.Interface.al` and `<Name>.Logic.Codeunit.al`. The codeunit is renamed `<Name> Logic` and its file renamed to the `.Logic.Codeunit.al` form. The source object must be moved/kept in the same triplet folder per `writing-al-code` rule 4. If it is not, surface the structural mismatch — do not silently restructure.
4. **More than one source object forwards to it** → refuse. A Logic codeunit serves exactly one source object (`writing-al-code` rule 4). Tell the user which sources the codeunit currently serves and ask them to split the codeunit before extracting.

The interface and codeunit must live in the **same folder** (per `writing-al-code` rule 3 for doublets; per the triplet folder layout for code-behind). Both files declare the codeunit's existing namespace (`namespace Vjeko.Demos.Library;` for everything in this project today).

Report the chosen outcome (doublet or triplet), the resolved interface and codeunit names, and the file paths before writing.

## Stage 3 — Author the interface and add `implements` to the codeunit.

### Interface file shape

Match the existing project style — there are several existing interfaces (`IAuthor.Interface.al`, `IBook.Interface.al`, `IPageRunner.Interface.al`, `IBookJournal.Interface.al`, …) that establish the canonical shape. Specifically:

- `interface I<Name>` — **no quotes** unless the name contains spaces (the project uses unquoted names where possible: `interface IAuthor`, `interface IPageRunner`).
- `Access = Internal;` as the first line of the body. The interface is project-internal.
- Procedure declarations only — signatures verbatim from every **public** procedure on the codeunit. Keep parameter names, types, `var` modifiers, and order exactly as on the codeunit. Local procedures stay out.
- **No XML doc comments.** This project uses none anywhere in `app/src/`. Default-no-comments per `CLAUDE.md` — only add a comment when the *why* is non-obvious (see `IPageRunner.Interface.al` for an example of when a design-rationale comment earns its keep).

### Codeunit changes

- Append `implements I<Name>` to the codeunit declaration. Do not add `Access = Internal;` to the codeunit — existing implementations in this project (`Author Logic`, `Book Logic`, `PageRunner`, …) do not declare it.
- For the **triplet** outcome only: rename the codeunit to `<Name> Logic` and the file to `<Name>.Logic.Codeunit.al`, both files in the entity's folder.
- A codeunit `implements` exactly one interface (`writing-al-code` rule 4). Do not introduce comma-separated multi-implements.

## Stage 4 — Wire the Factory.

Open `app/src/Factory/Factory.Codeunit.al` and add an entry for the new interface. Match the existing block style — there is no `#region`, the var-block is one declaration block at the top, and each entry contributes three things: a getter and an `Implement` overload. For example, an `Author` entry:

```al
var
    AuthorImplementation: Interface IAuthor;
    AuthorImplementationDefined: Boolean;
    // …other declarations…

internal procedure Author(): Interface IAuthor
var
    DefaultImplementation: Codeunit "Author Logic";
begin
    if not AuthorImplementationDefined then
        Implement(DefaultImplementation);
    exit(AuthorImplementation);
end;

internal procedure Implement(Implementation: Interface IAuthor)
begin
    AuthorImplementation := Implementation;
    AuthorImplementationDefined := true;
end;
```

Concretely for the new entry:

- Add `<Name>Implementation: Interface I<Name>;` and `<Name>ImplementationDefined: Boolean;` to the existing `var` block (do not start a new `var` block — append to the existing one).
- Add `internal procedure <Name>(): Interface I<Name>` whose local var is named **`DefaultImplementation`** (the project uses this exact name everywhere, never `Default<Name>Implementation`) and whose type is the concrete codeunit chosen in Stage 2 (`Codeunit "<Name> Logic"` for a triplet; `Codeunit <Name>` or `Codeunit "<Name>"` for a doublet, depending on whether the name has spaces).
- Add the `internal procedure Implement(Implementation: Interface I<Name>)` overload that assigns the var and sets the defined-flag.
- Place the new block alongside related entries. Strict alphabetical order is **not** the convention in this Factory (see the existing layout — `LibraryActivities` sits below `PageRunner`, etc.); group it where it belongs by feature/entity.

Do not introduce `#region` markers — the project's existing Factory uses none.

## Stage 5 — Update consumers.

Find every place that currently constructs the codeunit directly (`Codeunit "<Name>"` as a `var` or as a `Codeunit::` reference outside the Factory). Update each consumer per `writing-al-code` rules 2 (table consumers), 3 (non-table codeunit consumers reaching another doublet/triplet), and the table-codebehind-access rule (`.claude/rules/table-codebehind-access.md`). Both patterns already exist in the project; pick the one that matches the consumer's shape and follow the existing examples. Do not invent a third pattern.

If the codeunit was code-behind (triplet outcome), the **source object** is now the only thing that can name `Codeunit "<Name> Logic"` — and only inside the Factory. The source's triggers must forward through its `local procedure Logic(): Interface I<Name>` per the codebehind-access rule. Move any non-table consumers to the table's public interface or to the Factory getter, never to the Logic codeunit type.

## Stage 6 — Mandatory verification.

Per `CLAUDE.md`, after AL changes run the verification agents as **sub-agents in parallel** in a single message:

- `verify-coverage` for every (SUT codeunit, test codeunit) pair affected. Extracting an interface usually does not change behaviour, but if any test codeunit was retargeted to the new interface name or any test was added, verify the pair.
- `verify-mock` for any `<Name>.Mock.al` you introduced (rare for `/extract-interface` itself — but if you authored a mock to keep tests compiling, run it).
- `verify-wrapper` does not apply unless the codeunit is genuinely wrapping external code, in which case `/extract-interface` is the wrong command (Stage 1 should have refused).

Build with `mcp__al__al_build` / `mcp__al__al_compile` and run the suite with `mcp__al__al_run_tests`. The change is not done until the build is clean, the suite is green, and every spawned agent reports `Verdict: covered` or `Verdict: conformant`.

## Output

Report concisely:
- The resolved codeunit, the chosen outcome (doublet / triplet), the resolved interface name and the two file paths.
- The number of public procedures lifted into the interface.
- The number of consumers updated, listed by file.
- The Factory entry added.
- Build and test status, plus the verify-* verdicts.
- If you stopped early (Stage 1 refusal, multi-source ambiguity in Stage 2), say which stage and why.
