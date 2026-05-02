namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99150 "Library Setup Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OnDelete_AnyRecord_RaisesCannotDeleteSetupError()
    var
        LibrarySetup: Record "Library Setup" temporary;
        LibrarySetupLogic: Codeunit "Library Setup Logic";
    begin
        // Arrange
        LibrarySetup."Primary Key" := 'ANY';

        // Act
        asserterror LibrarySetupLogic.OnDelete(LibrarySetup);

        // Assert
        Assert.ExpectedError('The Library Setup record cannot be deleted.');
    end;

    [Test]
    procedure GetRecordOnce_PrimaryKeyAlreadyPopulated_LeavesRecordAndStoreUntouched()
    var
        LibrarySetup: Record "Library Setup" temporary;
        LibrarySetupLogic: Codeunit "Library Setup Logic";
    begin
        // Arrange
        LibrarySetup."Primary Key" := 'EXISTING';
        LibrarySetup."Default Loan Duration (Days)" := 14;
        LibrarySetup."Max Active Loans Per Member" := 5;

        // Act
        LibrarySetupLogic.GetRecordOnce(LibrarySetup);

        // Assert
        Assert.AreEqual('EXISTING', LibrarySetup."Primary Key", 'Primary Key should remain unchanged when already populated.');
        Assert.AreEqual(14, LibrarySetup."Default Loan Duration (Days)", 'Default Loan Duration should not be reset by Init when early-exit applies.');
        Assert.AreEqual(5, LibrarySetup."Max Active Loans Per Member", 'Max Active Loans should not be reset by Init when early-exit applies.');
        LibrarySetup.Reset();
        Assert.RecordCount(LibrarySetup, 0);
    end;

    [Test]
    procedure GetRecordOnce_EmptyKeyAndStoredRecordExists_LoadsStoredFieldValuesOntoParameter()
    var
        LibrarySetup: Record "Library Setup" temporary;
        LibrarySetupLogic: Codeunit "Library Setup Logic";
    begin
        // Arrange
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Default Loan Duration (Days)" := 21;
        LibrarySetup."Max Active Loans Per Member" := 7;
        LibrarySetup.Insert();
        Clear(LibrarySetup);

        // Act
        LibrarySetupLogic.GetRecordOnce(LibrarySetup);

        // Assert
        Assert.AreEqual('', LibrarySetup."Primary Key", 'Primary Key should be the empty key after Get.');
        Assert.AreEqual(21, LibrarySetup."Default Loan Duration (Days)", 'Default Loan Duration should be loaded from the stored row.');
        Assert.AreEqual(7, LibrarySetup."Max Active Loans Per Member", 'Max Active Loans should be loaded from the stored row.');
        LibrarySetup.Reset();
        Assert.RecordCount(LibrarySetup, 1);
    end;

    [Test]
    procedure GetRecordOnce_EmptyKeyAndNoStoredRecord_InsertsNewRowKeyedByEmptyString()
    var
        LibrarySetup: Record "Library Setup" temporary;
        LibrarySetupLogic: Codeunit "Library Setup Logic";
    begin
        // Arrange
        LibrarySetup."Primary Key" := '';

        // Act
        LibrarySetupLogic.GetRecordOnce(LibrarySetup);

        // Assert
        LibrarySetup.Reset();
        Assert.RecordCount(LibrarySetup, 1);
        Assert.IsTrue(LibrarySetup.Get(''), 'A row keyed by the empty string should have been inserted.');
    end;
}
