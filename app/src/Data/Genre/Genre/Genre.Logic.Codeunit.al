namespace Vjeko.Demos.Library;

codeunit 50120 "Genre Logic" implements IGenre
{
    procedure OnDelete(var Genre: Record Genre)
    var
        Book: Record Book;
    begin
        OnDelete(Genre, Book);
    end;

    internal procedure OnDelete(var Genre: Record Genre; var Book: Record Book)
    var
        CannotDeleteGenreErr: Label 'You cannot delete Genre %1 because it is used on one or more Books.', Comment = '%1 = Genre Code';
    begin
        Book.SetRange("Genre Code", Genre."Code");
        if not Book.IsEmpty() then
            Error(CannotDeleteGenreErr, Genre."Code");
    end;
}
