namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99120 "Language Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OnDelete_NoBookUsesLanguage_DoesNotErrorAndLeavesBooksIntact()
    var
        Language: Record Language temporary;
        Book: Record Book temporary;
        LanguageLogic: Codeunit "Language Logic";
    begin
        // Arrange
        Language."Code" := 'EN';
        Book."No." := 'B001';
        Book."Language Code" := 'DE';
        Book."Author No." := 'EN';
        Book.Insert();
        Book."No." := 'B002';
        Book."Language Code" := 'FR';
        Book."Author No." := 'AUTH-2';
        Book.Insert();

        // Act
        LanguageLogic.OnDelete(Language, Book);

        // Assert
        Book.Reset();
        Assert.RecordCount(Book, 2);
        Assert.IsTrue(Book.Get('B001'), 'Book B001 must survive when its language does not match.');
        Assert.IsTrue(Book.Get('B002'), 'Book B002 must survive when its language does not match.');
    end;

    [Test]
    procedure OnDelete_BookUsesLanguage_ErrorsNamingThatLanguageAndBook()
    var
        Language: Record Language temporary;
        Book: Record Book temporary;
        LanguageLogic: Codeunit "Language Logic";
    begin
        // Arrange
        Language."Code" := 'EN';
        Book."No." := 'B999';
        Book."Language Code" := 'DE';
        Book."Author No." := 'AUTH-X';
        Book.Insert();
        Book."No." := 'B001';
        Book."Language Code" := 'EN';
        Book."Author No." := 'AUTH-Y';
        Book.Insert();

        // Act
        asserterror LanguageLogic.OnDelete(Language, Book);

        // Assert
        Assert.ExpectedError('You cannot delete Language EN because it is used on Book B001.');
    end;
}
