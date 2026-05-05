namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99210 "Book Journal Post Line Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Post_LoanLine_InsertedEntryIsOpenAndUsesFallbackCodes()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
        EntryNo: Integer;
    begin
        // Arrange
        BookJournalTemplate.Name := 'TPL';
        BookJournalTemplate."Source Code" := 'TSRC';
        BookJournalTemplate."Reason Code" := 'TRSN';
        BookJournalTemplate.Insert();
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."Reason Code" := 'BRSN';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Line No." := 10000;
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Due Date" := DMY2Date(10, 5, 2026);
        BookJournalLine.Quantity := 1;

        // Act
        EntryNo := SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry);

        // Assert
        Assert.AreEqual(1, EntryNo, 'First posted entry should get Entry No. 1 in temporary ledger.');
        Assert.IsTrue(BookLedgerEntry.Get(EntryNo), 'Posted ledger entry should exist.');
        Assert.IsTrue(BookLedgerEntry.Open, 'Loan entry must be open.');
        Assert.AreEqual('TSRC', BookLedgerEntry."Source Code", 'Line source should fall back to template source.');
        Assert.AreEqual('BRSN', BookLedgerEntry."Reason Code", 'Line reason should fall back to batch reason first.');
    end;

    [Test]
    procedure Validate_ReturnLineWithoutAppliesToEntry_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Applies-to Entry');
    end;

    [Test]
    procedure Validate_PostingDateBlank_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Posting Date');
    end;

    [Test]
    procedure Validate_DocumentNoBlank_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Book No." := 'B001';
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Document No.');
    end;

    [Test]
    procedure Validate_BookNoBlank_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Book No.');
    end;

    [Test]
    procedure Validate_QuantityBlank_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Quantity');
    end;

    [Test]
    procedure Validate_LoanMemberNoBlank_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Member No.');
    end;

    [Test]
    procedure Validate_LoanDueDateBlank_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Due Date');
    end;

    [Test]
    procedure Validate_LoanWithAllRequiredFields_Succeeds()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine.Quantity := 1;
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Due Date" := DMY2Date(10, 5, 2026);

        // Act
        SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.IsTrue(true, 'Validation should succeed for a loan line with all required fields populated.');
    end;

    [Test]
    procedure Validate_ReturnMemberNoBlank_RaisesTestFieldError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('Member No.');
    end;

    [Test]
    procedure Validate_ReturnAppliedToNonExistentEntry_RaisesOpenLoanError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Applies-to Entry" := 99;
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('open Loan entry');
    end;

    [Test]
    procedure Validate_ReturnAppliedToNonLoanEntryType_RaisesOpenLoanError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookLedgerEntry."Entry No." := 10;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Destroy;
        BookLedgerEntry."Book No." := 'B001';
        BookLedgerEntry."Member No." := 'M001';
        BookLedgerEntry.Open := true;
        BookLedgerEntry.Insert();

        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Applies-to Entry" := 10;
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('open Loan entry');
    end;

    [Test]
    procedure Validate_ReturnAppliedToDifferentBook_RaisesConsistencyError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookLedgerEntry."Entry No." := 10;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Book No." := 'B777';
        BookLedgerEntry."Member No." := 'M001';
        BookLedgerEntry.Open := true;
        BookLedgerEntry.Insert();

        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Applies-to Entry" := 10;
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('same Book and Member');
    end;

    [Test]
    procedure Validate_ReturnReferencingValidOpenLoan_Succeeds()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookLedgerEntry."Entry No." := 10;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Book No." := 'B001';
        BookLedgerEntry."Member No." := 'M001';
        BookLedgerEntry.Open := true;
        BookLedgerEntry.Insert();

        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Applies-to Entry" := 10;
        BookJournalLine.Quantity := 1;

        // Act
        SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.IsTrue(true, 'Validation should succeed when return line references a valid open loan for the same book and member.');
    end;

    [Test]
    procedure Validate_OtherEntryType_PassesBasicValidationOnly()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Destroy;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine.Quantity := 1;

        // Act
        SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.IsTrue(true, 'Validation should succeed for non-loan, non-return entry types with basic fields populated.');
    end;

    [Test]
    procedure Validate_ReturnAppliedToClosedLoan_RaisesOpenLoanError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookLedgerEntry."Entry No." := 10;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Book No." := 'B001';
        BookLedgerEntry."Member No." := 'M001';
        BookLedgerEntry.Open := false;
        BookLedgerEntry.Insert();

        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Applies-to Entry" := 10;
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('open Loan entry');
    end;

    [Test]
    procedure Post_LoanLineWithOwnCodes_UsesLineSourceAndReason()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
        EntryNo: Integer;
    begin
        // Arrange
        BookJournalTemplate.Name := 'TPL';
        BookJournalTemplate."Source Code" := 'TSRC';
        BookJournalTemplate."Reason Code" := 'TRSN';
        BookJournalTemplate.Insert();
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."Reason Code" := 'BRSN';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Line No." := 10000;
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Due Date" := DMY2Date(10, 5, 2026);
        BookJournalLine.Quantity := 1;
        BookJournalLine."Source Code" := 'LSRC';
        BookJournalLine."Reason Code" := 'LRSN';

        // Act
        EntryNo := SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry);

        // Assert
        Assert.IsTrue(BookLedgerEntry.Get(EntryNo), 'Posted ledger entry should exist.');
        Assert.AreEqual('LSRC', BookLedgerEntry."Source Code", 'Source should come from line when provided.');
        Assert.AreEqual('LRSN', BookLedgerEntry."Reason Code", 'Reason should come from line when provided.');
    end;

    [Test]
    procedure Post_LoanLineWithoutBatchReason_UsesTemplateReason()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
        EntryNo: Integer;
    begin
        // Arrange
        BookJournalTemplate.Name := 'TPL';
        BookJournalTemplate."Source Code" := 'TSRC';
        BookJournalTemplate."Reason Code" := 'TRSN';
        BookJournalTemplate.Insert();
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch."Reason Code" := '';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Line No." := 10000;
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Due Date" := DMY2Date(10, 5, 2026);
        BookJournalLine.Quantity := 1;

        // Act
        EntryNo := SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry);

        // Assert
        Assert.IsTrue(BookLedgerEntry.Get(EntryNo), 'Posted ledger entry should exist.');
        Assert.AreEqual('TRSN', BookLedgerEntry."Reason Code", 'Reason should fall back to template when batch and line are blank.');
    end;

    [Test]
    procedure Post_OtherEntryType_InsertsClosedEntryWithoutApplying()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
        EntryNo: Integer;
    begin
        // Arrange
        BookJournalTemplate.Name := 'TPL';
        BookJournalTemplate.Insert();
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Line No." := 10000;
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Destroy;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine.Quantity := 1;

        // Act
        EntryNo := SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry);

        // Assert
        Assert.IsTrue(BookLedgerEntry.Get(EntryNo), 'Posted ledger entry should exist.');
        Assert.IsFalse(BookLedgerEntry.Open, 'Non-loan entry must not be open.');
        BookLedgerEntry.Reset();
        Assert.RecordCount(BookLedgerEntry, 1);
    end;

    [Test]
    procedure Validate_ReturnLineAppliedToDifferentMember_RaisesConsistencyError()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        BookLedgerEntry."Entry No." := 10;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Book No." := 'B001';
        BookLedgerEntry."Member No." := 'M777';
        BookLedgerEntry.Open := true;
        BookLedgerEntry.Insert();

        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Applies-to Entry" := 10;
        BookJournalLine.Quantity := 1;

        // Act
        asserterror SUT.Validate(BookJournalLine, BookLedgerEntry);

        // Assert
        Assert.ExpectedError('same Book and Member');
    end;

    [Test]
    procedure Post_ReturnLineWithOpenLoan_ClosesLoanAndSetsClosedByEntryNo()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
        ReturnEntryNo: Integer;
    begin
        // Arrange
        BookJournalTemplate.Name := 'TPL';
        BookJournalTemplate.Insert();
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch.Insert();

        BookLedgerEntry."Entry No." := 10;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Book No." := 'B001';
        BookLedgerEntry."Member No." := 'M001';
        BookLedgerEntry.Open := true;
        BookLedgerEntry.Insert();

        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Line No." := 10000;
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Return;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Applies-to Entry" := 10;
        BookJournalLine.Quantity := 1;

        // Act
        ReturnEntryNo := SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry);

        // Assert
        Assert.IsTrue(BookLedgerEntry.Get(10), 'Applied loan entry should exist.');
        Assert.IsFalse(BookLedgerEntry.Open, 'Applied loan entry must be closed after return posting.');
        Assert.AreEqual(ReturnEntryNo, BookLedgerEntry."Closed by Entry No.", 'Applied loan entry should store the closing return entry no.');
    end;

    [Test]
    procedure Post_LedgerAlreadyHasEntries_AssignsNextSequentialEntryNo()
    var
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        SUT: Codeunit "Book Journal Post Line";
        EntryNo: Integer;
    begin
        // Arrange
        BookJournalTemplate.Name := 'TPL';
        BookJournalTemplate.Insert();
        BookJournalBatch."Journal Template Name" := 'TPL';
        BookJournalBatch.Name := 'BAT';
        BookJournalBatch.Insert();
        BookLedgerEntry."Entry No." := 10;
        BookLedgerEntry."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookLedgerEntry."Book No." := 'B000';
        BookLedgerEntry."Member No." := 'M000';
        BookLedgerEntry.Open := true;
        BookLedgerEntry.Insert();
        BookJournalLine."Journal Template Name" := 'TPL';
        BookJournalLine."Journal Batch Name" := 'BAT';
        BookJournalLine."Line No." := 10000;
        BookJournalLine."Entry Type" := Enum::"Book Entry Type"::Loan;
        BookJournalLine."Posting Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document Date" := DMY2Date(1, 5, 2026);
        BookJournalLine."Document No." := 'D001';
        BookJournalLine."Book No." := 'B001';
        BookJournalLine."Member No." := 'M001';
        BookJournalLine."Due Date" := DMY2Date(10, 5, 2026);
        BookJournalLine.Quantity := 1;

        // Act
        EntryNo := SUT.Post(BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry);

        // Assert
        Assert.AreEqual(11, EntryNo, 'Posted entry should use the next sequential entry no. after the current maximum.');
    end;
}
