namespace Vjeko.Demos.Library.Tests;

using Vjeko.Demos.Library;

codeunit 99230 "Loan Post Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Post_LoanNoBlank_RaisesTestFieldError()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        InsertLoanHeader(LoanHeader, '', 'M001', DMY2Date(1, 5, 2026), DMY2Date(2, 5, 2026), DMY2Date(20, 5, 2026), DMY2Date(16, 5, 2026), 'EXT001', 'R001', 'Desc');

        // Act
        asserterror SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.ExpectedError('must have a value');
        Assert.AreEqual(0, PostLineMock.CountInvoked_Post(), 'Collaborator must not be invoked when header validation fails.');
    end;

    [Test]
    procedure Post_NoLines_RaisesNothingToPostError()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        InsertLoanHeader(LoanHeader, 'L001', 'M001', DMY2Date(1, 5, 2026), DMY2Date(2, 5, 2026), DMY2Date(20, 5, 2026), DMY2Date(16, 5, 2026), 'EXT001', 'R001', 'Desc');

        // Act
        asserterror SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.ExpectedError('Nothing to post');
        Assert.AreEqual(0, PostLineMock.CountInvoked_Post(), 'Collaborator must not be invoked when there are no lines.');
    end;

    [Test]
    procedure Post_MemberNoBlank_RaisesTestFieldError()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        InsertLoanHeader(LoanHeader, 'L010', '', DMY2Date(1, 5, 2026), DMY2Date(2, 5, 2026), DMY2Date(20, 5, 2026), DMY2Date(16, 5, 2026), 'EXT010', 'R010', 'Desc');

        // Act
        asserterror SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.ExpectedError('must have a value');
        Assert.AreEqual(0, PostLineMock.CountInvoked_Post(), 'Collaborator must not be invoked when header validation fails.');
    end;

    [Test]
    procedure Post_PostingDateBlank_RaisesTestFieldError()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        InsertLoanHeader(LoanHeader, 'L011', 'M001', DMY2Date(1, 5, 2026), 0D, DMY2Date(20, 5, 2026), DMY2Date(16, 5, 2026), 'EXT011', 'R011', 'Desc');

        // Act
        asserterror SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.ExpectedError('must have a value');
        Assert.AreEqual(0, PostLineMock.CountInvoked_Post(), 'Collaborator must not be invoked when header validation fails.');
    end;

    [Test]
    procedure Post_DocumentDateBlank_RaisesTestFieldError()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        InsertLoanHeader(LoanHeader, 'L012', 'M001', DMY2Date(1, 5, 2026), DMY2Date(2, 5, 2026), 0D, DMY2Date(16, 5, 2026), 'EXT012', 'R012', 'Desc');

        // Act
        asserterror SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.ExpectedError('must have a value');
        Assert.AreEqual(0, PostLineMock.CountInvoked_Post(), 'Collaborator must not be invoked when header validation fails.');
    end;

    [Test]
    procedure Post_LoanLine_InvokesPostLineAndCreatesPostedDocumentAndDeletesSource()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        PostLineMock.Expect_Post(101);
        InsertLoanHeader(LoanHeader, 'L001', 'M001', DMY2Date(1, 5, 2026), DMY2Date(2, 5, 2026), DMY2Date(20, 5, 2026), DMY2Date(16, 5, 2026), 'EXT001', 'R001', 'Desc');
        InsertLoanLine(LoanLine, 'L001', 10000, Enum::"Loan Line Type"::Loan, 'B001', 'Book One', 1, DMY2Date(16, 5, 2026), 0);

        // Act
        SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.AreEqual(1, PostLineMock.CountInvoked_Post(), 'Post line collaborator must be called once per posted loan line.');
        Assert.IsFalse(LoanHeader.Get('L001'), 'Loan Header should be deleted after successful posting.');
        Assert.IsFalse(LoanLine.Get('L001', 10000), 'Loan Line should be deleted after successful posting.');
        Assert.IsTrue(PostedLoanHeader.Get('L001'), 'Posted Loan Header should be created.');
        Assert.IsTrue(PostedLoanLine.Get('L001', 10000), 'Posted Loan Line should be created.');
        Assert.AreEqual(101, PostedLoanLine."Book Ledger Entry No.", 'Posted Loan Line should keep the entry number returned by collaborator.');
    end;

    [Test]
    procedure Post_LoanLine_CreatesRegisterForPostedEntryRange()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        BookRegister.DeleteAll();
        PostLineMock.Expect_Post(701);
        InsertLoanHeader(LoanHeader, 'L007', 'M001', DMY2Date(7, 5, 2026), DMY2Date(7, 5, 2026), DMY2Date(25, 5, 2026), DMY2Date(21, 5, 2026), 'EXT007', 'R007', 'Register');
        InsertLoanLine(LoanLine, 'L007', 10000, Enum::"Loan Line Type"::Loan, 'B001', 'Book One', 1, DMY2Date(21, 5, 2026), 0);

        // Act
        SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        BookRegister.Reset();
        Assert.RecordCount(BookRegister, 1);
        BookRegister.FindFirst();
        Assert.AreEqual(701, BookRegister."From Entry No.", 'Register must start at the first posted entry no.');
        Assert.AreEqual(701, BookRegister."To Entry No.", 'Single-line loan posting must have matching From/To entry no.');
    end;

    [Test]
    procedure Post_MultipleLoanLines_InvokesPostLinePerLine()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        PostLineMock.Expect_Post(222);
        InsertLoanHeader(LoanHeader, 'L003', 'M001', DMY2Date(4, 5, 2026), DMY2Date(4, 5, 2026), DMY2Date(22, 5, 2026), DMY2Date(18, 5, 2026), 'EXT003', 'R003', 'Multi');
        InsertLoanLine(LoanLine, 'L003', 10000, Enum::"Loan Line Type"::Loan, 'B001', 'Book One', 1, DMY2Date(18, 5, 2026), 0);
        InsertLoanLine(LoanLine, 'L003', 20000, Enum::"Loan Line Type"::Loan, 'B002', 'Book Two', 1, DMY2Date(19, 5, 2026), 0);

        // Act
        SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.AreEqual(2, PostLineMock.CountInvoked_Post(), 'Post line collaborator must be called once per loan line.');
        PostedLoanLine.Reset();
        Assert.RecordCount(PostedLoanLine, 2);
        Assert.IsTrue(PostedLoanLine.Get('L003', 10000), 'First posted line should exist.');
        Assert.IsTrue(PostedLoanLine.Get('L003', 20000), 'Second posted line should exist.');
    end;

    [Test]
    procedure Post_MultipleLoanLinesWithRealPostLine_RegisterSpansFromFirstToLastEntry()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineService: Codeunit "Book Journal Post Line";
    begin
        // Arrange
        InsertLoanHeader(LoanHeader, 'L008', 'M001', DMY2Date(8, 5, 2026), DMY2Date(8, 5, 2026), DMY2Date(26, 5, 2026), DMY2Date(22, 5, 2026), 'EXT008', 'R008', 'Range');
        InsertLoanLine(LoanLine, 'L008', 10000, Enum::"Loan Line Type"::Loan, 'B001', 'Book One', 1, DMY2Date(22, 5, 2026), 0);
        InsertLoanLine(LoanLine, 'L008', 20000, Enum::"Loan Line Type"::Loan, 'B002', 'Book Two', 1, DMY2Date(23, 5, 2026), 0);

        // Act
        SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineService);

        // Assert
        BookRegister.Reset();
        Assert.RecordCount(BookRegister, 1);
        BookRegister.FindFirst();
        Assert.AreEqual(1, BookRegister."From Entry No.", 'Register must start at first posted entry no. for multi-line posting.');
        Assert.AreEqual(2, BookRegister."To Entry No.", 'Register must end at last posted entry no. for multi-line posting.');
        Assert.IsTrue(BookRegister."From Entry No." < BookRegister."To Entry No.", 'Multi-line posting must produce a register range where From is less than To.');
    end;

    [Test]
    procedure Post_ReturnLine_InvokesPostLineAndCreatesPostedReturnLine()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        PostLineMock.Expect_Post(333);
        InsertLoanHeader(LoanHeader, 'L002', 'M001', DMY2Date(3, 5, 2026), DMY2Date(3, 5, 2026), DMY2Date(21, 5, 2026), DMY2Date(17, 5, 2026), 'EXT002', 'R002', 'Return');
        InsertLoanLine(LoanLine, 'L002', 10000, Enum::"Loan Line Type"::Return, 'B001', 'Book One', 1, 0D, 10);

        // Act
        SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.AreEqual(1, PostLineMock.CountInvoked_Post(), 'Return line should call post-line collaborator once.');
        Assert.IsTrue(PostedLoanLine.Get('L002', 10000), 'Posted return line should be created.');
        Assert.AreEqual(333, PostedLoanLine."Book Ledger Entry No.", 'Posted return line should keep collaborator return value.');
        Assert.AreEqual(10, PostedLoanLine."Applies-to Entry", 'Posted return line should preserve applies-to entry.');
    end;

    [Test]
    procedure Post_HeaderPostingAndReasonFields_ArePropagatedToPostedHeader()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        PostLineMock.Expect_Post(400);
        InsertLoanHeader(LoanHeader, 'L004', 'M001', DMY2Date(5, 5, 2026), DMY2Date(6, 5, 2026), DMY2Date(7, 5, 2026), DMY2Date(19, 5, 2026), 'EXT004', 'R004', 'Posting Desc');
        InsertLoanLine(LoanLine, 'L004', 10000, Enum::"Loan Line Type"::Loan, 'B001', 'Book One', 1, DMY2Date(19, 5, 2026), 0);

        // Act
        SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.IsTrue(PostedLoanHeader.Get('L004'), 'Posted Loan Header should be created.');
        Assert.AreEqual(DMY2Date(6, 5, 2026), PostedLoanHeader."Posting Date", 'Posting Date should be propagated to posted header.');
        Assert.AreEqual(DMY2Date(7, 5, 2026), PostedLoanHeader."Document Date", 'Document Date should be propagated to posted header.');
        Assert.AreEqual('R004', PostedLoanHeader."Reason Code", 'Reason Code should be propagated to posted header.');
        Assert.AreEqual('Posting Desc', PostedLoanHeader."Posting Description", 'Posting Description should be propagated to posted header.');
    end;

    [Test]
    procedure Post_LineWithNonMatchingDocumentNo_IsNotProcessedOrDeleted()
    var
        LoanHeader: Record "Loan Header" temporary;
        LoanLine: Record "Loan Line" temporary;
        PostedLoanHeader: Record "Posted Loan Header" temporary;
        PostedLoanLine: Record "Posted Loan Line" temporary;
        BookJournalLine: Record "Book Journal Line" temporary;
        BookJournalBatch: Record "Book Journal Batch" temporary;
        BookJournalTemplate: Record "Book Journal Template" temporary;
        BookLedgerEntry: Record "Book Ledger Entry" temporary;
        BookRegister: Record "Book Register" temporary;
        SUT: Codeunit "Loan Post";
        PostLineMock: Codeunit "Book Journal Post Line Mock";
    begin
        // Arrange
        PostLineMock.Expect_Post(500);
        InsertLoanHeader(LoanHeader, 'L006', 'M001', DMY2Date(6, 5, 2026), DMY2Date(6, 5, 2026), DMY2Date(24, 5, 2026), DMY2Date(20, 5, 2026), 'EXT006', 'R006', 'Filter');
        InsertLoanLine(LoanLine, 'L006', 10000, Enum::"Loan Line Type"::Loan, 'B001', 'Book One', 1, DMY2Date(20, 5, 2026), 0);
        InsertLoanLine(LoanLine, 'L999', 10000, Enum::"Loan Line Type"::Loan, 'B002', 'Book Two', 1, DMY2Date(20, 5, 2026), 0);

        // Act
        SUT.Post(LoanHeader, LoanLine, PostedLoanHeader, PostedLoanLine, BookJournalLine, BookJournalBatch, BookJournalTemplate, BookLedgerEntry, BookRegister, PostLineMock);

        // Assert
        Assert.AreEqual(1, PostLineMock.CountInvoked_Post(), 'Only lines for the posted document should trigger collaborator posting.');
        Assert.IsFalse(LoanLine.Get('L006', 10000), 'Matching loan line should be posted and deleted.');
        Assert.IsTrue(LoanLine.Get('L999', 10000), 'Non-matching loan line should remain untouched.');
    end;

    local procedure InsertLoanHeader(var LoanHeader: Record "Loan Header" temporary; LoanNo: Code[20]; MemberNo: Code[20]; LoanDate: Date; PostingDate: Date; DocumentDate: Date; DueDate: Date; ExternalDocumentNo: Code[35]; ReasonCode: Code[10]; PostingDescription: Text[100])
    begin
        LoanHeader.Init();
        LoanHeader."No." := LoanNo;
        LoanHeader."Member No." := MemberNo;
        LoanHeader."Member Name" := 'Member';
        LoanHeader."Loan Date" := LoanDate;
        LoanHeader."Posting Date" := PostingDate;
        LoanHeader."Document Date" := DocumentDate;
        LoanHeader."Due Date" := DueDate;
        LoanHeader."External Document No." := ExternalDocumentNo;
        LoanHeader."Reason Code" := ReasonCode;
        LoanHeader."Posting Description" := PostingDescription;
        LoanHeader.Insert();
    end;

    local procedure InsertLoanLine(var LoanLine: Record "Loan Line" temporary; DocumentNo: Code[20]; LineNo: Integer; LineType: Enum "Loan Line Type"; BookNo: Code[20]; Description: Text[100]; Quantity: Decimal; DueDate: Date; AppliesToEntryNo: Integer)
    begin
        LoanLine.Init();
        LoanLine."Document No." := DocumentNo;
        LoanLine."Line No." := LineNo;
        LoanLine.Type := LineType;
        LoanLine."Book No." := BookNo;
        LoanLine.Description := Description;
        LoanLine.Quantity := Quantity;
        LoanLine."Due Date" := DueDate;
        LoanLine."Applies-to Entry" := AppliesToEntryNo;
        LoanLine.Insert();
    end;

}

