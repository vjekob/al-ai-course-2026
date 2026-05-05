namespace Vjeko.Demos.Library;

table 50135 "Book Ledger Entry"
{
    Caption = 'Book Ledger Entry';
    DataClassification = CustomerContent;
    LookupPageId = "Book Ledger Entries";
    DrillDownPageId = "Book Ledger Entries";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            ToolTip = 'Specifies the unique number of the ledger entry.';
            AutoIncrement = true;
        }
        field(2; "Posting Date"; Date)
        {
            Caption = 'Posting Date';
            ToolTip = 'Specifies the accounting date of this entry.';
        }
        field(3; "Document Date"; Date)
        {
            Caption = 'Document Date';
            ToolTip = 'Specifies the document date of this entry.';
        }
        field(4; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            ToolTip = 'Specifies the document that produced this entry.';
        }
        field(5; "Entry Type"; Enum "Book Entry Type")
        {
            Caption = 'Entry Type';
            ToolTip = 'Specifies the type of book event recorded by this entry.';
        }
        field(6; "Book No."; Code[20])
        {
            Caption = 'Book No.';
            ToolTip = 'Specifies the book affected by this entry.';
            TableRelation = Book."No.";
        }
        field(7; Description; Text[100])
        {
            Caption = 'Description';
            ToolTip = 'Specifies a description for this entry.';
        }
        field(8; Quantity; Decimal)
        {
            Caption = 'Quantity';
            ToolTip = 'Specifies the quantity recorded by this entry.';
        }
        field(9; "Member No."; Code[20])
        {
            Caption = 'Member No.';
            ToolTip = 'Specifies the member involved in this entry. Relevant for Entry Type Loan and Return.';
            TableRelation = Member."No.";
        }
        field(10; "Due Date"; Date)
        {
            Caption = 'Due Date';
            ToolTip = 'Specifies the due date of the loan. Relevant for Entry Type Loan.';
        }
        field(11; Open; Boolean)
        {
            Caption = 'Open';
            ToolTip = 'Specifies whether this Loan entry is still open and has not yet been closed by a Return.';
        }
        field(12; "Closed by Entry No."; Integer)
        {
            Caption = 'Closed by Entry No.';
            ToolTip = 'Specifies the Entry No. of the Return entry that closed this Loan entry.';
            TableRelation = "Book Ledger Entry"."Entry No.";
        }
        field(13; "Source Code"; Code[10])
        {
            Caption = 'Source Code';
            ToolTip = 'Specifies the source code identifying the origin of this entry.';
            TableRelation = Microsoft.Foundation.AuditCodes."Source Code";
        }
        field(14; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            ToolTip = 'Specifies the reason code that explains why this entry was created.';
            TableRelation = Microsoft.Foundation.AuditCodes."Reason Code";
        }
        field(15; "User ID"; Code[50])
        {
            Caption = 'User ID';
            ToolTip = 'Specifies the user that created this entry.';
            DataClassification = EndUserIdentifiableInformation;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(BookPosting; "Book No.", "Posting Date") { }
        key(BookOpen; "Book No.", "Entry Type", Open) { }
        key(MemberPosting; "Member No.", "Posting Date") { }
        key(MemberOpen; "Member No.", Open) { }
        key(DocumentPosting; "Document No.", "Posting Date") { }
    }
}
