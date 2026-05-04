namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99180 "Book Journal Batch Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure EnsureDefault_DefaultBatchExistsForTemplate_LoadsStoredFieldValuesOntoParameter()
    var
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Batch Logic";
    begin
        // Arrange
        BookJournalBatch."Journal Template Name" := 'DEFAULT';
        BookJournalBatch.Name := 'DEFAULT';
        BookJournalBatch.Description := 'Pre-existing';
        BookJournalBatch.Insert();
        Clear(BookJournalBatch);

        // Act
        SUT.EnsureDefault(BookJournalBatch, 'DEFAULT');

        // Assert
        Assert.AreEqual('DEFAULT', BookJournalBatch."Journal Template Name", 'Template Name should be loaded from the existing default row.');
        Assert.AreEqual('DEFAULT', BookJournalBatch.Name, 'Name should be loaded from the existing default row.');
        Assert.AreEqual('Pre-existing', BookJournalBatch.Description, 'Description from the existing default row should be surfaced.');
        BookJournalBatch.Reset();
        Assert.RecordCount(BookJournalBatch, 1);
    end;

    [Test]
    procedure EnsureDefault_NoDefaultBatchForTemplate_InsertsRowUnderThatTemplate()
    var
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Batch Logic";
    begin
        // Arrange
        BookJournalBatch."Journal Template Name" := 'OTHER';
        BookJournalBatch.Name := 'DEFAULT';
        BookJournalBatch.Insert();
        Clear(BookJournalBatch);

        // Act
        SUT.EnsureDefault(BookJournalBatch, 'DEFAULT');

        // Assert
        Assert.AreEqual('DEFAULT', BookJournalBatch."Journal Template Name", 'EnsureDefault must scope the new batch to the supplied template.');
        Assert.AreEqual('DEFAULT', BookJournalBatch.Name, 'EnsureDefault must populate Name with DEFAULT after insert.');
        BookJournalBatch.Reset();
        Assert.RecordCount(BookJournalBatch, 2);
        Assert.IsTrue(BookJournalBatch.Get('DEFAULT', 'DEFAULT'), 'DEFAULT batch under DEFAULT template must exist after EnsureDefault.');
        Assert.IsTrue(BookJournalBatch.Get('OTHER', 'DEFAULT'), 'Pre-existing batch under OTHER template must be left intact.');
    end;
}
