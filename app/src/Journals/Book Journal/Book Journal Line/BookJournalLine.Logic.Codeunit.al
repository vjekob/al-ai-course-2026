namespace Vjeko.Demos.Library;

codeunit 50157 "Book Journal Line Logic" implements IBookJournalLine
{
    procedure OnInsert(var BookJournalLine: Record "Book Journal Line")
    var
        BookJournalBatch: Record "Book Journal Batch";
        LastBookJournalLine: Record "Book Journal Line";
    begin
        AssignNoFromSeries(BookJournalLine, BookJournalBatch, LastBookJournalLine);
    end;

    procedure OnValidateDocumentNo(var BookJournalLine: Record "Book Journal Line"; var xBookJournalLine: Record "Book Journal Line")
    var
        BookJournalBatch: Record "Book Journal Batch";
    begin
        OnValidateDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch);
    end;

    procedure AssistEditDocumentNo(var BookJournalLine: Record "Book Journal Line"; var xBookJournalLine: Record "Book Journal Line"): Boolean
    var
        BookJournalBatch: Record "Book Journal Batch";
    begin
        exit(AssistEditDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch));
    end;

    internal procedure AssignNoFromSeries(var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var LastBookJournalLine: Record "Book Journal Line")
    begin
        if BookJournalLine."Document No." <> '' then
            exit;
        if TryInheritFromLastLine(BookJournalLine, LastBookJournalLine) then
            exit;
        BookJournalBatch.Get(BookJournalLine."Journal Template Name", BookJournalLine."Journal Batch Name");
        BookJournalBatch.TestField("No. Series");
        BookJournalLine."No. Series" := BookJournalBatch."No. Series";
        BookJournalLine."Document No." := NoSeries().GetNextNo(BookJournalBatch."No. Series");
    end;

    local procedure TryInheritFromLastLine(var BookJournalLine: Record "Book Journal Line"; var LastBookJournalLine: Record "Book Journal Line"): Boolean
    begin
        LastBookJournalLine.SetRange("Journal Template Name", BookJournalLine."Journal Template Name");
        LastBookJournalLine.SetRange("Journal Batch Name", BookJournalLine."Journal Batch Name");
        if not LastBookJournalLine.FindLast() then
            exit(false);
        if LastBookJournalLine."Document No." = '' then
            exit(false);
        BookJournalLine."Document No." := LastBookJournalLine."Document No.";
        BookJournalLine."No. Series" := LastBookJournalLine."No. Series";
        exit(true);
    end;

    internal procedure OnValidateDocumentNo(var BookJournalLine: Record "Book Journal Line"; var xBookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch")
    begin
        if BookJournalLine."Document No." = xBookJournalLine."Document No." then
            exit;
        BookJournalBatch.Get(BookJournalLine."Journal Template Name", BookJournalLine."Journal Batch Name");
        BookJournalBatch.TestField("No. Series");
        NoSeries().TestManual(BookJournalBatch."No. Series", BookJournalLine."Document No.");
        BookJournalLine."No. Series" := '';
    end;

    internal procedure AssistEditDocumentNo(var BookJournalLine: Record "Book Journal Line"; var xBookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"): Boolean
    var
        NewSeriesCode: Code[20];
    begin
        BookJournalBatch.Get(BookJournalLine."Journal Template Name", BookJournalLine."Journal Batch Name");
        BookJournalBatch.TestField("No. Series");
        if not NoSeries().LookupRelatedNoSeries(BookJournalBatch."No. Series", xBookJournalLine."No. Series", NewSeriesCode) then
            exit(false);
        NoSeries().TestManual(BookJournalBatch."No. Series");
        BookJournalLine."No. Series" := NewSeriesCode;
        BookJournalLine."Document No." := NoSeries().GetNextNo(NewSeriesCode);
        exit(true);
    end;

    local procedure NoSeries(): Interface INoSeries
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.NoSeries());
    end;
}
