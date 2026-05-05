namespace Vjeko.Demos.Library;

codeunit 50160 PageRunner implements IPageRunner
{
    Access = Internal;

    procedure RunJournalBatchPage(var Record: Record "Book Journal Batch"): Action
    begin
        exit(Page.RunModal(Page::"Book Journal Batches", Record));
    end;
}