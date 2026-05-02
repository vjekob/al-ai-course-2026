namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99110 "Genre Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OnDelete_GenreHasNoMatchingBooks_LeavesOtherGenresBooksIntact()
    var
        Genre: Record Genre temporary;
        Book: Record Book temporary;
        GenreLogic: Codeunit "Genre Logic";
    begin
        // Arrange
        Genre."Code" := 'FICTION';
        Book."No." := 'B001';
        Book."Genre Code" := 'NF';
        Book.Insert();
        Book."No." := 'B002';
        Book."Genre Code" := 'BIOGRAPHY';
        Book.Insert();
        Book."No." := 'B003';
        Book."Genre Code" := 'SCIENCE';
        Book.Insert();

        // Act
        GenreLogic.OnDelete(Genre, Book);

        // Assert
        Book.Reset();
        Assert.AreEqual(3, Book.Count(), 'OnDelete must not touch books that reference a different genre.');
        Book.Get('B001');
        Assert.AreEqual('NF', Book."Genre Code", 'Genre Code of B001 must be preserved.');
        Book.Get('B002');
        Assert.AreEqual('BIOGRAPHY', Book."Genre Code", 'Genre Code of B002 must be preserved.');
        Book.Get('B003');
        Assert.AreEqual('SCIENCE', Book."Genre Code", 'Genre Code of B003 must be preserved.');
    end;

    [Test]
    procedure OnDelete_GenreHasMatchingBook_ThrowsErrorMentioningGenreAndBook()
    var
        Genre: Record Genre temporary;
        Book: Record Book temporary;
        GenreLogic: Codeunit "Genre Logic";
    begin
        // Arrange
        Genre."Code" := 'FICTION';
        Book."No." := 'B001';
        Book."Genre Code" := 'FICTION';
        Book.Insert();
        Book."No." := 'B002';
        Book."Genre Code" := 'NF';
        Book.Insert();

        // Act
        asserterror GenreLogic.OnDelete(Genre, Book);

        // Assert
        Assert.ExpectedError('You cannot delete Genre FICTION because it is used on one or more Books.');
    end;
}
