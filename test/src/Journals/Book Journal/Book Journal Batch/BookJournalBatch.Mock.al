// Mock for interface IBookJournalBatch.
// If changes are required to this, use the `writing-mocks` skill.
namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99520 "Book Journal Batch Mock" implements IBookJournalBatch
{
    var
        // Spy state
        _ensureDefaultInvocationCount: Integer;
        _ensureDefaultLastTemplateName: Code[10];

    // === IBookJournalBatch implementation ===

    procedure EnsureDefault(var _bookJournalBatch: Record "Book Journal Batch"; _templateName: Code[10])
    begin
        _ensureDefaultInvocationCount += 1;
        _ensureDefaultLastTemplateName := _templateName;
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

    procedure IsInvokedWith_EnsureDefault(_templateName: Code[10]): Boolean
    begin
        exit((_ensureDefaultInvocationCount > 0)
            and (_ensureDefaultLastTemplateName = _templateName));
    end;
}
