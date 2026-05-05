namespace Vjeko.Demos.Library;

interface IBookJournal
{
    Access = Internal;

    procedure OpenJournal(var BookJournalLine: Record "Book Journal Line"; var CurrentTemplateName: Code[10]; var CurrentBatchName: Code[10]);
    procedure LookupBatch(var BookJournalLine: Record "Book Journal Line"; var CurrentTemplateName: Code[10]; var CurrentBatchName: Code[10]);
    procedure ValidateBatch(var BookJournalLine: Record "Book Journal Line"; CurrentTemplateName: Code[10]; CurrentBatchName: Code[10]);
    procedure PostBatch(var BookJournalLine: Record "Book Journal Line"; CurrentTemplateName: Code[10]; CurrentBatchName: Code[10]);
}
