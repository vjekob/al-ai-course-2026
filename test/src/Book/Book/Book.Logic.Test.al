namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99120 "Book Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesConfigured_AssignsNextNoAndStoresSeriesCode()
    var
        Book: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := 'BOOK';
        LibrarySetup.Insert();
        Mock.Expect_GetNextNo('B001');
        Book."No." := '';

        // Act
        BookLogic.AssignNoFromSeries(Book, LibrarySetup);

        // Assert
        Assert.AreEqual('B001', Book."No.", 'Book "No." should be set to next number from series.');
        Assert.AreEqual('BOOK', Book."No. Series", 'Book "No. Series" should be set to the configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('BOOK'), 'GetNextNo should be invoked with the configured "Book Nos.".');
    end;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesNotConfigured_ErrorsOnBookNosTestField()
    var
        Book: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := '';
        LibrarySetup.Insert();
        Book."No." := '';

        // Act
        asserterror BookLogic.AssignNoFromSeries(Book, LibrarySetup);

        // Assert
        Assert.ExpectedError('Book Nos.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "Book Nos." is blank.');
    end;

    [Test]
    procedure AssignNoFromSeries_NoAlreadyAssigned_LeavesNoAndSeriesUntouchedAndDoesNotInvokeSeries()
    var
        Book: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := 'BOOK';
        LibrarySetup.Insert();
        Book."No." := 'TYPED';
        Book."No. Series" := '';

        // Act
        BookLogic.AssignNoFromSeries(Book, LibrarySetup);

        // Assert
        Assert.AreEqual('TYPED', Book."No.", 'Book "No." must remain untouched when already assigned.');
        Assert.AreEqual('', Book."No. Series", 'Book "No. Series" must remain untouched when "No." was already assigned.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "No." is already assigned.');
    end;

    [Test]
    procedure OnValidateNo_NoUnchanged_NoOpAndDoesNotInvokeSeries()
    var
        Book: Record Book temporary;
        xBook: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := 'BOOK';
        LibrarySetup.Insert();
        Book."No." := 'B001';
        Book."No. Series" := 'BOOK';
        xBook."No." := 'B001';
        xBook."No. Series" := 'BOOK';

        // Act
        BookLogic.OnValidateNo(Book, xBook, LibrarySetup);

        // Assert
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "No." is unchanged.');
        Assert.AreEqual('BOOK', Book."No. Series", 'Book "No. Series" must remain untouched when "No." is unchanged.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesConfigured_TestManualCalledAndSeriesCleared()
    var
        Book: Record Book temporary;
        xBook: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := 'BOOK';
        LibrarySetup.Insert();
        Book."No." := 'TYPED';
        Book."No. Series" := 'BOOK';
        xBook."No." := '';
        xBook."No. Series" := '';

        // Act
        BookLogic.OnValidateNo(Book, xBook, LibrarySetup);

        // Assert
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('BOOK', 'TYPED'),
            'TestManual should be invoked with the configured series and the entered No.');
        Assert.AreEqual('', Book."No. Series", 'Book "No. Series" should be cleared after manual entry.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesNotConfigured_ErrorsOnBookNosTestField()
    var
        Book: Record Book temporary;
        xBook: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := '';
        LibrarySetup.Insert();
        Book."No." := 'TYPED';
        xBook."No." := '';

        // Act
        asserterror BookLogic.OnValidateNo(Book, xBook, LibrarySetup);

        // Assert
        Assert.ExpectedError('Book Nos.');
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "Book Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_SeriesNotConfigured_ErrorsOnBookNosTestField()
    var
        Book: Record Book temporary;
        xBook: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := '';
        LibrarySetup.Insert();

        // Act
        asserterror BookLogic.AssistEdit(Book, xBook, LibrarySetup);

        // Assert
        Assert.ExpectedError('Book Nos.');
        Assert.IsFalse(Mock.IsInvoked_LookupRelatedNoSeries(), 'LookupRelatedNoSeries must not be invoked when "Book Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserSelectsRelatedSeries_AssignsSelectedSeriesAndNextNoAndReturnsTrue()
    var
        Book: Record Book temporary;
        xBook: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := 'BOOK';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(true);
        Mock.Expect_LookupRelatedNoSeries_Parameters('PICK');
        Mock.Expect_GetNextNo('P001');
        xBook."No. Series" := 'HILITE';

        // Act
        Result := BookLogic.AssistEdit(Book, xBook, LibrarySetup);

        // Assert
        Assert.IsTrue(Result, 'AssistEdit should return true when the user selects a series.');
        Assert.AreEqual('PICK', Book."No. Series", 'Book "No. Series" should hold the picked series code.');
        Assert.AreEqual('P001', Book."No.", 'Book "No." should be the next number from the picked series.');
        Assert.IsTrue(Mock.IsInvokedWith_LookupRelatedNoSeries('BOOK', 'HILITE', ''),
            'LookupRelatedNoSeries should be called with the configured series, the highlighted series, and a blank in/out value.');
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('BOOK'),
            'The 1-arg TestManual should be invoked with the configured "Book Nos." after pick.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('PICK'),
            'GetNextNo should be invoked with the picked series code.');
    end;

    [Test]
    procedure AssistEdit_UserCancelsLookup_LeavesBookUntouchedAndReturnsFalse()
    var
        Book: Record Book temporary;
        xBook: Record Book temporary;
        LibrarySetup: Record "Library Setup" temporary;
        BookLogic: Codeunit "Book Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Book Nos." := 'BOOK';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(false);
        Book."No." := 'EXISTING';
        Book."No. Series" := 'OLD';
        xBook."No. Series" := 'OLD';

        // Act
        Result := BookLogic.AssistEdit(Book, xBook, LibrarySetup);

        // Assert
        Assert.IsFalse(Result, 'AssistEdit should return false when the user cancels.');
        Assert.AreEqual('EXISTING', Book."No.", 'Book "No." must remain untouched on cancel.');
        Assert.AreEqual('OLD', Book."No. Series", 'Book "No. Series" must remain untouched on cancel.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when the user cancels.');
    end;
}
