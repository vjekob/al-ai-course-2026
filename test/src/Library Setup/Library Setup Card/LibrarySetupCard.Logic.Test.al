namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99160 "Library Setup Card Logic Test" implements ILibrarySetup
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        CapturedFiltersOnGetRecordOnce: Text;
        GetRecordOnceCallCount: Integer;
        OnDeleteCallCount: Integer;
        ResponsePrimaryKey: Code[10];
        ResponseLoanDuration: Integer;
        ResponseMaxActiveLoans: Integer;

    [Test]
    procedure OnOpenPage_RecordHasFilters_ResetsRecordBeforeDelegating()
    var
        LibrarySetup: Record "Library Setup" temporary;
        LibrarySetupCardLogic: Codeunit "Library Setup Card Logic";
        Stub: Codeunit "Library Setup Card Logic Test";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Stub);
        LibrarySetup.SetRange("Primary Key", 'NONEMPTY');
        LibrarySetup.SetFilter("Default Loan Duration (Days)", '>0');

        // Act
        LibrarySetupCardLogic.OnOpenPage(LibrarySetup);

        // Assert
        Assert.AreEqual(1, Stub.GetGetRecordOnceCallCount(),
            'OnOpenPage must delegate to GetRecordOnce so the filter capture is meaningful.');
        Assert.AreEqual('', Stub.GetCapturedFiltersOnGetRecordOnce(),
            'OnOpenPage must Reset() the record before delegating to GetRecordOnce.');
    end;

    [Test]
    procedure OnOpenPage_StubProvidesRecord_DelegatesToGetRecordOnceAndSurfacesItsOutput()
    var
        LibrarySetup: Record "Library Setup" temporary;
        LibrarySetupCardLogic: Codeunit "Library Setup Card Logic";
        Stub: Codeunit "Library Setup Card Logic Test";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Stub.ConfigureGetRecordOnceResponse('SEEDED', 17, 4);
        Factory.Implement(Stub);
        LibrarySetup."Primary Key" := 'CALLER';
        LibrarySetup."Default Loan Duration (Days)" := 99;
        LibrarySetup."Max Active Loans Per Member" := -1;

        // Act
        LibrarySetupCardLogic.OnOpenPage(LibrarySetup);

        // Assert
        Assert.AreEqual(1, Stub.GetGetRecordOnceCallCount(),
            'OnOpenPage must delegate exactly once to ILibrarySetup.GetRecordOnce.');
        Assert.AreEqual(0, Stub.GetOnDeleteCallCount(),
            'OnOpenPage must not invoke ILibrarySetup.OnDelete.');
        Assert.AreEqual('SEEDED', LibrarySetup."Primary Key",
            'Primary Key from GetRecordOnce was not surfaced on the caller''s record.');
        Assert.AreEqual(17, LibrarySetup."Default Loan Duration (Days)",
            'Default Loan Duration from GetRecordOnce was not surfaced on the caller''s record.');
        Assert.AreEqual(4, LibrarySetup."Max Active Loans Per Member",
            'Max Active Loans from GetRecordOnce was not surfaced on the caller''s record.');
    end;

    // --- ILibrarySetup stub implementation (recording double) ---

    procedure OnDelete(var LibrarySetup: Record "Library Setup")
    begin
        OnDeleteCallCount += 1;
    end;

    procedure GetRecordOnce(var LibrarySetup: Record "Library Setup")
    begin
        GetRecordOnceCallCount += 1;
        CapturedFiltersOnGetRecordOnce := LibrarySetup.GetFilters();
        LibrarySetup."Primary Key" := ResponsePrimaryKey;
        LibrarySetup."Default Loan Duration (Days)" := ResponseLoanDuration;
        LibrarySetup."Max Active Loans Per Member" := ResponseMaxActiveLoans;
    end;

    // --- Stub configuration / inspection helpers (called by the test bodies) ---

    internal procedure ConfigureGetRecordOnceResponse(PrimaryKey: Code[10]; LoanDuration: Integer; MaxActiveLoans: Integer)
    begin
        ResponsePrimaryKey := PrimaryKey;
        ResponseLoanDuration := LoanDuration;
        ResponseMaxActiveLoans := MaxActiveLoans;
    end;

    internal procedure GetCapturedFiltersOnGetRecordOnce(): Text
    begin
        exit(CapturedFiltersOnGetRecordOnce);
    end;

    internal procedure GetGetRecordOnceCallCount(): Integer
    begin
        exit(GetRecordOnceCallCount);
    end;

    internal procedure GetOnDeleteCallCount(): Integer
    begin
        exit(OnDeleteCallCount);
    end;
}
