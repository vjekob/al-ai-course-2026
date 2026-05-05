namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99190 "Book Journal Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OpenJournal_AnyState_DelegatesEnsureDefaultAndPropagatesNamesAndAppliesFilter()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Logic";
        TemplateMock: Codeunit "Book Journal Template Mock";
        BatchMock: Codeunit "Book Journal Batch Mock";
        Factory: Codeunit Factory;
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];
    begin
        // Arrange
        Factory.Implement(TemplateMock);
        Factory.Implement(BatchMock);
        BookJournalTemplate.Name := 'TPL';
        BookJournalBatch.Name := 'BAT';

        // Act
        SUT.OpenJournal(BookJournalLine, BookJournalTemplate, BookJournalBatch, CurrentTemplateName, CurrentBatchName);

        // Assert
        Assert.IsTrue(TemplateMock.IsInvoked_EnsureDefault(),
            'OpenJournal must delegate to IBookJournalTemplate.EnsureDefault.');
        Assert.IsTrue(BatchMock.IsInvokedWith_EnsureDefault('TPL'),
            'OpenJournal must delegate to IBookJournalBatch.EnsureDefault with the template name.');
        Assert.AreEqual('TPL', CurrentTemplateName, 'CurrentTemplateName should mirror BookJournalTemplate.Name.');
        Assert.AreEqual('BAT', CurrentBatchName, 'CurrentBatchName should mirror BookJournalBatch.Name.');
        BookJournalLine.FilterGroup(2);
        Assert.AreEqual('TPL', BookJournalLine.GetFilter("Journal Template Name"),
            'OpenJournal must constrain Book Journal Line to the resolved template at filter group 2.');
        Assert.AreEqual('BAT', BookJournalLine.GetFilter("Journal Batch Name"),
            'OpenJournal must constrain Book Journal Line to the resolved batch at filter group 2.');
    end;

    [Test]
    procedure PrepareBatchPicker_AnyTemplateAndBatchName_FiltersBatchToTemplateAndPositionsAtCurrent()
    var
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Logic";
    begin
        // Act
        SUT.PrepareBatchPicker(BookJournalBatch, 'TPL', 'BAT');

        // Assert
        Assert.AreEqual('TPL', BookJournalBatch.GetFilter("Journal Template Name"),
            'PrepareBatchPicker must restrict the lookup to the supplied template.');
        Assert.AreEqual('TPL', BookJournalBatch."Journal Template Name",
            'PrepareBatchPicker must position the lookup record on the supplied template.');
        Assert.AreEqual('BAT', BookJournalBatch.Name,
            'PrepareBatchPicker must position the lookup record on the supplied batch.');
    end;

    [Test]
    procedure LookupBatch_UserCancels_LeavesCurrentNamesAndFilterUnchanged()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Logic";
        PageRunnerMock: Codeunit "PageRunner Mock";
        Factory: Codeunit Factory;
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];
    begin
        // Arrange
        Factory.Implement(PageRunnerMock);
        PageRunnerMock.Expect_RunJournalBatchPage(Action::Cancel);
        CurrentTemplateName := 'TPL';
        CurrentBatchName := 'BAT';

        // Act
        SUT.LookupBatch(BookJournalLine, CurrentTemplateName, CurrentBatchName);

        // Assert
        Assert.AreEqual('TPL', CurrentTemplateName, 'LookupBatch must keep current template when lookup is canceled.');
        Assert.AreEqual('BAT', CurrentBatchName, 'LookupBatch must keep current batch when lookup is canceled.');
        Assert.IsTrue(PageRunnerMock.IsInvoked_RunJournalBatchPage(), 'LookupBatch must invoke RunJournalBatchPage.');
        BookJournalLine.FilterGroup(2);
        Assert.AreEqual('', BookJournalLine.GetFilter("Journal Template Name"),
            'LookupBatch must not apply picked-batch filter when lookup is canceled.');
        Assert.AreEqual('', BookJournalLine.GetFilter("Journal Batch Name"),
            'LookupBatch must not apply picked-batch filter when lookup is canceled.');
    end;

    [Test]
    procedure LookupBatch_UserSelectsBatch_UpdatesCurrentNamesAndAppliesPickedFilter()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Logic";
        PageRunnerMock: Codeunit "PageRunner Mock";
        Factory: Codeunit Factory;
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];
    begin
        // Arrange
        Factory.Implement(PageRunnerMock);
        PageRunnerMock.Expect_RunJournalBatchPage(Action::LookupOK);
        CurrentTemplateName := 'TPL';
        CurrentBatchName := 'BAT';

        // Act
        SUT.LookupBatch(BookJournalLine, CurrentTemplateName, CurrentBatchName);

        // Assert
        Assert.AreEqual('TPL', CurrentTemplateName, 'LookupBatch should keep current template when picked batch is unchanged.');
        Assert.AreEqual('BAT', CurrentBatchName, 'LookupBatch should keep current batch when picked batch is unchanged.');
        Assert.IsTrue(PageRunnerMock.IsInvoked_RunJournalBatchPage(), 'LookupBatch must invoke RunJournalBatchPage.');
        BookJournalLine.FilterGroup(2);
        Assert.AreEqual('TPL', BookJournalLine.GetFilter("Journal Template Name"),
            'LookupBatch must apply picked template filter on success.');
        Assert.AreEqual('BAT', BookJournalLine.GetFilter("Journal Batch Name"),
            'LookupBatch must apply picked batch filter on success.');
    end;

    [Test]
    procedure ApplyPickedBatch_BatchHoldsTemplateAndName_PropagatesNamesAndAppliesFilter()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Logic";
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];
    begin
        // Arrange
        BookJournalBatch."Journal Template Name" := 'PICKT';
        BookJournalBatch.Name := 'PICKB';
        CurrentTemplateName := 'OLDT';
        CurrentBatchName := 'OLDB';

        // Act
        SUT.ApplyPickedBatch(BookJournalLine, BookJournalBatch, CurrentTemplateName, CurrentBatchName);

        // Assert
        Assert.AreEqual('PICKT', CurrentTemplateName, 'CurrentTemplateName should be replaced with the picked batch''s template.');
        Assert.AreEqual('PICKB', CurrentBatchName, 'CurrentBatchName should be replaced with the picked batch''s name.');
        BookJournalLine.FilterGroup(2);
        Assert.AreEqual('PICKT', BookJournalLine.GetFilter("Journal Template Name"),
            'ApplyPickedBatch must constrain Book Journal Line to the picked template.');
        Assert.AreEqual('PICKB', BookJournalLine.GetFilter("Journal Batch Name"),
            'ApplyPickedBatch must constrain Book Journal Line to the picked batch.');
    end;

    [Test]
    procedure ValidateBatch_BatchExists_AppliesFilterMatchingTypedNames()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Logic";
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];
    begin
        // Arrange
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch.Insert();
        CurrentTemplateName := 'TPL';
        CurrentBatchName := 'BAT';

        // Act
        SUT.ValidateBatch(BookJournalLine, BookJournalBatch, CurrentTemplateName, CurrentBatchName);

        // Assert
        BookJournalLine.FilterGroup(2);
        Assert.AreEqual('TPL', BookJournalLine.GetFilter("Journal Template Name"),
            'ValidateBatch must constrain Book Journal Line to the typed template.');
        Assert.AreEqual('BAT', BookJournalLine.GetFilter("Journal Batch Name"),
            'ValidateBatch must constrain Book Journal Line to the typed batch.');
    end;

    [Test]
    procedure ValidateBatch_BatchMissing_RaisesGetError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Logic";
        CurrentTemplateName: Code[10];
        CurrentBatchName: Code[10];
    begin
        // Arrange
        CurrentTemplateName := 'TPL';
        CurrentBatchName := 'BAT';

        // Act
        asserterror SUT.ValidateBatch(BookJournalLine, BookJournalBatch, CurrentTemplateName, CurrentBatchName);

        // Assert
        Assert.ExpectedError('Book Journal Batch');
    end;

    [Test]
    procedure PostBatch_AnyCurrentBatch_DelegatesToBookJournalPostBatchService()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Logic";
        PostBatchMock: Codeunit "Book Journal Post Batch Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostBatchMock);

        // Act
        SUT.PostBatch(BookJournalLine, 'TPL', 'BAT');

        // Assert
        Assert.IsTrue(PostBatchMock.IsInvokedWith_Post('TPL', 'BAT'),
            'PostBatch must delegate to IBookJournalPostBatch through Factory with current template and batch.');
        BookJournalLine.FilterGroup(2);
        Assert.AreEqual('TPL', BookJournalLine.GetFilter("Journal Template Name"),
            'PostBatch must apply journal template filter after delegating posting.');
        Assert.AreEqual('BAT', BookJournalLine.GetFilter("Journal Batch Name"),
            'PostBatch must apply journal batch filter after delegating posting.');
    end;
}
