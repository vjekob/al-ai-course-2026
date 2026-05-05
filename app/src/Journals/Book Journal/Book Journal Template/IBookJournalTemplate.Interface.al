namespace Vjeko.Demos.Library;

interface IBookJournalTemplate
{
    Access = Internal;

    procedure EnsureDefault(var BookJournalTemplate: Record "Book Journal Template");
}
