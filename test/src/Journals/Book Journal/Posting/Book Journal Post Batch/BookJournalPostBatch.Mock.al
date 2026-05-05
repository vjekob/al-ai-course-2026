// Mock for interface IBookJournalPostBatch.
// If changes are required to this, use the `writing-mocks` skill.
namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99530 "Book Journal Post Batch Mock" implements IBookJournalPostBatch
{
    var
        _postInvocationCount: Integer;
        _postLastTemplateName: Code[10];
        _postLastBatchName: Code[10];

    procedure Post(var _bookJournalLine: Record "Book Journal Line"; _templateName: Code[10]; _batchName: Code[10])
    begin
        _postInvocationCount += 1;
        _postLastTemplateName := _templateName;
        _postLastBatchName := _batchName;
    end;

    procedure IsInvoked_Post(): Boolean
    begin
        exit(_postInvocationCount > 0);
    end;

    procedure CountInvoked_Post(): Integer
    begin
        exit(_postInvocationCount);
    end;

    procedure IsInvokedWith_Post(_templateName: Code[10]; _batchName: Code[10]): Boolean
    begin
        exit((_postInvocationCount > 0)
            and (_postLastTemplateName = _templateName)
            and (_postLastBatchName = _batchName));
    end;
}
