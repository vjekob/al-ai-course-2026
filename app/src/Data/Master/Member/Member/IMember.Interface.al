namespace Vjeko.Demos.Library;

interface IMember
{
    Access = Internal;

    procedure OnInsert(var Member: Record Member);
    procedure OnValidateNo(var Member: Record Member; var xMember: Record Member);
    procedure AssistEdit(var Member: Record Member; var xMember: Record Member): Boolean;
}
