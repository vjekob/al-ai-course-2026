namespace Vjeko.Demos.Library;

interface ILibraryActivities
{
    Access = Internal;

    procedure OnOpenPage(var LibraryCue: Record "Library Cue");
}
