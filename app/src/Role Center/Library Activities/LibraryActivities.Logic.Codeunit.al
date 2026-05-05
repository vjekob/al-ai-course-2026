namespace Vjeko.Demos.Library;

codeunit 50152 "Library Activities Logic" implements ILibraryActivities
{
    procedure OnOpenPage(var LibraryCue: Record "Library Cue")
    begin
        LibraryCue.Reset();
        EnsureSingletonExists(LibraryCue);
        ApplyFilters(LibraryCue);
    end;

    local procedure EnsureSingletonExists(var LibraryCue: Record "Library Cue")
    begin
        if LibraryCue.Get() then
            exit;
        LibraryCue.Init();
        LibraryCue."Primary Key" := '';
        LibraryCue.Insert();
    end;

    local procedure ApplyFilters(var LibraryCue: Record "Library Cue")
    begin
        LibraryCue.SetFilter("Overdue Date Filter", '..%1', WorkDate() - 1);
        LibraryCue.SetFilter("Posting Date Filter", '%1..%2', CalcDate('<-CM>', WorkDate()), WorkDate());
    end;
}
