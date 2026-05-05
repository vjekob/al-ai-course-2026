namespace Vjeko.Demos.Library;

codeunit 50119 "Author Logic" implements IAuthor
{
    procedure OnInsert(var Author: Record Author)
    var
        LibrarySetup: Record "Library Setup";
    begin
        AssignNoFromSeries(Author, LibrarySetup);
    end;

    procedure OnDelete(var Author: Record Author)
    var
        Book: Record Book;
    begin
        OnDelete(Author, Book);
    end;

    internal procedure OnDelete(var Author: Record Author; var Book: Record Book)
    begin
        Book.SetRange("Author No.", Author."No.");
        Book.DeleteAll(true);
    end;

    procedure OnValidateNo(var Author: Record Author; var xAuthor: Record Author)
    var
        LibrarySetup: Record "Library Setup";
    begin
        OnValidateNo(Author, xAuthor, LibrarySetup);
    end;

    procedure AssistEdit(var Author: Record Author; var xAuthor: Record Author): Boolean
    var
        LibrarySetup: Record "Library Setup";
    begin
        exit(AssistEdit(Author, xAuthor, LibrarySetup));
    end;

    internal procedure AssignNoFromSeries(var Author: Record Author; var LibrarySetup: Record "Library Setup")
    begin
        if Author."No." <> '' then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Author Nos.");
        Author."No. Series" := LibrarySetup."Author Nos.";
        Author."No." := NoSeries().GetNextNo(LibrarySetup."Author Nos.");
    end;

    internal procedure OnValidateNo(var Author: Record Author; var xAuthor: Record Author; var LibrarySetup: Record "Library Setup")
    begin
        if Author."No." = xAuthor."No." then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Author Nos.");
        NoSeries().TestManual(LibrarySetup."Author Nos.", Author."No.");
        Author."No. Series" := '';
    end;

    internal procedure AssistEdit(var Author: Record Author; var xAuthor: Record Author; var LibrarySetup: Record "Library Setup"): Boolean
    var
        NewSeriesCode: Code[20];
    begin
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Author Nos.");
        if not NoSeries().LookupRelatedNoSeries(LibrarySetup."Author Nos.", xAuthor."No. Series", NewSeriesCode) then
            exit(false);
        NoSeries().TestManual(LibrarySetup."Author Nos.");
        Author."No. Series" := NewSeriesCode;
        Author."No." := NoSeries().GetNextNo(NewSeriesCode);
        exit(true);
    end;

    local procedure NoSeries(): Interface INoSeries
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.NoSeries());
    end;
}

