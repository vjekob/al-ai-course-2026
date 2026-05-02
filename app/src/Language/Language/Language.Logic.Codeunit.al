namespace Vjeko.Demos.Library;

codeunit 50121 "Language Logic" implements ILanguage
{
    procedure OnDelete(var Language: Record Language)
    var
        Book: Record Book;
    begin
        OnDelete(Language, Book);
    end;

    internal procedure OnDelete(var Language: Record Language; var Book: Record Book)
    var
        CannotDeleteLanguageErr: Label 'You cannot delete Language %1 because it is used on Book %2.', Comment = '%1 = Language Code, %2 = Book No.';
    begin
        Book.SetRange("Language Code", Language."Code");
        if not Book.IsEmpty() then
            Error(CannotDeleteLanguageErr, Language."Code", Book."No.");
    end;
}
