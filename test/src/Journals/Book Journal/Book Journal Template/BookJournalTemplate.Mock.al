// Mock for interface IBookJournalTemplate.
// If changes are required to this, use the `writing-mocks` skill.
namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99510 "Book Journal Template Mock" implements IBookJournalTemplate
{
    var
        // Spy state
        _ensureDefaultInvocationCount: Integer;

    // === IBookJournalTemplate implementation ===

    procedure EnsureDefault(var _bookJournalTemplate: Record "Book Journal Template")
    begin
        _ensureDefaultInvocationCount += 1;
    end;

    // === Spy ===

    procedure IsInvoked_EnsureDefault(): Boolean
    begin
        exit(_ensureDefaultInvocationCount > 0);
    end;

    procedure CountInvoked_EnsureDefault(): Integer
    begin
        exit(_ensureDefaultInvocationCount);
    end;
}
