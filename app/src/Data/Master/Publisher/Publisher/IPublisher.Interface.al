namespace Vjeko.Demos.Library;

interface IPublisher
{
    Access = Internal;

    procedure OnInsert(var Publisher: Record Publisher);
    procedure OnDelete(var Publisher: Record Publisher);
    procedure OnValidateNo(var Publisher: Record Publisher; var xPublisher: Record Publisher);
    procedure AssistEdit(var Publisher: Record Publisher; var xPublisher: Record Publisher): Boolean;
}
