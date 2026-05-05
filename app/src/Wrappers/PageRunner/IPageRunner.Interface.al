namespace Vjeko.Demos.Library;

// IPageRunner wraps modal page invocations that must be testable.
//
// Design rationale:
//   BC's Page.RunModal() takes a Variant, which cannot be mocked through a
//   typed interface. Instead of using a generic Variant-based wrapper (which
//   would violate the substitution seam and require unsafe casts in tests),
//   every method here is CONCRETE: it names the exact entity being looked up
//   and accepts a typed record parameter.  When a new lookup page is needed,
//   add a new method — do NOT generalise back to Variant.

interface IPageRunner
{
    Access = Internal;

    procedure RunJournalBatchPage(var Record: Record "Book Journal Batch"): Action;
}