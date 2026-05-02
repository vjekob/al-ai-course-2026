namespace Vjeko.Demos.Library;

codeunit 50124 "Library Setup Logic" implements ILibrarySetup
{
    procedure OnDelete(var LibrarySetup: Record "Library Setup")
    var
        CannotDeleteSetupErr: Label 'The Library Setup record cannot be deleted.';
    begin
        Error(CannotDeleteSetupErr);
    end;

    procedure GetRecordOnce(var LibrarySetup: Record "Library Setup")
    begin
        if LibrarySetup."Primary Key" <> '' then
            exit;
        if not LibrarySetup.Get('') then
            InsertEmpty(LibrarySetup);
    end;

    local procedure InsertEmpty(var LibrarySetup: Record "Library Setup")
    begin
        LibrarySetup.Init();
        LibrarySetup."Primary Key" := '';
        LibrarySetup.Insert();
    end;
}
