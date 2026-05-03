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

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesConfigured_AssignsNextNoAndStoresSeriesCode()
    var
        Publisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := 'PUB';
        LibrarySetup.Insert();
        Mock.Expect_GetNextNo('P001');
        Publisher."No." := '';

        // Act
        PublisherLogic.AssignNoFromSeries(Publisher, LibrarySetup);

        // Assert
        Assert.AreEqual('P001', Publisher."No.", 'Publisher "No." should be set to next number from series.');
        Assert.AreEqual('PUB', Publisher."No. Series", 'Publisher "No. Series" should be set to the configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('PUB'), 'GetNextNo should be invoked with the configured "Publisher Nos.".');
    end;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesNotConfigured_ErrorsOnPublisherNosTestField()
    var
        Publisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := '';
        LibrarySetup.Insert();
        Publisher."No." := '';

        // Act
        asserterror PublisherLogic.AssignNoFromSeries(Publisher, LibrarySetup);

        // Assert
        Assert.ExpectedError('Publisher Nos.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "Publisher Nos." is blank.');
    end;

    [Test]
    procedure AssignNoFromSeries_NoAlreadyAssigned_LeavesNoAndSeriesUntouchedAndDoesNotInvokeSeries()
    var
        Publisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := 'PUB';
        LibrarySetup.Insert();
        Publisher."No." := 'TYPED';
        Publisher."No. Series" := '';

        // Act
        PublisherLogic.AssignNoFromSeries(Publisher, LibrarySetup);

        // Assert
        Assert.AreEqual('TYPED', Publisher."No.", 'Publisher "No." must remain untouched when already assigned.');
        Assert.AreEqual('', Publisher."No. Series", 'Publisher "No. Series" must remain untouched when "No." was already assigned.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "No." is already assigned.');
    end;

    [Test]
    procedure OnValidateNo_NoUnchanged_NoOpAndDoesNotInvokeSeries()
    var
        Publisher: Record Publisher temporary;
        xPublisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := 'PUB';
        LibrarySetup.Insert();
        Publisher."No." := 'P001';
        Publisher."No. Series" := 'PUB';
        xPublisher."No." := 'P001';
        xPublisher."No. Series" := 'PUB';

        // Act
        PublisherLogic.OnValidateNo(Publisher, xPublisher, LibrarySetup);

        // Assert
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "No." is unchanged.');
        Assert.AreEqual('PUB', Publisher."No. Series", 'Publisher "No. Series" must remain untouched when "No." is unchanged.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesConfigured_TestManualCalledAndSeriesCleared()
    var
        Publisher: Record Publisher temporary;
        xPublisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := 'PUB';
        LibrarySetup.Insert();
        Publisher."No." := 'TYPED';
        Publisher."No. Series" := 'PUB';
        xPublisher."No." := '';
        xPublisher."No. Series" := '';

        // Act
        PublisherLogic.OnValidateNo(Publisher, xPublisher, LibrarySetup);

        // Assert
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('PUB', 'TYPED'),
            'TestManual should be invoked with the configured series and the entered No.');
        Assert.AreEqual('', Publisher."No. Series", 'Publisher "No. Series" should be cleared after manual entry.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesNotConfigured_ErrorsOnPublisherNosTestField()
    var
        Publisher: Record Publisher temporary;
        xPublisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := '';
        LibrarySetup.Insert();
        Publisher."No." := 'TYPED';
        xPublisher."No." := '';

        // Act
        asserterror PublisherLogic.OnValidateNo(Publisher, xPublisher, LibrarySetup);

        // Assert
        Assert.ExpectedError('Publisher Nos.');
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "Publisher Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserSelectsRelatedSeries_AssignsSelectedSeriesAndNextNoAndReturnsTrue()
    var
        Publisher: Record Publisher temporary;
        xPublisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := 'PUB';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(true);
        Mock.Expect_LookupRelatedNoSeries_Parameters('PUB2');
        Mock.Expect_GetNextNo('P001');
        xPublisher."No. Series" := 'PUB';

        // Act
        Result := PublisherLogic.AssistEdit(Publisher, xPublisher, LibrarySetup);

        // Assert
        Assert.IsTrue(Result, 'AssistEdit should return true when user picks a series.');
        Assert.AreEqual('PUB2', Publisher."No. Series", 'Publisher "No. Series" should be set to the picked series.');
        Assert.AreEqual('P001', Publisher."No.", 'Publisher "No." should be set to the next number from the picked series.');
        Assert.IsTrue(Mock.IsInvokedWith_LookupRelatedNoSeries('PUB', 'PUB', ''),
            'LookupRelatedNoSeries should be invoked with the configured series and the current No. Series.');
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('PUB'),
            'TestManual (1-arg) should be invoked with the configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('PUB2'),
            'GetNextNo should be invoked with the picked series.');
    end;

    [Test]
    procedure AssistEdit_SeriesNotConfigured_ErrorsOnPublisherNosTestField()
    var
        Publisher: Record Publisher temporary;
        xPublisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := '';
        LibrarySetup.Insert();

        // Act
        asserterror PublisherLogic.AssistEdit(Publisher, xPublisher, LibrarySetup);

        // Assert
        Assert.ExpectedError('Publisher Nos.');
        Assert.IsFalse(Mock.IsInvoked_LookupRelatedNoSeries(), 'LookupRelatedNoSeries must not be invoked when "Publisher Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserCancelsLookup_LeavesEntityUntouchedAndReturnsFalse()
    var
        Publisher: Record Publisher temporary;
        xPublisher: Record Publisher temporary;
        LibrarySetup: Record "Library Setup" temporary;
        PublisherLogic: Codeunit "Publisher Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Publisher Nos." := 'PUB';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(false);
        Publisher."No." := '';
        Publisher."No. Series" := '';

        // Act
        Result := PublisherLogic.AssistEdit(Publisher, xPublisher, LibrarySetup);

        // Assert
        Assert.IsFalse(Result, 'AssistEdit should return false when user cancels.');
        Assert.AreEqual('', Publisher."No.", 'Publisher "No." must remain untouched after cancel.');
        Assert.AreEqual('', Publisher."No. Series", 'Publisher "No. Series" must remain untouched after cancel.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when user cancels.');
    end;
}
