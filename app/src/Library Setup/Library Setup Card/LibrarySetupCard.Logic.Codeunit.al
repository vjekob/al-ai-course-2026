namespace Vjeko.Demos.Library;

codeunit 50125 "Library Setup Card Logic" implements ILibrarySetupCard
{
    procedure OnOpenPage(var LibrarySetup: Record "Library Setup")
    var
        Factory: Codeunit Factory;
    begin
        LibrarySetup.Reset();
        Factory.LibrarySetup().GetRecordOnce(LibrarySetup);
    end;
}
