// Mock for interface IPageRunner.
// If changes are required to this, use the `writing-mocks` skill.
namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99540 "PageRunner Mock" implements IPageRunner
{
    var
        _runJournalBatchPageReturn: Action;
        _runJournalBatchPageInvocationCount: Integer;

    procedure RunJournalBatchPage(var _record: Record "Book Journal Batch"): Action
    begin
        _runJournalBatchPageInvocationCount += 1;
        exit(_runJournalBatchPageReturn);
    end;

    procedure Expect_RunJournalBatchPage(_returnValue: Action)
    begin
        _runJournalBatchPageReturn := _returnValue;
    end;

    procedure IsInvoked_RunJournalBatchPage(): Boolean
    begin
        exit(_runJournalBatchPageInvocationCount > 0);
    end;

    procedure CountInvoked_RunJournalBatchPage(): Integer
    begin
        exit(_runJournalBatchPageInvocationCount);
    end;
}