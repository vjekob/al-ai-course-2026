namespace Vjeko.Demos.Library;

interface ILibrarySetup
{
    Access = Internal;

    procedure OnDelete(var LibrarySetup: Record "Library Setup");
    procedure GetOrInsert(var LibrarySetup: Record "Library Setup");
}
