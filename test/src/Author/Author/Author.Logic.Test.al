namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99100 "Author Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OnDelete_AuthorHasBooks_DeletesOnlyThatAuthorsBooks()
    var
        Author: Record Author temporary;
        Book: Record Book temporary;
        AuthorLogic: Codeunit "Author Logic";
    begin
        // Arrange
        Author."No." := 'A001';
        Book."No." := 'B001';
        Book."Author No." := 'A001';
        Book.Insert();
        Book."No." := 'B002';
        Book."Author No." := 'A001';
        Book.Insert();
        Book."No." := 'B003';
        Book."Author No." := 'A002';
        Book.Insert();

        // Act
        AuthorLogic.OnDelete(Author, Book);

        // Assert
        Book.Reset();
        Assert.RecordCount(Book, 1);
        Assert.IsFalse(Book.Get('B001'), 'A001''s book B001 was not deleted.');
        Assert.IsFalse(Book.Get('B002'), 'A001''s book B002 was not deleted.');
        Assert.IsTrue(Book.Get('B003'), 'A002''s book B003 was wrongly deleted.');
    end;

    [Test]
    procedure OnDelete_AuthorHasNoBooks_LeavesOtherAuthorsBooksIntact()
    var
        Author: Record Author temporary;
        Book: Record Book temporary;
        AuthorLogic: Codeunit "Author Logic";
    begin
        // Arrange
        Author."No." := 'A001';
        Book."No." := 'A001';
        Book."Author No." := 'A002';
        Book.Insert();
        Book."No." := 'B003';
        Book."Author No." := 'A003';
        Book.Insert();

        // Act
        AuthorLogic.OnDelete(Author, Book);

        // Assert
        Book.Reset();
        Assert.RecordCount(Book, 2);
        Assert.IsTrue(Book.Get('A001'), 'A002''s book (No. = A001) was wrongly deleted.');
        Assert.IsTrue(Book.Get('B003'), 'A003''s book B003 was wrongly deleted.');
    end;
}
