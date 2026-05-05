namespace Vjeko.Demos.Library;

codeunit 50154 "Book Journal Template Logic" implements IBookJournalTemplate
{
    procedure EnsureDefault(var BookJournalTemplate: Record "Book Journal Template")
    begin
        if BookJournalTemplate.Get(DefaultTemplateName()) then
            exit;
        InsertDefault(BookJournalTemplate);
    end;

    local procedure InsertDefault(var BookJournalTemplate: Record "Book Journal Template")
    begin
        BookJournalTemplate.Init();
        BookJournalTemplate.Name := DefaultTemplateName();
        BookJournalTemplate.Description := 'Default';
        BookJournalTemplate.Insert();
    end;

    local procedure DefaultTemplateName(): Code[10]
    begin
        exit('DEFAULT');
    end;
}
