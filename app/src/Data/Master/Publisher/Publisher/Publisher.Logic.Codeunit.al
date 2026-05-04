namespace Vjeko.Demos.Library;

codeunit 50123 "Publisher Logic" implements IPublisher
{
    procedure OnInsert(var Publisher: Record Publisher)
    var
        LibrarySetup: Record "Library Setup";
    begin
        AssignNoFromSeries(Publisher, LibrarySetup);
    end;

    procedure OnDelete(var Publisher: Record Publisher)
    var
        Book: Record Book;
    begin
        OnDelete(Publisher, Book);
    end;

    internal procedure OnDelete(var Publisher: Record Publisher; var Book: Record Book)
    var
        CannotDeletePublisherErr: Label 'You cannot delete Publisher %1 because it is used on one or more Books.', Comment = '%1 = Publisher No.';
    begin
        Book.SetRange("Publisher No.", Publisher."No.");
        if not Book.IsEmpty() then
            Error(CannotDeletePublisherErr, Publisher."No.");
    end;

    procedure OnValidateNo(var Publisher: Record Publisher; var xPublisher: Record Publisher)
    var
        LibrarySetup: Record "Library Setup";
    begin
        OnValidateNo(Publisher, xPublisher, LibrarySetup);
    end;

    procedure AssistEdit(var Publisher: Record Publisher; var xPublisher: Record Publisher): Boolean
    var
        LibrarySetup: Record "Library Setup";
    begin
        exit(AssistEdit(Publisher, xPublisher, LibrarySetup));
    end;

    internal procedure AssignNoFromSeries(var Publisher: Record Publisher; var LibrarySetup: Record "Library Setup")
    begin
        if Publisher."No." <> '' then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Publisher Nos.");
        Publisher."No. Series" := LibrarySetup."Publisher Nos.";
        Publisher."No." := NoSeries().GetNextNo(LibrarySetup."Publisher Nos.");
    end;

    internal procedure OnValidateNo(var Publisher: Record Publisher; var xPublisher: Record Publisher; var LibrarySetup: Record "Library Setup")
    begin
        if Publisher."No." = xPublisher."No." then
            exit;
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Publisher Nos.");
        NoSeries().TestManual(LibrarySetup."Publisher Nos.", Publisher."No.");
        Publisher."No. Series" := '';
    end;

    internal procedure AssistEdit(var Publisher: Record Publisher; var xPublisher: Record Publisher; var LibrarySetup: Record "Library Setup"): Boolean
    var
        NewSeriesCode: Code[20];
    begin
        LibrarySetup.GetOrInsert();
        LibrarySetup.TestField("Publisher Nos.");
        if not NoSeries().LookupRelatedNoSeries(LibrarySetup."Publisher Nos.", xPublisher."No. Series", NewSeriesCode) then
            exit(false);
        NoSeries().TestManual(LibrarySetup."Publisher Nos.");
        Publisher."No. Series" := NewSeriesCode;
        Publisher."No." := NoSeries().GetNextNo(NewSeriesCode);
        exit(true);
    end;

    local procedure NoSeries(): Interface INoSeries
    var
        Factory: Codeunit Factory;
    begin
        exit(Factory.NoSeries());
    end;
}
