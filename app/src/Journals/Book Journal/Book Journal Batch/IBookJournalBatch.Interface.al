namespace Vjeko.Demos.Library;

interface IBookJournalBatch
{
    Access = Internal;

    procedure EnsureDefault(var BookJournalBatch: Record "Book Journal Batch"; TemplateName: Code[10]);
}
