namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99220 "Book Journal Post Batch Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Post_EmptyBatch_RaisesNothingToPostError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Book Journal Post Batch";
        PostLineService: Codeunit "Book Journal Post Line";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostLineService);
        InsertTemplate(BookJournalTemplate, 'TPL', 'TSRC', 'TRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'BAT', 'BRSN');

        // Act
        asserterror SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, 'TPL', 'BAT');

        // Assert
        Assert.ExpectedError('Nothing to post');
    end;

    [Test]
    procedure Post_BatchHasLines_CreatesRegisterAndDeletesOnlyPostedBatchLines()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Book Journal Post Batch";
        PostLineService: Codeunit "Book Journal Post Line";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostLineService);
        InsertTemplate(BookJournalTemplate, 'TPL', 'TSRC', 'TRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'BAT', 'BRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'OTH', 'BRSN');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 10000, Enum::"Book Entry Type"::Loan, 'B001', 'M001', 1, 'D001', 0, '', '');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 20000, Enum::"Book Entry Type"::Destroy, 'B002', '', 1, 'D002', 0, 'LSRC', 'LRSN');
        InsertLine(BookJournalLine, 'TPL', 'OTH', 10000, Enum::"Book Entry Type"::Loan, 'B003', 'M003', 1, 'D003', 0, '', '');

        // Act
        SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, 'TPL', 'BAT');

        // Assert
        BookLedgerEntry.Reset();
        Assert.RecordCount(BookLedgerEntry, 2);
        BookRegister.Reset();
        Assert.RecordCount(BookRegister, 1);
        BookRegister.FindFirst();
        Assert.AreEqual('BAT', BookRegister."Journal Batch Name", 'Register should reference only the posted batch.');
        Assert.IsTrue(BookRegister."From Entry No." > 0, 'Register From Entry No. should be assigned.');
        Assert.IsTrue(BookRegister."To Entry No." >= BookRegister."From Entry No.", 'Register entry range should be valid.');
        Assert.IsFalse(BookJournalLine.Get('TPL', 'BAT', 10000), 'Posted line should be deleted from posted batch.');
        Assert.IsFalse(BookJournalLine.Get('TPL', 'BAT', 20000), 'Posted line should be deleted from posted batch.');
        Assert.IsTrue(BookJournalLine.Get('TPL', 'OTH', 10000), 'Lines from other batches must remain untouched.');
    end;

    [Test]
    procedure Post_BatchReasonPresent_RegisterUsesBatchReasonAndTracksFirstLastRange()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Book Journal Post Batch";
        PostLineService: Codeunit "Book Journal Post Line";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostLineService);
        InsertTemplate(BookJournalTemplate, 'TPL', 'TSRC', 'TRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'BAT', 'BRSN');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 10000, Enum::"Book Entry Type"::Loan, 'B001', 'M001', 1, 'D001', 0, '', '');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 20000, Enum::"Book Entry Type"::Loan, 'B002', 'M002', 1, 'D002', 0, '', '');

        // Act
        SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, 'TPL', 'BAT');

        // Assert
        BookRegister.FindFirst();
        Assert.AreEqual('BRSN', BookRegister."Reason Code", 'Register must use batch reason code when batch reason is present.');
        Assert.AreEqual(1, BookRegister."From Entry No.", 'Register From Entry No. must match the first posted entry no.');
        Assert.AreEqual(2, BookRegister."To Entry No.", 'Register To Entry No. must match the last posted entry no.');
    end;

    [Test]
    procedure Post_SingleLineBatchReasonPresent_RegisterUsesBatchReasonAndMatchingFromToEntryNo()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Book Journal Post Batch";
        PostLineService: Codeunit "Book Journal Post Line";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostLineService);
        InsertTemplate(BookJournalTemplate, 'TPL', 'TSRC', 'TRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'BAT', 'BRSN');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 10000, Enum::"Book Entry Type"::Loan, 'B001', 'M001', 1, 'D001', 0, '', '');

        // Act
        SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, 'TPL', 'BAT');

        // Assert
        BookRegister.FindFirst();
        Assert.AreEqual('BRSN', BookRegister."Reason Code", 'Register must use batch reason code when batch reason is present.');
        Assert.AreEqual(BookRegister."From Entry No.", BookRegister."To Entry No.", 'Single-line batch must produce matching From and To entry numbers.');
        Assert.AreEqual('BAT', BookRegister."Journal Batch Name", 'Register must reference the posted batch.');
        Assert.IsFalse(BookJournalLine.Get('TPL', 'BAT', 10000), 'Posted line should be deleted from the batch after successful posting.');
    end;

    [Test]
    procedure Post_BatchReasonBlank_RegisterUsesTemplateReason()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Book Journal Post Batch";
        PostLineService: Codeunit "Book Journal Post Line";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostLineService);
        InsertTemplate(BookJournalTemplate, 'TPL', 'TSRC', 'TRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'BAT', '');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 10000, Enum::"Book Entry Type"::Loan, 'B001', 'M001', 1, 'D001', 0, '', '');

        // Act
        SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, 'TPL', 'BAT');

        // Assert
        BookRegister.FindFirst();
        Assert.AreEqual('TRSN', BookRegister."Reason Code", 'Register must use template reason code when batch reason is blank.');
        Assert.AreEqual(1, BookRegister."From Entry No.", 'From Entry No. should match posted entry no. for single-line batch.');
        Assert.AreEqual(1, BookRegister."To Entry No.", 'To Entry No. should match posted entry no. for single-line batch.');
    end;

    [Test]
    procedure Post_MultipleLinesBatchReasonBlank_RegisterUsesTemplateReasonAndTracksEntryRange()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Book Journal Post Batch";
        PostLineService: Codeunit "Book Journal Post Line";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostLineService);
        InsertTemplate(BookJournalTemplate, 'TPL', 'TSRC', 'TRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'BAT', '');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 10000, Enum::"Book Entry Type"::Loan, 'B001', 'M001', 1, 'D001', 0, '', '');
        InsertLine(BookJournalLine, 'TPL', 'BAT', 20000, Enum::"Book Entry Type"::Loan, 'B002', 'M002', 1, 'D002', 0, '', '');

        // Act
        SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, 'TPL', 'BAT');

        // Assert
        BookRegister.FindFirst();
        Assert.AreEqual('TRSN', BookRegister."Reason Code", 'Register must use template reason when batch reason is blank with multiple lines.');
        Assert.IsTrue(BookRegister."From Entry No." < BookRegister."To Entry No.", 'Multiple-line batch must produce an entry range where From is less than To.');
    end;

    [Test]
    procedure Post_ReturnLine_ClosesAppliedLoanEntry()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Book Journal Post Batch";
        ReturnEntryNo: Integer;
        PostLineService: Codeunit "Book Journal Post Line";
        Factory: Codeunit Factory;
    begin
        // Arrange
        Factory.Implement(PostLineService);
        InsertTemplate(BookJournalTemplate, 'TPL', 'TSRC', 'TRSN');
        InsertBatch(BookJournalBatch, 'TPL', 'BAT', 'BRSN');
        BookLedgerEntry."Entry No." := 70;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Book No." := 'B001';
        BookLedgerEntry."Member No." := 'M001';
        BookLedgerEntry.Open := true;
        BookLedgerEntry.Insert();
        InsertLine(BookJournalLine, 'TPL', 'BAT', 10000, Enum::"Book Entry Type"::Return, 'B001', 'M001', 1, 'D001', 70, '', '');

        // Act
        SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, 'TPL', 'BAT');

        // Assert
        BookLedgerEntry.SetRange("Entry Type", Enum::"Book Entry Type"::Return);
        BookLedgerEntry.FindFirst();
        ReturnEntryNo := BookLedgerEntry."Entry No.";
        BookLedgerEntry.Reset();
        Assert.IsTrue(BookLedgerEntry.Get(70), 'Applied loan entry should exist.');
        Assert.IsFalse(BookLedgerEntry.Open, 'Applied loan entry should be closed by posting return line.');
        Assert.AreEqual(ReturnEntryNo, BookLedgerEntry."Closed by Entry No.", 'Applied loan entry should reference the posted return entry no.');
    end;

    local procedure InsertTemplate(var BookJournalTemplate: Record "Book Journal Template" temporary; Name: Code[10]; SourceCode: Code[10]; ReasonCode: Code[10])
    begin
        BookJournalTemplate.Init();
        BookJournalTemplate.Name := Name;
        BookJournalTemplate."Source Code" := SourceCode;
        BookJournalTemplate."Reason Code" := ReasonCode;
        BookJournalTemplate.Insert();
    end;

    local procedure InsertBatch(var BookJournalBatch: Record "Book Journal Batch" temporary; TemplateName: Code[10]; BatchName: Code[10]; ReasonCode: Code[10])
    begin
        BookJournalBatch.Init();
        BookJournalBatch."Journal Template Name" := TemplateName;
        BookJournalBatch.Name := BatchName;
        BookJournalBatch."Reason Code" := ReasonCode;
        BookJournalBatch.Insert();
    end;

    local procedure InsertLine(var BookJournalLine: Record "Book Journal Line" temporary; TemplateName: Code[10]; BatchName: Code[10]; LineNo: Integer; EntryType: Enum "Book Entry Type"; BookNo: Code[20]; MemberNo: Code[20]; Quantity: Decimal; DocumentNo: Code[20]; AppliesToEntryNo: Integer; SourceCode: Code[10]; ReasonCode: Code[10])
    begin
        BookJournalLine.Init();
        BookJournalLine."Journal Template Name" := TemplateName;
        BookJournalLine."Journal Batch Name" := BatchName;
        BookJournalLine."Line No." := LineNo;
        BookJournalLine."Entry Type" := EntryType;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := DocumentNo;
        BookJournalLine."Book No." := BookNo;
        BookJournalLine."Member No." := MemberNo;
        BookJournalLine.Quantity := Quantity;
        BookJournalLine."Due Date" := DMY2Date(10, 5, 2026);
        BookJournalLine."Applies-to Entry" := AppliesToEntryNo;
        BookJournalLine."Source Code" := SourceCode;
        BookJournalLine."Reason Code" := ReasonCode;
        BookJournalLine.Insert();
    end;
}
