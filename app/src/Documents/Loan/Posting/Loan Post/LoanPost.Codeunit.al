namespace Vjeko.Demos.Library;

codeunit 50161 "Loan Post" implements ILoanPost
{
    var
        NothingToPostErr: Label 'Nothing to post.';

    procedure Post(var LoanHeader: Record "Loan Header")
    var
        LoanLine: Record "Loan Line";
        PostedLoanHeader: Record "Posted Loan Header";
        PostedLoanLine: Record "Posted Loan Line";
        BookJournalLine: Record "Book Journal Line";
        BookJournalBatch: Record "Book Journal Batch";
        BookJournalTemplate: Record "Book Journal Template";
        BookLedgerEntry: Record "Book Ledger Entry";
        BookRegister: Record "Book Register";
    begin
        Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, BookJournalPostLine());
    end;

    internal procedure Post(var LoanHeader: Record "Loan Header"; var LoanLine: Record "Loan Line"; var PostedLoanHeader: Record "Posted Loan Header"; var PostedLoanLine: Record "Posted Loan Line"; var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"; var BookLedgerEntry: Record "Book Ledger Entry"; var BookRegister: Record "Book Register"; PostLineService: Interface IBookJournalPostLine)
    var
        FirstEntryNo: Integer;
        LastEntryNo: Integer;
        PostedEntryNo: Integer;
    begin
        ValidateLoanHeader(LoanHeader);

        FilterLoanLines(LoanLine, LoanHeader."No.");
        if not LoanLine.FindSet() then
            Error(NothingToPostErr);

        InsertPostedLoanHeader(LoanHeader, PostedLoanHeader);

        repeat
            PostedEntryNo := InsertPostedLoanLine(LoanHeader, LoanLine, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, PostLineService);
            UpdateEntryRange(PostedEntryNo, FirstEntryNo, LastEntryNo);
        until LoanLine.Next() = 0;

        InsertRegister(BookRegister, BookJournalBatch, BookJournalTemplate, FirstEntryNo, LastEntryNo);

        DeleteSourceDocument(LoanHeader, LoanLine);
    end;

    local procedure ValidateLoanHeader(var LoanHeader: Record "Loan Header")
    begin
        LoanHeader.TestField("No.");
        LoanHeader.TestField("Member No.");
        LoanHeader.TestField("Posting Date");
        LoanHeader.TestField("Document Date");
    end;

    local procedure FilterLoanLines(var LoanLine: Record "Loan Line"; LoanNo: Code[20])
    begin
        LoanLine.Reset();
        LoanLine.SetRange("Document No.", LoanNo);
    end;

    local procedure InsertPostedLoanHeader(var LoanHeader: Record "Loan Header"; var PostedLoanHeader: Record "Posted Loan Header")
    begin
        PostedLoanHeader.Init();
        PostedLoanHeader."No." := LoanHeader."No.";
        PostedLoanHeader."Member No." := LoanHeader."Member No.";
        PostedLoanHeader."Member Name" := LoanHeader."Member Name";
        PostedLoanHeader."Loan Date" := LoanHeader."Loan Date";
        PostedLoanHeader."Posting Date" := LoanHeader."Posting Date";
        PostedLoanHeader."Document Date" := LoanHeader."Document Date";
        PostedLoanHeader."Due Date" := LoanHeader."Due Date";
        PostedLoanHeader."External Document No." := LoanHeader."External Document No.";
        PostedLoanHeader."Reason Code" := LoanHeader."Reason Code";
        PostedLoanHeader."Posting Description" := LoanHeader."Posting Description";
        PostedLoanHeader."Source Code" := '';
        PostedLoanHeader."User ID" := CopyStr(UserId(), 1, MaxStrLen(PostedLoanHeader."User ID"));
        PostedLoanHeader."No. Printed" := 0;
        PostedLoanHeader.Insert();
    end;

    local procedure InsertPostedLoanLine(var LoanHeader: Record "Loan Header"; var LoanLine: Record "Loan Line"; var PostedLoanLine: Record "Posted Loan Line"; var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"; var BookLedgerEntry: Record "Book Ledger Entry"; PostLineService: Interface IBookJournalPostLine): Integer
    var
        PostedEntryNo: Integer;
    begin
        PostedEntryNo := PostLoanLine(LoanHeader, LoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, PostLineService);

        PostedLoanLine.Init();
        PostedLoanLine."Document No." := LoanLine."Document No.";
        PostedLoanLine."Line No." := LoanLine."Line No.";
        PostedLoanLine.Type := LoanLine.Type;
        PostedLoanLine."Book No." := LoanLine."Book No.";
        PostedLoanLine.Description := LoanLine.Description;
        PostedLoanLine.Quantity := LoanLine.Quantity;
        PostedLoanLine."Due Date" := LoanLine."Due Date";
        PostedLoanLine."Applies-to Entry" := LoanLine."Applies-to Entry";
        PostedLoanLine."Book Ledger Entry No." := PostedEntryNo;
        PostedLoanLine.Insert();

        exit(PostedEntryNo);
    end;

    local procedure UpdateEntryRange(EntryNo: Integer; var FirstEntryNo: Integer; var LastEntryNo: Integer)
    begin
        if FirstEntryNo = 0 then
            FirstEntryNo := EntryNo;
        LastEntryNo := EntryNo;
    end;

    local procedure InsertRegister(var BookRegister: Record "Book Register"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"; FromEntryNo: Integer; ToEntryNo: Integer)
    begin
        BookRegister.Init();
        BookRegister."From Entry No." := FromEntryNo;
        BookRegister."To Entry No." := ToEntryNo;
        BookRegister."Creation Date" := CurrentDateTime();
        BookRegister."Source Code" := BookJournalTemplate."Source Code";
        BookRegister."Reason Code" := ResolveRegisterReasonCode(BookJournalBatch, BookJournalTemplate);
        BookRegister."Journal Batch Name" := BookJournalBatch.Name;
        BookRegister."User ID" := CopyStr(UserId(), 1, MaxStrLen(BookRegister."User ID"));
        BookRegister.Insert();
    end;

    local procedure ResolveRegisterReasonCode(var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"): Code[10]
    begin
        if BookJournalBatch."Reason Code" <> '' then
            exit(BookJournalBatch."Reason Code");
        exit(BookJournalTemplate."Reason Code");
    end;

    local procedure PostLoanLine(var LoanHeader: Record "Loan Header"; var LoanLine: Record "Loan Line"; var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"; var BookLedgerEntry: Record "Book Ledger Entry"; PostLineService: Interface IBookJournalPostLine): Integer
    begin
        BookJournalLine.Init();
        BookJournalLine."Posting Date" := LoanHeader."Posting Date";
        BookJournalLine."Document Date" := LoanHeader."Document Date";
        BookJournalLine."Document No." := LoanHeader."No.";
        BookJournalLine."Entry Type" := MapEntryType(LoanLine.Type);
        BookJournalLine."Book No." := LoanLine."Book No.";
        BookJournalLine.Description := LoanLine.Description;
        BookJournalLine.Quantity := LoanLine.Quantity;
        BookJournalLine."Member No." := LoanHeader."Member No.";
        BookJournalLine."Due Date" := LoanLine."Due Date";
        BookJournalLine."Applies-to Entry" := LoanLine."Applies-to Entry";
        BookJournalLine."Reason Code" := LoanHeader."Reason Code";

        BookJournalTemplate.Init();
        BookJournalTemplate."Source Code" := '';
        BookJournalTemplate."Reason Code" := LoanHeader."Reason Code";

        BookJournalBatch.Init();
        BookJournalBatch."Reason Code" := LoanHeader."Reason Code";

        exit(PostLineService.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry));
    end;

    local procedure MapEntryType(LoanLineType: Enum "Loan Line Type"): Enum "Book Entry Type"
    begin
        case LoanLineType of
            Enum::"Loan Line Type"::Loan:
                exit(Enum::"Book Entry Type"::Loan);
            Enum::"Loan Line Type"::Return:
                exit(Enum::"Book Entry Type"::Return);
        end;
    end;

    local procedure DeleteSourceDocument(var LoanHeader: Record "Loan Header"; var LoanLine: Record "Loan Line")
    begin
        FilterLoanLines(LoanLine, LoanHeader."No.");
        LoanLine.DeleteAll(true);
        LoanHeader.Delete(true);
    end;

    local procedure BookJournalPostLine(): Interface IBookJournalPostLine
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.BookJournalPostLine());
    end;
}
