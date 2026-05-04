namespace Vjeko.Demos.Library;

codeunit 50127 "Book Logic" implements IBook
{
    procedure OnInsert(var Book: Record Book)
    var
        LibrarySetup: Record "Library Setup";
    begin
        AssignNoFromSeries(Book, LibrarySetup);
    end;

    procedure OnValidateNo(var Book: Record Book; var xBook: Record Book)
    var
        LibrarySetup: Record "Library Setup";
    begin
        OnValidateNo(Book, xBook, LibrarySetup);
    end;

    procedure AssistEdit(var Book: Record Book; var xBook: Record Book): Boolean
    var
        LibrarySetup: Record "Library Setup";
    begin
        exit(AssistEdit(Book, xBook, LibrarySetup));
    end;

    internal procedure AssignNoFromSeries(var Book: Record Book; var LibrarySetup: Record "Library Setup")
    begin
        if Book."No." <> '' then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Book Nos.");
        Book."No. Series" := LibrarySetup."Book Nos.";
        Book."No." := NoSeries().GetNextNo(LibrarySetup."Book Nos.");
    end;

    internal procedure OnValidateNo(var Book: Record Book; var xBook: Record Book; var LibrarySetup: Record "Library Setup")
    begin
        if Book."No." = xBook."No." then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Book Nos.");
        NoSeries().TestManual(LibrarySetup."Book Nos.", Book."No.");
        Book."No. Series" := '';
    end;

    internal procedure AssistEdit(var Book: Record Book; var xBook: Record Book; var LibrarySetup: Record "Library Setup"): Boolean
    var
        NewSeriesCode: Code[20];
    begin
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Book Nos.");
        if not NoSeries().LookupRelatedNoSeries(LibrarySetup."Book Nos.", xBook."No. Series", NewSeriesCode) then
            exit(false);
        NoSeries().TestManual(LibrarySetup."Book Nos.");
        Book."No. Series" := NewSeriesCode;
        Book."No." := NoSeries().GetNextNo(NewSeriesCode);
        exit(true);
    end;

    local procedure NoSeries(): Interface INoSeries
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.NoSeries());
    end;
}
