namespace Vjeko.Demos.Library;

codeunit 50123 "Publisher Logic" implements IPublisher
{
    procedure OnDelete(var Publisher: Record Publisher)
    var
        Book: Record Book;
    begin
        OnDelete(Publisher, Book);
    end;

    internal procedure OnDelete(var Publisher: Record Publisher; var Book: Record Book)
    var
        CannotDeletePublisherErr: Label 'You cannot delete Publisher %1 because it is used on one or more Books.', Comment = '%1 = Publisher No.';
    begin
        Book.SetRange("Publisher No.", Publisher."No.");
        if not Book.IsEmpty() then
            Error(CannotDeletePublisherErr, Publisher."No.");
    end;
}
