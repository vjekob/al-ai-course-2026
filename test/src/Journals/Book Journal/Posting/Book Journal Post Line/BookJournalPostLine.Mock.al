// Mock for interface IBookJournalPostLine.
// If changes are required to this, use the `writing-mocks` skill.
namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99550 "Book Journal Post Line Mock" implements IBookJournalPostLine
{
    var
        _postInvocationCount: Integer;
        _validateInvocationCount: Integer;

        _postReturn: Integer;

    procedure Validate(var _bookJournalLine: Record "Book Journal Line"; var _bookLedgerEntry: Record "Book Ledger Entry")
    begin
        _validateInvocationCount += 1;
    end;

    procedure Post(var _bookJournalLine: Record "Book Journal Line"; var _bookJournalBatch: Record "Book Journal Batch"; var _bookJournalTemplate: Record "Book Journal Template"; var _bookLedgerEntry: Record "Book Ledger Entry"): Integer
    begin
        _postInvocationCount += 1;
        exit(_postReturn);
    end;

    procedure Expect_Post(_returnValue: Integer)
    begin
        _postReturn := _returnValue;
    end;

    procedure IsInvoked_Validate(): Boolean
    begin
        exit(_validateInvocationCount > 0);
    end;

    procedure CountInvoked_Validate(): Integer
    begin
        exit(_validateInvocationCount);
    end;

    procedure IsInvoked_Post(): Boolean
    begin
        exit(_postInvocationCount > 0);
    end;

    procedure CountInvoked_Post(): Integer
    begin
        exit(_postInvocationCount);
    end;
}