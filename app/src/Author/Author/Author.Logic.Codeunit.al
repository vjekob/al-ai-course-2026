namespace Vjeko.Demos.Library;

codeunit 50119 "Author Logic" implements IAuthor
{
    procedure OnDelete(var Author: Record Author)
    var
        Book: Record Book;
    begin
        OnDelete(Author, Book);
    end;

    internal procedure OnDelete(var Author: Record Author; var Book: Record Book)
    begin
        Book.SetRange("Author No.", Author."No.");
        Book.DeleteAll(true);
    end;
}
