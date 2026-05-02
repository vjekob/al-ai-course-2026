namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99140 "Publisher Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OnDelete_PublisherHasBooks_ThrowsErrorNamingTargetPublisherAndItsBook()
    var
        Publisher: Record Publisher temporary;
        Book: Record Book temporary;
        PublisherLogic: Codeunit "Publisher Logic";
    begin
        // Arrange
        Publisher."No." := 'P001';
        Book."No." := 'B100';
        Book."Publisher No." := 'P001';
        Book.Insert();
        Book."No." := 'B200';
        Book."Publisher No." := 'P002';
        Book.Insert();

        // Act
        asserterror PublisherLogic.OnDelete(Publisher, Book);

        // Assert
        Assert.ExpectedError('You cannot delete Publisher P001 because it is used on one or more Books.');
    end;

    [Test]
    procedure OnDelete_PublisherHasNoOwnBooksButOthersExist_DoesNotThrowAndLeavesAllBooksIntact()
    var
        Publisher: Record Publisher temporary;
        Book: Record Book temporary;
        PublisherLogic: Codeunit "Publisher Logic";
    begin
        // Arrange
        Publisher."No." := 'P001';
        Book."No." := 'P001';
        Book."Publisher No." := 'P002';
        Book.Insert();
        Book."No." := 'B300';
        Book."Publisher No." := 'P003';
        Book.Insert();

        // Act
        PublisherLogic.OnDelete(Publisher, Book);

        // Assert
        Book.Reset();
        Assert.RecordCount(Book, 2);
        Assert.IsTrue(Book.Get('P001'), 'P002''s book (No. = P001) was wrongly removed.');
        Assert.IsTrue(Book.Get('B300'), 'P003''s book B300 was wrongly removed.');
    end;
}
