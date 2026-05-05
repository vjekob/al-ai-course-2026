namespace Vjeko.Demos.Library;

interface IBookJournalPostLine
{
    Access = Internal;

    procedure Validate(var BookJournalLine: Record "Book Journal Line"; var BookLedgerEntry: Record "Book Ledger Entry");
    procedure Post(var BookJournalLine: Record "Book Journal Line"; var BookJournalBatch: Record "Book Journal Batch"; var BookJournalTemplate: Record "Book Journal Template"; var BookLedgerEntry: Record "Book Ledger Entry"): Integer;
}
