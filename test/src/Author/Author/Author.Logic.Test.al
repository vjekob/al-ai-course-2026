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

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesConfigured_AssignsNextNoAndStoresSeriesCode()
    var
        Author: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := 'AUTH';
        LibrarySetup.Insert();
        Mock.Expect_GetNextNo('A001');
        Author."No." := '';

        // Act
        AuthorLogic.AssignNoFromSeries(Author, LibrarySetup);

        // Assert
        Assert.AreEqual('A001', Author."No.", 'Author "No." should be set to next number from series.');
        Assert.AreEqual('AUTH', Author."No. Series", 'Author "No. Series" should be set to the configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('AUTH'), 'GetNextNo should be invoked with the configured "Author Nos.".');
    end;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesNotConfigured_ErrorsOnAuthorNosTestField()
    var
        Author: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := '';
        LibrarySetup.Insert();
        Author."No." := '';

        // Act
        asserterror AuthorLogic.AssignNoFromSeries(Author, LibrarySetup);

        // Assert
        Assert.ExpectedError('Author Nos.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "Author Nos." is blank.');
    end;

    [Test]
    procedure AssignNoFromSeries_NoAlreadyAssigned_LeavesNoAndSeriesUntouchedAndDoesNotInvokeSeries()
    var
        Author: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := 'AUTH';
        LibrarySetup.Insert();
        Author."No." := 'TYPED';
        Author."No. Series" := '';

        // Act
        AuthorLogic.AssignNoFromSeries(Author, LibrarySetup);

        // Assert
        Assert.AreEqual('TYPED', Author."No.", 'Author "No." must remain untouched when already assigned.');
        Assert.AreEqual('', Author."No. Series", 'Author "No. Series" must remain untouched when "No." was already assigned.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "No." is already assigned.');
    end;

    [Test]
    procedure OnValidateNo_NoUnchanged_NoOpAndDoesNotInvokeSeries()
    var
        Author: Record Author temporary;
        xAuthor: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := 'AUTH';
        LibrarySetup.Insert();
        Author."No." := 'A001';
        Author."No. Series" := 'AUTH';
        xAuthor."No." := 'A001';
        xAuthor."No. Series" := 'AUTH';

        // Act
        AuthorLogic.OnValidateNo(Author, xAuthor, LibrarySetup);

        // Assert
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "No." is unchanged.');
        Assert.AreEqual('AUTH', Author."No. Series", 'Author "No. Series" must remain untouched when "No." is unchanged.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesConfigured_TestManualCalledAndSeriesCleared()
    var
        Author: Record Author temporary;
        xAuthor: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := 'AUTH';
        LibrarySetup.Insert();
        Author."No." := 'TYPED';
        Author."No. Series" := 'AUTH';
        xAuthor."No." := '';
        xAuthor."No. Series" := '';

        // Act
        AuthorLogic.OnValidateNo(Author, xAuthor, LibrarySetup);

        // Assert
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('AUTH', 'TYPED'),
            'TestManual should be invoked with the configured series and the entered No.');
        Assert.AreEqual('', Author."No. Series", 'Author "No. Series" should be cleared after manual entry.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesNotConfigured_ErrorsOnAuthorNosTestField()
    var
        Author: Record Author temporary;
        xAuthor: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := '';
        LibrarySetup.Insert();
        Author."No." := 'TYPED';
        xAuthor."No." := '';

        // Act
        asserterror AuthorLogic.OnValidateNo(Author, xAuthor, LibrarySetup);

        // Assert
        Assert.ExpectedError('Author Nos.');
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "Author Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserSelectsRelatedSeries_AssignsSelectedSeriesAndNextNoAndReturnsTrue()
    var
        Author: Record Author temporary;
        xAuthor: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := 'AUTH';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(true);
        Mock.Expect_LookupRelatedNoSeries_Parameters('PICK');
        Mock.Expect_GetNextNo('P001');
        xAuthor."No. Series" := 'HILITE';

        // Act
        Result := AuthorLogic.AssistEdit(Author, xAuthor, LibrarySetup);

        // Assert
        Assert.IsTrue(Result, 'AssistEdit should return true when the user selects a series.');
        Assert.AreEqual('PICK', Author."No. Series", 'Author "No. Series" should hold the picked series code.');
        Assert.AreEqual('P001', Author."No.", 'Author "No." should be the next number from the picked series.');
        Assert.IsTrue(Mock.IsInvokedWith_LookupRelatedNoSeries('AUTH', 'HILITE', ''),
            'LookupRelatedNoSeries should be called with the configured series, the highlighted series, and a blank in/out value.');
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('AUTH'),
            'The 1-arg TestManual should be invoked with the configured "Author Nos." after pick.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('PICK'),
            'GetNextNo should be invoked with the picked series code.');
    end;

    [Test]
    procedure AssistEdit_SeriesNotConfigured_ErrorsOnAuthorNosTestField()
    var
        Author: Record Author temporary;
        xAuthor: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := '';
        LibrarySetup.Insert();

        // Act
        asserterror AuthorLogic.AssistEdit(Author, xAuthor, LibrarySetup);

        // Assert
        Assert.ExpectedError('Author Nos.');
        Assert.IsFalse(Mock.IsInvoked_LookupRelatedNoSeries(), 'LookupRelatedNoSeries must not be invoked when "Author Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserCancelsLookup_LeavesAuthorUntouchedAndReturnsFalse()
    var
        Author: Record Author temporary;
        xAuthor: Record Author temporary;
        LibrarySetup: Record "Library Setup" temporary;
        AuthorLogic: Codeunit "Author Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Author Nos." := 'AUTH';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(false);
        Author."No." := 'EXISTING';
        Author."No. Series" := 'OLD';
        xAuthor."No. Series" := 'OLD';

        // Act
        Result := AuthorLogic.AssistEdit(Author, xAuthor, LibrarySetup);

        // Assert
        Assert.IsFalse(Result, 'AssistEdit should return false when the user cancels.');
        Assert.AreEqual('EXISTING', Author."No.", 'Author "No." must remain untouched on cancel.');
        Assert.AreEqual('OLD', Author."No. Series", 'Author "No. Series" must remain untouched on cancel.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when the user cancels.');
    end;
}
