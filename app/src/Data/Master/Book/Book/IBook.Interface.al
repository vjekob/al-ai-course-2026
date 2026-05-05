namespace Vjeko.Demos.Library;

interface IBook
{
    Access = Internal;

    procedure OnInsert(var Book: Record Book);
    procedure OnValidateNo(var Book: Record Book; var xBook: Record Book);
    procedure AssistEdit(var Book: Record Book; var xBook: Record Book): Boolean;
}
