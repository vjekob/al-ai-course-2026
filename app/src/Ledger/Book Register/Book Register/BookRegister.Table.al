namespace Vjeko.Demos.Library;

table 50136 "Book Register"
{
    Caption = 'Book Register';
    DataClassification = CustomerContent;
    LookupPageId = "Book Registers";
    DrillDownPageId = "Book Registers";

    fields
    {
        field(1; "No."; Integer)
        {
            Caption = 'No.';
            ToolTip = 'Specifies the unique number of the register entry.';
            AutoIncrement = true;
        }
        field(2; "From Entry No."; Integer)
        {
            Caption = 'From Entry No.';
            ToolTip = 'Specifies the first Book Ledger Entry No. covered by this register entry.';
            TableRelation = "Book Ledger Entry"."Entry No.";
        }
        field(3; "To Entry No."; Integer)
        {
            Caption = 'To Entry No.';
            ToolTip = 'Specifies the last Book Ledger Entry No. covered by this register entry.';
            TableRelation = "Book Ledger Entry"."Entry No.";
        }
        field(4; "Creation Date"; DateTime)
        {
            Caption = 'Creation Date';
            ToolTip = 'Specifies when this register entry was created.';
        }
        field(5; "Source Code"; Code[10])
        {
            Caption = 'Source Code';
            ToolTip = 'Specifies the source code identifying the origin of the entries in this register.';
            TableRelation = Microsoft.Foundation.AuditCodes."Source Code";
        }
        field(6; "Journal Batch Name"; Code[10])
        {
            Caption = 'Journal Batch Name';
            ToolTip = 'Specifies the journal batch the entries were posted from. Empty when posted from a document.';
        }
        field(7; "User ID"; Code[50])
        {
            Caption = 'User ID';
            ToolTip = 'Specifies the user that posted the entries in this register.';
            DataClassification = EndUserIdentifiableInformation;
        }
        field(8; "Reason Code"; Code[10])
        {
            Caption = 'Reason Code';
            ToolTip = 'Specifies the reason code applied to the entries in this register.';
            TableRelation = Microsoft.Foundation.AuditCodes."Reason Code";
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
        key(Creation; "Creation Date") { }
        key(User; "User ID") { }
    }
}
