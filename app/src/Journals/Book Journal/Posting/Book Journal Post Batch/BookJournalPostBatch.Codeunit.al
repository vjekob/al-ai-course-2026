namespace Vjeko.Demos.Library;

codeunit 50159 "Book Journal Post Batch" implements IBookJournalPostBatch
{
    var
        NothingToPostErr: Label 'Nothing to post.';

    procedure Post(var BookJournalLine: Record "Book Journal Line"; TemplateName: Code[10]; BatchName: Code[10])
    var
        BookJournalBatch: Record "Book Journal Batch";
        BookJournalTemplate: Record "Book Journal Template";
        BookLedgerEntry: Record "Book Ledger Entry";
        BookRegister: Record "Book Register";
    begin
        Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, TemplateName, BatchName);
    end;

    internal procedure Post(var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"; var BookLedgerEntry: Record "Book Ledger Entry"; var BookRegister: Record "Book Register"; TemplateName: Code[10]; BatchName: Code[10])
    var
        FirstEntryNo: Integer;
        LastEntryNo: Integer;
        PostedEntryNo: Integer;
    begin
        BookJournalBatch.Get(TemplateName, BatchName);
        BookJournalTemplate.Get(TemplateName);

        FilterBatchLines(BookJournalLine, TemplateName, BatchName);
        if not BookJournalLine.FindSet() then
            Error(NothingToPostErr);

        repeat
            PostLineService().Validate(BookJournalLine, BookLedgerEntry);
        until BookJournalLine.Next() = 0;

        FilterBatchLines(BookJournalLine, TemplateName, BatchName);
        BookJournalLine.FindSet();
        repeat
            PostedEntryNo := PostLineService().Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry);
            UpdateEntryRange(PostedEntryNo, FirstEntryNo, LastEntryNo);
        until BookJournalLine.Next() = 0;

        InsertRegister(BookRegister, BookJournalBatch, BookJournalTemplate, FirstEntryNo, LastEntryNo);
        DeleteBatchLines(BookJournalLine, TemplateName, BatchName);
    end;

    local procedure FilterBatchLines(var BookJournalLine: Record "Book Journal Line"; TemplateName: Code[10]; BatchName: Code[10])
    begin
        BookJournalLine.Reset();
        BookJournalLine.SetRange("Journal Template Name", TemplateName);
        BookJournalLine.SetRange("Journal Batch Name", BatchName);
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

    local procedure DeleteBatchLines(var BookJournalLine: Record "Book Journal Line"; TemplateName: Code[10]; BatchName: Code[10])
    begin
        FilterBatchLines(BookJournalLine, TemplateName, BatchName);
        BookJournalLine.DeleteAll(true);
    end;

    local procedure PostLineService(): Interface IBookJournalPostLine
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.BookJournalPostLine());
    end;
}
