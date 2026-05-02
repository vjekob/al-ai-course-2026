namespace Vjeko.Demos.Library;

interface IMember
{
    Access = Internal;

    procedure OnInsert(var Member: Record Member);
}
