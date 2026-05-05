namespace Vjeko.Demos.Library;

codeunit 50156 "Book Journal Logic" implements IBookJournal
{
    procedure OpenJournal(var BookJournalLine: Record "Book Journal Line"; var CurrentTemplateName: Code[10]; var CurrentBatchName: Code[10])
    var
        BookJournalTemplate: Record "Book Journal Template";
        BookJournalBatch: Record "Book Journal Batch";
    begin
        OpenJournal(BookJournalLine, BookJournalTemplate, BookJournalBatch, CurrentTemplateName, CurrentBatchName);
    end;

    procedure LookupBatch(var BookJournalLine: Record "Book Journal Line"; var CurrentTemplateName: Code[10]; var CurrentBatchName: Code[10])
    var
        BookJournalBatch: Record "Book Journal Batch";
    begin
        PrepareBatchPicker(BookJournalBatch, CurrentTemplateName, CurrentBatchName);
        if PageRunner().RunJournalBatchPage(BookJournalBatch) <> Action::LookupOK then
            exit;
        ApplyPickedBatch(BookJournalLine, BookJournalBatch, CurrentTemplateName, CurrentBatchName);
    end;

    procedure ValidateBatch(var BookJournalLine: Record "Book Journal Line"; CurrentTemplateName: Code[10]; CurrentBatchName: Code[10])
    var
        BookJournalBatch: Record "Book Journal Batch";
    begin
        ValidateBatch(BookJournalLine, BookJournalBatch, CurrentTemplateName, CurrentBatchName);
    end;

    procedure PostBatch(var BookJournalLine: Record "Book Journal Line"; CurrentTemplateName: Code[10]; CurrentBatchName: Code[10])
    begin
        BookJournalPostBatch().Post(BookJournalLine, CurrentTemplateName, CurrentBatchName);
        ApplyFilter(BookJournalLine, CurrentTemplateName, CurrentBatchName);
    end;

    internal procedure OpenJournal(var BookJournalLine: Record "Book Journal Line"; var BookJournalTemplate: Record "Book Journal Template"; var BookJournalBatch: Record "Book Journal Batch"; var CurrentTemplateName: Code[10]; var CurrentBatchName: Code[10])
    begin
        BookJournalTemplate.EnsureDefault();
        BookJournalBatch.EnsureDefault(BookJournalTemplate.Name);
        CurrentTemplateName := BookJournalTemplate.Name;
        CurrentBatchName := BookJournalBatch.Name;
        ApplyFilter(BookJournalLine, CurrentTemplateName, CurrentBatchName);
    end;

    internal procedure PrepareBatchPicker(var BookJournalBatch: Record "Book Journal Batch"; CurrentTemplateName: Code[10]; CurrentBatchName: Code[10])
    begin
        BookJournalBatch.SetRange("Journal Template Name", CurrentTemplateName);
        BookJournalBatch."Journal Template Name" := CurrentTemplateName;
        BookJournalBatch.Name := CurrentBatchName;
    end;

    internal procedure ApplyPickedBatch(var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var CurrentTemplateName: Code[10]; var CurrentBatchName: Code[10])
    begin
        CurrentTemplateName := BookJournalBatch."Journal Template Name";
        CurrentBatchName := BookJournalBatch.Name;
        ApplyFilter(BookJournalLine, CurrentTemplateName, CurrentBatchName);
    end;

    internal procedure ValidateBatch(var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; CurrentTemplateName: Code[10]; CurrentBatchName: Code[10])
    begin
        BookJournalBatch.Get(CurrentTemplateName, CurrentBatchName);
        ApplyFilter(BookJournalLine, CurrentTemplateName, CurrentBatchName);
    end;

    local procedure ApplyFilter(var BookJournalLine: Record "Book Journal Line"; TemplateName: Code[10]; BatchName: Code[10])
    begin
        BookJournalLine.FilterGroup(2);
        BookJournalLine.SetRange("Journal Template Name", TemplateName);
        BookJournalLine.SetRange("Journal Batch Name", BatchName);
        BookJournalLine.FilterGroup(0);
    end;

    local procedure BookJournalPostBatch(): Interface IBookJournalPostBatch
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.BookJournalPostBatch());
    end;

    local procedure PageRunner(): Interface IPageRunner
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.PageRunner());
    end;
}
