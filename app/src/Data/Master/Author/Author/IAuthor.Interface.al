namespace Vjeko.Demos.Library;

interface IAuthor
{
    Access = Internal;

    procedure OnInsert(var Author: Record Author);
    procedure OnDelete(var Author: Record Author);
    procedure OnValidateNo(var Author: Record Author; var xAuthor: Record Author);
    procedure AssistEdit(var Author: Record Author; var xAuthor: Record Author): Boolean;
}
