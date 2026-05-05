namespace Vjeko.Demos.Library;

using Microsoft.Foundation.NoSeries;

table 50134 "Book Journal Line"
{
    Caption = 'Book Journal Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Journal Template Name"; Code[10])
        {
            Caption = 'Journal Template Name';
            ToolTip = 'Specifies the journal template this line belongs to.';
            TableRelation = "Book Journal Template".Name;
        }
        field(2; "Journal Batch Name"; Code[10])
        {
            Caption = 'Journal Batch Name';
            ToolTip = 'Specifies the journal batch this line belongs to.';
            TableRelation = "Book Journal Batch".Name where("Journal Template Name" = field("Journal Template Name"));
        }
        field(3; "Line No."; Integer)
        {
            Caption = 'Line No.';
            ToolTip = 'Specifies the line number within the journal batch.';
        }
        field(4; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            ToolTip = 'Specifies the date on which this line will be posted.';
        }
        field(5; "Document Date"; Date)
        {
            Caption = 'Document Date';
            ToolTip = 'Specifies the document date for this line.';
        }
        field(6; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            ToolTip = 'Specifies the document number assigned to this line.';

            trigger OnValidate()
            begin
                Logic().OnValidateDocumentNo(Rec, xRec);
            end;
        }
        field(7; "Entry Type"; Enum "Book Entry Type")
        {
            Caption = 'Entry Type';
            ToolTip = 'Specifies the type of book event recorded by this line.';
        }
        field(8; "Book No."; Code[20])
        {
            Caption = 'Book No.';
            ToolTip = 'Specifies the book that this line refers to.';
            TableRelation = Book."No.";
        }
        field(9; Description; Text[100])
        {
            Caption = 'Description';
            ToolTip = 'Specifies a description for this line.';
        }
        field(10; Quantity; Decimal)
        {
            Caption = 'Quantity';
            ToolTip = 'Specifies the quantity recorded by this line.';
        }
        field(11; "Member No."; Code[20])
        {
            Caption = 'Member No.';
            ToolTip = 'Specifies the member that this line applies to. Relevant for Entry Type Loan and Return.';
            TableRelation = Member."No.";
        }
        field(12; "Due Date"; Date)
        {
            Caption = 'Due Date';
            ToolTip = 'Specifies the due date for the loan. Relevant for Entry Type Loan.';
        }
        field(13; "Applies-to Entry"; Integer)
        {
            Caption = 'Applies-to Entry';
            ToolTip = 'Specifies the open Book Ledger Entry that this return closes. Relevant for Entry Type Return.';
            TableRelation = "Book Ledger Entry"."Entry No." where("Book No." = field("Book No."), Open = const(true));
        }
        field(14; "Source Code"; Code[10])
        {
            Caption = 'Source Code';
            ToolTip = 'Specifies the source code identifying the origin of this line.';
            TableRelation = Microsoft.Foundation.AuditCodes."Source Code";
        }
        field(15; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            ToolTip = 'Specifies the reason code that explains why this line is recorded.';
            TableRelation = Microsoft.Foundation.AuditCodes."Reason Code";
        }
        field(16; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            ToolTip = 'Specifies the number series used to assign the Document No. of this line.';
            TableRelation = "No. Series";
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Journal Template Name", "Journal Batch Name", "Line No.")
        {
            Clustered = true;
        }
        key(Document; "Document No.", "Posting Date") { }
        key(Book; "Book No.") { }
    }

    var
        _logic: Interface IBookJournalLine;
        _logicInitialized: Boolean;

    trigger OnInsert()
    begin
        Logic().OnInsert(Rec);
    end;

    procedure AssistEditDocumentNo(var xBookJournalLine: Record "Book Journal Line"): Boolean
    begin
        exit(Logic().AssistEditDocumentNo(Rec, xBookJournalLine));
    end;

    local procedure Logic(): Interface IBookJournalLine
    var
        Factory: Codeunit Factory;
    begin
        if not _logicInitialized then begin
            _logic := Factory.BookJournalLine();
            _logicInitialized := true;
        end;
        exit(_logic);
    end;
}
