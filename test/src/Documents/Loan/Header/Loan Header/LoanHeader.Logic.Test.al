namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99231 "Loan Header Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesConfigured_AssignsNextNoAndStoresSeriesCode()
    var
        LoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := 'LOAN';
        LibrarySetup.Insert();
        Mock.Expect_GetNextNo('L001');
        LoanHeader."No." := '';

        // Act
        LoanHeaderLogic.AssignNoFromSeries(LoanHeader, LibrarySetup);

        // Assert
        Assert.AreEqual('L001', LoanHeader."No.", 'Loan "No." should be set to next number from series.');
        Assert.AreEqual('LOAN', LoanHeader."No. Series", 'Loan "No. Series" should be set to the configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('LOAN'), 'GetNextNo should be invoked with the configured "Loan Nos.".');
    end;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesNotConfigured_ErrorsOnLoanNosTestField()
    var
        LoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := '';
        LibrarySetup.Insert();
        LoanHeader."No." := '';

        // Act
        asserterror LoanHeaderLogic.AssignNoFromSeries(LoanHeader, LibrarySetup);

        // Assert
        Assert.ExpectedError('Loan Nos.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "Loan Nos." is blank.');
    end;

    [Test]
    procedure AssignNoFromSeries_NoAlreadyAssigned_LeavesNoAndSeriesUntouchedAndDoesNotInvokeSeries()
    var
        LoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := 'LOAN';
        LibrarySetup.Insert();
        LoanHeader."No." := 'TYPED';
        LoanHeader."No. Series" := '';

        // Act
        LoanHeaderLogic.AssignNoFromSeries(LoanHeader, LibrarySetup);

        // Assert
        Assert.AreEqual('TYPED', LoanHeader."No.", 'Loan "No." must remain untouched when already assigned.');
        Assert.AreEqual('', LoanHeader."No. Series", 'Loan "No. Series" must remain untouched when "No." was already assigned.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "No." is already assigned.');
    end;

    [Test]
    procedure OnValidateNo_NoUnchanged_NoOpAndDoesNotInvokeSeries()
    var
        LoanHeader: Record "Loan Header" temporary;
        xLoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := 'LOAN';
        LibrarySetup.Insert();
        LoanHeader."No." := 'L001';
        LoanHeader."No. Series" := 'LOAN';
        xLoanHeader."No." := 'L001';
        xLoanHeader."No. Series" := 'LOAN';

        // Act
        LoanHeaderLogic.OnValidateNo(LoanHeader, xLoanHeader, LibrarySetup);

        // Assert
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "No." is unchanged.');
        Assert.AreEqual('LOAN', LoanHeader."No. Series", 'Loan "No. Series" must remain untouched when "No." is unchanged.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesConfigured_TestManualCalledAndSeriesCleared()
    var
        LoanHeader: Record "Loan Header" temporary;
        xLoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := 'LOAN';
        LibrarySetup.Insert();
        LoanHeader."No." := 'TYPED';
        LoanHeader."No. Series" := 'LOAN';
        xLoanHeader."No." := '';
        xLoanHeader."No. Series" := '';

        // Act
        LoanHeaderLogic.OnValidateNo(LoanHeader, xLoanHeader, LibrarySetup);

        // Assert
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('LOAN', 'TYPED'),
            'TestManual should be invoked with the configured series and the entered No.');
        Assert.AreEqual('', LoanHeader."No. Series", 'Loan "No. Series" should be cleared after manual entry.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesNotConfigured_ErrorsOnLoanNosTestField()
    var
        LoanHeader: Record "Loan Header" temporary;
        xLoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := '';
        LibrarySetup.Insert();
        LoanHeader."No." := 'TYPED';
        xLoanHeader."No." := '';

        // Act
        asserterror LoanHeaderLogic.OnValidateNo(LoanHeader, xLoanHeader, LibrarySetup);

        // Assert
        Assert.ExpectedError('Loan Nos.');
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "Loan Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserSelectsRelatedSeries_AssignsSelectedSeriesAndNextNoAndReturnsTrue()
    var
        LoanHeader: Record "Loan Header" temporary;
        xLoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := 'LOAN';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(true);
        Mock.Expect_LookupRelatedNoSeries_Parameters('PICK');
        Mock.Expect_GetNextNo('L002');
        xLoanHeader."No. Series" := 'HILITE';

        // Act
        Result := LoanHeaderLogic.AssistEdit(LoanHeader, xLoanHeader, LibrarySetup);

        // Assert
        Assert.IsTrue(Result, 'AssistEdit should return true when the user selects a series.');
        Assert.AreEqual('PICK', LoanHeader."No. Series", 'Loan "No. Series" should hold the picked series code.');
        Assert.AreEqual('L002', LoanHeader."No.", 'Loan "No." should be the next number from the picked series.');
        Assert.IsTrue(Mock.IsInvokedWith_LookupRelatedNoSeries('LOAN', 'HILITE', ''),
            'LookupRelatedNoSeries should be called with the configured series, the highlighted series, and a blank in/out value.');
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('LOAN'),
            'The 1-arg TestManual should be invoked with the configured "Loan Nos." after pick.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('PICK'),
            'GetNextNo should be invoked with the picked series code.');
    end;

    [Test]
    procedure AssistEdit_SeriesNotConfigured_ErrorsOnLoanNosTestField()
    var
        LoanHeader: Record "Loan Header" temporary;
        xLoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := '';
        LibrarySetup.Insert();

        // Act
        asserterror LoanHeaderLogic.AssistEdit(LoanHeader, xLoanHeader, LibrarySetup);

        // Assert
        Assert.ExpectedError('Loan Nos.');
        Assert.IsFalse(Mock.IsInvoked_LookupRelatedNoSeries(), 'LookupRelatedNoSeries must not be invoked when "Loan Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserCancelsLookup_LeavesLoanUntouchedAndReturnsFalse()
    var
        LoanHeader: Record "Loan Header" temporary;
        xLoanHeader: Record "Loan Header" temporary;
        LibrarySetup: Record "Library Setup" temporary;
        LoanHeaderLogic: Codeunit "Loan Header Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        ClearLastError();
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Loan Nos." := 'LOAN';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(false);
        LoanHeader."No." := 'EXISTING';
        LoanHeader."No. Series" := 'OLD';
        xLoanHeader."No. Series" := 'OLD';

        // Act
        Result := LoanHeaderLogic.AssistEdit(LoanHeader, xLoanHeader, LibrarySetup);

        // Assert
        Assert.IsFalse(Result, 'AssistEdit should return false when the user cancels.');
        Assert.AreEqual('EXISTING', LoanHeader."No.", 'Loan "No." must remain untouched on cancel.');
        Assert.AreEqual('OLD', LoanHeader."No. Series", 'Loan "No. Series" must remain untouched on cancel.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when the user cancels.');
    end;
}