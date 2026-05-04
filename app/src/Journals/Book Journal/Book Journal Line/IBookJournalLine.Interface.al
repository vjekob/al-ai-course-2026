namespace Vjeko.Demos.Library;

interface IBookJournalLine
{
    Access = Internal;

    procedure OnInsert(var BookJournalLine: Record "Book Journal Line");
    procedure OnValidateDocumentNo(var BookJournalLine: Record "Book Journal Line"; var xBookJournalLine: Record "Book Journal Line");
    procedure AssistEditDocumentNo(var BookJournalLine: Record "Book Journal Line"; var xBookJournalLine: Record "Book Journal Line"): Boolean;
}
