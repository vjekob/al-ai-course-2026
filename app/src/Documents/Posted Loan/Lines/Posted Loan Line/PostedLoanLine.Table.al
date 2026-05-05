namespace Vjeko.Demos.Library;

table 50131 "Posted Loan Line"
{
    Caption = 'Posted Loan Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            ToolTip = 'Specifies the posted loan document this line belongs to.';
            TableRelation = "Posted Loan Header"."No.";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            ToolTip = 'Specifies the line number within the posted loan document.';
        }
        field(3; Type; Enum "Loan Line Type")
        {
            Caption = 'Type';
            ToolTip = 'Specifies whether this line recorded a loan or a return.';
        }
        field(4; "Book No."; Code[20])
        {
            Caption = 'Book No.';
            ToolTip = 'Specifies the book that this line referred to.';
            TableRelation = Book."No.";
        }
        field(5; Description; Text[100])
        {
            Caption = 'Description';
            ToolTip = 'Specifies the description of the line at the time of posting.';
        }
        field(6; Quantity; Decimal)
        {
            Caption = 'Quantity';
            ToolTip = 'Specifies the quantity recorded by this line.';
        }
        field(7; "Due Date"; Date)
        {
            Caption = 'Due Date';
            ToolTip = 'Specifies the date by which the loan must be returned. Relevant for Type = Loan.';
        }
        field(8; "Applies-to Entry"; Integer)
        {
            Caption = 'Applies-to Entry';
            ToolTip = 'Specifies the Book Ledger Entry of the open loan that this return closed. Relevant for Type = Return.';
            TableRelation = "Book Ledger Entry"."Entry No.";
        }
        field(9; "Book Ledger Entry No."; Integer)
        {
            Caption = 'Book Ledger Entry No.';
            ToolTip = 'Specifies the Book Ledger Entry produced by posting this line.';
            TableRelation = "Book Ledger Entry"."Entry No.";
        }
    }

    keys
    {
        key(PK; "Document No.", "Line No.")
        {
            Clustered = true;
        }
        key(Book; "Book No.") { }
        key(LedgerEntry; "Book Ledger Entry No.") { }
    }
}
