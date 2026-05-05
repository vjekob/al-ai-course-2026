namespace Vjeko.Demos.Library;

codeunit 50158 "Book Journal Post Line" implements IBookJournalPostLine
{
    var
        ReturnMustReferenceOpenLoanErr: Label 'Applies-to Entry must reference an open Loan entry.';
        ReturnMustReferenceSameBookAndMemberErr: Label 'Applies-to Entry must reference an open Loan entry for the same Book and Member.';

    procedure Validate(var BookJournalLine: Record "Book Journal Line"; var BookLedgerEntry: Record "Book Ledger Entry")
    begin
        BookJournalLine.TestField("Posting Date");
        BookJournalLine.TestField("Document No.");
        BookJournalLine.TestField("Book No.");
        BookJournalLine.TestField(Quantity);
        case BookJournalLine."Entry Type" of
            Enum::"Book Entry Type"::Loan:
                begin
                    BookJournalLine.TestField("Member No.");
                    BookJournalLine.TestField("Due Date");
                end;
            Enum::"Book Entry Type"::Return:
                begin
                    BookJournalLine.TestField("Member No.");
                    BookJournalLine.TestField("Applies-to Entry");
                    ValidateAppliedLoan(BookJournalLine, BookLedgerEntry);
                end;
        end;
    end;

    procedure Post(var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"; var BookLedgerEntry: Record "Book Ledger Entry"): Integer
    var
        PostedEntryNo: Integer;
    begin
        Validate(BookJournalLine, BookLedgerEntry);

        BookLedgerEntry.Init();
        BookLedgerEntry."Entry No." := NextEntryNo(BookLedgerEntry);
        BookLedgerEntry."Posting Date" := BookJournalLine."Posting Date";
        BookLedgerEntry."Document Date" := BookJournalLine."Document Date";
        BookLedgerEntry."Document No." := BookJournalLine."Document No.";
        BookLedgerEntry."Entry Type" := BookJournalLine."Entry Type";
        BookLedgerEntry."Book No." := BookJournalLine."Book No.";
        BookLedgerEntry.Description := BookJournalLine.Description;
        BookLedgerEntry.Quantity := BookJournalLine.Quantity;
        BookLedgerEntry."Member No." := BookJournalLine."Member No.";
        BookLedgerEntry."Due Date" := BookJournalLine."Due Date";
        BookLedgerEntry.Open := BookJournalLine."Entry Type" = Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Closed by Entry No." := 0;
        BookLedgerEntry."Source Code" := ResolveSourceCode(BookJournalLine, BookJournalTemplate);
        BookLedgerEntry."Reason Code" := ResolveReasonCode(BookJournalLine, BookJournalBatch, BookJournalTemplate);
        BookLedgerEntry."User ID" := CopyStr(UserId(), 1, MaxStrLen(BookLedgerEntry."User ID"));
        BookLedgerEntry.Insert();
        PostedEntryNo := BookLedgerEntry."Entry No.";

        if BookJournalLine."Entry Type" = Enum::"Book Entry Type"::Return then
            CloseAppliedLoan(BookJournalLine, BookLedgerEntry, PostedEntryNo);

        exit(PostedEntryNo);
    end;

    local procedure ValidateAppliedLoan(var BookJournalLine: Record "Book Journal Line"; var BookLedgerEntry: Record "Book Ledger Entry")
    begin
        if not BookLedgerEntry.Get(BookJournalLine."Applies-to Entry") then
            Error(ReturnMustReferenceOpenLoanErr);
        if (BookLedgerEntry."Entry Type" <> Enum::"Book Entry Type"::Loan) or (not BookLedgerEntry.Open) then
            Error(ReturnMustReferenceOpenLoanErr);
        if (BookLedgerEntry."Book No." <> BookJournalLine."Book No.") or (BookLedgerEntry."Member No." <> BookJournalLine."Member No.") then
            Error(ReturnMustReferenceSameBookAndMemberErr);
    end;

    local procedure CloseAppliedLoan(var BookJournalLine: Record "Book Journal Line"; var BookLedgerEntry: Record "Book Ledger Entry"; PostedEntryNo: Integer)
    begin
        BookLedgerEntry.Reset();
        BookLedgerEntry.Get(BookJournalLine."Applies-to Entry");
        BookLedgerEntry.Open := false;
        BookLedgerEntry."Closed by Entry No." := PostedEntryNo;
        BookLedgerEntry.Modify();
    end;

    local procedure ResolveSourceCode(var BookJournalLine: Record "Book Journal Line"; var BookJournalTemplate: Record "Book Journal Template"): Code[10]
    begin
        if BookJournalLine."Source Code" <> '' then
            exit(BookJournalLine."Source Code");
        exit(BookJournalTemplate."Source Code");
    end;

    local procedure ResolveReasonCode(var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"): Code[10]
    begin
        if BookJournalLine."Reason Code" <> '' then
            exit(BookJournalLine."Reason Code");
        if BookJournalBatch."Reason Code" <> '' then
            exit(BookJournalBatch."Reason Code");
        exit(BookJournalTemplate."Reason Code");
    end;

    local procedure NextEntryNo(var BookLedgerEntry: Record "Book Ledger Entry"): Integer
    begin
        BookLedgerEntry.Reset();
        if not BookLedgerEntry.FindLast() then
            exit(1);
        exit(BookLedgerEntry."Entry No." + 1);
    end;
}
