namespace Vjeko.Demos.Library;

codeunit 50155 "Book Journal Batch Logic" implements IBookJournalBatch
{
    procedure EnsureDefault(var BookJournalBatch: Record "Book Journal Batch"; TemplateName: Code[10])
    begin
        if BookJournalBatch.Get(TemplateName, DefaultBatchName()) then
            exit;
        InsertDefault(BookJournalBatch, TemplateName);
    end;

    local procedure InsertDefault(var BookJournalBatch: Record "Book Journal Batch"; TemplateName: Code[10])
    begin
        BookJournalBatch.Init();
        BookJournalBatch."Journal Template Name" := TemplateName;
        BookJournalBatch.Name := DefaultBatchName();
        BookJournalBatch.Description := 'Default';
        BookJournalBatch.Insert();
    end;

    local procedure DefaultBatchName(): Code[10]
    begin
        exit('DEFAULT');
    end;
}
