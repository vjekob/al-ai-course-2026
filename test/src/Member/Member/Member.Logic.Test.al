namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99130 "Member Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OnInsert_MemberSinceIsBlank_AssignsExactCurrentDate()
    var
        Member: Record Member temporary;
        MemberLogic: Codeunit "Member Logic";
        CurrentDate: Date;
    begin
        // Arrange
        CurrentDate := DMY2Date(15, 6, 2024);
        Member."No." := 'M001';
        Member."Member Since" := 0D;

        // Act
        MemberLogic.OnInsert(Member, CurrentDate);

        // Assert
        Assert.AreEqual(DMY2Date(15, 6, 2024), Member."Member Since", 'Member Since must be set to the supplied CurrentDate when blank.');
    end;

    [Test]
    procedure OnInsert_MemberSinceAlreadySet_PreservesExistingDate()
    var
        Member: Record Member temporary;
        MemberLogic: Codeunit "Member Logic";
        CurrentDate: Date;
    begin
        // Arrange
        CurrentDate := DMY2Date(15, 6, 2024);
        Member."No." := 'M002';
        Member."Member Since" := DMY2Date(1, 1, 2020);

        // Act
        MemberLogic.OnInsert(Member, CurrentDate);

        // Assert
        Assert.AreEqual(DMY2Date(1, 1, 2020), Member."Member Since", 'Member Since must remain unchanged when it already has a value.');
    end;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesConfigured_AssignsNextNoAndStoresSeriesCode()
    var
        Member: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := 'MEM';
        LibrarySetup.Insert();
        Mock.Expect_GetNextNo('M001');
        Member."No." := '';

        // Act
        MemberLogic.AssignNoFromSeries(Member, LibrarySetup);

        // Assert
        Assert.AreEqual('M001', Member."No.", 'Member "No." should be set to next number from series.');
        Assert.AreEqual('MEM', Member."No. Series", 'Member "No. Series" should be set to the configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('MEM'), 'GetNextNo should be invoked with the configured "Member Nos.".');
    end;

    [Test]
    procedure AssignNoFromSeries_NoIsBlankAndSeriesNotConfigured_ErrorsOnMemberNosTestField()
    var
        Member: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := '';
        LibrarySetup.Insert();
        Member."No." := '';

        // Act
        asserterror MemberLogic.AssignNoFromSeries(Member, LibrarySetup);

        // Assert
        Assert.ExpectedError('Member Nos.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "Member Nos." is blank.');
    end;

    [Test]
    procedure AssignNoFromSeries_NoAlreadyAssigned_LeavesNoAndSeriesUntouchedAndDoesNotInvokeSeries()
    var
        Member: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := 'MEM';
        LibrarySetup.Insert();
        Member."No." := 'TYPED';
        Member."No. Series" := '';

        // Act
        MemberLogic.AssignNoFromSeries(Member, LibrarySetup);

        // Assert
        Assert.AreEqual('TYPED', Member."No.", 'Member "No." must remain untouched when already assigned.');
        Assert.AreEqual('', Member."No. Series", 'Member "No. Series" must remain untouched when "No." was already assigned.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "No." is already assigned.');
    end;

    [Test]
    procedure OnValidateNo_NoUnchanged_NoOpAndDoesNotInvokeSeries()
    var
        Member: Record Member temporary;
        xMember: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := 'MEM';
        LibrarySetup.Insert();
        Member."No." := 'M001';
        Member."No. Series" := 'MEM';
        xMember."No." := 'M001';
        xMember."No. Series" := 'MEM';

        // Act
        MemberLogic.OnValidateNo(Member, xMember, LibrarySetup);

        // Assert
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "No." is unchanged.');
        Assert.AreEqual('MEM', Member."No. Series", 'Member "No. Series" must remain untouched when "No." is unchanged.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesConfigured_TestManualCalledAndSeriesCleared()
    var
        Member: Record Member temporary;
        xMember: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := 'MEM';
        LibrarySetup.Insert();
        Member."No." := 'TYPED';
        Member."No. Series" := 'MEM';
        xMember."No." := '';
        xMember."No. Series" := '';

        // Act
        MemberLogic.OnValidateNo(Member, xMember, LibrarySetup);

        // Assert
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('MEM', 'TYPED'),
            'TestManual should be invoked with the configured series and the entered No.');
        Assert.AreEqual('', Member."No. Series", 'Member "No. Series" should be cleared after manual entry.');
    end;

    [Test]
    procedure OnValidateNo_NoChangedAndSeriesNotConfigured_ErrorsOnMemberNosTestField()
    var
        Member: Record Member temporary;
        xMember: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := '';
        LibrarySetup.Insert();
        Member."No." := 'TYPED';
        xMember."No." := '';

        // Act
        asserterror MemberLogic.OnValidateNo(Member, xMember, LibrarySetup);

        // Assert
        Assert.ExpectedError('Member Nos.');
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "Member Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserSelectsRelatedSeries_AssignsSelectedSeriesAndNextNoAndReturnsTrue()
    var
        Member: Record Member temporary;
        xMember: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := 'MEM';
        LibrarySetup.Insert();
        xMember."No. Series" := 'MEM';
        Mock.Expect_LookupRelatedNoSeries(true);
        Mock.Expect_LookupRelatedNoSeries_Parameters('MEM2');
        Mock.Expect_GetNextNo('M001');

        // Act
        Result := MemberLogic.AssistEdit(Member, xMember, LibrarySetup);

        // Assert
        Assert.IsTrue(Result, 'AssistEdit should return true when user picks a series.');
        Assert.AreEqual('MEM2', Member."No. Series", 'Member "No. Series" should be set to the picked series.');
        Assert.AreEqual('M001', Member."No.", 'Member "No." should be set to the next number from the picked series.');
        Assert.IsTrue(Mock.IsInvokedWith_LookupRelatedNoSeries('MEM', 'MEM', ''),
            'LookupRelatedNoSeries should be invoked with the configured series and the current No. Series.');
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('MEM'),
            'TestManual (1-arg) should be invoked with the configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('MEM2'),
            'GetNextNo should be invoked with the picked series.');
    end;

    [Test]
    procedure AssistEdit_SeriesNotConfigured_ErrorsOnMemberNosTestField()
    var
        Member: Record Member temporary;
        xMember: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := '';
        LibrarySetup.Insert();

        // Act
        asserterror MemberLogic.AssistEdit(Member, xMember, LibrarySetup);

        // Assert
        Assert.ExpectedError('Member Nos.');
        Assert.IsFalse(Mock.IsInvoked_LookupRelatedNoSeries(), 'LookupRelatedNoSeries must not be invoked when "Member Nos." is blank.');
    end;

    [Test]
    procedure AssistEdit_UserCancelsLookup_LeavesEntityUntouchedAndReturnsFalse()
    var
        Member: Record Member temporary;
        xMember: Record Member temporary;
        LibrarySetup: Record "Library Setup" temporary;
        MemberLogic: Codeunit "Member Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        LibrarySetup."Primary Key" := '';
        LibrarySetup."Member Nos." := 'MEM';
        LibrarySetup.Insert();
        Mock.Expect_LookupRelatedNoSeries(false);
        Member."No." := '';
        Member."No. Series" := '';

        // Act
        Result := MemberLogic.AssistEdit(Member, xMember, LibrarySetup);

        // Assert
        Assert.IsFalse(Result, 'AssistEdit should return false when user cancels.');
        Assert.AreEqual('', Member."No.", 'Member "No." must remain untouched after cancel.');
        Assert.AreEqual('', Member."No. Series", 'Member "No. Series" must remain untouched after cancel.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when user cancels.');
    end;
}
