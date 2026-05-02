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
}
