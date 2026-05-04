namespace Vjeko.Demos.Library;

interface ILibrarySetupCard
{
    Access = Internal;

    procedure OnOpenPage(var LibrarySetup: Record "Library Setup");
}
