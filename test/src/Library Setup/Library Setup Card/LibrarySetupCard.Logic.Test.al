namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99160 "Library Setup Card Logic Test" implements ILibrarySetup
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        CapturedFiltersOnGetOrInsert: Text;
        GetOrInsertCallCount: Integer;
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
        Assert.AreEqual(1, Stub.GetGetOrInsertCallCount(),
            'OnOpenPage must delegate to GetOrInsert so the filter capture is meaningful.');
        Assert.AreEqual('', Stub.GetCapturedFiltersOnGetOrInsert(),
            'OnOpenPage must Reset() the record before delegating to GetOrInsert.');
    end;

    [Test]
    procedure OnOpenPage_StubProvidesRecord_DelegatesToGetOrInsertAndSurfacesItsOutput()
    var
        LibrarySetup: Record "Library Setup" temporary;
        LibrarySetupCardLogic: Codeunit "Library Setup Card Logic";
        Stub: Codeunit "Library Setup Card Logic Test";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Stub.ConfigureGetOrInsertResponse('SEEDED', 17, 4);
        Factory.Implement(Stub);
        LibrarySetup."Primary Key" := 'CALLER';
        LibrarySetup."Default Loan Duration (Days)" := 99;
        LibrarySetup."Max Active Loans Per Member" := -1;

        // Act
        LibrarySetupCardLogic.OnOpenPage(LibrarySetup);

        // Assert
        Assert.AreEqual(1, Stub.GetGetOrInsertCallCount(),
            'OnOpenPage must delegate exactly once to ILibrarySetup.GetOrInsert.');
        Assert.AreEqual(0, Stub.GetOnDeleteCallCount(),
            'OnOpenPage must not invoke ILibrarySetup.OnDelete.');
        Assert.AreEqual('SEEDED', LibrarySetup."Primary Key",
            'Primary Key from GetOrInsert was not surfaced on the caller''s record.');
        Assert.AreEqual(17, LibrarySetup."Default Loan Duration (Days)",
            'Default Loan Duration from GetOrInsert was not surfaced on the caller''s record.');
        Assert.AreEqual(4, LibrarySetup."Max Active Loans Per Member",
            'Max Active Loans from GetOrInsert was not surfaced on the caller''s record.');
    end;

    // --- ILibrarySetup stub implementation (recording double) ---

    procedure OnDelete(var LibrarySetup: Record "Library Setup")
    begin
        OnDeleteCallCount += 1;
    end;

    procedure GetOrInsert(var LibrarySetup: Record "Library Setup")
    begin
        GetOrInsertCallCount += 1;
        CapturedFiltersOnGetOrInsert := LibrarySetup.GetFilters();
        LibrarySetup."Primary Key" := ResponsePrimaryKey;
        LibrarySetup."Default Loan Duration (Days)" := ResponseLoanDuration;
        LibrarySetup."Max Active Loans Per Member" := ResponseMaxActiveLoans;
    end;

    // --- Stub configuration / inspection helpers (called by the test bodies) ---

    internal procedure ConfigureGetOrInsertResponse(PrimaryKey: Code[10]; LoanDuration: Integer; MaxActiveLoans: Integer)
    begin
        ResponsePrimaryKey := PrimaryKey;
        ResponseLoanDuration := LoanDuration;
        ResponseMaxActiveLoans := MaxActiveLoans;
    end;

    internal procedure GetCapturedFiltersOnGetOrInsert(): Text
    begin
        exit(CapturedFiltersOnGetOrInsert);
    end;

    internal procedure GetGetOrInsertCallCount(): Integer
    begin
        exit(GetOrInsertCallCount);
    end;

    internal procedure GetOnDeleteCallCount(): Integer
    begin
        exit(OnDeleteCallCount);
    end;
}
