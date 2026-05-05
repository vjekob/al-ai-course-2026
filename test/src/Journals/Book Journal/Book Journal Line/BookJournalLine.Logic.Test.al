namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99200 "Book Journal Line Logic Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure AssignNoFromSeries_DocumentNoIsBlankAndBatchEmptyAndSeriesConfigured_AssignsNextNoAndStoresSeriesCode()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        LastBookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        Mock.Expect_GetNextNo('D001');
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := '';

        // Act
        SUT.AssignNoFromSeries(BookJournalLine, BookJournalBatch, LastBookJournalLine);

        // Assert
        Assert.AreEqual('D001', BookJournalLine."Document No.", 'Line "Document No." should be set to next number from series.');
        Assert.AreEqual('JNL', BookJournalLine."No. Series", 'Line "No. Series" should be set to the batch''s configured series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('JNL'), 'GetNextNo should be invoked with the batch''s "No. Series".');
    end;

    [Test]
    procedure AssignNoFromSeries_DocumentNoIsBlankAndBatchEmptyAndSeriesNotConfigured_ErrorsOnNoSeriesTestField()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        LastBookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := '';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := '';

        // Act
        asserterror SUT.AssignNoFromSeries(BookJournalLine, BookJournalBatch, LastBookJournalLine);

        // Assert
        Assert.ExpectedError('No. Series');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when batch "No. Series" is blank.');
    end;

    [Test]
    procedure AssignNoFromSeries_DocumentNoAlreadyAssigned_LeavesDocumentNoAndSeriesUntouchedAndDoesNotInvokeSeries()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        LastBookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := 'TYPED';
        BookJournalLine."No. Series" := '';

        // Act
        SUT.AssignNoFromSeries(BookJournalLine, BookJournalBatch, LastBookJournalLine);

        // Assert
        Assert.AreEqual('TYPED', BookJournalLine."Document No.", 'Line "Document No." must remain untouched when already assigned.');
        Assert.AreEqual('', BookJournalLine."No. Series", 'Line "No. Series" must remain untouched when "Document No." was already assigned.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when "Document No." is already assigned.');
    end;

    [Test]
    procedure AssignNoFromSeries_DocumentNoIsBlankAndPreviousLineHasBlankDocumentNo_FallsThroughToSeriesAndAssignsNextNo()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        LastBookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        LastBookJournalLine."Journal Template Name" := 'TPL';
        LastBookJournalLine."Journal Batch Name" := 'BAT';
        LastBookJournalLine."Line No." := 10000;
        LastBookJournalLine."Document No." := '';
        LastBookJournalLine."No. Series" := '';
        LastBookJournalLine.Insert();
        Mock.Expect_GetNextNo('D001');
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := '';

        // Act
        SUT.AssignNoFromSeries(BookJournalLine, BookJournalBatch, LastBookJournalLine);

        // Assert
        Assert.AreEqual('D001', BookJournalLine."Document No.", 'Line "Document No." should be assigned from series when previous line has blank Document No.');
        Assert.AreEqual('JNL', BookJournalLine."No. Series", 'Line "No. Series" should be the batch''s configured series when previous line has blank Document No.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('JNL'), 'GetNextNo should be invoked with the batch''s "No. Series" when previous line has blank Document No.');
    end;

    [Test]
    procedure AssignNoFromSeries_DocumentNoIsBlankAndPreviousLineExists_InheritsDocumentNoAndSeriesAndDoesNotInvokeSeries()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        LastBookJournalLine: Record "Book Journal Line" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        LastBookJournalLine."Journal Template Name" := 'TPL';
        LastBookJournalLine."Journal Batch Name" := 'BAT';
        LastBookJournalLine."Line No." := 10000;
        LastBookJournalLine."Document No." := 'PREV';
        LastBookJournalLine."No. Series" := 'JNL';
        LastBookJournalLine.Insert();
        LastBookJournalLine."Journal Template Name" := 'OTHER';
        LastBookJournalLine."Journal Batch Name" := 'OTHER';
        LastBookJournalLine."Line No." := 20000;
        LastBookJournalLine."Document No." := 'WRONG';
        LastBookJournalLine."No. Series" := 'WRONG';
        LastBookJournalLine.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := '';

        // Act
        SUT.AssignNoFromSeries(BookJournalLine, BookJournalBatch, LastBookJournalLine);

        // Assert
        Assert.AreEqual('PREV', BookJournalLine."Document No.", 'Line "Document No." should inherit the previous line''s Document No.');
        Assert.AreEqual('JNL', BookJournalLine."No. Series", 'Line "No. Series" should inherit the previous line''s No. Series.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when a previous line in the batch already has a Document No.');
    end;

    [Test]
    procedure OnValidateDocumentNo_DocumentNoUnchanged_NoOpAndDoesNotInvokeSeries()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        xBookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."No. Series" := 'JNL';
        xBookJournalLine."Document No." := 'D001';
        xBookJournalLine."No. Series" := 'JNL';

        // Act
        SUT.OnValidateDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch);

        // Assert
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when "Document No." is unchanged.');
        Assert.AreEqual('JNL', BookJournalLine."No. Series", 'Line "No. Series" must remain untouched when "Document No." is unchanged.');
    end;

    [Test]
    procedure OnValidateDocumentNo_DocumentNoChangedAndSeriesConfigured_TestManualCalledAndSeriesCleared()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        xBookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := 'TYPED';
        BookJournalLine."No. Series" := 'JNL';
        xBookJournalLine."Journal Template Name" := 'TPL';
        xBookJournalLine."Journal Batch Name" := 'BAT';
        xBookJournalLine."Document No." := '';
        xBookJournalLine."No. Series" := '';

        // Act
        SUT.OnValidateDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch);

        // Assert
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('JNL', 'TYPED'),
            'TestManual should be invoked with the batch series and the entered Document No.');
        Assert.AreEqual('', BookJournalLine."No. Series", 'Line "No. Series" should be cleared after manual entry.');
    end;

    [Test]
    procedure OnValidateDocumentNo_DocumentNoChangedAndSeriesNotConfigured_ErrorsOnNoSeriesTestField()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        xBookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := '';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := 'TYPED';
        xBookJournalLine."Journal Template Name" := 'TPL';
        xBookJournalLine."Journal Batch Name" := 'BAT';
        xBookJournalLine."Document No." := '';

        // Act
        asserterror SUT.OnValidateDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch);

        // Assert
        Assert.ExpectedError('No. Series');
        Assert.IsFalse(Mock.IsInvoked_TestManual(), 'TestManual must not be invoked when batch "No. Series" is blank.');
    end;

    [Test]
    procedure AssistEditDocumentNo_UserSelectsRelatedSeries_AssignsSelectedSeriesAndNextNoAndReturnsTrue()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        xBookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        Mock.Expect_LookupRelatedNoSeries(true);
        Mock.Expect_LookupRelatedNoSeries_Parameters('JNL2');
        Mock.Expect_GetNextNo('D001');
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        xBookJournalLine."No. Series" := 'JNL';

        // Act
        Result := SUT.AssistEditDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch);

        // Assert
        Assert.IsTrue(Result, 'AssistEditDocumentNo should return true when user picks a series.');
        Assert.AreEqual('JNL2', BookJournalLine."No. Series", 'Line "No. Series" should be set to the picked series.');
        Assert.AreEqual('D001', BookJournalLine."Document No.", 'Line "Document No." should be set to the next number from the picked series.');
        Assert.IsTrue(Mock.IsInvokedWith_LookupRelatedNoSeries('JNL', 'JNL', ''),
            'LookupRelatedNoSeries should be invoked with the batch series and the current line "No. Series".');
        Assert.IsTrue(Mock.IsInvokedWith_TestManual('JNL'),
            'TestManual (1-arg) should be invoked with the batch series.');
        Assert.IsTrue(Mock.IsInvokedWith_GetNextNo('JNL2'),
            'GetNextNo should be invoked with the picked series.');
    end;

    [Test]
    procedure AssistEditDocumentNo_SeriesNotConfigured_ErrorsOnNoSeriesTestField()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        xBookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := '';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';

        // Act
        asserterror SUT.AssistEditDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch);

        // Assert
        Assert.ExpectedError('No. Series');
        Assert.IsFalse(Mock.IsInvoked_LookupRelatedNoSeries(), 'LookupRelatedNoSeries must not be invoked when batch "No. Series" is blank.');
    end;

    [Test]
    procedure AssistEditDocumentNo_UserCancelsLookup_LeavesEntityUntouchedAndReturnsFalse()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        xBookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        SUT: Codeunit "Book Journal Line Logic";
        Mock: Codeunit "No. Series Mock";
        Factory: Codeunit Factory;
        Result: Boolean;
    begin
        // Arrange
        Factory.Implement(Mock);
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."No. Series" := 'JNL';
        BookJournalBatch.Insert();
        Mock.Expect_LookupRelatedNoSeries(false);
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Document No." := '';
        BookJournalLine."No. Series" := '';

        // Act
        Result := SUT.AssistEditDocumentNo(BookJournalLine, xBookJournalLine, BookJournalBatch);

        // Assert
        Assert.IsFalse(Result, 'AssistEditDocumentNo should return false when user cancels.');
        Assert.AreEqual('', BookJournalLine."Document No.", 'Line "Document No." must remain untouched after cancel.');
        Assert.AreEqual('', BookJournalLine."No. Series", 'Line "No. Series" must remain untouched after cancel.');
        Assert.IsFalse(Mock.IsInvoked_GetNextNo(), 'GetNextNo must not be invoked when user cancels.');
    end;
}
