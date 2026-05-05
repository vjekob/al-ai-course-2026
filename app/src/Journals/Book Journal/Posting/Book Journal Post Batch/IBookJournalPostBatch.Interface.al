namespace Vjeko.Demos.Library;

interface IBookJournalPostBatch
{
    Access = Internal;

    procedure Post(var BookJournalLine: Record "Book Journal Line"; TemplateName: Code[10]; BatchName: Code[10]);
}
