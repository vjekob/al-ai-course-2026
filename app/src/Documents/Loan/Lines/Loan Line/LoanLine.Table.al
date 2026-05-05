namespace Vjeko.Demos.Library;

table 50129 "Loan Line"
{
    Caption = 'Loan Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            ToolTip = 'Specifies the loan document this line belongs to.';
            TableRelation = "Loan Header"."No.";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Line No.';
            ToolTip = 'Specifies the line number within the loan document.';
        }
        field(3; Type; Enum "Loan Line Type")
        {
            Caption = 'Type';
            ToolTip = 'Specifies whether this line records a loan or a return.';
        }
        field(4; "Book No."; Code[20])
        {
            Caption = 'Book No.';
            ToolTip = 'Specifies the book that this line refers to.';
            TableRelation = Book."No.";
        }
        field(5; Description; Text[100])
        {
            Caption = 'Description';
            ToolTip = 'Specifies the description of the line, copied from the Book record.';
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
            ToolTip = 'Specifies the Book Ledger Entry of the open loan that this return closes. Relevant for Type = Return.';
            TableRelation = "Book Ledger Entry"."Entry No." where("Book No." = field("Book No."), Open = const(true));
        }
    }

    keys
    {
        key(PK; "Document No.", "Line No.")
        {
            Clustered = true;
        }
        key(TypeBook; "Document No.", Type, "Book No.") { }
        key(Book; "Book No.") { }
    }
}
