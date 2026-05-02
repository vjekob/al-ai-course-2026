namespace Vjeko.Demos.Library;

interface IAuthor
{
    Access = Internal;

    procedure OnDelete(var Author: Record Author);
}
