namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99170 "Book Jnl. Template Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure EnsureDefault_DefaultRowExists_LoadsStoredFieldValuesOntoParameter()
    var
        BookJournalTemplate: Record "Book Journal Template" temporary;
        SUT: Codeunit "Book Journal Template Logic";
    begin
        // Arrange
        BookJournalTemplate.Name := 'DEFAULT';
        BookJournalTemplate.Description := 'Pre-existing';
        BookJournalTemplate.Insert();
        Clear(BookJournalTemplate);

        // Act
        SUT.EnsureDefault(BookJournalTemplate);

        // Assert
        Assert.AreEqual('DEFAULT', BookJournalTemplate.Name, 'Name should be loaded from the existing default row.');
        Assert.AreEqual('Pre-existing', BookJournalTemplate.Description, 'Description from the existing default row should be surfaced.');
        BookJournalTemplate.Reset();
        Assert.RecordCount(BookJournalTemplate, 1);
    end;

    [Test]
    procedure EnsureDefault_NoDefaultRow_InsertsRowKeyedDEFAULT()
    var
        BookJournalTemplate: Record "Book Journal Template" temporary;
        SUT: Codeunit "Book Journal Template Logic";
    begin
        // Arrange
        BookJournalTemplate.Name := 'OTHER';
        BookJournalTemplate.Insert();
        Clear(BookJournalTemplate);

        // Act
        SUT.EnsureDefault(BookJournalTemplate);

        // Assert
        Assert.AreEqual('DEFAULT', BookJournalTemplate.Name, 'EnsureDefault must populate Name with DEFAULT after insert.');
        BookJournalTemplate.Reset();
        Assert.RecordCount(BookJournalTemplate, 2);
        Assert.IsTrue(BookJournalTemplate.Get('DEFAULT'), 'A row keyed DEFAULT should have been inserted.');
        Assert.IsTrue(BookJournalTemplate.Get('OTHER'), 'Pre-existing OTHER row must be left intact.');
    end;
}
